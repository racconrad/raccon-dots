use std::fs;
use std::path::Path;
use std::process::{Command, Stdio};

use crate::dotfiles::doctor::DiagnosticCheck;

pub const DEFAULT_COMPAT: &str = ">=0.3.0 <0.4.0";

pub type Semver = (u32, u32, u32);

pub fn parse_version(raw: &str) -> Option<Semver> {
    for token in raw.split(|c: char| !(c.is_ascii_alphanumeric() || c == '.')) {
        let cleaned = token.trim_start_matches('v').trim_end_matches('.');
        let mut parts = cleaned.split('.');
        let major: u32 = match parts.next().and_then(|p| p.parse().ok()) {
            Some(v) => v,
            None => continue,
        };
        let minor: u32 = match parts.next().and_then(|p| p.parse().ok()) {
            Some(v) => v,
            None => continue,
        };
        let patch: u32 = parts
            .next()
            .and_then(|p| p.parse().ok())
            .unwrap_or(0);
        return Some((major, minor, patch));
    }
    None
}

pub fn format_version((major, minor, patch): Semver) -> String {
    format!("{major}.{minor}.{patch}")
}

pub fn version_satisfies(version: Semver, range: &str) -> bool {
    let mut matched_any = false;
    for clause in range.split(|c: char| c.is_whitespace() || c == ',') {
        let clause = clause.trim();
        if clause.is_empty() {
            continue;
        }
        let (op, rest) = if let Some(r) = clause.strip_prefix(">=") {
            (">=", r)
        } else if let Some(r) = clause.strip_prefix("<=") {
            ("<=", r)
        } else if let Some(r) = clause.strip_prefix('>') {
            (">", r)
        } else if let Some(r) = clause.strip_prefix('<') {
            ("<", r)
        } else if let Some(r) = clause.strip_prefix('=') {
            ("=", r)
        } else {
            ("=", clause)
        };
        let target = match parse_version(rest) {
            Some(v) => v,
            None => return false,
        };
        matched_any = true;
        let ok = match op {
            ">=" => version >= target,
            "<=" => version <= target,
            ">" => version > target,
            "<" => version < target,
            "=" => version == target,
            _ => false,
        };
        if !ok {
            return false;
        }
    }
    matched_any
}

pub fn expected_compat(home: &Path) -> String {
    let path = home.join(".config/quickshell/raccon/release.json");
    if let Ok(content) = fs::read_to_string(path) {
        if let Ok(json) = serde_json::from_str::<serde_json::Value>(&content) {
            if let Some(range) = json.get("quickshell").and_then(|v| v.as_str()) {
                let trimmed = range.trim();
                if !trimmed.is_empty() {
                    return trimmed.to_string();
                }
            }
        }
    }
    DEFAULT_COMPAT.to_string()
}

pub fn installed_version() -> Result<Semver, String> {
    let output = Command::new("qs")
        .arg("--version")
        .stdin(Stdio::null())
        .output()
        .map_err(|e| format!("Could not run qs --version: {e}"))?;
    let combined = format!(
        "{} {}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
    parse_version(&combined)
        .ok_or_else(|| format!("Unrecognized qs --version output: {}", combined.trim()))
}

pub fn compat_mismatch(home: &Path) -> Option<String> {
    let version = installed_version().ok()?;
    let range = expected_compat(home);
    if version_satisfies(version, &range) {
        None
    } else {
        Some(format!(
            "Quickshell {} is outside the tested range ({}) for these dotfiles.",
            format_version(version),
            range
        ))
    }
}

pub fn version_check(home: &Path) -> DiagnosticCheck {
    let range = expected_compat(home);
    match installed_version() {
        Ok(version) if version_satisfies(version, &range) => DiagnosticCheck {
            category: "Quickshell".into(),
            name: "Version".into(),
            status: "ok".into(),
            detail: format!("Quickshell {} satisfies {}.", format_version(version), range),
            hint: String::new(),
        },
        Ok(version) => DiagnosticCheck {
            category: "Quickshell".into(),
            name: "Version".into(),
            status: "warn".into(),
            detail: format!(
                "Quickshell {} is outside the tested range ({}).",
                format_version(version),
                range
            ),
            hint: "Update raccon-dots or check QML compatibility for this Quickshell release.".into(),
        },
        Err(reason) => DiagnosticCheck {
            category: "Quickshell".into(),
            name: "Version".into(),
            status: "warn".into(),
            detail: reason,
            hint: format!("Expected Quickshell {range}."),
        },
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_arch_and_plain_version_strings() {
        assert_eq!(
            parse_version("Quickshell 0.3.2 (revision , distributed by Arch Linux)"),
            Some((0, 3, 2))
        );
        assert_eq!(parse_version("quickshell 0.4.0-1.1"), Some((0, 4, 0)));
        assert_eq!(parse_version("v0.3"), Some((0, 3, 0)));
        assert_eq!(parse_version("no version here"), None);
    }

    #[test]
    fn evaluates_semver_ranges() {
        assert!(version_satisfies((0, 3, 0), ">=0.3.0 <0.4.0"));
        assert!(version_satisfies((0, 3, 2), ">=0.3.0 <0.4.0"));
        assert!(!version_satisfies((0, 2, 9), ">=0.3.0 <0.4.0"));
        assert!(!version_satisfies((0, 4, 0), ">=0.3.0 <0.4.0"));
        assert!(!version_satisfies((0, 3, 2), ""));
    }
}
