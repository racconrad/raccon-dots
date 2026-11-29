use std::path::Path;

use crate::menu::calendar::events::{events_path, load_events};
use crate::menu::calendar::view::snapshot;
use crate::util::watch::{emit_line, DirWatch};

pub fn watch(runtime: &Path) {
    let tracked = [runtime.join("calendar-date.json"), events_path()];
    let watcher = DirWatch::new(&tracked, &[]);
    let mut previous = String::new();
    loop {
        let frame = match load_events() {
            Ok(ev) => snapshot(runtime, Some(&ev), ""),
            Err(err) => snapshot(runtime, Some(&[]), &err),
        };
        let line = frame.to_string();
        if line != previous {
            if !emit_line(&line) { return; }
            previous = line;
        }
        // The periodic wake-up rolls the grid over at midnight.
        watcher.wait(15_000);
    }
}
