extends Node3D

const MallBuilder = preload("res://scripts/mall_builder.gd")
const PlayerController = preload("res://scripts/player.gd")
const HunterController = preload("res://scripts/hunter.gd")
const AbilityManager = preload("res://scripts/prop_abilities.gd")
const WeaponRuntime = preload("res://scripts/weapon_runtime.gd")
const ArsenalRegistry = preload("res://scripts/arsenal_registry.gd")
const InventoryManager = preload("res://scripts/cosmetic_inventory.gd")
const FriendsNetwork = preload("res://scripts/friends_network.gd")
const CharacterCosmetics = preload("res://scripts/character_cosmetics.gd")
const MapRegistry = preload("res://scripts/map_registry.gd")

const PREP_TIME := 12.0
const ROUND_TIME := 150.0
const ESCAPE_TIME := 45.0
const SENSITIVITY_STEPS := [0.0016, 0.0024, 0.0032, 0.004]
const FOV_STEPS := [70.0, 78.0, 88.0]
const SIGNAL_EFFECTS := [
	{"id": "basic_whistle", "name": "Обычный свист", "reward": 5, "cost": 0, "duration": 5.0, "description": "Короткий сигнал. Охотник проверит твоё укрытие."},
	{"id": "loud_whistle", "name": "Громкий свист", "reward": 10, "cost": 35, "duration": 9.0, "description": "Громкий импульс: охотник дольше ищет источник."},
	{"id": "confetti_pop", "name": "Конфетти-хлопушка", "reward": 15, "cost": 65, "duration": 7.0, "description": "Яркий хлопок и небольшое облако конфетти."},
	{"id": "sky_balloon", "name": "Воздушный шар", "reward": 20, "cost": 100, "duration": 8.0, "description": "Большой шар поднимается над укрытием вместе с конфетти."}
]
const DIFFICULTIES := [
	{"name": "ЛЕГКО", "hunt_speed": 4.4, "patrol_speed": 2.0, "detection_range": 14.0, "round_time": 120.0},
	{"name": "НОРМАЛЬНО", "hunt_speed": 5.6, "patrol_speed": 2.4, "detection_range": 19.0, "round_time": 150.0},
	{"name": "СЛОЖНО", "hunt_speed": 6.8, "patrol_speed": 2.8, "detection_range": 24.0, "round_time": 180.0}
]
const ACHIEVEMENT_LABELS := {
	"first_hide": "Первое укрытие",
	"first_win": "Первая победа",
	"hunter_slayer": "Охотник повержен",
	"first_ability": "Тактический трюк",
	"first_cache": "Первая находка",
	"vending_explorer": "Последний перекус",
	"trash_tosser": "Чистота — дело рук",
	"flower_fall": "Не стой на пути",
	"mall_abandoned_egg": "Тайна заброшенного ТЦ",
	"mall_blackout_egg": "Свет во тьме",
	"mall_neon_egg": "Неоновый секрет",
	"egg_collector": "Коллекционер пасхалок",
	"mall_interactor": "Любопытный посетитель",
	"all_objects": "Потрогал всё вокруг",
	"three_caches": "Охотник за тайниками",
	"five_wins": "Опытный выживший",
	"ten_hides": "Мастер маскировки",
	"three_abilities": "Тактический специалист",
	"first_escape": "Успешный побег",
	"no_noise_escape": "Тихий выход",
	"all_eggs": "Хранитель секретов",
	"relay_first_part": "Первая деталь",
	"relay_repaired": "Сборщик реликвии",
	"secret_door_open": "За закрытой дверью",
	"secret_room_reward": "Сокровище заброшенного ТЦ",
	"coffee_spill": "Кофе больше не спасти",
	"fallen_furniture": "Мебель не пережила ночь",
	"glass_breaker": "Хрупкое наследие",
	"repair_quest_complete": "Секретный маршрут открыт"
}
var sensitivity_index := 1
var fov_index := 1
var difficulty_index := 1
var round_duration := ROUND_TIME

var player: HideAndSeekPlayer
var hunter: MallHunter
var abilities: OtkatPropAbilities
var weapon_runtime: OtkatWeaponRuntime
var inventory: OtkatCosmeticInventory
var mall: AbandonedMallBuilder
var extraction_area: Area3D
var total_wins := 0
var total_losses := 0
var dev_test_points := 0
var achievements: Array[String] = []
var selected_weapon_id := "ap_scout"
var selected_map_id := "mall_abandoned"
var loot_nodes: Array[Node3D] = []
var collected_easter_eggs: Array[String] = []
var interacted_object_kinds: Array[String] = []
var collected_cache_count := 0
var hide_count := 0
var ability_use_count := 0
var quiet_escape_ready := true
var secret_parts: Array[String] = []
var secret_module_ready := false
var secret_module_picked_up := false
var secret_door_open := false
var secret_reward_claimed := false
var ability_buttons: Array[Button] = []
var weapon_buttons: Array[Button] = []
var ammo_label: Label
var hunter_health_label: Label
var victory_message := "Ты добрался до выхода и выбрался из торгового центра."
var pending_fire := false
var round_phase := "prepare"
var phase_time := PREP_TIME
var finished := false
var round_active := false
var escape_timed_out := false
var disguised := false
var disguise_visual: Node3D
var whistle_cooldown := 0.0
var whistles_used_this_round := 0
var signal_menu: PopupMenu
var chat_panel: PanelContainer
var chat_log: RichTextLabel
var chat_input: LineEdit
var chat_button: Button
var disguise_menu_button: Button
var hud_timer: Label
var hud_status: Label
var hud_hint: Label
var stamina_label: Label
var screen_layer: CanvasLayer
var friends_network: OtkatFriendsNetwork
var friends_address_input: LineEdit
var friends_room_name_input: LineEdit
var friends_password_input: LineEdit
var friends_port_input: LineEdit
var friends_status_label: Label

func _ready() -> void:
	friends_network = FriendsNetwork.new()
	friends_network.name = "FriendsNetwork"
	add_child(friends_network)
	friends_network.connection_status_changed.connect(_on_friends_connection_status)
	friends_network.chat_message_received.connect(_on_chat_message_received)
	_load_selected_map()
	_build_world()
	_spawn_characters()
	_restore_secret_quest_objects()
	_hide_collected_map_easter_egg()
	_reset_loot_caches()
	_build_hud()
	_build_main_menu()

func _build_world() -> void:
	mall = MallBuilder.new()
	mall.name = "AbandonedShoppingMall"
	add_child(mall)
	mall.build(selected_map_id)
	extraction_area = Area3D.new()
	extraction_area.name = "ExtractionZone"
	extraction_area.position = Vector3(0, 1.0, -32.0)
	extraction_area.collision_layer = 0
	extraction_area.collision_mask = 1
	var extraction_shape := CollisionShape3D.new()
	var extraction_box := BoxShape3D.new()
	extraction_box.size = Vector3(8.5, 2.4, 5.0)
	extraction_shape.shape = extraction_box
	extraction_area.add_child(extraction_shape)
	extraction_area.body_entered.connect(_on_extraction_body_entered)
	add_child(extraction_area)

func _restore_secret_quest_objects() -> void:
	if selected_map_id != "mall_abandoned":
		return
	for item in mall.interactable_nodes.duplicate():
		if not is_instance_valid(item):
			continue
		var kind := str(item.get_meta("interaction_kind", ""))
		if kind == "relay_part" and secret_parts.has(str(item.get_meta("part_id", ""))):
			mall.interactable_nodes.erase(item)
			item.queue_free()
		elif kind == "secret_door":
			if secret_door_open:
				item.rotation.y = -1.35
				item.set_meta("door_open", true)
			else:
				item.set_meta("door_open", false)
		elif kind == "secret_reward" and secret_reward_claimed:
			mall.interactable_nodes.erase(item)
			item.queue_free()
	if secret_module_ready and not secret_module_picked_up:
		_spawn_secret_power_module()

func _spawn_secret_power_module() -> void:
	if not is_instance_valid(mall):
		return
	for item in mall.interactable_nodes:
		if is_instance_valid(item) and str(item.get_meta("interaction_kind", "")) == "power_module":
			return
	var module := Node3D.new()
	module.name = "RelayPowerModule"
	module.position = Vector3(-21.6, 0.62, -8.0)
	module.set_meta("interaction_kind", "power_module")
	module.set_meta("interaction_title", "Энергетический модуль")
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.42, 0.28, 0.24)
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#58c9c4")
	material.metallic = 0.55
	material.roughness = 0.28
	material.emission_enabled = true
	material.emission = Color("#318e91")
	material.emission_energy_multiplier = 0.8
	visual.material_override = material
	module.add_child(visual)
	var glow := OmniLight3D.new()
	glow.light_color = Color("#58c9c4")
	glow.light_energy = 0.55
	glow.omni_range = 2.0
	module.add_child(glow)
	mall.add_child(module)
	mall.interactable_nodes.append(module)

func _spawn_characters() -> void:
	player = PlayerController.new()
	player.name = "Survivor"
	player.position = Vector3(-23.0, 0.1, 17.0)
	player.interact_callback = Callable(self, "_toggle_disguise")
	player.noise_emitted.connect(_on_player_noise)
	add_child(player)
	player.set_physics_process(false)
	player.set_process_input(false)
	var touch_controls := player.get_node_or_null("TouchControls")
	if touch_controls:
		touch_controls.visible = false

	hunter = HunterController.new()
	hunter.name = "MallHunter"
	hunter.position = Vector3(23.0, 0.1, -17.0)
	hunter.set_physics_process(false)
	hunter.target = player
	hunter.caught_survivor.connect(_on_player_caught)
	hunter.hunter_defeated.connect(_on_hunter_defeated)
	add_child(hunter)

	inventory = InventoryManager.new()
	if not inventory.owns_weapon("ap_scout"):
		inventory.unlock_weapon("ap_scout")
	if not inventory.owns_skin("ap_scout_tape"):
		inventory.unlock_skin("ap_scout_tape")
	inventory.equip_skin("ap_scout", "ap_scout_tape")
	_load_profile_stats()
	if not inventory.owns_character_skin("survivor_default"):
		inventory.unlock_character_skin("survivor_default")
	CharacterCosmetics.apply_to(player, inventory.equipped_character_skin)

	weapon_runtime = WeaponRuntime.new()
	weapon_runtime.name = "SurvivorWeapon"
	weapon_runtime.shooter = player
	weapon_runtime.position = Vector3(0.32, -0.25, -0.55)
	player.camera.add_child(weapon_runtime)
	player.weapon_mount = weapon_runtime
	player.fire_callback = Callable(self, "_fire_weapon")
	weapon_runtime.target_hit.connect(_on_weapon_hit)
	weapon_runtime.ammo_changed.connect(_on_ammo_changed)
	weapon_runtime.weapon_blocked.connect(_on_weapon_blocked)
	weapon_runtime.equip("apocalypse", selected_weapon_id, inventory.get_equipped_skin(selected_weapon_id))
	weapon_runtime.set_process(false)

	abilities = AbilityManager.new()
	abilities.name = "PropAbilities"
	abilities.set_process(false)
	add_child(abilities)
	abilities.decoy_created.connect(_on_decoy_created)
	abilities.hunter_frozen.connect(_on_hunter_frozen)
	abilities.hunter_bagged.connect(_on_hunter_bagged)
	abilities.ability_used.connect(_on_ability_used)
	abilities.ability_blocked.connect(_on_ability_blocked)

