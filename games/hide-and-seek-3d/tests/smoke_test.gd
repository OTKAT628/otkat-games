extends SceneTree

const CharacterCosmetics = preload("res://scripts/character_cosmetics.gd")
const MapRegistry = preload("res://scripts/map_registry.gd")

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("Main scene could not be loaded.")
		return

	var game = packed.instantiate()
	root.add_child(game)
	await process_frame

	if game.player == null or game.hunter == null or game.mall == null:
		_fail("Game did not create player, hunter and mall.")
		return
	if game.player.get_node_or_null("SurvivorFootsteps") == null or game.hunter.get_node_or_null("HunterHeavyFootsteps") == null:
		_fail("Survivor or hunter footstep audio was not initialized.")
		return
	if game.get_node_or_null("GameHUD/ChatPanel") == null:
		_fail("Lobby and in-game chat panel was not created.")
		return
	var chat_messages: Array[String] = []
	game.friends_network.chat_message_received.connect(func(sender: String, message: String): chat_messages.append(sender + ":" + message))
	game.friends_network.send_chat_message("Проверка чата")
	if chat_messages.size() != 1 or chat_messages[0] != "Ты:Проверка чата":
		_fail("Local chat message did not reach the chat signal.")
		return
	if not game._can_use_dev_commands():
		_fail("Debug smoke test should have access to local developer commands.")
		return
	var credits_before := game.inventory.credits
	var give_result: String = game._execute_dev_command("/give coins 123")
	if game.inventory.credits != credits_before + 123 or not give_result.contains("123"):
		_fail("Developer command did not grant test credits.")
		return
	var points_before := game.dev_test_points
	game._execute_dev_command("/give points 45")
	if game.dev_test_points != points_before + 45:
		_fail("Developer command did not grant test points.")
		return
	game._execute_dev_command("/give achievement first_win")
	if not game.achievements.has("first_win"):
		_fail("Developer command did not unlock the requested achievement.")
		return
	game._execute_dev_command("/give skin ap_rivet_rust")
	if not game.inventory.owns_weapon("ap_rivet") or not game.inventory.owns_skin("ap_rivet_rust"):
		_fail("Giving a weapon skin did not also unlock its required weapon.")
		return
	game._execute_dev_command("/unlock all")
	if game.inventory.owned_character_skins.size() < CharacterCosmetics.get_skins().size() or game.inventory.owned_maps.size() < MapRegistry.get_maps().size():
		_fail("Developer unlock-all command did not unlock the current maps and character outfits.")
		return
	if game.inventory.owned_weapons.is_empty() or game.inventory.owned_skins.is_empty() or game.inventory.owned_signal_effects.size() < game.SIGNAL_EFFECTS.size() or game.achievements.size() < game.ACHIEVEMENT_LABELS.size():
		_fail("Developer unlock-all command did not unlock every current item, signal effect and achievement.")
		return
	if CharacterCosmetics.get_skins().size() < 6:
		_fail("The survivor outfit catalog is incomplete.")
		return
	if not CharacterCosmetics.apply_to(game.player, "survivor_neon"):
		_fail("The neon survivor outfit did not apply.")
		return
	if not game.player.body_visual.material_override.albedo_color.is_equal_approx(Color("#54c8c0")):
		_fail("The survivor body palette did not change.")
		return
	if game.player.body_visual.get_node_or_null("CosmeticAccessory/SignalAntenna") == null:
		_fail("The neon outfit antenna accessory did not appear.")
		return
	if not CharacterCosmetics.apply_to(game.player, "survivor_default"):
		_fail("The default survivor outfit did not restore.")
		return
	game.inventory.unlock_character_skin("survivor_neon")
	if not game.inventory.equip_character_skin("survivor_neon") or game.inventory.equipped_character_skin != "survivor_neon":
		_fail("Character skin ownership/equip did not persist.")
		return
	var inventory_script = load("res://scripts/cosmetic_inventory.gd")
	var reloaded_inventory = inventory_script.new()
	if not reloaded_inventory.owns_character_skin("survivor_neon") or reloaded_inventory.equipped_character_skin != "survivor_neon":
		_fail("Character skin inventory did not survive reload.")
		return
	if MapRegistry.get_maps().size() < 3:
		_fail("The playable map variant catalog is incomplete.")
		return
	game.call("_cycle_map")
	if game.selected_map_id != "mall_blackout" or game.mall.get_node("WorldEnvironment").environment.ambient_light_energy > 0.3:
		_fail("The blackout mall variant did not apply its lighting profile.")
		return
	game.call("_cycle_map")
	if game.selected_map_id != "mall_neon" or game.mall.get_node("WorldEnvironment").environment.background_color != Color("#090b19"):
		_fail("The neon mall variant did not apply its atmosphere.")
		return
	game.call("_cycle_map")
	if game.selected_map_id != "mall_abandoned":
		_fail("Map selection did not cycle back to the base mall.")
		return
	if game.friends_network == null or not game.friends_network.has_method("host_room") or not game.friends_network.has_method("join_room"):
		_fail("Friends room networking controls did not initialize.")
		return
	var room_result: int = game.friends_network.host_room(24561, "Smoke Test Room", "otkat-test")
	if room_result != OK or not game.friends_network.room_host or game.friends_network.room_name != "Smoke Test Room":
		_fail("Friends room could not be created with its room name and password.")
		return
	game.friends_network.leave_room(false)
	if not is_instance_valid(game.screen_layer):
		_fail("Main menu did not initialize.")
		return
	if game.get_node_or_null("GameHUD/MobilePauseButton") == null:
		_fail("Mobile pause control was not created.")
		return
	var visual_script = load("res://scripts/weapon_visual.gd")
	var skin_visual = visual_script.new()
	var candy_finish: Dictionary = skin_visual._finish_for_skin("ca_popper_candy")
	var veil_finish: Dictionary = skin_visual._finish_for_skin("my_reliquary_veil")
	if candy_finish.get("base", "") != "#a84f82" or veil_finish.get("base", "") != "#46345e":
		_fail("Weapon skins did not resolve to their distinct visual finishes.")
		return
	if game.mall.disguise_points.size() < 20:
		_fail("Mall did not create enough disguise points.")
		return
	if game.mall.disguise_kinds.size() != game.mall.disguise_points.size():
		_fail("Mall disguise metadata is not aligned with its prop anchors.")
		return

	var old_difficulty := game.difficulty_index
	game.call("_cycle_difficulty")
	if game.difficulty_index == old_difficulty or game.hunter.hunt_speed <= 0.0:
		_fail("Difficulty setting did not update hunter tuning.")
		return
	game.difficulty_index = 1
	game._apply_difficulty()
	var old_sensitivity := game.sensitivity_index
	var old_fov := game.fov_index
	game.call("_cycle_sensitivity")
	game.call("_cycle_fov")
	if game.sensitivity_index == old_sensitivity or game.fov_index == old_fov:
		_fail("Sensitivity and FOV controls did not cycle.")
		return
	var saved_settings := ConfigFile.new()
	if saved_settings.load("user://otkat_hide_seek_profile.cfg") != OK:
		_fail("Profile settings file was not saved.")
		return
	if int(saved_settings.get_value("settings", "sensitivity", -1)) != game.sensitivity_index or int(saved_settings.get_value("settings", "fov", -1)) != game.fov_index:
		_fail("Control settings were not persisted.")
		return

	game.player.velocity = Vector3(3.0, 0.0, 2.0)
	game.hunter.velocity = Vector3(-2.0, 0.0, 1.0)
	game.call("_start_round")
	await process_frame
	if game.player.velocity.length() > 0.001 or game.hunter.velocity.length() > 0.001:
		_fail("Round restart did not reset character velocities.")
		return
	if not game.round_active:
		_fail("Round did not start.")
		return
	if game.weapon_runtime.ammo_in_magazine <= 0 or not game.inventory.owns_weapon("ap_scout"):
		_fail("Starter weapon or ammunition was not initialized.")
		return
	var credits_before_cache := game.inventory.credits
	game.player.global_position = game.loot_nodes[0].global_position
	game.call("_toggle_disguise")
	if game.inventory.credits != credits_before_cache + 20 or not game.achievements.has("first_cache"):
		_fail("Supply cache did not award credits and achievement.")
		return
	game.call("_start_round")
	await process_frame
	if game.loot_nodes.size() != 3:
		_fail("Supply caches were not restored for a new round.")
		return
	for cache in game.loot_nodes:
		if not is_instance_valid(cache):
			_fail("A respawned supply cache is missing.")
			return
	game.weapon_runtime.ammo_in_magazine = 7
	game.weapon_runtime.reload_weapon()
	if not game.weapon_runtime.is_reloading:
		_fail("Reload did not start.")
		return
	game.weapon_runtime._complete_reload()
	if game.weapon_runtime.ammo_in_magazine != 12:
		_fail("Reload did not refill the magazine.")
		return

	for i in range(game.loot_nodes.size()):
		game.loot_nodes[i].global_position = Vector3(100.0 + i * 10.0, 0.0, 100.0)
	game.player.global_position = game.mall.disguise_points[0] + Vector3(0, 0, 0.8)
	game.call("_toggle_disguise")
	if not game.player.disguised or game.player.collision_layer != 0 or game.weapon_runtime.is_weapon_visible():
		_fail("Disguise did not hide the player, weapon and player collision.")
		return
	if not game.achievements.has("first_hide"):
		_fail("First-hide achievement was not unlocked.")
		return
	game.call("_leave_disguise")
	if game.player.disguised or game.player.collision_layer == 0 or not game.weapon_runtime.is_weapon_visible():
		_fail("Leaving disguise did not restore the player and weapon.")
		return

	game.call("_start_round")
	game.round_phase = "hunt"
	game.disguised = true
	game.player.set_disguised(true, game.player.global_position)
	var credits_before_whistle: int = game.inventory.credits
	game.call("_whistle_for_help")
	if game.inventory.credits != credits_before_whistle + 5 or game.whistles_used_this_round != 1 or game.hunter.lure_time <= 0.0:
		_fail("Whistle did not reward credits and attract the hunter while disguised.")
		return
	game.call("_whistle_for_help")
	if game.inventory.credits != credits_before_whistle + 5:
		_fail("Whistle cooldown did not prevent duplicate rewards.")
		return
	game.whistle_cooldown = 0.0
	game.whistles_used_this_round = 3
	game.call("_whistle_for_help")
	if game.inventory.credits != credits_before_whistle + 5:
		_fail("Whistle round limit did not prevent extra rewards.")
		return
	game.call("_leave_disguise")
	game.inventory.add_credits(250)
	var initial_signal_credits: int = game.inventory.credits
	game.call("_select_signal_effect", 1)
	if not game.inventory.owns_signal_effect("loud_whistle") or game.inventory.equipped_signal_effect != "loud_whistle" or game.inventory.credits != initial_signal_credits - 35:
		_fail("Signal effect purchase or equip did not persist in inventory.")
		return
	game.call("_select_signal_effect", 2)
	if not game.inventory.owns_signal_effect("confetti_pop"):
		_fail("Confetti effect could not be unlocked.")
		return
	game.call("_select_signal_effect", 3)
	if not game.inventory.owns_signal_effect("sky_balloon"):
		_fail("Balloon effect could not be unlocked.")
		return
	game.call("_select_signal_effect", 0)
	game.call("_spawn_signal_effect", "sky_balloon")
	var balloon_effect = game.get_node_or_null("SignalEffect/RewardBalloon")
	if balloon_effect == null or game.get_node_or_null("SignalEffect/ConfettiBurst") == null:
		_fail("Balloon signal did not create its balloon and confetti visuals.")
		return
	var interactable_count := game.mall.interactable_nodes.size()
	if interactable_count < 4:
		_fail("Mall did not spawn vending machine, trash bin, planter and one map-specific Easter egg.")
		return
	var vending_node: Node3D
	var trash_node: Node3D
	var planter_node: Node3D
	for item in game.mall.interactable_nodes:
		match str(item.get_meta("interaction_kind", "")):
			"vending": vending_node = item
			"trash": trash_node = item
			"planter": planter_node = item
	if vending_node == null or trash_node == null or planter_node == null or game.mall.easter_egg_node == null:
		_fail("Interactive mall objects are missing.")
		return
	game.player.global_position = vending_node.global_position
	if not game._try_interact_with_world_object() or not game.achievements.has("vending_explorer"):
		_fail("Vending machine interaction did not work.")
		return
	game.player.global_position = trash_node.global_position
	if not game._try_interact_with_world_object() or not game.achievements.has("trash_tosser"):
		_fail("Trash bin interaction did not work.")
		return
	game.player.global_position = planter_node.global_position
	if not game._try_interact_with_world_object() or not game.achievements.has("flower_fall"):
		_fail("Planter interaction did not work.")
		return
	game.player.global_position = game.mall.easter_egg_node.global_position
	if not game._try_interact_with_world_object() or not game.achievements.has(game.selected_map_id + "_egg"):
		_fail("The map Easter egg did not unlock its achievement.")
		return
	var coffee_node: Node3D
	var chair_node: Node3D
	var table_node: Node3D
	var glass_node: Node3D
	for item in game.mall.interactable_nodes:
		if not is_instance_valid(item):
			continue
		match str(item.get_meta("interaction_kind", "")):
			"coffee": coffee_node = item
			"chair": chair_node = item
			"table": table_node = item
			"glass": glass_node = item
	if coffee_node == null or chair_node == null or table_node == null or glass_node == null:
		_fail("Coffee spill, fallen chair, table or broken glass props are missing.")
		return
	game.player.global_position = coffee_node.global_position
	game._try_interact_with_world_object()
	if not game.achievements.has("coffee_spill"):
		_fail("Coffee spill interaction did not unlock its achievement.")
		return
	game.player.global_position = chair_node.global_position
	game._try_interact_with_world_object()
	if not game.achievements.has("fallen_furniture"):
		_fail("Fallen chair interaction did not unlock its achievement.")
		return
	game.player.global_position = table_node.global_position
	game._try_interact_with_world_object()
	game.player.global_position = glass_node.global_position
	game._try_interact_with_world_object()
	if not game.achievements.has("glass_breaker"):
		_fail("Broken glass interaction did not unlock its achievement.")
		return
	if game.selected_map_id == "mall_abandoned":
		var parts: Array[Node3D] = []
		var vending: Node3D
		var door: Node3D
		var reward: Node3D
		for item in game.mall.interactable_nodes:
			if not is_instance_valid(item):
				continue
			match str(item.get_meta("interaction_kind", "")):
				"relay_part": parts.append(item)
				"vending": vending = item
				"secret_door": door = item
				"secret_reward": reward = item
		if parts.size() != 3 or vending == null or door == null or reward == null:
			_fail("The abandoned mall repair quest is missing parts, trade machine, door or reward.")
			return
		game.secret_parts.clear()
		game.secret_module_ready = false
		game.secret_module_picked_up = false
		game.secret_door_open = false
		game.secret_reward_claimed = false
		for part in parts:
			game.player.global_position = part.global_position
			if not game._try_interact_with_world_object():
				_fail("Could not collect a repair part.")
				return
		if game.secret_parts.size() != 3:
			_fail("Three repair parts were not collected.")
			return
		game.player.global_position = vending.global_position
		game._try_interact_with_world_object()
		if not game.secret_module_ready:
			_fail("Trading the three parts at the vending machine did not create the power module.")
			return
		var module_node: Node3D
		for item in game.mall.interactable_nodes:
			if is_instance_valid(item) and str(item.get_meta("interaction_kind", "")) == "power_module":
				module_node = item
				break
		if module_node == null:
			_fail("The exchanged power module did not appear in the world.")
			return
		game.player.global_position = module_node.global_position
		game._try_interact_with_world_object()
		if not game.secret_module_picked_up:
			_fail("The player could not pick up the power module.")
			return
		game.player.global_position = door.global_position
		game._try_interact_with_world_object()
		if not game.secret_door_open:
			_fail("The power module did not open the maintenance door.")
			return
		game.player.global_position = reward.global_position
		game._try_interact_with_world_object()
		if not game.secret_reward_claimed or not game.achievements.has("secret_room_reward"):
			_fail("The hidden OTKAT relic did not grant its reward and achievement.")
			return
	game.round_active = false
	game.finished = false

	game.player._set_crouch_pose(true)
	if not is_equal_approx(game.player.body_capsule.height, 1.05):
		_fail("Crouch did not change the player collision capsule.")
		return
	game.player._set_crouch_pose(false)
	game.player.toggle_camera_mode()
	if not game.player.third_person:
		_fail("Third-person camera mode did not activate.")
		return
	game.player.toggle_camera_mode()
	if game.player.third_person or game.weapon_runtime.is_weapon_visible() == false:
		_fail("First-person camera mode did not restore the weapon view.")
		return

	var initial_hunter_health := game.hunter.health
	game.call("_on_weapon_hit", game.hunter, "ap_scout")
	if game.hunter.health >= initial_hunter_health:
		_fail("Weapon hit did not damage the hunter.")
		return

	game.round_phase = "hunt"
	game.call("_use_ability", "freeze")
	if game.hunter.frozen_time <= 0.0:
		_fail("Freeze ability did not affect the hunter.")
		return
	game.call("_use_ability", "bag")
	if game.hunter.bagged_time <= 0.0:
		_fail("Bag ability did not slow the hunter.")
		return
	game.call("_use_ability", "decoy")
	if game.hunter.lure_time <= 0.0:
		_fail("Decoy ability did not lure the hunter.")
		return
	if game.get_node_or_null("DecoyEcho") == null:
		_fail("Decoy ability did not create a visible decoy.")
		return
	if not game.achievements.has("first_ability"):
		_fail("Ability achievement was not unlocked.")
		return

	var previous_wins := game.total_wins
	game.hunter.take_damage(game.hunter.health)
	if not game.finished or not game.achievements.has("hunter_slayer") or not game.achievements.has("first_win"):
		_fail("Hunter defeat did not unlock achievements and finish the match.")
		return
	if game.mall.exit_gate_visual.visible or game.mall.exit_gate_body.collision_layer != 0:
		_fail("Defeating the hunter did not open the extraction gate.")
		return
	if game.total_wins != previous_wins + 1 or game.inventory.credits < 100:
		_fail("Victory reward and profile progression were not saved.")
		return

	var wins_before_escape := game.total_wins
	game.call("_start_round")
	await process_frame
	if not game.mall.exit_gate_visual.visible or game.mall.exit_gate_body.collision_layer != 1:
		_fail("The exit gate did not close when a new round began.")
		return
	game.round_phase = "escape"
	game.mall.open_exit()
	if game.mall.exit_gate_visual.visible or game.mall.exit_gate_body.collision_layer != 0:
		_fail("The exit gate did not visually and physically open.")
		return
	game.call("_on_extraction_body_entered", game.player)
	if not game.finished or game.total_wins != wins_before_escape + 1:
		_fail("Reaching the open extraction zone did not complete the round.")
		return

	var previous_losses := game.total_losses
	var credits_before_loss := game.inventory.credits
	game.call("_start_round")
	await process_frame
	game.call("_finish", false)
	if game.total_losses != previous_losses + 1 or game.inventory.credits != credits_before_loss + 25:
		_fail("Defeat did not save loss statistics and consolation credits.")
		return

	print("OTKAT Hide & Seek smoke test passed.")
	quit(0)

func _fail(message: String) -> void:
	push_error("OTKAT Hide & Seek smoke test failed: " + message)
	quit(1)
