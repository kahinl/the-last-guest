extends RefCounted
## G24-G26 otel hikâye zinciri. Anahtar metinleri lang.csv'de hazır;
## burada yalnız "hangi etkileşimden sonra hangi ipucu, hangi hedef
## okunduysa atla" tablosu var. Oynatma çağıran tarafta (inspect_item /
## pistolPicking) Speech.say ile yapılır.
## Not: global class_name yerine preload kullanılıyor; headless runtime
## global class cache'ine bağımlı kalmamak için.

## flag_name -> [ipucu anahtarı, atlama bayrağı]
const AFTER := {
	"journal_01_read": ["journal_hint_2", "journal_02_read"],
	"journal_02_read": ["journal_hint_3", "journal_03_read"],
	"journal_03_read": ["journal_hint_4", "journal_04_read"],
	"journal_04_read": ["journal_hint_5", "journal_05_read"],
	"journal_05_read": ["journal_hint_tapes", "tape2_picked"],
	"bath_mirror_seen": ["bath_syringe_hint", "syringe_found"],
	"gift_bird_found": ["hint_room3", "journal_05_read"],
	"symptom3_done": ["hint_syringe_missing", "syringe_found"],
}


static func next_hint(source_flag: String) -> String:
	if not AFTER.has(source_flag):
		return ""
	var entry: Array = AFTER[source_flag]
	var key: String = entry[0]
	var skip_flag: String = entry[1]
	if GameState.story_hints_seen.has(key):
		return ""
	if skip_flag != "" and GameState.flag(skip_flag):
		return ""
	return key


static func mark_played(key: String) -> void:
	if key != "":
		GameState.story_hints_seen[key] = true