func _reset_loot_caches() -> void:
	for node in loot_nodes:
		if is_instance_valid(node):
			node.queue_free()
	loot_nodes.clear()
	var cache_positions := [
		Vector3(-14.0, 0.0, -5.0),
		Vector3(4.0, 0.0, 17.0),
		Vector3(19.0, 0.0, -4.0)
	]
	for point in cache_positions:
		var cache := Node3D.new()
		cache.name = "AbandonedSupplyCache"
		cache.position = point
		var box := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		box_mesh.size = Vector3(0.52, 0.38, 0.42)
		box.mesh = box_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("#b88b3d")
		material.metallic = 0.42
		material.roughness = 0.34
		material.emission_enabled = true
		material.emission = Color("#6b4718")
		material.emission_energy_multiplier = 0.45
		box.material_override = material
		box.position.y = 0.48
		cache.add_child(box)
		var beacon := OmniLight3D.new()
		beacon.position.y = 0.85
		beacon.light_color = Color("#e5b95e")
		beacon.light_energy = 0.35
		beacon.omni_range = 2.8
		cache.add_child(beacon)
		add_child(cache)
		loot_nodes.append(cache)

func _try_interact_with_world_object() -> bool:
	if not is_instance_valid(mall) or not is_instance_valid(player):
		return false
	var nearest: Node3D
	var nearest_distance := 2.6
	for item in mall.interactable_nodes:
		if not is_instance_valid(item) or not item.visible:
			continue
		var distance := player.global_position.distance_to(item.global_position)
		if distance <= nearest_distance:
			nearest = item
			nearest_distance = distance
	if nearest == null:
		return false
	var kind := str(nearest.get_meta("interaction_kind", ""))
	var title := str(nearest.get_meta("interaction_title", "Предмет"))
	if kind == "easter_egg":
		var map_id := str(nearest.get_meta("easter_map_id", selected_map_id))
		nearest.queue_free()
		if not collected_easter_eggs.has(map_id):
			collected_easter_eggs.append(map_id)
		inventory.add_credits(75)
		_unlock_achievement(map_id + "_egg")
		var egg_count := 0
		for egg_id in ["mall_abandoned_egg", "mall_blackout_egg", "mall_neon_egg"]:
			if achievements.has(egg_id):
				egg_count += 1
		if egg_count >= 3:
			_unlock_achievement("egg_collector")
			_unlock_achievement("all_eggs")
		hud_status.text = "ПАСХАЛЬНЫЙ ПРЕДМЕТ: %s  +75 КРЕДИТОВ" % title
		_play_game_sound("ability")
		return true
	if kind == "relay_part":
		var part_id := str(nearest.get_meta("part_id", ""))
		nearest.queue_free()
		if not secret_parts.has(part_id):
			secret_parts.append(part_id)
			_save_profile_stats()
		if secret_parts.size() == 1:
			_unlock_achievement("relay_first_part")
		if secret_parts.size() >= 3:
			_unlock_achievement("relay_repaired")
			hud_status.text = "Все три детали собраны! Отнеси их к старому торговому автомату."
		else:
			hud_status.text = "Найдена деталь: %s (%d/3)" % [title, secret_parts.size()]
		_play_game_sound("interact")
		return true
	if kind == "power_module":
		secret_module_picked_up = true
		nearest.queue_free()
		_save_profile_stats()
		hud_status.text = "ЭНЕРГЕТИЧЕСКИЙ МОДУЛЬ ПОЛУЧЕН. Отнеси его к запертой технической двери."
		_play_game_sound("ability")
		return true
	if kind == "secret_door":
		if secret_door_open:
			hud_status.text = "Техническая дверь уже открыта."
			return true
		if not secret_module_picked_up:
			hud_status.text = "Дверь заперта. Обменяй три детали у автомата и забери энергетический модуль."
			return true
		secret_door_open = true
		nearest.set_meta("door_open", true)
		nearest.rotation.y = -1.35
		_save_profile_stats()
		_unlock_achievement("secret_door_open")
		_unlock_achievement("repair_quest_complete")
		hud_status.text = "Дверь открыта! Внутри спрятана реликвия OTKAT."
		_play_game_sound("ability")
		return true
	if kind == "secret_reward":
		if not secret_door_open or secret_reward_claimed:
			hud_status.text = "Реликвия пока недоступна."
			return true
		secret_reward_claimed = true
		nearest.queue_free()
		inventory.add_credits(300)
		dev_test_points += 150
		_save_profile_stats()
		_unlock_achievement("secret_room_reward")
		hud_status.text = "ЗОЛОТАЯ ЭМБЛЕМА OTKAT: +300 МОНЕТ, +150 БОНУСНЫХ ОЧКОВ!"
		_play_game_sound("ability")
		return true
	if not interacted_object_kinds.has(kind):
		interacted_object_kinds.append(kind)
	match kind:
		"vending":
			if selected_map_id == "mall_abandoned" and secret_parts.size() >= 3 and not secret_module_ready:
				secret_module_ready = true
				secret_module_picked_up = false
				_spawn_secret_power_module()
				_save_profile_stats()
				hud_status.text = "Автомат обменял три детали на энергетический модуль. Забери его и неси к технической двери!"
				_unlock_achievement("relay_repaired")
			else:
				nearest.rotate_y(0.18)
				nearest.position.z += 0.18
				inventory.add_credits(5)
				_unlock_achievement("vending_explorer")
				hud_status.text = "Ты ударил по автомату. Он загудел и выдал +5 кредитов."
			_play_game_sound("interact")
		"trash":
			nearest.rotation.z = -0.95
			_unlock_achievement("trash_tosser")
			hud_status.text = "Ты опрокинул мусорную корзину!"
			_play_game_sound("interact")
		"planter":
			nearest.rotation.x = 0.85
			_unlock_achievement("flower_fall")
			hud_status.text = "Цветочный горшок упал на бок!"
			_play_game_sound("interact")
		"coffee":
			nearest.rotate_y(0.35)
			_unlock_achievement("coffee_spill")
			hud_status.text = "Ты задел стакан — кофе разлилось ещё сильнее."
			_play_game_sound("interact")
		"chair":
			nearest.rotation.z = -1.25
			_unlock_achievement("fallen_furniture")
			hud_status.text = "Стул опрокинут!"
			_play_game_sound("interact")
		"table":
			nearest.rotation.z = 1.0
			_unlock_achievement("fallen_furniture")
			hud_status.text = "Стол с грохотом перевернулся!"
			_play_game_sound("interact")
		"glass":
			nearest.queue_free()
			_unlock_achievement("glass_breaker")
			hud_status.text = "Осколки стекла разлетелись по полу."
			_play_game_sound("interact")
	if interacted_object_kinds.size() >= 3:
		_unlock_achievement("mall_interactor")
		_unlock_achievement("all_objects")
	return true

