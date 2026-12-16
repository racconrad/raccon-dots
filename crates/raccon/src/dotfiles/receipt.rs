use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::fs;
use std::path::Path;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ReceiptFileEntry {
    pub sha256: String,
    pub mode: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Receipt {
    pub schema: u32,
    pub name: String,
    pub version: String,
    pub modules: Vec<String>,
    pub choices: HashMap<String, String>,
    #[serde(default)]
    pub files: HashMap<String, ReceiptFileEntry>,
    #[serde(default)]
    pub installed_at: Option<String>,
}

pub fn read_receipt(home: &Path) -> Option<Receipt> {
    let path = home.join(".rdot");
    if let Ok(content) = fs::read_to_string(&path) {
        if let Ok(receipt) = serde_json::from_str::<Receipt>(&content) {
            return Some(receipt);
        }
    }
    None
}
