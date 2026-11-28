extends RefCounted
class_name OtkatCosmeticInventory
## Local prototype inventory. Server-authoritative ownership is required for online play.

const SAVE_PATH := "user://otkat_hide_seek_inventory.json"

var owned_weapons: Array[String] = []
var owned_skins: Array[String] = []
var equipped_skins: Dictionary = {}
var owned_character_skins: Array[String] = []
var equipped_character_skin: String = "survivor_default"
var owned_signal_effects: Array[String] = ["basic_whistle"]
var owned_maps: Array[String] = ["mall_abandoned"]
var equipped_signal_effect: String = "basic_whistle"
var credits: int = 0

func _init() -> void:
	load_inventory()

func owns_weapon(weapon_id: String) -> bool:
	return owned_weapons.has(weapon_id)

func owns_skin(skin_id: String) -> bool:
	return owned_skins.has(skin_id)

func unlock_weapon(weapon_id: String) -> void:
	if not owned_weapons.has(weapon_id):
		owned_weapons.append(weapon_id)
		save_inventory()

func unlock_skin(skin_id: String) -> void:
	if not owned_skins.has(skin_id):
		owned_skins.append(skin_id)
		save_inventory()

func equip_skin(weapon_id: String, skin_id: String) -> bool:
	if not owns_weapon(weapon_id) or not owns_skin(skin_id):
		return false
	equipped_skins[weapon_id] = skin_id
	save_inventory()
	return true

func get_equipped_skin(weapon_id: String) -> String:
	return str(equipped_skins.get(weapon_id, ""))

func owns_character_skin(skin_id: String) -> bool:
	return owned_character_skins.has(skin_id)

func unlock_character_skin(skin_id: String) -> void:
	if not owns_character_skin(skin_id):
		owned_character_skins.append(skin_id)
		save_inventory()

func equip_character_skin(skin_id: String) -> bool:
	if not owns_character_skin(skin_id):
		return false
	equipped_character_skin = skin_id
	save_inventory()
	return true

func owns_map(map_id: String) -> bool:
	return owned_maps.has(map_id)

func unlock_map(map_id: String) -> void:
	if not owns_map(map_id):
		owned_maps.append(map_id)
		save_inventory()

func owns_signal_effect(effect_id: String) -> bool:
	return owned_signal_effects.has(effect_id)

func unlock_signal_effect(effect_id: String) -> void:
	if not owns_signal_effect(effect_id):
		owned_signal_effects.append(effect_id)
		save_inventory()

func equip_signal_effect(effect_id: String) -> bool:
	if not owns_signal_effect(effect_id):
		return false
	equipped_signal_effect = effect_id
	save_inventory()
	return true

func add_credits(amount: int) -> void:
	credits = maxi(0, credits + amount)
	save_inventory()

func spend_credits(amount: int) -> bool:
	if amount < 0 or credits < amount:
		return false
	credits -= amount
	save_inventory()
	return true

func save_inventory() -> void:
	var payload := {
		"version": 4,
		"credits": credits,
		"owned_weapons": owned_weapons,
		"owned_skins": owned_skins,
		"equipped_skins": equipped_skins,
		"owned_character_skins": owned_character_skins,
		"equipped_character_skin": equipped_character_skin,
		"owned_signal_effects": owned_signal_effects,
		"equipped_signal_effect": equipped_signal_effect,
		"owned_maps": owned_maps
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(payload))

func load_inventory() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	credits = maxi(0, int(parsed.get("credits", 0)))
	owned_weapons.clear()
	for item in parsed.get("owned_weapons", []):
		owned_weapons.append(str(item))
	owned_skins.clear()
	for item in parsed.get("owned_skins", []):
		owned_skins.append(str(item))
	equipped_skins = parsed.get("equipped_skins", {}).duplicate(true)
	owned_character_skins.clear()
	for item in parsed.get("owned_character_skins", []):
		owned_character_skins.append(str(item))
	equipped_character_skin = str(parsed.get("equipped_character_skin", "survivor_default"))
	owned_signal_effects.clear()
	for effect_id in parsed.get("owned_signal_effects", ["basic_whistle"]):
		owned_signal_effects.append(str(effect_id))
	owned_maps.clear()
	for map_id in parsed.get("owned_maps", ["mall_abandoned"]):
		owned_maps.append(str(map_id))
	if not owned_maps.has("mall_abandoned"):
		owned_maps.append("mall_abandoned")
	if not owned_signal_effects.has("basic_whistle"):
		owned_signal_effects.append("basic_whistle")
	equipped_signal_effect = str(parsed.get("equipped_signal_effect", "basic_whistle"))
	if not owned_signal_effects.has(equipped_signal_effect):
		equipped_signal_effect = "basic_whistle"
	if not owned_character_skins.has("survivor_default"):
		owned_character_skins.append("survivor_default")
	if not owned_character_skins.has(equipped_character_skin):
		equipped_character_skin = "survivor_default"