func _try_collect_loot() -> bool:
	for i in range(loot_nodes.size()):
		var cache := loot_nodes[i]
		if not is_instance_valid(cache):
			continue
		if player.global_position.distance_to(cache.global_position) <= 1.65:
			cache.queue_free()
			loot_nodes[i] = null
			inventory.add_credits(20)
			collected_cache_count += 1
			_unlock_achievement("first_cache")
			if collected_cache_count >= 3:
				_unlock_achievement("three_caches")
			hud_status.text = "НАЙДЕН ТАЙНИК: +20 КРЕДИТОВ"
			return true
	return false

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameHUD"
	layer.layer = 5
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(14, 14)
	var viewport_size := get_viewport().get_visible_rect().size
	panel.custom_minimum_size = Vector2(minf(420.0, viewport_size.x - 28.0), 116.0)
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color(0.055, 0.075, 0.085, 0.88)
	hud_style.border_color = Color("#a9873e")
	hud_style.set_border_width_all(1)
	hud_style.set_corner_radius_all(10)
	hud_style.content_margin_left = 12
	hud_style.content_margin_right = 12
	hud_style.content_margin_top = 8
	hud_style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", hud_style)
	layer.add_child(panel)

	var mobile_pause := Button.new()
	mobile_pause.name = "MobilePauseButton"
	mobile_pause.text = "ПАУЗА"
	mobile_pause.custom_minimum_size = Vector2(92, 46)
	mobile_pause.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	mobile_pause.position = Vector2(-106, 14)
	mobile_pause.add_theme_font_size_override("font_size", 14)
	mobile_pause.pressed.connect(_pause_round)
	mobile_pause.visible = OS.has_feature("mobile")
	layer.add_child(mobile_pause)

	var column := VBoxContainer.new()
	panel.add_child(column)

	hud_timer = Label.new()
	hud_timer.add_theme_font_size_override("font_size", 25)
	hud_timer.add_theme_color_override("font_color", Color("#f3d16b"))
	column.add_child(hud_timer)

	hud_status = Label.new()
	hud_status.add_theme_font_size_override("font_size", 17)
	hud_status.add_theme_color_override("font_color", Color("#e4e6df"))
	column.add_child(hud_status)

	hud_hint = Label.new()
	hud_hint.text = "WASD — движение  •  E — тайник / маскировка  •  H — сигнал  •  мышь — обзор  •  Esc — пауза"
	hud_hint.add_theme_font_size_override("font_size", 14)
	hud_hint.add_theme_color_override("font_color", Color("#aeb8b8"))
	column.add_child(hud_hint)

	stamina_label = Label.new()
	stamina_label.add_theme_font_size_override("font_size", 15)
	stamina_label.add_theme_color_override("font_color", Color("#8fd2a0"))
	column.add_child(stamina_label)

	ammo_label = Label.new()
	ammo_label.add_theme_font_size_override("font_size", 15)
	ammo_label.add_theme_color_override("font_color", Color("#e6c36a"))
	column.add_child(ammo_label)

	hunter_health_label = Label.new()
	hunter_health_label.add_theme_font_size_override("font_size", 15)
	hunter_health_label.add_theme_color_override("font_color", Color("#e58b7b"))
	column.add_child(hunter_health_label)

	var ability_row := HBoxContainer.new()
	ability_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	ability_row.position = Vector2(-330, 136)
	ability_row.add_theme_constant_override("separation", 8)
	layer.add_child(ability_row)
	for ability in [
		{"id": "decoy", "label": "Q  ОБМАН"},
		{"id": "freeze", "label": "F  ЗАМОРОЗКА"},
		{"id": "bag", "label": "G  МЕШОК"}
	]:
		var ability_button := Button.new()
		ability_button.text = str(ability.label)
		ability_button.custom_minimum_size = Vector2(104, 48)
		ability_button.add_theme_font_size_override("font_size", 13)
		ability_button.pressed.connect(_use_ability.bind(str(ability.id)))
		ability_row.add_child(ability_button)
		ability_buttons.append(ability_button)
	ability_row.visible = OS.has_feature("mobile")

	var weapon_row := HBoxContainer.new()
	weapon_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	weapon_row.position = Vector2(-350, 192)
	weapon_row.add_theme_constant_override("separation", 8)
	layer.add_child(weapon_row)
	for action in [
		{"label": "СТРЕЛЯТЬ", "callback": Callable(self, "_fire_weapon")},
		{"label": "ПЕРЕЗАРЯДИТЬ", "callback": Callable(self, "_reload_weapon")},
		{"label": "СИГНАЛЫ / ЭФФЕКТЫ", "callback": Callable(self, "_show_signal_menu")}
	]:
		var weapon_button := Button.new()
		weapon_button.text = str(action.label)
		weapon_button.custom_minimum_size = Vector2(108, 48)
		weapon_button.add_theme_font_size_override("font_size", 13)
		weapon_button.pressed.connect(action.callback)
		weapon_row.add_child(weapon_button)
		weapon_buttons.append(weapon_button)
	weapon_row.visible = OS.has_feature("mobile")

	disguise_menu_button = Button.new()
	disguise_menu_button.name = "DisguiseMenuButton"
	disguise_menu_button.text = "МАСКИРОВКА"
	disguise_menu_button.custom_minimum_size = Vector2(132, 44)
	disguise_menu_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	disguise_menu_button.position = Vector2(-250, 70)
	disguise_menu_button.add_theme_font_size_override("font_size", 14)
	disguise_menu_button.pressed.connect(_show_disguise_menu)
	disguise_menu_button.visible = false
	layer.add_child(disguise_menu_button)

	chat_button = Button.new()
	chat_button.name = "ChatButton"
	chat_button.text = "ЧАТ"
	chat_button.custom_minimum_size = Vector2(92, 44)
	chat_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	chat_button.position = Vector2(-106, 70)
	chat_button.pressed.connect(_toggle_chat_panel)
	chat_button.visible = false
	layer.add_child(chat_button)
	_build_chat_panel(layer)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-7, -13)
	crosshair.add_theme_font_size_override("font_size", 25)
	crosshair.add_theme_color_override("font_color", Color(1, 0.91, 0.66, 0.8))
	layer.add_child(crosshair)

func _build_chat_panel(layer: CanvasLayer) -> void:
	chat_panel = PanelContainer.new()
	chat_panel.name = "ChatPanel"
	chat_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	chat_panel.position = Vector2(-372, 122)
	chat_panel.custom_minimum_size = Vector2(350, 330)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.06, 0.96)
	style.border_color = Color("#a9873e")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	chat_panel.add_theme_stylebox_override("panel", style)
	layer.add_child(chat_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	chat_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "ЧАТ КОМНАТЫ / ИГРЫ"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#f3d16b"))
	header.add_child(title)
	var close_button := Button.new()
	close_button.text = "×"
	close_button.pressed.connect(_toggle_chat_panel)
	header.add_child(close_button)
	chat_log = RichTextLabel.new()
	chat_log.name = "ChatHistory"
	chat_log.bbcode_enabled = true
	chat_log.fit_content = false
	chat_log.scroll_following = true
	chat_log.custom_minimum_size = Vector2(320, 220)
	column.add_child(chat_log)
	var send_row := HBoxContainer.new()
	column.add_child(send_row)
	chat_input = LineEdit.new()
	chat_input.name = "ChatInput"
	chat_input.placeholder_text = "Напиши сообщение…"
	chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_input.max_length = 180
	chat_input.text_submitted.connect(_send_chat_from_input)
	send_row.add_child(chat_input)
	var send_button := Button.new()
	send_button.text = "ОТПРАВИТЬ"
	send_button.pressed.connect(_send_chat_from_input.bind(""))
	send_row.add_child(send_button)
	chat_panel.visible = false

func _toggle_chat_panel() -> void:
	if not is_instance_valid(chat_panel):
		return
	chat_panel.visible = not chat_panel.visible
	if chat_panel.visible and is_instance_valid(chat_input):
		chat_input.grab_focus()

func _play_game_sound(sound_id: String) -> void:
	var settings := {
		"interact": [620.0, 880.0, 0.11],
		"reload": [390.0, 520.0, 0.18],
		"ability": [510.0, 760.0, 0.22],
		"chat": [740.0, 980.0, 0.09],
		"fire": [170.0, 110.0, 0.13]
	}
	var sound: Array = settings.get(sound_id, settings.interact)
	var rate := 22050
	var count := int(rate * float(sound[2]))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var progress := float(i) / float(count)
		var frequency := lerpf(float(sound[0]), float(sound[1]), progress)
		var envelope := (1.0 - progress) * minf(1.0, progress * 18.0)
		var sample := int(sin(TAU * frequency * float(i) / float(rate)) * envelope * 15000.0)
		bytes.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_db = -8.0
	add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()

func _send_chat_from_input(_submitted_text: String = "") -> void:
	if not is_instance_valid(chat_input):
		return
	var message := chat_input.text.strip_edges()
	if message.is_empty():
		return
	if message.begins_with("/"):
		if _can_use_dev_commands():
			_on_chat_message_received("РАЗРАБОТЧИК", message)
			var result := _execute_dev_command(message)
			_on_chat_message_received("СИСТЕМА", result)
		else:
			_on_chat_message_received("СИСТЕМА", "Команды разработчика доступны только в отладочной сборке и ведущему комнаты.")
		_play_game_sound("chat")
		chat_input.clear()
		return
	friends_network.send_chat_message(message)
	_play_game_sound("chat")
	chat_input.clear()

func _on_chat_message_received(sender: String, message: String) -> void:
	if not is_instance_valid(chat_log):
		return
	var safe_sender := sender.replace("[", "\\[").replace("]", "\\]")
	var safe_message := message.replace("[", "\\[").replace("]", "\\]")
	chat_log.append_text("[color=#f3d16b]%s[/color]: %s\n" % [safe_sender, safe_message])

func _build_main_menu() -> void:
	if is_instance_valid(chat_button):
		chat_button.visible = friends_network.connection_active
	_show_screen(
		"OTKAT  |  HIDE & SEEK",
		"ЗАБРОШЕННЫЙ ТОРГОВЫЙ ЦЕНТР\n\nТы — выживший. У тебя 12 секунд, чтобы спрятаться среди предметов. Затем охотник начнёт патрулировать и искать тебя. Переживи охоту, дождись открытия северного выхода и доберись до ворот!",
		[
			{"text": "НАЧАТЬ ИГРУ", "action": Callable(self, "_start_round")},
			{"text": "ИГРА С ДРУЗЬЯМИ", "action": Callable(self, "_show_friends_menu")},
			{"text": "КАК ИГРАТЬ", "action": Callable(self, "_show_controls_help")},
			{"text": "АРСЕНАЛ", "action": Callable(self, "_show_armory")},
			{"text": "ОБЛИКИ ПЕРСОНАЖА", "action": Callable(self, "_show_character_skins")},
			{"text": "КАРТА: %s" % str(MapRegistry.get_map(selected_map_id).name), "action": Callable(self, "_cycle_map")},
			{"text": "ПРОФИЛЬ", "action": Callable(self, "_show_profile")},
			{"text": "НАСТРОЙКИ", "action": Callable(self, "_show_settings")},
			{"text": "ВЫХОД", "action": Callable(self, "_exit_game")}
		]
	)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _show_friends_menu() -> void:
	if is_instance_valid(screen_layer):
		screen_layer.queue_free()
	screen_layer = CanvasLayer.new()
	screen_layer.name = "FriendsMenu"
	screen_layer.layer = 20
	add_child(screen_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.028, 0.9)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_layer.add_child(shade)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var viewport_size := get_viewport().get_visible_rect().size
	var panel_size := Vector2(minf(560.0, viewport_size.x - 24.0), minf(760.0, viewport_size.y - 24.0))
	panel.position = -panel_size * 0.5
	panel.custom_minimum_size = panel_size
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#171d22")
	style.border_color = Color("#d7ae42")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	screen_layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	panel.add_child(column)
	var title := Label.new()
	title.text = "ИГРА С ДРУЗЬЯМИ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("#f3d16b"))
	column.add_child(title)
	var help := Label.new()
	help.text = "Создай комнату или подключись к другу по IP, названию и паролю. До 12 игроков. В одной Wi-Fi сети укажи локальный IP хоста. Для интернета может понадобиться проброс UDP-порта 24560 на роутере."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", 14)
	column.add_child(help)
	var room_label := Label.new()
	room_label.text = "НАЗВАНИЕ КОМНАТЫ"
	column.add_child(room_label)
	friends_room_name_input = LineEdit.new()
	friends_room_name_input.text = "OTKAT Room"
	friends_room_name_input.custom_minimum_size.y = 42
	column.add_child(friends_room_name_input)
	var password_label := Label.new()
	password_label.text = "ПАРОЛЬ КОМНАТЫ"
	column.add_child(password_label)
	friends_password_input = LineEdit.new()
	friends_password_input.placeholder_text = "Пароль (можно оставить пустым)"
	friends_password_input.secret = true
	friends_password_input.custom_minimum_size.y = 42
	column.add_child(friends_password_input)
	var address_label := Label.new()
	address_label.text = "IP-АДРЕС ХОСТА (для подключения)"
	column.add_child(address_label)
	friends_address_input = LineEdit.new()
	friends_address_input.placeholder_text = "Например, 192.168.1.25"
	friends_address_input.custom_minimum_size.y = 42
	column.add_child(friends_address_input)
	var port_label := Label.new()
	port_label.text = "UDP-ПОРТ"
	column.add_child(port_label)
	friends_port_input = LineEdit.new()
	friends_port_input.text = str(FriendsNetwork.DEFAULT_PORT)
	friends_port_input.custom_minimum_size.y = 42
	friends_port_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	column.add_child(friends_port_input)
	friends_status_label = Label.new()
	friends_status_label.text = "Не подключено. Комнаты работают по IP и UDP; интернет-релей пока не подключён."
	friends_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	friends_status_label.add_theme_color_override("font_color", Color("#d9bd78"))
	column.add_child(friends_status_label)
	var host_button := Button.new()
	host_button.text = "СОЗДАТЬ КОМНАТУ"
	host_button.custom_minimum_size.y = 46
	host_button.pressed.connect(_host_friends_room)
	column.add_child(host_button)
	var join_button := Button.new()
	join_button.text = "ПОДКЛЮЧИТЬСЯ К ДРУГУ"
	join_button.custom_minimum_size.y = 46
	join_button.pressed.connect(_join_friends_room)
	column.add_child(join_button)
	var start_button := Button.new()
	start_button.text = "НАЧАТЬ РАУНД В КОМНАТЕ"
	start_button.custom_minimum_size.y = 46
	start_button.pressed.connect(_start_round)
	column.add_child(start_button)
	var leave_button := Button.new()
	leave_button.text = "ПОКИНУТЬ КОМНАТУ"
	leave_button.custom_minimum_size.y = 42
	leave_button.pressed.connect(_leave_friends_room)
	column.add_child(leave_button)
	var back_button := Button.new()
	back_button.text = "НАЗАД"
	back_button.custom_minimum_size.y = 42
	back_button.pressed.connect(_build_main_menu)
	column.add_child(back_button)

func _parse_friends_port() -> int:
	var value := int(friends_port_input.text) if is_instance_valid(friends_port_input) else FriendsNetwork.DEFAULT_PORT
	return clampi(value, 1024, 65535)

func _host_friends_room() -> void:
	friends_network.host_room(_parse_friends_port(), friends_room_name_input.text, friends_password_input.text)

func _join_friends_room() -> void:
	if not is_instance_valid(friends_address_input):
		return
	friends_network.join_room(friends_address_input.text, _parse_friends_port(), friends_room_name_input.text, friends_password_input.text)

func _leave_friends_room() -> void:
	friends_network.leave_room()
	_show_friends_menu()

func _on_friends_connection_status(message: String, connected: bool) -> void:
	if is_instance_valid(friends_status_label):
		friends_status_label.text = message
		friends_status_label.add_theme_color_override("font_color", Color("#8fd2a0") if connected else Color("#d9bd78"))
	if is_instance_valid(chat_button):
		chat_button.visible = connected or round_active

func _show_screen(title_text: String, body_text: String, buttons: Array) -> void:
	if is_instance_valid(screen_layer):
		screen_layer.queue_free()
	screen_layer = CanvasLayer.new()
	screen_layer.name = "MenuOverlay"
	screen_layer.layer = 20
	add_child(screen_layer)

	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.028, 0.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_layer.add_child(shade)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var viewport_size := get_viewport().get_visible_rect().size
	var panel_size := Vector2(minf(520.0, viewport_size.x - 28.0), minf(620.0, viewport_size.y - 28.0))
	panel.position = -panel_size * 0.5
	panel.custom_minimum_size = panel_size
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#171d22")
	panel_style.border_color = Color("#d7ae42")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 26
	panel_style.content_margin_bottom = 26
	panel.add_theme_stylebox_override("panel", panel_style)
	screen_layer.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)

	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#f3d16b"))
	column.add_child(title)

	var body := Label.new()
	body.text = body_text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_size_override("font_size", 17)
	body.add_theme_color_override("font_color", Color("#e2e4df"))
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)

	var button_scroll := ScrollContainer.new()
	button_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button_scroll.custom_minimum_size.y = 220
	column.add_child(button_scroll)
	var button_stack := VBoxContainer.new()
	button_stack.add_theme_constant_override("separation", 8)
	button_scroll.add_child(button_stack)

	for item in buttons:
		var button := Button.new()
		button.text = str(item["text"])
		button.custom_minimum_size = Vector2(0, 48)
		button.add_theme_font_size_override("font_size", 17)
		button.add_theme_color_override("font_color", Color("#e8e4d7"))
		button.add_theme_color_override("font_hover_color", Color("#fff1b7"))
		button.add_theme_color_override("font_pressed_color", Color("#171d22"))
		var button_normal := StyleBoxFlat.new()
		button_normal.bg_color = Color("#252e32")
		button_normal.border_color = Color("#75633d")
		button_normal.set_border_width_all(1)
		button_normal.set_corner_radius_all(7)
		button_normal.content_margin_left = 12
		button_normal.content_margin_right = 12
		var button_hover := button_normal.duplicate() as StyleBoxFlat
		button_hover.bg_color = Color("#384448")
		button_hover.border_color = Color("#e2bd5c")
		var button_pressed := button_normal.duplicate() as StyleBoxFlat
		button_pressed.bg_color = Color("#d2aa4a")
		button_pressed.border_color = Color("#f4d77e")
		button.add_theme_stylebox_override("normal", button_normal)
		button.add_theme_stylebox_override("hover", button_hover)
		button.add_theme_stylebox_override("pressed", button_pressed)
		button.add_theme_stylebox_override("focus", button_hover)
		button.pressed.connect(item["action"])
		button_stack.add_child(button)

