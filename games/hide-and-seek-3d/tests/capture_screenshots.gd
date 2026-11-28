extends SceneTree

const OUTPUT_DIR := "/tmp/otkat-hide-seek-screenshots"

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_DIR)
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Screenshot capture: main scene could not be loaded.")
		quit(1)
		return
	var game = packed.instantiate()
	root.add_child(game)
	await process_frame
	await create_timer(1.5).timeout
	var menu_image := root.get_texture().get_image()
	if menu_image.save_png(OUTPUT_DIR + "/01-main-menu.png") != OK:
		push_error("Screenshot capture: failed to save main menu.")
		quit(1)
		return
	game.call("_start_round")
	await process_frame
	await create_timer(2.0).timeout
	var gameplay_image := root.get_texture().get_image()
	if gameplay_image.save_png(OUTPUT_DIR + "/02-gameplay-mall.png") != OK:
		push_error("Screenshot capture: failed to save gameplay.")
		quit(1)
		return
	print("OTKAT Hide & Seek screenshots captured: ", OUTPUT_DIR)
	quit(0)
