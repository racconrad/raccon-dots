use serde::{Deserialize, Serialize};
use std::fs;
use std::path::PathBuf;

use crate::menu::calendar::date::parse_iso;
use crate::util::paths::share_dir;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CalendarEvent {
    pub id: String,
    pub date: String,
    pub title: String,
}

pub fn events_path() -> PathBuf {
    share_dir().join("events.json")
}

pub fn load_events() -> Result<Vec<CalendarEvent>, String> {
    let path = events_path();
    let content = match fs::read_to_string(&path) {
        Ok(c) => c,
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => return Ok(Vec::new()),
        Err(_) => return Err("Could not read the agenda. Your events file was preserved.".into()),
    };
    let rows: Vec<CalendarEvent> = serde_json::from_str(&content)
        .map_err(|_| "Could not read the agenda. Your events file was preserved.".to_string())?;
    for row in &rows {
        if parse_iso(&row.date).is_none() {
            return Err("An event has an invalid date. Your events file was preserved.".into());
        }
    }
    Ok(rows)
}