func _load_selected_map() -> void:
	var config := ConfigFile.new()
	if config.load("user://otkat_hide_seek_profile.cfg") == OK:
		var saved_map := str(config.get_value("settings", "map", "mall_abandoned"))
		selected_map_id = saved_map if MapRegistry.has_map(saved_map) else "mall_abandoned"

func _hide_collected_map_easter_egg() -> void:
	if achievements.has(selected_map_id + "_egg") and is_instance_valid(mall.easter_egg_node):
		mall.interactable_nodes.erase(mall.easter_egg_node)
		mall.easter_egg_node.queue_free()
		mall.easter_egg_node = null

func _cycle_map() -> void:
	selected_map_id = MapRegistry.next_map(selected_map_id)
	if is_instance_valid(mall):
		remove_child(mall)
		mall.queue_free()
	if is_instance_valid(extraction_area):
		remove_child(extraction_area)
		extraction_area.queue_free()
	_build_world()
	_restore_secret_quest_objects()
	_hide_collected_map_easter_egg()
	player.global_position = Vector3(-23.0, 0.1, 17.0)
	hunter.global_position = Vector3(23.0, 0.1, -17.0)
	var config := ConfigFile.new()
	config.load("user://otkat_hide_seek_profile.cfg")
	config.set_value("settings", "map", selected_map_id)
	config.save("user://otkat_hide_seek_profile.cfg")
	_build_main_menu()

func _show_character_skins() -> void:
	var buttons: Array = []
	for skin in CharacterCosmetics.get_skins():
		var skin_id := str(skin.id)
		var action: Callable
		var label_text: String
		if inventory.owns_character_skin(skin_id):
			label_text = ("✓ НАДЕТЬ: %s" if inventory.equipped_character_skin != skin_id else "НАДЕТО: %s") % str(skin.name)
			action = Callable(self, "_equip_character_skin").bind(skin_id)
		else:
			label_text = "ОТКРЫТЬ: %s — %d кр." % [str(skin.name), int(skin.value)]
			action = Callable(self, "_buy_character_skin").bind(skin_id)
		buttons.append({"text": label_text, "action": action})
	buttons.append({"text": "НАЗАД", "action": Callable(self, "_build_main_menu")})
	_show_screen("ГАРДЕРОБ ВЫЖИВШЕГО", "Облики меняют цвета костюма, шлема и аксессуары. Все покупки — только за игровые кредиты. Баланс и скорость персонажа не меняются.", buttons)

func _buy_character_skin(skin_id: String) -> void:
	var skin := CharacterCosmetics.get_skin(skin_id)
	if skin.is_empty():
		return
	if not inventory.spend_credits(int(skin.value)):
		_show_screen("НЕ ХВАТАЕТ КРЕДИТОВ", "Нужно %d кредитов. Сейчас у тебя %d." % [int(skin.value), inventory.credits], [{"text": "К ГАРДЕРОБУ", "action": Callable(self, "_show_character_skins")}])
		return
	inventory.unlock_character_skin(skin_id)
	_equip_character_skin(skin_id)

func _equip_character_skin(skin_id: String) -> void:
	if inventory.equip_character_skin(skin_id):
		CharacterCosmetics.apply_to(player, skin_id)
	_show_character_skins()

func _load_profile_stats() -> void:
	var config := ConfigFile.new()
	if config.load("user://otkat_hide_seek_profile.cfg") == OK:
		total_wins = int(config.get_value("stats", "wins", 0))
		total_losses = int(config.get_value("stats", "losses", 0))
		dev_test_points = maxi(0, int(config.get_value("stats", "dev_test_points", 0)))
		achievements.clear()
		for achievement_id in config.get_value("stats", "achievements", []):
			achievements.append(str(achievement_id))
		secret_parts.clear()
		for part_id in config.get_value("secret_quest", "parts", []):
			secret_parts.append(str(part_id))
		secret_module_ready = bool(config.get_value("secret_quest", "module_ready", false))
		secret_module_picked_up = bool(config.get_value("secret_quest", "module_picked_up", false))
		secret_door_open = bool(config.get_value("secret_quest", "door_open", false))
		secret_reward_claimed = bool(config.get_value("secret_quest", "reward_claimed", false))
		selected_weapon_id = str(config.get_value("loadout", "weapon", "ap_scout"))
		difficulty_index = clampi(int(config.get_value("settings", "difficulty", 1)), 0, DIFFICULTIES.size() - 1)
		sensitivity_index = clampi(int(config.get_value("settings", "sensitivity", sensitivity_index)), 0, SENSITIVITY_STEPS.size() - 1)
		fov_index = clampi(int(config.get_value("settings", "fov", fov_index)), 0, FOV_STEPS.size() - 1)
	player.mouse_sensitivity = SENSITIVITY_STEPS[sensitivity_index]
	player.touch_look_sensitivity = player.mouse_sensitivity * 1.65
	player.camera.fov = FOV_STEPS[fov_index]
	if not inventory.owns_weapon(selected_weapon_id):
		selected_weapon_id = "ap_scout"
	_apply_difficulty()

