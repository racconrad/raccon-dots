//! Checks for the Hyprland binds: scripts they call, canvas commands the daemon understands, repeated keys.
//! Binds run through `exec_cmd`, which hides every failure, so a broken bind otherwise just does nothing.

use serde_json::Value;
use std::collections::BTreeMap;
use std::fs;
use std::os::unix::fs::PermissionsExt;
use std::path::{Path, PathBuf};
use std::process::Command;

use crate::dotfiles::doctor::DiagnosticCheck;

fn check(name: &str, bad: Vec<String>, ok: String, fail_status: &str, hint: &str) -> DiagnosticCheck {
    let clean = bad.is_empty();
    DiagnosticCheck {
        category: "Binds".into(),
        name: name.into(),
        status: if clean { "ok".into() } else { fail_status.into() },
        detail: if clean { ok } else { bad.join(", ") },
        hint: if clean { String::new() } else { hint.into() },
    }
}

fn lua_files(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(entries) = fs::read_dir(dir) else { return };
    for path in entries.filter_map(|e| e.ok()).map(|e| e.path()) {
        if path.is_dir() {
            lua_files(&path, out);
        } else if path.extension().is_some_and(|e| e == "lua") {
            out.push(path);
        }
    }
}

/// Names after `~/.local/bin/` in a Lua file.
pub fn referenced_scripts(text: &str) -> Vec<String> {
    let mut names: Vec<String> = text
        .split("~/.local/bin/")
        .skip(1)
        .map(|rest| rest.chars().take_while(|c| c.is_ascii_alphanumeric() || "-_.".contains(*c)).collect::<String>())
        .filter(|n| !n.is_empty())
        .collect();
    names.sort();
    names.dedup();
    names
}

/// First word of every `canvas("...")` call.
pub fn canvas_words(text: &str) -> Vec<String> {
    let mut words: Vec<String> = text
        .split("canvas(\"")
        .skip(1)
        .map(|rest| rest.chars().take_while(|c| c.is_ascii_lowercase() || *c == '-').collect::<String>())
        .filter(|w| !w.is_empty())
        .collect();
    words.sort();
    words.dedup();
    words
}

/// Keys bound more than once by consuming binds (a non-consuming bind may share its key).
pub fn duplicate_binds(binds: &Value) -> Vec<String> {
    let mut groups: BTreeMap<String, u32> = BTreeMap::new();
    for b in binds.as_array().into_iter().flatten() {
        if b["non_consuming"].as_bool() == Some(true) {
            continue;
        }
        let key = format!(
            "mods {} + {}{}",
            b["modmask"], b["key"].as_str().unwrap_or("?"), if b["release"].as_bool() == Some(true) { " (release)" } else { "" }
        );
        *groups.entry(key).or_default() += 1;
    }
    groups.into_iter().filter(|(_, n)| *n > 1).map(|(k, n)| format!("{k} x{n}")).collect()
}

fn command_output(program: &str, args: &[&str]) -> Option<String> {
    let out = Command::new(program).args(args).output().ok()?;
    Some(String::from_utf8_lossy(&out.stdout).into_owned() + &String::from_utf8_lossy(&out.stderr))
}

pub fn binds_checks(home: &Path) -> Vec<DiagnosticCheck> {
    let mut files = Vec::new();
    lua_files(&home.join(".config/hypr"), &mut files);
    let text: String = files.iter().filter_map(|f| fs::read_to_string(f).ok()).collect::<Vec<_>>().join("\n");
    let bin = home.join(".local/bin");

    let missing: Vec<String> = referenced_scripts(&text)
        .into_iter()
        .filter(|n| !fs::metadata(bin.join(n)).is_ok_and(|m| m.is_file() && m.permissions().mode() & 0o111 != 0))
        .collect();
    let mut checks = vec![check(
        "Scripts",
        missing.iter().map(|n| format!("~/.local/bin/{n}")).collect(),
        "Every script the binds call is installed.".into(),
        "fail",
        "Run './install.sh --update' or reinstall the hyprland and desktop modules.",
    )];

    // The wrapper forwards what it does not handle, so a word is known if either the daemon or the wrapper names it.
    let daemon = command_output(&bin.join("hypr-canvas").to_string_lossy(), &["--help"]);
    let wrapper = fs::read_to_string(bin.join("raccon-canvas")).unwrap_or_default();
    match daemon {
        Some(help) => {
            let unknown: Vec<String> = canvas_words(&text)
                .into_iter()
                .filter(|w| !help.contains(w.as_str()) && !wrapper.contains(&format!("{w})")) && !wrapper.contains(&format!("|{w}")) && !wrapper.contains(&format!("{w}|")))
                .collect();
            checks.push(check(
                "Canvas commands",
                unknown,
                "The daemon or wrapper understands every canvas command the binds send.".into(),
                "fail",
                "Rebuild hypr-canvas (make install) or reinstall the hyprland module.",
            ));
        }
        None => checks.push(DiagnosticCheck {
            category: "Binds".into(),
            name: "Canvas commands".into(),
            status: "warn".into(),
            detail: "hypr-canvas is not installed.".into(),
            hint: "Run './install.sh --setup hypr-canvas'.".into(),
        }),
    }

    if let Some(json) = command_output("hyprctl", &["binds", "-j"]).and_then(|t| serde_json::from_str::<Value>(&t).ok()) {
        checks.push(check("Repeated keys", duplicate_binds(&json), format!("{} binds, none share a key.", json.as_array().map_or(0, Vec::len)), "warn", "Remove or change one of the binds."));
    }
    checks
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn finds_scripts_and_canvas_words() {
        let t = "run(\"~/.local/bin/raccon-clip\") exec(\"~/.local/bin/raccon-float display\") canvas(\"zoom in\") canvas(\"drag-start pan\")";
        assert_eq!(referenced_scripts(t), ["raccon-clip", "raccon-float"]);
        assert_eq!(canvas_words(t), ["drag-start", "zoom"]);
    }

    #[test]
    fn only_consuming_duplicates_count() {
        let b: Value = serde_json::from_str(
            r#"[{"modmask":64,"key":"A","non_consuming":false},{"modmask":64,"key":"A","non_consuming":false},
                {"modmask":64,"key":"mouse:272","non_consuming":false},{"modmask":64,"key":"mouse:272","non_consuming":true}]"#,
        )
        .unwrap();
        assert_eq!(duplicate_binds(&b), ["mods 64 + A x2"]);
    }
}
