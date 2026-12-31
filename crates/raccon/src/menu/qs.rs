use std::fs::{self, File};
use std::io;
use std::process::{Command, Stdio};
use std::thread;
use std::time::Duration;

use crate::dotfiles::quickshell::compat_mismatch;
use crate::util::{paths, watch::FileLock};

fn qs() -> Command {
    let mut command = Command::new("qs");
    command.args(["-c", "raccon"]).stdin(Stdio::null());
    command
}

pub fn qs_ipc(function: &str, args: &[&str]) -> Result<String, String> {
    let output = qs()
        .args(["ipc", "call", "raccon", function])
        .args(args)
        .output()
        .map_err(qs_error)?;
    let stdout = String::from_utf8_lossy(&output.stdout).trim().to_string();
    if output.status.success() {
        return Ok(stdout);
    }
    let stderr = String::from_utf8_lossy(&output.stderr);
    let message = [stderr.trim(), stdout.as_str()]
        .into_iter()
        .find(|s| !s.is_empty())
        .unwrap_or("Quickshell IPC did not respond.");
    Err(message.into())
}

pub fn qs_ensure() -> Result<(), String> {
    if qs_ipc("ping", &[]).is_ok() {
        return Ok(());
    }
    let _lock = FileLock::lock(&paths::runtime_root().join("raccon-quickshell-start.lock"))
        .ok_or("Could not lock Quickshell startup.")?;
    if qs_ipc("ping", &[]).is_ok() {
        return Ok(());
    }

    let log_path = paths::runtime_root().join("raccon-quickshell-start.log");
    let stderr_io = File::create(&log_path)
        .map(Stdio::from)
        .unwrap_or_else(|_| Stdio::null());

    let status = qs()
        .args(["--no-duplicate", "--daemonize"])
        .stdout(Stdio::null())
        .stderr(stderr_io)
        .status()
        .map_err(qs_error)?;
    if !status.success() {
        let log = fs::read_to_string(&log_path).unwrap_or_default();
        return Err(format_startup_failure(
            &format!("Quickshell exited with {status}."),
            &log,
            compat_mismatch(&paths::home_dir()).as_deref(),
        ));
    }
    // The instance can exist before its QML handler is registered.
    for _ in 0..40 {
        if qs_ipc("ping", &[]).is_ok() {
            return Ok(());
        }
        thread::sleep(Duration::from_millis(50));
    }
    let log = fs::read_to_string(&log_path).unwrap_or_default();
    Err(format_startup_failure(
        "The raccon Quickshell instance did not respond; check qs -c raccon log.",
        &log,
        compat_mismatch(&paths::home_dir()).as_deref(),
    ))
}

fn format_startup_failure(base: &str, stderr_log: &str, mismatch: Option<&str>) -> String {
    let mut parts = vec![base.to_string()];
    if let Some(line) = stderr_log
        .lines()
        .map(str::trim)
        .find(|line| !line.is_empty())
    {
        parts.push(format!("stderr: {line}"));
    }
    if let Some(note) = mismatch {
        parts.push(note.to_string());
    }
    parts.join(" ")
}

fn qs_error(error: io::Error) -> String {
    format!("Could not run qs: {error}")
}

#[cfg(test)]
mod tests {
    use super::format_startup_failure;

    #[test]
    fn startup_failure_includes_stderr_and_version_mismatch() {
        let msg = format_startup_failure(
            "Quickshell exited with exit status: 1.",
            "\nERROR scene: Failed to load shell.qml\nmore detail\n",
            Some("Quickshell 0.4.0 is outside the tested range (>=0.3.0 <0.4.0) for these dotfiles."),
        );
        assert!(msg.contains("exit status: 1"));
        assert!(msg.contains("stderr: ERROR scene: Failed to load shell.qml"));
        assert!(msg.contains("outside the tested range"));
    }

    #[test]
    fn startup_failure_stays_clean_when_log_and_mismatch_are_empty() {
        let msg = format_startup_failure("base error", "   \n", None);
        assert_eq!(msg, "base error");
    }
}