func _apply_difficulty() -> void:
	var settings: Dictionary = DIFFICULTIES[difficulty_index]
	hunter.hunt_speed = float(settings.hunt_speed)
	hunter.patrol_speed = float(settings.patrol_speed)
	hunter.detection_range = float(settings.detection_range)
	round_duration = float(settings.round_time)

func _save_profile_stats() -> void:
	var config := ConfigFile.new()
	config.set_value("stats", "wins", total_wins)
	config.set_value("stats", "losses", total_losses)
	config.set_value("stats", "dev_test_points", dev_test_points)
	config.set_value("stats", "achievements", achievements)
	config.set_value("secret_quest", "parts", secret_parts)
	config.set_value("secret_quest", "module_ready", secret_module_ready)
	config.set_value("secret_quest", "module_picked_up", secret_module_picked_up)
	config.set_value("secret_quest", "door_open", secret_door_open)
	config.set_value("secret_quest", "reward_claimed", secret_reward_claimed)
	config.set_value("loadout", "weapon", selected_weapon_id)
	config.set_value("settings", "difficulty", difficulty_index)
	config.set_value("settings", "sensitivity", sensitivity_index)
	config.set_value("settings", "fov", fov_index)
	config.set_value("settings", "map", selected_map_id)
	config.save("user://otkat_hide_seek_profile.cfg")

func _show_profile() -> void:
	var unlocked_names: Array[String] = []
	for achievement_id in achievements:
		unlocked_names.append(str(ACHIEVEMENT_LABELS.get(achievement_id, achievement_id)))
	var achievement_text := "Пока нет"
	if not unlocked_names.is_empty():
		achievement_text = unlocked_names[0]
		for i in range(1, unlocked_names.size()):
			achievement_text += ", " + unlocked_names[i]
	_show_screen(
		"ПРОФИЛЬ ВЫЖИВШЕГО",
		"Победы: %d\nПоражения: %d\nКредиты: %d\nТестовые очки: %d\nОружие открыто: %d\nСкины оружия: %d\nОблики персонажа: %d\nДостижения: %d\nСекретная реликвия: %s\nДетали реле: %d/3\n%s\n\nВыбранное оружие: %s" % [
			total_wins, total_losses, inventory.credits, dev_test_points, inventory.owned_weapons.size(),
			inventory.owned_skins.size(), inventory.owned_character_skins.size(), achievements.size(),
			("Найдена" if secret_reward_claimed else "Не найдена"), secret_parts.size(), achievement_text, selected_weapon_id
		],
		[{"text": "НАЗАД", "action": Callable(self, "_build_main_menu")}]
	)

func _unlock_achievement(achievement_id: String) -> void:
	if achievements.has(achievement_id):
		return
	achievements.append(achievement_id)
	_save_profile_stats()
	if is_instance_valid(hud_status):
		hud_status.text = "ДОСТИЖЕНИЕ: %s" % str(ACHIEVEMENT_LABELS.get(achievement_id, achievement_id))

func _can_use_dev_commands() -> bool:
	if not OS.is_debug_build():
		return false
	if is_instance_valid(friends_network) and friends_network.connection_active and not friends_network.room_host:
		return false
	return true

func _execute_dev_command(raw_command: String) -> String:
	var parts := raw_command.strip_edges().split(" ", false)
	if parts.is_empty() or not str(parts[0]).begins_with("/"):
		return "Команда должна начинаться со слэша."
	var command := str(parts[0]).to_lower()
	if command == "/help" or command == "/commands":
		return "Команды тестера: /give coins <число>; /give points <число>; /give achievement <id|all>; /give weapon <id>; /give skin <id>; /unlock skins|characters|maps|items|all. Доступно только в debug-сборке ведущему."
	if command == "/give":
		if parts.size() < 3:
			return "Формат: /give coins|points|achievement|weapon|skin <значение>."
		var kind := str(parts[1]).to_lower()
		var value := str(parts[2]).to_lower()
		match kind:
			"coins", "credits", "монеты", "кредиты":
				if not value.is_valid_int():
					return "Укажи целое число монет."
				var amount := clampi(int(value), 0, 1000000)
				if amount <= 0:
					return "Количество должно быть от 1 до 1000000."
				inventory.add_credits(amount)
				return "Выдано %d кредитов. Баланс: %d." % [amount, inventory.credits]
			"points", "очки":
				if not value.is_valid_int():
					return "Укажи целое число очков."
				var points := clampi(int(value), 0, 1000000)
				if points <= 0:
					return "Количество должно быть от 1 до 1000000."
				dev_test_points = mini(1000000000, dev_test_points + points)
				_save_profile_stats()
				return "Выдано %d тестовых очков. Всего: %d." % [points, dev_test_points]
			"achievement", "достижение":
				if value == "all" or value == "все":
					for achievement_id in ACHIEVEMENT_LABELS.keys():
						_unlock_achievement(str(achievement_id))
					return "Открыты все %d доступных достижений." % ACHIEVEMENT_LABELS.size()
				if not ACHIEVEMENT_LABELS.has(value):
					return "Неизвестное достижение. Напиши /help и проверь ID."
				var was_unlocked := achievements.has(value)
				_unlock_achievement(value)
				return "Достижение уже открыто." if was_unlocked else "Открыто достижение: %s." % str(ACHIEVEMENT_LABELS[value])
			"weapon", "оружие":
				if _unlock_weapon_by_id(value):
					return "Оружие %s добавлено в инвентарь." % value
				return "Оружие с ID «%s» не найдено." % value
			"skin", "скин":
				if _unlock_weapon_skin_by_id(value):
					return "Скин %s добавлен в инвентарь." % value
				return "Скин с ID «%s» не найден." % value
			_:
				return "Неизвестный тип выдачи. Используй /help."
	if command == "/unlock":
		if parts.size() < 2:
			return "Формат: /unlock skins|characters|maps|items|all."
		var category := str(parts[1]).to_lower()
		match category:
			"skins", "скины":
				var skin_count := _unlock_all_character_skins()
				skin_count += _unlock_all_weapon_skins()
				return "Открыты все доступные облики и скины оружия: %d." % skin_count
			"characters", "персонажи":
				return "Открыты все %d доступных обликов выжившего." % _unlock_all_character_skins()
			"maps", "locations", "локации", "карты":
				var map_count := 0
				for map_data in MapRegistry.get_maps():
					var map_id := str(map_data.id)
					if not inventory.owns_map(map_id):
						map_count += 1
					inventory.unlock_map(map_id)
				return "Открыты все %d доступных вариантов карт. Сейчас это варианты одной карты ТЦ, не новые самостоятельные локации." % map_count
			"items", "предметы":
				return "Открыто содержимое предметов: %d новых предметов и скинов." % _unlock_all_items()
			"all", "всё", "все":
				var total := _unlock_all_items()
				total += _unlock_all_character_skins()
				total += _unlock_all_weapon_skins()
				for map_data in MapRegistry.get_maps():
					inventory.unlock_map(str(map_data.id))
				for achievement_id in ACHIEVEMENT_LABELS.keys():
					_unlock_achievement(str(achievement_id))
				return "Полная разблокировка текущего каталога завершена. Добавлено %d предметов/обликов; открыты все текущие варианты карт и достижения." % total
			_:
				return "Неизвестная категория. Используй /help."
	return "Неизвестная команда. Напиши /help."

func _unlock_weapon_by_id(weapon_id: String) -> bool:
	for world_id in ArsenalRegistry.WORLD_NAMES.keys():
		for weapon in ArsenalRegistry.get_world_weapons(str(world_id)):
			if str(weapon.id) == weapon_id:
				inventory.unlock_weapon(weapon_id)
				return true
	return false

func _unlock_weapon_skin_by_id(skin_id: String) -> bool:
	for world_id in ArsenalRegistry.WORLD_NAMES.keys():
		for weapon in ArsenalRegistry.get_world_weapons(str(world_id)):
			for skin in weapon.get("skins", []):
				if str(skin.id) == skin_id:
					inventory.unlock_weapon(str(weapon.id))
					inventory.unlock_skin(skin_id)
					return true
	return false

func _unlock_all_character_skins() -> int:
	var added := 0
	for skin in CharacterCosmetics.get_skins():
		var skin_id := str(skin.id)
		if not inventory.owns_character_skin(skin_id):
			added += 1
		inventory.unlock_character_skin(skin_id)
	return added

func _unlock_all_weapon_skins() -> int:
	var added := 0
	for world_id in ArsenalRegistry.WORLD_NAMES.keys():
		for weapon in ArsenalRegistry.get_world_weapons(str(world_id)):
			for skin in weapon.get("skins", []):
				var weapon_id := str(weapon.id)
				if not inventory.owns_weapon(weapon_id):
					added += 1
				inventory.unlock_weapon(weapon_id)
				var skin_id := str(skin.id)
				if not inventory.owns_skin(skin_id):
					added += 1
				inventory.unlock_skin(skin_id)
	return added

func _unlock_all_items() -> int:
	var added := 0
	for world_id in ArsenalRegistry.WORLD_NAMES.keys():
		for weapon in ArsenalRegistry.get_world_weapons(str(world_id)):
			var weapon_id := str(weapon.id)
			if not inventory.owns_weapon(weapon_id):
				added += 1
			inventory.unlock_weapon(weapon_id)
			for skin in weapon.get("skins", []):
				var skin_id := str(skin.id)
				if not inventory.owns_skin(skin_id):
					added += 1
				inventory.unlock_skin(skin_id)
	for effect in SIGNAL_EFFECTS:
		var effect_id := str(effect.id)
		if not inventory.owns_signal_effect(effect_id):
			added += 1
		inventory.unlock_signal_effect(effect_id)
	return added

func _show_armory() -> void:
	var buttons: Array = []
	for item in ArsenalRegistry.get_world_weapons("apocalypse"):
		var weapon_id := str(item.id)
		var button_text := ""
		var action: Callable
		if inventory.owns_weapon(weapon_id):
			button_text = "ВЫБРАТЬ: %s" % str(item.name)
			action = Callable(self, "_equip_weapon").bind(weapon_id)
		else:
			button_text = "КУПИТЬ: %s — %d кр." % [str(item.name), int(item.value)]
			action = Callable(self, "_buy_weapon").bind(weapon_id)
		buttons.append({"text": button_text, "action": action})
	buttons.append({"text": "НАЗАД", "action": Callable(self, "_build_main_menu")})
	_show_screen("АРСЕНАЛ", "Оружие мира Апокалипсиса. Покупки совершаются только за игровые кредиты. Выбранное оружие: %s." % selected_weapon_id, buttons)

func _buy_weapon(weapon_id: String) -> void:
	var item := ArsenalRegistry.get_weapon("apocalypse", weapon_id)
	if item.is_empty():
		return
	if not inventory.spend_credits(int(item.value)):
		_show_screen("НЕ ХВАТАЕТ КРЕДИТОВ", "Нужно %d кредитов. Сейчас у тебя %d." % [int(item.value), inventory.credits], [{"text": "В АРСЕНАЛ", "action": Callable(self, "_show_armory")}])
		return
	inventory.unlock_weapon(weapon_id)
	_equip_weapon(weapon_id)

func _equip_weapon(weapon_id: String) -> void:
	if not inventory.owns_weapon(weapon_id):
		return
	selected_weapon_id = weapon_id
	_save_profile_stats()
	weapon_runtime.equip("apocalypse", selected_weapon_id, inventory.get_equipped_skin(selected_weapon_id))
	_show_weapon_skins(weapon_id)

func _show_weapon_skins(weapon_id: String) -> void:
	var item := ArsenalRegistry.get_weapon("apocalypse", weapon_id)
	var buttons: Array = []
	for skin in item.get("skins", []):
		var skin_id := str(skin.id)
		var action: Callable
		var label_text: String
		if inventory.owns_skin(skin_id):
			label_text = "ЭКИПИРОВАТЬ СКИН: %s" % str(skin.name)
			action = Callable(self, "_equip_skin").bind(weapon_id, skin_id)
		else:
			label_text = "КУПИТЬ СКИН: %s — %d кр." % [str(skin.name), int(skin.value)]
			action = Callable(self, "_buy_skin").bind(weapon_id, skin_id)
		buttons.append({"text": label_text, "action": action})
	buttons.append({"text": "НАЗАД К ОРУЖИЮ", "action": Callable(self, "_show_armory")})
	_show_screen(str(item.name), "Выбирай оформление оружия. Скины не дают боевого преимущества.", buttons)

func _buy_skin(weapon_id: String, skin_id: String) -> void:
	var skin := ArsenalRegistry.get_skin("apocalypse", weapon_id, skin_id)
	if skin.is_empty():
		return
	if not inventory.spend_credits(int(skin.value)):
		_show_screen("НЕ ХВАТАЕТ КРЕДИТОВ", "Нужно %d кредитов. Сейчас у тебя %d." % [int(skin.value), inventory.credits], [{"text": "К СКИНАМ", "action": Callable(self, "_show_weapon_skins").bind(weapon_id)}])
		return
	inventory.unlock_skin(skin_id)
	_equip_skin(weapon_id, skin_id)

func _equip_skin(weapon_id: String, skin_id: String) -> void:
	if inventory.equip_skin(weapon_id, skin_id) and selected_weapon_id == weapon_id:
		weapon_runtime.equip("apocalypse", weapon_id, skin_id)
	_show_weapon_skins(weapon_id)

func _show_settings() -> void:
	_show_screen(
		"НАСТРОЙКИ",
		"Настрой управление и обзор под себя. Значения применяются сразу.",
		[
			{"text": "ЧУВСТВИТЕЛЬНОСТЬ: %.1f" % (player.mouse_sensitivity * 1000.0), "action": Callable(self, "_cycle_sensitivity")},
			{"text": "ПОЛЕ ЗРЕНИЯ: %d°" % int(player.camera.fov), "action": Callable(self, "_cycle_fov")},
			{"text": "СЛОЖНОСТЬ: %s" % str(DIFFICULTIES[difficulty_index].name), "action": Callable(self, "_cycle_difficulty")},
			{"text": "НАЗАД", "action": Callable(self, "_build_main_menu")}
		]
	)

func _cycle_sensitivity() -> void:
	sensitivity_index = (sensitivity_index + 1) % SENSITIVITY_STEPS.size()
	player.mouse_sensitivity = SENSITIVITY_STEPS[sensitivity_index]
	player.touch_look_sensitivity = player.mouse_sensitivity * 1.65
	_save_profile_stats()
	_show_settings()

func _cycle_fov() -> void:
	fov_index = (fov_index + 1) % FOV_STEPS.size()
	player.camera.fov = FOV_STEPS[fov_index]
	_save_profile_stats()
	_show_settings()

func _cycle_difficulty() -> void:
	difficulty_index = (difficulty_index + 1) % DIFFICULTIES.size()
	_apply_difficulty()
	_save_profile_stats()
	_show_settings()

func _exit_game() -> void:
	get_tree().quit()

func _show_controls_help() -> void:
	_show_screen(
		"УПРАВЛЕНИЕ",
		"КОМПЬЮТЕР\nWASD или стрелки — движение. Shift — бег (расходует выносливость). Ctrl — присесть и двигаться тише. V — переключить вид от первого/третьего лица. Мышь — обзор. E — тайник / маскировка. Q — обман, F — заморозка, G — мешок. Esc — пауза. R — перезарядка; после завершения раунда R начинает заново. ЛКМ — выстрел.\n\nANDROID\nЛевая половина экрана — движение. Правая — обзор. Кнопки «Бег», «Присесть», «Маскировка», «Камера», «Стрелять», «Перезарядить» и три способности находятся на экране.\n\nЦЕЛЬ\nНайди укрытие до выхода охотника. Переживи охоту, затем доберись до открывшихся северных ворот за 45 секунд или победи охотника.",
		[{"text": "НАЗАД", "action": Callable(self, "_build_main_menu")}]
	)

func _start_round(sync_from_host: bool = false) -> void:
	quiet_escape_ready = true
	if friends_network.connection_active and not friends_network.room_host and not sync_from_host:
		if is_instance_valid(friends_status_label):
			friends_status_label.text = "Ожидаем, пока ведущий начнёт раунд."
		return
	if friends_network.room_host and friends_network.connection_active:
		friends_network.rpc("_begin_round_on_clients")
	if is_instance_valid(screen_layer):
		screen_layer.queue_free()
	screen_layer = null
	_reset_loot_caches()
	mall.close_exit()
	finished = false
	escape_timed_out = false
	round_active = true
	if is_instance_valid(chat_button):
		chat_button.visible = true
	round_phase = "prepare"
	phase_time = PREP_TIME
	disguised = false
	whistle_cooldown = 0.0
	whistles_used_this_round = 0
	if is_instance_valid(disguise_visual):
		disguise_visual.queue_free()
	player.set_disguised(false)
	player.global_position = Vector3(-23.0, 0.1, 17.0)
	player.velocity = Vector3.ZERO
	player.stamina = 100.0
	player.noise_timer = 0.0
	player.touch_sprint = false
	player.touch_crouch = false
	player.is_sprinting = false
	player.is_crouching = false
	player._set_crouch_pose(false)
	abilities.cooldowns.clear()
	abilities.set_process(true)
	weapon_runtime.set_process(true)
	weapon_runtime.equip("apocalypse", selected_weapon_id, inventory.get_equipped_skin(selected_weapon_id))
	pending_fire = false
	victory_message = "Ты пережил всю охоту и выбрался из торгового центра."
	player.set_physics_process(true)
	player.set_process_input(true)
	var touch_controls := player.get_node_or_null("TouchControls")
	if touch_controls:
		touch_controls.visible = OS.has_feature("mobile")
	for button in ability_buttons:
		button.get_parent().visible = OS.has_feature("mobile")
	for button in weapon_buttons:
		button.get_parent().visible = OS.has_feature("mobile")
	hunter.health = 100
	hunter.global_position = Vector3(23.0, 0.1, -17.0)
	hunter.velocity = Vector3.ZERO
	hunter.avoid_direction = 1.0
	hunter.avoid_timer = 0.0
	hunter.frozen_time = 0.0
	hunter.bagged_time = 0.0
	hunter.lure_time = 0.0
	hunter.search_time = 0.0
	hunter.state = "patrol"
	hunter.patrol_index = 0
	hunter.set_physics_process(false)
	hud_hint.text = "WASD — движение  •  E — тайник / маскировка  •  Esc — пауза"
	hud_status.text = "Найди предмет и замаскируйся до выхода охотника."
	_update_hud()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(_delta: float) -> void:
	if pending_fire:
		pending_fire = false
		if round_active and not finished and (round_phase == "hunt" or round_phase == "escape"):
			weapon_runtime.try_fire(player.camera.global_position, player.get_camera_direction())

func _process(delta: float) -> void:
	if not round_active or finished:
		return
	phase_time -= delta
	whistle_cooldown = maxf(0.0, whistle_cooldown - delta)
	if round_phase == "prepare" and phase_time <= 0.0:
		round_phase = "hunt"
		phase_time = round_duration
		hunter.set_physics_process(true)
		hud_status.text = "Охотник вышел на поиски. Продержись до открытия выхода!"
	elif round_phase == "hunt" and phase_time <= 0.0:
		round_phase = "escape"
		phase_time = ESCAPE_TIME
		mall.open_exit()
		hud_status.text = "ВЫХОД ОТКРЫТ! Доберись до северных ворот за 45 секунд."
	elif round_phase == "escape" and phase_time <= 0.0:
		hud_status.text = "Ты не успел добраться до выхода."
		escape_timed_out = true
		_finish(false)
	_update_hud()

func _toggle_disguise() -> void:
	if not round_active or finished:
		return
	if _try_collect_loot():
		_play_game_sound("interact")
		return
	if _try_interact_with_world_object():
		return
	if disguised:
		_leave_disguise()
		_play_game_sound("interact")
		return
	_show_disguise_menu()

func _show_disguise_menu() -> void:
	if not round_active or finished:
		return
	_pause_round()
	var buttons: Array = []
	var options := [
		{"id": 0, "name": "Тележка", "hint": "Широкая металлическая корзина"},
		{"id": 1, "name": "Бочка", "hint": "Высокая деревянная бочка"},
		{"id": 2, "name": "Витрина", "hint": "Прямоугольная торговая стойка"},
		{"id": 3, "name": "Цветочный горшок", "hint": "Большой напольный вазон"},
		{"id": 4, "name": "Чемодан", "hint": "Небольшой дорожный чемодан"}
	]
	for option in options:
		buttons.append({
			"text": "%s  —  %s" % [str(option.name), str(option.hint)],
			"action": Callable(self, "_choose_disguise_kind").bind(int(option.id))
		})
	buttons.append({"text": "ОТМЕНА / НАЗАД", "action": Callable(self, "_resume_round")})
	_show_screen("ВЫБОР ПРЕДМЕТА", "Выбери любой тип маскировки. Ты превратишься в него прямо на месте, даже если рядом нет такого предмета.", buttons)

func _choose_disguise_kind(kind: int) -> void:
	if kind < 0 or kind > 4:
		_resume_round()
		return
	if disguised:
		_leave_disguise()
	_resume_round()
	_apply_disguise_kind(kind)

func _apply_disguise_kind(kind: int) -> void:
	if not round_active or finished or kind < 0 or kind > 4:
		return
	var anchor := player.global_position + Vector3.UP * 0.5
	disguised = true
	player.set_disguised(true, anchor)
	_create_disguise_visual(anchor, kind)
	_play_game_sound("interact")
	hide_count += 1
	_unlock_achievement("first_hide")
	if hide_count >= 10:
		_unlock_achievement("ten_hides")
	hud_status.text = "Маскировка: %s. Выбери момент, чтобы сменить предмет." % ["тележка", "бочка", "витрина", "цветочный горшок", "чемодан"][kind]

func _use_ability(ability_id: String) -> void:
	if not round_active or finished or (round_phase != "hunt" and round_phase != "escape"):
		hud_status.text = "Способности доступны во время охоты и побега."
		return
	var ability_position := player.global_position - player.global_transform.basis.z * 4.0
	if player.disguised:
		ability_position += Vector3.UP * 0.5
	abilities.global_position = ability_position
	abilities.use_ability(ability_id, hunter)
	ability_use_count += 1
	if ability_use_count >= 3:
		_unlock_achievement("three_abilities")
	_play_game_sound("ability")

func _show_signal_menu() -> void:
	if not is_instance_valid(signal_menu):
		signal_menu = PopupMenu.new()
		signal_menu.name = "SignalEffectsMenu"
		add_child(signal_menu)
		signal_menu.id_pressed.connect(_select_signal_effect)
	signal_menu.clear()
	for index in range(SIGNAL_EFFECTS.size()):
		var effect: Dictionary = SIGNAL_EFFECTS[index]
		var effect_id := str(effect.id)
		var owned := inventory.owns_signal_effect(effect_id)
		var equipped := inventory.equipped_signal_effect == effect_id
		var price_text := "ОТКРЫТЬ" if int(effect.cost) == 0 else "%d кр." % int(effect.cost)
		var state_text := " • ВЫБРАНО" if equipped else (" • ЕСТЬ" if owned else " • " + price_text)
		signal_menu.add_item("%s — +%d%s" % [str(effect.name), int(effect.reward), state_text], index)
	signal_menu.popup_centered(Vector2i(430, 280))

func _select_signal_effect(index: int) -> void:
	if index < 0 or index >= SIGNAL_EFFECTS.size():
		return
	var effect: Dictionary = SIGNAL_EFFECTS[index]
	var effect_id := str(effect.id)
	if not inventory.owns_signal_effect(effect_id):
		var cost := int(effect.cost)
		if not inventory.spend_credits(cost):
			hud_status.text = "Нужно %d кредитов. У тебя: %d." % [cost, inventory.credits]
			return
		inventory.unlock_signal_effect(effect_id)
	inventory.equip_signal_effect(effect_id)
	hud_status.text = "Выбран эффект: %s. Награда за сигнал: +%d." % [str(effect.name), int(effect.reward)]

func _whistle_for_help() -> void:
	if not round_active or finished or (round_phase != "hunt" and round_phase != "escape"):
		hud_status.text = "Подавать сигнал можно только во время охоты или побега."
		return
	if not disguised or not player.disguised:
		hud_status.text = "Чтобы позвать на помощь, сначала замаскируйся."
		return
	if whistles_used_this_round >= 3:
		hud_status.text = "На этот раунд сигналы закончились."
		return
	if whistle_cooldown > 0.0:
		hud_status.text = "Подожди ещё %d сек. перед следующим сигналом." % ceili(whistle_cooldown)
		return
	var effect: Dictionary = {}
	for candidate in SIGNAL_EFFECTS:
		if str(candidate.id) == inventory.equipped_signal_effect:
			effect = candidate
			break
	if effect.is_empty():
		effect = SIGNAL_EFFECTS[0]
	whistles_used_this_round += 1
	whistle_cooldown = 25.0
	inventory.add_credits(int(effect.reward))
	hunter.investigate_position(player.global_position, float(effect.duration))
	_spawn_signal_effect(str(effect.id))
	hud_status.text = "%s: +%d КРЕДИТОВ. Охотник услышал сигнал! (%d/3)" % [str(effect.name).to_upper(), int(effect.reward), whistles_used_this_round]

func _play_signal_tone(effect_id: String) -> void:
	var sample_rate := 22050
	var duration := 0.62 if effect_id == "loud_whistle" else 0.32
	var frequency := 1320.0 if effect_id == "loud_whistle" else 1850.0
	var sample_count := int(sample_rate * duration)
	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var progress := float(sample_index) / float(sample_count)
		var envelope := (1.0 - progress) * minf(1.0, progress * 24.0)
		var sample_value := int(sin(TAU * frequency * float(sample_index) / float(sample_rate)) * envelope * 23000.0)
		pcm.encode_s16(sample_index * 2, sample_value)
	var whistle_stream := AudioStreamWAV.new()
	whistle_stream.format = AudioStreamWAV.FORMAT_16_BITS
	whistle_stream.mix_rate = sample_rate
	whistle_stream.stereo = false
	whistle_stream.data = pcm
	var audio := AudioStreamPlayer3D.new()
	audio.name = "SignalWhistleAudio"
	audio.stream = whistle_stream
	audio.volume_db = 2.0 if effect_id == "loud_whistle" else -4.0
	audio.finished.connect(audio.queue_free)
	add_child(audio)
	audio.play()

func _spawn_signal_effect(effect_id: String) -> void:
	_play_signal_tone(effect_id)
	var effect_root := Node3D.new()
	effect_root.name = "SignalEffect"
	effect_root.global_position = player.global_position + Vector3.UP * 0.8
	add_child(effect_root)
	if effect_id == "confetti_pop" or effect_id == "sky_balloon":
		var particles := GPUParticles3D.new()
		particles.name = "ConfettiBurst"
		particles.amount = 42 if effect_id == "sky_balloon" else 24
		particles.lifetime = 1.8
		particles.one_shot = true
		particles.explosiveness = 0.96
		var process_material := ParticleProcessMaterial.new()
		process_material.direction = Vector3(0.0, 1.0, 0.0)
		process_material.spread = 180.0
		process_material.initial_velocity_min = 2.0
		process_material.initial_velocity_max = 5.5 if effect_id == "sky_balloon" else 3.8
		process_material.gravity = Vector3(0.0, -4.5, 0.0)
		process_material.scale_min = 0.07
		process_material.scale_max = 0.16
		var confetti_gradient := Gradient.new()
		confetti_gradient.add_point(0.0, Color("#ffcf4a"))
		confetti_gradient.add_point(0.28, Color("#ff6b6b"))
		confetti_gradient.add_point(0.56, Color("#56d8c8"))
		confetti_gradient.add_point(0.82, Color("#a98bff"))
		confetti_gradient.add_point(1.0, Color("#f5f0dc"))
		var confetti_ramp := GradientTexture1D.new()
		confetti_ramp.gradient = confetti_gradient
		process_material.color_ramp = confetti_ramp
		particles.process_material = process_material
		var confetti_mesh := BoxMesh.new()
		confetti_mesh.size = Vector3(0.12, 0.045, 0.025)
		particles.draw_pass_1 = confetti_mesh
		effect_root.add_child(particles)
		particles.emitting = true
	if effect_id == "sky_balloon":
		var balloon := MeshInstance3D.new()
		balloon.name = "RewardBalloon"
		var balloon_mesh := SphereMesh.new()
		balloon_mesh.radius = 0.88
		balloon_mesh.height = 1.85
		balloon.mesh = balloon_mesh
		var balloon_material := StandardMaterial3D.new()
		balloon_material.albedo_color = Color("#f4c94f")
		balloon_material.roughness = 0.32
		balloon.material_override = balloon_material
		balloon.position = Vector3(0.0, 0.7, 0.0)
		effect_root.add_child(balloon)
		var string_mesh := MeshInstance3D.new()
		var rope := CylinderMesh.new()
		rope.top_radius = 0.012
		rope.bottom_radius = 0.012
		rope.height = 1.5
		string_mesh.mesh = rope
		var rope_material := StandardMaterial3D.new()
		rope_material.albedo_color = Color("#eee6d0")
		string_mesh.material_override = rope_material
		string_mesh.position = Vector3(0.0, -0.15, 0.0)
		effect_root.add_child(string_mesh)
		var tween := create_tween()
		tween.tween_property(balloon, "position:y", 6.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(string_mesh, "position:y", 5.15, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_callback(effect_root.queue_free).set_delay(1.0)
	elif effect_id == "loud_whistle":
		var pulse := GPUParticles3D.new()
		pulse.name = "LoudWhistlePulse"
		pulse.amount = 18
		pulse.lifetime = 0.9
		pulse.one_shot = true
		pulse.explosiveness = 1.0
		var pulse_material := ParticleProcessMaterial.new()
		pulse_material.direction = Vector3.UP
		pulse_material.spread = 180.0
		pulse_material.initial_velocity_min = 1.0
		pulse_material.initial_velocity_max = 2.5
		pulse_material.gravity = Vector3.ZERO
		pulse_material.scale_min = 0.04
		pulse_material.scale_max = 0.08
		pulse.process_material = pulse_material
		var pulse_mesh := SphereMesh.new()
		pulse_mesh.radius = 0.045
		pulse_mesh.height = 0.09
		pulse.draw_pass_1 = pulse_mesh
		effect_root.add_child(pulse)
		pulse.emitting = true
	var cleanup := get_tree().create_timer(4.5)
	cleanup.timeout.connect(func():
		if is_instance_valid(effect_root):
			effect_root.queue_free()
	)

func _fire_weapon() -> void:
	if not round_active or finished or (round_phase != "hunt" and round_phase != "escape"):
		hud_status.text = "Стрелять можно только во время охоты и побега."
		return
	if player.disguised:
		hud_status.text = "Нельзя стрелять, пока ты замаскирован."
		return
	pending_fire = true
	_play_game_sound("fire")

func _reload_weapon() -> void:
	if not round_active or finished:
		return
	weapon_runtime.reload_weapon()
	_play_game_sound("reload")

func _on_ammo_changed(current: int, reserve: int) -> void:
	if is_instance_valid(ammo_label):
		ammo_label.text = "ПАТРОНЫ  %02d / %02d" % [current, reserve]

func _on_weapon_blocked(reason: String) -> void:
	hud_status.text = reason

func _on_weapon_hit(target: Object, weapon_id: String) -> void:
	if target == hunter:
		var weapon_data := ArsenalRegistry.get_weapon("apocalypse", weapon_id)
		var damage := int(weapon_data.get("damage", 0))
		hunter.take_damage(damage)
		hud_status.text = "Попадание! Здоровье охотника: %d%%" % hunter.health

func _on_hunter_defeated() -> void:
	mall.open_exit()
	_unlock_achievement("hunter_slayer")
	victory_message = "Ты победил охотника и открыл выход из торгового центра!"
	_finish(true)

func _on_player_noise(point: Vector3, radius: float) -> void:
	if round_phase == "hunt" or round_phase == "escape":
		quiet_escape_ready = false
		if not player.disguised:
			hunter.hear_noise(point, radius)

func _on_decoy_created(point: Vector3, duration: float) -> void:
	hunter.investigate_position(point, duration)
	var decoy: Node3D
	var visual_offset := Vector3.UP * 0.9
	if player.disguised and is_instance_valid(disguise_visual):
		decoy = disguise_visual.duplicate() as Node3D
		visual_offset = Vector3.ZERO
	else:
		decoy = player.body_visual.duplicate() as Node3D
	decoy.name = "DecoyEcho"
	add_child(decoy)
	decoy.global_position = point + visual_offset
	await get_tree().create_timer(duration).timeout
	if is_instance_valid(decoy):
		decoy.queue_free()

func _on_hunter_frozen(duration: float) -> void:
	hunter.apply_freeze(duration)
	hud_status.text = "Охотник заморожен на %.1f сек." % duration

func _on_hunter_bagged(duration: float) -> void:
	hunter.apply_bag(duration)
	hud_status.text = "Охотник замедлен на %.1f сек." % duration

func _on_ability_used(ability_id: String, cooldown: float) -> void:
	_unlock_achievement("first_ability")
	var names := {"decoy": "Обман", "freeze": "Заморозка", "bag": "Мешок"}
	hud_status.text = "%s активирована. Перезарядка: %d сек." % [names.get(ability_id, ability_id), int(cooldown)]

func _on_ability_blocked(reason: String) -> void:
	hud_status.text = reason

func _leave_disguise() -> void:
	disguised = false
	if is_instance_valid(disguise_visual):
		disguise_visual.queue_free()
	player.set_disguised(false)
	hud_status.text = "Ты вышел из маскировки. Найди новое укрытие!"

func _nearest_disguise_index() -> int:
	var best_index := -1
	var best_distance := 3.2
	for i in range(mall.disguise_points.size()):
		var distance := player.global_position.distance_to(mall.disguise_points[i])
		if distance < best_distance:
			best_distance = distance
			best_index = i
	return best_index

func _make_prop_part(parent: Node3D, part_name: String, size: Vector3, local_pos: Vector3, color: Color, cylinder: bool = false) -> void:
	var visual := MeshInstance3D.new()
	visual.name = part_name
	var mesh: Mesh
	if cylinder:
		var cylinder_mesh := CylinderMesh.new()
		cylinder_mesh.top_radius = size.x * 0.5
		cylinder_mesh.bottom_radius = size.x * 0.5
		cylinder_mesh.height = size.y
		mesh = cylinder_mesh
	else:
		var box_mesh := BoxMesh.new()
		box_mesh.size = size
		mesh = box_mesh
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	visual.material_override = material
	visual.position = local_pos
	parent.add_child(visual)

func _create_disguise_visual(anchor: Vector3, kind: int) -> void:
	if is_instance_valid(disguise_visual):
		disguise_visual.queue_free()
	disguise_visual = Node3D.new()
	disguise_visual.name = "PlayerDisguiseProp"
	disguise_visual.position = anchor
	add_child(disguise_visual)
	match kind:
		0:
			_make_prop_part(disguise_visual, "CartBasket", Vector3(1.1, 0.55, 0.7), Vector3(0, 0.08, 0), Color("#66716e"))
			_make_prop_part(disguise_visual, "CartBase", Vector3(1.0, 0.08, 0.65), Vector3(0, -0.27, 0), Color("#3e4847"))
			for x in [-0.42, 0.42]:
				for z in [-0.25, 0.25]:
					_make_prop_part(disguise_visual, "CartWheel", Vector3(0.16, 0.12, 0.12), Vector3(x, -0.42, z), Color("#252a2b"), true)
		1:
			_make_prop_part(disguise_visual, "BarrelBody", Vector3(0.92, 1.15, 0.92), Vector3(0, 0.08, 0), Color("#77624b"), true)
			for y in [-0.28, 0.28]:
				_make_prop_part(disguise_visual, "BarrelBand", Vector3(0.98, 0.07, 0.98), Vector3(0, y, 0), Color("#343b3a"), true)
		2:
			_make_prop_part(disguise_visual, "DisplayBase", Vector3(1.2, 1.15, 0.8), Vector3(0, 0.08, 0), Color("#726653"))
			_make_prop_part(disguise_visual, "DisplayTop", Vector3(1.28, 0.12, 0.88), Vector3(0, 0.7, 0), Color("#4a5c5d"))
		3:
			_make_prop_part(disguise_visual, "PlanterPot", Vector3(1.25, 0.72, 1.25), Vector3(0, -0.08, 0), Color("#5d5548"), true)
			_make_prop_part(disguise_visual, "PlanterFoliage", Vector3(0.95, 0.55, 0.95), Vector3(0, 0.48, 0), Color("#435b42"), true)
		_:
			_make_prop_part(disguise_visual, "SuitcaseBody", Vector3(0.85, 0.55, 0.48), Vector3(0, -0.22, 0), Color("#806448"))
			_make_prop_part(disguise_visual, "SuitcaseHandle", Vector3(0.32, 0.12, 0.08), Vector3(0, 0.12, 0), Color("#343638"))

func _on_extraction_body_entered(body: Node3D) -> void:
	if body != player or not round_active or finished or round_phase != "escape":
		return
	victory_message = "Ты добрался до северных ворот и выбрался из торгового центра!"
	_unlock_achievement("first_escape")
	if quiet_escape_ready:
		_unlock_achievement("no_noise_escape")
	_finish(true)

func _on_player_caught() -> void:
	_finish(false)

func _finish(won: bool) -> void:
	if finished:
		return
	if won:
		total_wins += 1
		_unlock_achievement("first_win")
		if total_wins >= 5:
			_unlock_achievement("five_wins")
		inventory.add_credits(100)
		victory_message += "\nНаграда: +100 кредитов."
	else:
		total_losses += 1
		inventory.add_credits(25)
	_save_profile_stats()
	finished = true
	round_active = false
	player.set_physics_process(false)
	player.set_process_input(false)
	hunter.set_physics_process(false)
	abilities.set_process(false)
	weapon_runtime.set_process(false)
	pending_fire = false
	var touch_controls := player.get_node_or_null("TouchControls")
	if touch_controls:
		touch_controls.visible = false
	for button in ability_buttons:
		button.get_parent().visible = false
	for button in weapon_buttons:
		button.get_parent().visible = false
	if is_instance_valid(disguise_menu_button):
		disguise_menu_button.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var result_title := "ПОБЕДА!" if won else ("ВРЕМЯ ВЫШЛО" if escape_timed_out else "ТЕБЯ НАШЛИ")
	var result_body := victory_message if won else ("Выход был открыт, но время истекло. В следующий раз двигайся к северным воротам заранее." if escape_timed_out else "Охотник обнаружил тебя. Попробуй другую точку, используй маскировку и способности.")
	_show_screen(
		result_title,
		result_body,
		[
			{"text": "ИГРАТЬ ЕЩЁ РАЗ", "action": Callable(self, "_start_round")},
			{"text": "В ГЛАВНОЕ МЕНЮ", "action": Callable(self, "_build_main_menu")}
		]
	)

func _pause_round() -> void:
	if not round_active or finished:
		return
	round_active = false
	player.set_physics_process(false)
	player.set_process_input(false)
	hunter.set_physics_process(false)
	abilities.set_process(false)
	weapon_runtime.set_process(false)
	pending_fire = false
	var touch_controls := player.get_node_or_null("TouchControls")
	if touch_controls:
		touch_controls.visible = false
	for button in ability_buttons:
		button.get_parent().visible = false
	for button in weapon_buttons:
		button.get_parent().visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_screen(
		"ПАУЗА",
		"Раунд приостановлен. Текущее время и положение сохранены.",
		[
			{"text": "ПРОДОЛЖИТЬ", "action": Callable(self, "_resume_round")},
			{"text": "ЗАНОВО", "action": Callable(self, "_start_round")},
			{"text": "В ГЛАВНОЕ МЕНЮ", "action": Callable(self, "_build_main_menu")}
		]
	)

func _resume_round() -> void:
	if is_instance_valid(screen_layer):
		screen_layer.queue_free()
	screen_layer = null
	round_active = true
	abilities.set_process(true)
	weapon_runtime.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	hunter.set_physics_process(round_phase != "prepare")
	var touch_controls := player.get_node_or_null("TouchControls")
	if touch_controls:
		touch_controls.visible = OS.has_feature("mobile")
	for button in ability_buttons:
		button.get_parent().visible = OS.has_feature("mobile")
	for button in weapon_buttons:
		button.get_parent().visible = OS.has_feature("mobile")
	if is_instance_valid(disguise_menu_button):
		disguise_menu_button.visible = OS.has_feature("mobile")
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if round_active:
				_pause_round()
			elif not finished and is_instance_valid(screen_layer):
				_build_main_menu()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_R and finished:
			_start_round()
		elif event.keycode == KEY_R and round_active:
			_reload_weapon()
		elif event.keycode == KEY_Q:
			_use_ability("decoy")
		elif event.keycode == KEY_F:
			_use_ability("freeze")
		elif event.keycode == KEY_G:
			_use_ability("bag")
		elif event.keycode == KEY_H:
			_whistle_for_help()
		elif event.keycode == KEY_T:
			_show_disguise_menu()

func _update_hud() -> void:
	if not is_instance_valid(hud_timer) or not round_active:
		return
	var prefix := "ПОДГОТОВКА" if round_phase == "prepare" else ("ПОБЕГ" if round_phase == "escape" else "ОХОТА")
	hud_timer.text = "%s  •  %03d" % [prefix, int(ceil(maxf(phase_time, 0.0)))]
	if is_instance_valid(stamina_label):
		stamina_label.text = "ВЫНОСЛИВОСТЬ  %d%%" % int(round(player.stamina))
	if is_instance_valid(hunter_health_label):
		hunter_health_label.text = "ОХОТНИК  %d%%" % hunter.health
