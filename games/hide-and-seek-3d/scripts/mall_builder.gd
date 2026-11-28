extends Node3D
class_name AbandonedMallBuilder

var disguise_points: Array[Vector3] = []
var disguise_kinds: Array[int] = []
var interactable_nodes: Array[Node3D] = []
var easter_egg_node: Node3D
var rng := RandomNumberGenerator.new()
var exit_gate_visual: MeshInstance3D
var exit_gate_body: StaticBody3D

func build(map_id: String = "mall_abandoned") -> void:
	rng.seed = 6282026
	_build_lighting()
	_build_shell()
	_build_atrium()
	_build_shops()
	_build_debris()
	_build_environment_clutter(map_id)
	_build_props()
	_build_interactables(map_id)
	_build_overgrowth()
	_build_atmosphere_details()
	_build_otkat_visual_upgrade()
	_apply_map_variant(map_id)

func _material(color: Color, roughness: float = 0.88, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _box(name: String, size: Vector3, pos: Vector3, mat: Material, solid: bool = true) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = name
	visual.mesh = mesh
	visual.material_override = mat
	visual.position = pos
	add_child(visual)
	if solid:
		var body := StaticBody3D.new()
		body.name = name + "Collision"
		body.position = pos
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		add_child(body)
	return visual

func _cylinder(name: String, radius: float, height: float, pos: Vector3, mat: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var visual := MeshInstance3D.new()
	visual.name = name
	visual.mesh = mesh
	visual.material_override = mat
	visual.position = pos
	add_child(visual)
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	body.add_child(shape)
	add_child(body)

func _build_lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.055, 0.075, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.27, 0.31)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.19, 0.23, 0.22)
	env.fog_density = 0.012
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color(0.72, 0.79, 0.82)
	sun.light_energy = 0.45
	sun.shadow_enabled = true
	add_child(sun)

	for p in [Vector3(-17, 7, -12), Vector3(0, 7, -12), Vector3(17, 7, -12),
			Vector3(-17, 7, 12), Vector3(0, 7, 12), Vector3(17, 7, 12)]:
		var light := OmniLight3D.new()
		light.position = p
		light.light_color = Color(0.72, 0.84, 0.91)
		light.light_energy = 1.15
		light.omni_range = 15.0
		light.shadow_enabled = false
		add_child(light)

func _build_shell() -> void:
	var concrete := _material(Color("#42484a"))
	var floor_mat := _material(Color("#77766d"), 0.62)
	var dark := _material(Color("#20272a"))
	var glass := _material(Color(0.16, 0.29, 0.32, 0.72), 0.18, 0.22)
	var tile := _material(Color("#a5a095"), 0.48)
	_box("MallFloor", Vector3(64, 0.8, 48), Vector3(0, -0.4, 0), floor_mat)
	_box("NorthWallLeft", Vector3(28, 10, 1), Vector3(-18, 4.6, -24), concrete)
	_box("NorthWallRight", Vector3(28, 10, 1), Vector3(18, 4.6, -24), concrete)
	_box("NorthExitLintel", Vector3(8, 3.0, 1), Vector3(0, 8.1, -24), concrete)
	_box("ExitWalkway", Vector3(14, 0.8, 16), Vector3(0, -0.4, -32), floor_mat)
	_build_exit_gate()
	_box("SouthWall", Vector3(64, 10, 1), Vector3(0, 4.6, 24), concrete)
	_box("WestWall", Vector3(1, 10, 48), Vector3(-32, 4.6, 0), concrete)
	_box("EastWall", Vector3(1, 10, 48), Vector3(32, 4.6, 0), concrete)
	_box("Ceiling", Vector3(64, 0.7, 48), Vector3(0, 9.6, 0), dark)
	_box("AtriumTile", Vector3(22, 0.08, 16), Vector3(0, 0.03, 0), tile, false)
	for x in [-27.0, -18.0, -9.0, 9.0, 18.0, 27.0]:
		for z in [-19.0, 19.0]:
			_cylinder("ConcretePillar", 0.65, 9.0, Vector3(x, 4.5, z), concrete)
	for x in [-31.0, 31.0]:
		_box("ShopfrontGlass", Vector3(0.12, 4.4, 9.0), Vector3(x * 0.88, 2.2, 0), glass, false)
	_box("BrokenCeilingOpening", Vector3(12, 0.15, 7), Vector3(0, 9.1, -2), dark, false)
	_add_sign_text("NORTH EXIT", Vector3(0, 5.2, -23.25), PI, Color("#d9c47c"))
	_add_sign_text("MALL DIRECTORY", Vector3(-3.5, 2.25, -0.25), 0.0, Color("#9bc7c5"))
	# Cracked floor strips and faded navigation lines.
	for x in range(-28, 29, 4):
		_box("TileSeam", Vector3(0.035, 0.012, 46), Vector3(x, 0.012, 0), dark, false)
	for z in range(-20, 21, 4):
		_box("TileSeam", Vector3(62, 0.012, 0.035), Vector3(0, 0.013, z), dark, false)

func _build_exit_gate() -> void:
	var gate_material := _material(Color("#343a3b"), 0.55, 0.48)
	var warning_material := _material(Color("#b18a3d"), 0.58, 0.28)
	exit_gate_visual = MeshInstance3D.new()
	exit_gate_visual.name = "ExtractionGateVisual"
	var gate_mesh := BoxMesh.new()
	gate_mesh.size = Vector3(7.7, 6.25, 0.22)
	exit_gate_visual.mesh = gate_mesh
	exit_gate_visual.material_override = gate_material
	exit_gate_visual.position = Vector3(0, 3.12, -23.55)
	add_child(exit_gate_visual)
	for y in [1.0, 3.0, 5.0]:
		var bar := MeshInstance3D.new()
		var bar_mesh := BoxMesh.new()
		bar_mesh.size = Vector3(7.65, 0.09, 0.28)
		bar.mesh = bar_mesh
		bar.material_override = warning_material
		bar.position = Vector3(0, y - 3.12, 0.16)
		exit_gate_visual.add_child(bar)
	exit_gate_body = StaticBody3D.new()
	exit_gate_body.name = "ExtractionGateCollision"
	exit_gate_body.position = exit_gate_visual.position
	var gate_shape := CollisionShape3D.new()
	var gate_collision := BoxShape3D.new()
	gate_collision.size = gate_mesh.size
	gate_shape.shape = gate_collision
	exit_gate_body.add_child(gate_shape)
	add_child(exit_gate_body)

func open_exit() -> void:
	if is_instance_valid(exit_gate_visual):
		exit_gate_visual.visible = false
	if is_instance_valid(exit_gate_body):
		exit_gate_body.collision_layer = 0
		exit_gate_body.collision_mask = 0

func close_exit() -> void:
	if is_instance_valid(exit_gate_visual):
		exit_gate_visual.visible = true
	if is_instance_valid(exit_gate_body):
		exit_gate_body.collision_layer = 1
		exit_gate_body.collision_mask = 1

func _build_atrium() -> void:
	var rust := _material(Color("#765342"))
	var faded_blue := _material(Color("#52666a"))
	var sign_mat := _material(Color("#d0b77a"), 0.7, 0.05)
	_box("CollapsedKioskBase", Vector3(5.2, 1.1, 3.2), Vector3(-3.5, 0.55, 1.5), rust)
	_box("KioskCanopy", Vector3(5.8, 0.28, 3.7), Vector3(-3.5, 2.0, 1.5), faded_blue)
	_box("FallenDirectory", Vector3(0.22, 2.4, 3.2), Vector3(8, 1.15, -3), sign_mat)
	_box("DirectoryBase", Vector3(1.0, 0.25, 1.0), Vector3(8, 0.15, -3), dark_material())
	# Broken escalator silhouette: rails and steps, intentionally blocked as scenery.
	for side in [-1.0, 1.0]:
		_box("EscalatorRail", Vector3(0.24, 1.25, 10), Vector3(13.5 + side * 2.0, 1.0, 5), rust)
	for i in range(10):
		_box("EscalatorStep", Vector3(3.7, 0.16, 0.62), Vector3(13.5, 0.18 + i * 0.105, 1.0 + i * 0.82), faded_blue)

func dark_material() -> Material:
	return _material(Color("#252b2c"))

func _add_sign_text(text_value: String, point: Vector3, facing_y: float, color: Color) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = point
	label.rotation.y = facing_y
	label.font_size = 42
	label.pixel_size = 0.009
	label.modulate = color
	label.outline_size = 9
	label.outline_modulate = Color("#151b1e")
	label.shaded = true
	add_child(label)

func _build_shops() -> void:
	var wall := _material(Color("#5a5a52"))
	var shutter := _material(Color("#30383b"), 0.55, 0.18)
	var counter := _material(Color("#665b4c"))
	var sign_names := ["FOOD COURT", "ARCADE", "FASHION", "CINEMA", "TECH", "STORAGE"]
	var sign_index := 0
	for side in [-1.0, 1.0]:
		for i in range(3):
			var z := -15.0 + i * 14.0
			var x := side * 25.0
			_box("ClosedShopPartition", Vector3(9.0, 4.0, 0.55), Vector3(x, 2.0, z), wall)
			_box("ShopRollerShutter", Vector3(0.16, 3.0, 7.0), Vector3(x - side * 4.3, 1.8, z), shutter)
			_box("AbandonedCounter", Vector3(2.8, 1.15, 1.0), Vector3(x - side * 1.3, 0.58, z + 2.2), counter)
			_box("ShopSign", Vector3(6.2, 0.55, 0.22), Vector3(x - side * 1.4, 4.25, z), _material(Color("#8d7450")), false)
			_add_sign_text(sign_names[sign_index], Vector3(x - side * 1.4, 4.18, z - 0.16), PI * 0.5 * side, Color("#e5c779"))
			sign_index += 1

func _build_debris() -> void:
	var rubble := _material(Color("#5c5b55"))
	var paper := _material(Color("#b5a88c"))
	for i in range(34):
		var x := rng.randf_range(-27, 27)
		var z := rng.randf_range(-21, 21)
		if absf(x) < 11 and absf(z) < 8:
			continue
		var size := Vector3(rng.randf_range(0.2, 1.0), rng.randf_range(0.08, 0.35), rng.randf_range(0.2, 0.9))
		_box("ConcreteDebris", size, Vector3(x, size.y * 0.5, z), rubble if i % 3 else paper, false)

func _is_clear_prop_position(candidate: Vector3) -> bool:
	if absf(candidate.x) > 19.5 or absf(candidate.z) > 21.0:
		return false
	if absf(candidate.x) < 7.0 and absf(candidate.z) < 5.0:
		return false
	if candidate.distance_to(Vector3(-3.5, 0.0, 1.5)) < 4.6:
		return false
	if candidate.distance_to(Vector3(13.5, 0.0, 5.0)) < 5.8:
		return false
	for pillar_x in [-27.0, -18.0, -9.0, 9.0, 18.0, 27.0]:
		for pillar_z in [-19.0, 19.0]:
			if candidate.distance_to(Vector3(pillar_x, 0.0, pillar_z)) < 1.8:
				return false
	for shop_z in [-15.0, -1.0, 13.0]:
		if absf(candidate.x) > 19.8 and absf(candidate.z - shop_z) < 2.0:
			return false
	for existing in disguise_points:
		if candidate.distance_to(existing) < 2.8:
			return false
	return true

func _build_props() -> void:
	var colors := [
		_material(Color("#7b6a51")), _material(Color("#526c69")),
		_material(Color("#8a8270")), _material(Color("#42494c")),
		_material(Color("#92714f")), _material(Color("#65716b"))
	]
	for i in range(30):
		var pos := Vector3.ZERO
		var found_position := false
		for attempt in range(100):
			var candidate := Vector3(rng.randf_range(-19.0, 19.0), 0.0, rng.randf_range(-21.0, 21.0))
			if _is_clear_prop_position(candidate):
				pos = candidate
				found_position = true
				break
		if not found_position:
			continue
		var kind := i % 5
		match kind:
			0:
				_box("AbandonedCart", Vector3(1.1, 0.9, 0.7), pos + Vector3(0, 0.45, 0), colors[i % colors.size()])
			1:
				_cylinder("OldBarrel", 0.48, 1.15, pos + Vector3(0, 0.58, 0), colors[i % colors.size()])
			2:
				_box("ShopDisplay", Vector3(1.2, 1.35, 0.8), pos + Vector3(0, 0.68, 0), colors[i % colors.size()])
			3:
				_cylinder("LargePlanter", 0.7, 0.75, pos + Vector3(0, 0.38, 0), colors[i % colors.size()])
			4:
				_box("LostSuitcase", Vector3(0.85, 0.55, 0.48), pos + Vector3(0, 0.28, 0), colors[i % colors.size()])
		disguise_points.append(pos + Vector3(0, 0.5, 0))
		disguise_kinds.append(kind)

func _create_interactable(object_name: String, kind: String, title: String, point: Vector3, color: Color, size: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = object_name
	root.position = point
	root.set_meta("interaction_kind", kind)
	root.set_meta("interaction_title", title)
	var visual := MeshInstance3D.new()
	visual.name = "Visual"
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.material_override = _material(color, 0.62, 0.12)
	root.add_child(visual)
	var body := StaticBody3D.new()
	body.name = "CollisionBody"
	var shape := CollisionShape3D.new()
	var collision := BoxShape3D.new()
	collision.size = size
	shape.shape = collision
	body.add_child(shape)
	root.add_child(body)
	add_child(root)
	interactable_nodes.append(root)
	return root

func _build_interactables(map_id: String) -> void:
	interactable_nodes.clear()
	var vending := _create_interactable("BrokenVendingMachine", "vending", "Старый торговый автомат", Vector3(-23.0, 1.15, -8.0), Color("#477b78"), Vector3(1.05, 2.3, 0.82))
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.68, 0.72, 0.035)
	screen.mesh = screen_mesh
	screen.material_override = _material(Color("#8bc9b7"), 0.24, 0.18)
	screen.position = Vector3(0.0, 0.35, -0.43)
	vending.add_child(screen)
	var trash := _create_interactable("LooseTrashBin", "trash", "Мусорная корзина", Vector3(18.0, 0.42, 16.0), Color("#59615c"), Vector3(0.72, 0.84, 0.72))
	var trash_visual := trash.get_node("Visual") as MeshInstance3D
	var trash_mesh := CylinderMesh.new()
	trash_mesh.top_radius = 0.36
	trash_mesh.bottom_radius = 0.43
	trash_mesh.height = 0.84
	trash_visual.mesh = trash_mesh
	var lid := MeshInstance3D.new()
	var lid_mesh := CylinderMesh.new()
	lid_mesh.top_radius = 0.42
	lid_mesh.bottom_radius = 0.42
	lid_mesh.height = 0.09
	lid.mesh = lid_mesh
	lid.material_override = _material(Color("#343a3b"), 0.48, 0.4)
	lid.position.y = 0.47
	trash.add_child(lid)
	var planter := _create_interactable("LooseFlowerPlanter", "planter", "Цветочный горшок", Vector3(-14.0, 0.42, -13.0), Color("#765847"), Vector3(0.92, 0.84, 0.92))
	var coffee_spill := _create_interactable("SpilledCoffeeCup", "coffee", "Пролитый кофе", Vector3(-10.5, 0.04, 5.5), Color("#33241c"), Vector3(0.92, 0.025, 0.72))
	var coffee_mesh := CylinderMesh.new()
	coffee_mesh.top_radius = 0.46
	coffee_mesh.bottom_radius = 0.46
	coffee_mesh.height = 0.025
	(coffee_spill.get_node("Visual") as MeshInstance3D).mesh = coffee_mesh
	var chair_prop := _create_interactable("FallenChair", "chair", "Опрокинутый стул", Vector3(13.2, 0.38, 7.3), Color("#5a5550"), Vector3(0.72, 0.76, 0.72))
	chair_prop.rotation.z = -0.25
	var chair_visual := chair_prop.get_node("Visual") as MeshInstance3D
	chair_visual.mesh = BoxMesh.new()
	chair_visual.mesh.size = Vector3(0.72, 0.12, 0.72)
	var chair_back := MeshInstance3D.new()
	var chair_back_mesh := BoxMesh.new()
	chair_back_mesh.size = Vector3(0.12, 0.78, 0.72)
	chair_back.mesh = chair_back_mesh
	chair_back.material_override = _material(Color("#5a5550"))
	chair_back.position = Vector3(-0.28, 0.38, 0.0)
	chair_prop.add_child(chair_back)
	for leg_offset in [Vector3(-0.27, -0.25, -0.27), Vector3(0.27, -0.25, -0.27), Vector3(-0.27, -0.25, 0.27), Vector3(0.27, -0.25, 0.27)]:
		var chair_leg := MeshInstance3D.new()
		var chair_leg_mesh := BoxMesh.new()
		chair_leg_mesh.size = Vector3(0.07, 0.5, 0.07)
		chair_leg.mesh = chair_leg_mesh
		chair_leg.material_override = _material(Color("#5a5550"))
		chair_leg.position = leg_offset
		chair_prop.add_child(chair_leg)
	var table_prop := _create_interactable("LooseTable", "table", "Шаткий стол", Vector3(11.0, 0.42, 8.0), Color("#55483a"), Vector3(1.6, 0.16, 1.1))
	table_prop.rotation.z = 0.65
	for leg_offset in [Vector3(-0.68, -0.42, -0.43), Vector3(0.68, -0.42, -0.43), Vector3(-0.68, -0.42, 0.43), Vector3(0.68, -0.42, 0.43)]:
		var leg := MeshInstance3D.new()
		var leg_mesh := BoxMesh.new()
		leg_mesh.size = Vector3(0.11, 0.82, 0.11)
		leg.mesh = leg_mesh
		leg.material_override = _material(Color("#55483a"))
		leg.position = leg_offset
		table_prop.add_child(leg)
	var glass_prop := _create_interactable("BrokenGlass", "glass", "Осколки стекла", Vector3(22.0, 0.06, -2.0), Color("#91a9a5"), Vector3(0.65, 0.035, 0.55))
	for shard_index in range(5):
		var shard := MeshInstance3D.new()
		var shard_mesh := BoxMesh.new()
		shard_mesh.size = Vector3(0.16 + shard_index * 0.025, 0.025, 0.08)
		shard.mesh = shard_mesh
		shard.material_override = _material(Color("#91a9a5"), 0.18, 0.28)
		shard.position = Vector3(-0.25 + shard_index * 0.12, 0.035, rng.randf_range(-0.16, 0.16))
		shard.rotation.y = rng.randf_range(-PI, PI)
		glass_prop.add_child(shard)
	var planter_visual := planter.get_node("Visual") as MeshInstance3D
	var planter_mesh := CylinderMesh.new()
	planter_mesh.top_radius = 0.39
	planter_mesh.bottom_radius = 0.46
	planter_mesh.height = 0.84
	planter_visual.mesh = planter_mesh
	var flower := MeshInstance3D.new()
	var flower_mesh := SphereMesh.new()
	flower_mesh.radius = 0.42
	flower_mesh.height = 0.82
	flower.mesh = flower_mesh
	flower.material_override = _material(Color("#a56bb9"))
	flower.position.y = 0.68
	planter.add_child(flower)
	var egg_positions := {
		"mall_abandoned": Vector3(9.2, 0.38, -7.4),
		"mall_blackout": Vector3(-8.6, 0.38, 15.8),
		"mall_neon": Vector3(21.0, 0.38, -17.5)
	}
	var egg_names := {
		"mall_abandoned": "Старая маска шута",
		"mall_blackout": "Погасший кристалл",
		"mall_neon": "Неоновая эмблема"
	}
	easter_egg_node = _create_interactable("HiddenEasterEgg", "easter_egg", str(egg_names.get(map_id, "Секрет OTKAT")), egg_positions.get(map_id, Vector3(9.2, 0.38, -7.4)), Color("#e8c34f"), Vector3(0.42, 0.42, 0.42))
	easter_egg_node.set_meta("easter_map_id", map_id)
	var egg_visual := easter_egg_node.get_node("Visual") as MeshInstance3D
	var egg_mesh := SphereMesh.new()
	egg_mesh.radius = 0.24
	egg_mesh.height = 0.46
	egg_visual.mesh = egg_mesh
	egg_visual.position.y = 0.08
	egg_visual.rotation.z = 0.28
	var glow := OmniLight3D.new()
	glow.name = "EasterEggGlow"
	glow.light_color = Color("#f4ca58")
	glow.light_energy = 0.22
	glow.omni_range = 1.2
	easter_egg_node.add_child(glow)
	if map_id == "mall_abandoned":
		_build_repair_quest()

func _build_environment_clutter(map_id: String) -> void:
	var coffee := _material(Color("#241b17"), 0.96)
	var coffee_edge := _material(Color("#45352a"), 0.94)
	var wood := _material(Color("#55483a"), 0.92)
	var fabric := _material(Color("#5a5550"), 0.95)
	var glass := _material(Color("#91a9a5"), 0.22, 0.28)
	# Damage is concentrated in a few believable pockets, leaving cleaner routes.
	for spill in [
		[Vector3(-10.5, 0.025, 5.5), Vector3(1.25, 0.025, 0.82)],
		[Vector3(14.5, 0.025, -12.0), Vector3(0.82, 0.025, 1.1)],
		[Vector3(3.0, 0.025, 18.0), Vector3(1.5, 0.025, 0.55)]
	]:
		var puddle := _box("DriedCoffeeSpill", spill[1], spill[0], coffee, false)
		puddle.rotation.y = rng.randf_range(-0.7, 0.7)
		var rim := _box("CoffeeStainEdge", spill[1] * Vector3(1.12, 0.5, 1.12), spill[0] + Vector3(0.0, -0.004, 0.0), coffee_edge, false)
		rim.rotation = puddle.rotation
	# The food-court table and chair are interactive props built below.
	# Cracked shopfront glass and scattered fragments.
	for shard in range(12):
		var pos := Vector3(22.0 + rng.randf_range(-2.2, 2.2), 0.035, -2.0 + rng.randf_range(-1.6, 1.6))
		var piece := _box("BrokenGlassShard", Vector3(rng.randf_range(0.12, 0.42), 0.025, rng.randf_range(0.08, 0.28)), pos, glass, false)
		piece.rotation.y = rng.randf_range(-PI, PI)
	# Smaller map-specific debris dressing.
	var debris_count := 8 if map_id == "mall_abandoned" else 4
	for idx in range(debris_count):
		var pos := Vector3(rng.randf_range(-24.0, 24.0), 0.04, rng.randf_range(-18.0, 18.0))
		var scrap := _box("ScatteredShopDebris", Vector3(0.18, 0.08, 0.34), pos, wood if idx % 2 == 0 else fabric, false)
		scrap.rotation.y = rng.randf_range(-PI, PI)

func _build_repair_quest() -> void:
	var part_data := [
		["relay_coil", "Катушка старого реле", Vector3(-4.5, 0.34, -17.0), Color("#b68b49")],
		["relay_fuse", "Перегоревший предохранитель", Vector3(8.5, 0.34, 15.0), Color("#7d9c9b")],
		["relay_handle", "Ручка аварийного привода", Vector3(18.5, 0.34, -5.0), Color("#8d765b")]
	]
	for entry in part_data:
		var part := _create_interactable("RelayPart_" + str(entry[0]), "relay_part", str(entry[1]), entry[2], entry[3], Vector3(0.42, 0.28, 0.42))
		part.set_meta("part_id", str(entry[0]))
		var visual := part.get_node("Visual") as MeshInstance3D
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.18
		mesh.bottom_radius = 0.18
		mesh.height = 0.34
		visual.mesh = mesh
		visual.rotation.z = 0.65
	# A sealed maintenance room is built into the east service corridor.
	_box("SecretRoomFloor", Vector3(5.4, 0.12, 6.4), Vector3(27.5, 0.06, -7.0), _material(Color("#353a3a")), false)
	_box("SecretRoomBackWall", Vector3(0.18, 3.2, 6.4), Vector3(30.2, 1.6, -7.0), _material(Color("#343b3c")), true)
	_box("SecretRoomNorthWall", Vector3(5.4, 3.2, 0.18), Vector3(27.5, 1.6, -10.2), _material(Color("#343b3c")), true)
	_box("SecretRoomSouthWall", Vector3(5.4, 3.2, 0.18), Vector3(27.5, 1.6, -3.8), _material(Color("#343b3c")), true)
	var door := _create_interactable("SealedMaintenanceDoor", "secret_door", "Запертая техническая дверь", Vector3(24.8, 1.3, -7.0), Color("#6a3730"), Vector3(0.24, 2.6, 2.1))
	door.set_meta("door_open", false)
	var panel := MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.06, 0.55, 0.36)
	panel.mesh = panel_mesh
	panel.material_override = _material(Color("#b64b3f"), 0.35, 0.2)
	panel.position = Vector3(-0.17, 0.25, -0.65)
	door.add_child(panel)
	var reward := _create_interactable("HiddenOTKATRelic", "secret_reward", "Золотая эмблема OTKAT", Vector3(28.0, 0.55, -7.0), Color("#e8c34f"), Vector3(0.58, 0.58, 0.58))
	var reward_mesh := SphereMesh.new()
	reward_mesh.radius = 0.32
	reward_mesh.height = 0.62
	(reward.get_node("Visual") as MeshInstance3D).mesh = reward_mesh
	var reward_light := OmniLight3D.new()
	reward_light.light_color = Color("#f4ca58")
	reward_light.light_energy = 0.75
	reward_light.omni_range = 3.5
	reward.add_child(reward_light)

func _build_overgrowth() -> void:
	var mold_dark := _material(Color("#293d32"), 0.98)
	var mold_mid := _material(Color("#405343"), 0.96)
	var vine_mat := _material(Color("#344b35"), 0.92)
	var vine_light := _material(Color("#536347"), 0.9)
	# Irregular damp patches on the floor and lower walls.
	for i in range(26):
		var x := rng.randf_range(-29.0, 29.0)
		var z := rng.randf_range(-21.0, 21.0)
		var sx := rng.randf_range(0.45, 2.4)
		var sz := rng.randf_range(0.35, 1.8)
		var patch := _box("MoldPatchFloor", Vector3(sx, 0.018, sz), Vector3(x, 0.018, z), mold_dark if i % 2 == 0 else mold_mid, false)
		patch.rotation.y = rng.randf_range(-0.6, 0.6)
	# Vertical mold stains along the outer walls.
	for side in [-1.0, 1.0]:
		for i in range(9):
			var z := -20.0 + i * 5.0
			var stain := _box("MoldStainWall", Vector3(0.025, rng.randf_range(0.8, 2.8), rng.randf_range(0.5, 2.0)), Vector3(side * 31.42, rng.randf_range(1.2, 3.0), z), mold_mid, false)
			stain.rotation.x = rng.randf_range(-0.12, 0.12)
	# Hanging roots and vines: short linked cylinders keep the mesh inexpensive.
	for i in range(18):
		var start := Vector3(rng.randf_range(-29.0, 29.0), 8.9, rng.randf_range(-21.0, 21.0))
		var length := rng.randf_range(1.1, 3.8)
		var sway := Vector3(rng.randf_range(-1.2, 1.2), -length, rng.randf_range(-1.2, 1.2))
		_add_vine_segment(start, start + sway * 0.45, vine_mat, 0.055)
		_add_vine_segment(start + sway * 0.45, start + sway, vine_light if i % 3 == 0 else vine_mat, 0.04)

func _add_vine_segment(a: Vector3, b: Vector3, mat: Material, radius: float) -> void:
	var delta := b - a
	var length := delta.length()
	if length < 0.05:
		return
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.72
	mesh.bottom_radius = radius
	mesh.height = length
	var visual := MeshInstance3D.new()
	visual.name = "HangingVine"
	visual.mesh = mesh
	visual.material_override = mat
	visual.position = (a + b) * 0.5
	visual.look_at(b, Vector3.UP)
	visual.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	add_child(visual)

func _build_atmosphere_details() -> void:
	var broken_glass := _material(Color(0.42, 0.55, 0.57, 0.42), 0.12, 0.28)
	var dirty_metal := _material(Color("#303638"), 0.82, 0.32)
	# Fallen ceiling frames and shards suggest long-term abandonment.
	for i in range(12):
		var x := rng.randf_range(-27.0, 27.0)
		var z := rng.randf_range(-21.0, 21.0)
		if absf(x) < 8.0 and absf(z) < 6.0:
			continue
		var shard := _box("BrokenGlassShard", Vector3(rng.randf_range(0.25, 0.8), 0.025, rng.randf_range(0.18, 0.55)), Vector3(x, 0.035, z), broken_glass, false)
		shard.rotation.y = rng.randf_range(-PI, PI)
	for i in range(5):
		var beam := _box("FallenCeilingFrame", Vector3(rng.randf_range(2.5, 5.5), 0.12, 0.16), Vector3(rng.randf_range(-25.0, 25.0), rng.randf_range(0.5, 2.2), rng.randf_range(-20.0, 20.0)), dirty_metal, false)
		beam.rotation.z = rng.randf_range(-0.7, 0.7)

func _apply_map_variant(map_id: String) -> void:
	var world := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world == null or world.environment == null:
		return
	match map_id:
		"mall_blackout":
			world.environment.background_color = Color("#070b12")
			world.environment.ambient_light_color = Color("#31404b")
			world.environment.ambient_light_energy = 0.22
			world.environment.fog_light_color = Color("#182631")
			world.environment.fog_density = 0.022
			for child in get_children():
				if child is DirectionalLight3D:
					child.light_energy = 0.12
				elif child is OmniLight3D:
					child.light_energy = 0.24
			_add_emergency_lights(Color("#df654c"))
		"mall_neon":
			world.environment.background_color = Color("#090b19")
			world.environment.ambient_light_color = Color("#53617f")
			world.environment.ambient_light_energy = 0.48
			world.environment.fog_light_color = Color("#20234b")
			world.environment.fog_density = 0.016
			for child in get_children():
				if child is DirectionalLight3D:
					child.light_energy = 0.24
				elif child is OmniLight3D:
					child.light_color = Color("#54dce3") if int(child.position.x) % 2 == 0 else Color("#a56bda")
					child.light_energy = 0.78
			_add_emergency_lights(Color("#56e4df"))

func _add_emergency_lights(light_color: Color) -> void:
	for point in [Vector3(-20, 3.2, -8), Vector3(20, 3.2, -8), Vector3(-20, 3.2, 10), Vector3(20, 3.2, 10)]:
		var light := OmniLight3D.new()
		light.name = "MapVariantEmergencyLight"
		light.position = point
		light.light_color = light_color
		light.light_energy = 1.55
		light.omni_range = 9.0
		light.shadow_enabled = false
		add_child(light)


func _build_otkat_visual_upgrade() -> void:
	# High-impact art pass: neon storefronts, glossy atrium accents and readable mall landmarks.
	var gold := _material(Color("#f2c64f"), 0.34, 0.24)
	var purple := _material(Color("#8d48c7"), 0.32, 0.12)
	var cyan := _material(Color("#38cbd0"), 0.28, 0.18)
	var glass := _material(Color(0.13, 0.22, 0.29, 0.52), 0.16, 0.3)
	var upholstery := _material(Color("#59445f"), 0.86)
	var leaf := _material(Color("#355b43"), 0.92)
	var planter := _material(Color("#45484a"), 0.62, 0.18)

	# Upper gallery fascia and balcony rails frame the atrium. These are visual scenery,
	# not falsely presented as walkable navigation.
	for side in [-1.0, 1.0]:
		_box("UpperGalleryFascia", Vector3(20.0, 0.38, 0.7), Vector3(side * 20.0, 5.85, 0.0), dark_material(), false)
		_box("UpperGalleryNeonTrim", Vector3(20.0, 0.075, 0.12), Vector3(side * 20.0, 5.58, -0.38), cyan if side < 0 else purple, false)
		for z in [-15.0, -5.0, 5.0, 15.0]:
			_box("GalleryBalustradePost", Vector3(0.12, 1.05, 0.12), Vector3(side * 20.0, 6.35, z), gold, false)
		_box("GalleryHandrail", Vector3(0.14, 0.14, 38.0), Vector3(side * 20.0, 6.9, 0.0), gold, false)

	# Brighter shop portals with luminous sign bands and window display blocks.
	var shop_colors := [purple, cyan, gold, purple, cyan, gold]
	var shop_titles := ["PLAY MORE", "FASHION", "TECH", "ARCADE", "DRINKS", "OTKAT STORE"]
	var index := 0
	for side in [-1.0, 1.0]:
		for z in [-15.0, -1.0, 13.0]:
			var x := side * 27.1
			var accent: Material = shop_colors[index]
			_box("StorefrontGlassPanel", Vector3(0.10, 3.2, 7.4), Vector3(x, 2.45, z), glass, false)
			_box("StorefrontSignGlow", Vector3(0.22, 0.62, 7.6), Vector3(x - side * 0.16, 4.55, z), accent, false)
			_add_sign_text(shop_titles[index], Vector3(x - side * 0.32, 4.48, z), PI * 0.5 * side, Color("#fff0b0"))
			for display_z in [-2.2, 0.0, 2.2]:
				_box("ShopDisplayPedestal", Vector3(0.9, 0.16, 0.85), Vector3(x - side * 0.8, 0.45, z + display_z), gold if index % 2 == 0 else cyan, false)
				_box("ShopDisplayObject", Vector3(0.48, 0.85, 0.42), Vector3(x - side * 0.8, 0.92, z + display_z), upholstery, false)
			index += 1

	# Seating islands, large planters and accent lamps give the open atrium a lived-in scale.
	for point in [Vector3(-10.0, 0.0, 10.0), Vector3(10.0, 0.0, -10.0), Vector3(-17.0, 0.0, 2.0), Vector3(17.0, 0.0, -2.0)]:
		_box("MallSofaBase", Vector3(3.0, 0.48, 1.0), point + Vector3(0, 0.48, 0), upholstery, false)
		_box("MallSofaBack", Vector3(3.0, 1.0, 0.28), point + Vector3(0, 1.12, 0.36), upholstery, false)
		_box("SofaArmLeft", Vector3(0.3, 0.75, 1.0), point + Vector3(-1.35, 0.72, 0), gold, false)
		_box("SofaArmRight", Vector3(0.3, 0.75, 1.0), point + Vector3(1.35, 0.72, 0), gold, false)

	for point in [Vector3(-14.0, 0.0, 8.0), Vector3(14.0, 0.0, -8.0), Vector3(-5.0, 0.0, -15.0), Vector3(5.0, 0.0, 15.0)]:
		_cylinder("AtriumPlanter", 0.95, 0.55, point + Vector3(0, 0.28, 0), planter)
		for leaf_index in range(5):
			var angle := TAU * float(leaf_index) / 5.0
			var stem := _box("PlanterLeaf", Vector3(0.12, 1.55, 0.42), point + Vector3(cos(angle) * 0.42, 1.05, sin(angle) * 0.42), leaf, false)
			stem.rotation.z = cos(angle) * 0.24
			stem.rotation.x = sin(angle) * 0.24

	for point in [Vector3(-16.0, 0.0, -8.0), Vector3(16.0, 0.0, 8.0), Vector3(0.0, 0.0, 18.0)]:
		var lamp := OmniLight3D.new()
		lamp.name = "AtriumAccentLight"
		lamp.position = point + Vector3(0, 4.0, 0)
		lamp.light_color = Color("#d49aff") if point.x < 0 else Color("#ffd45f")
		lamp.light_energy = 1.25
		lamp.omni_range = 11.0
		lamp.shadow_enabled = false
		add_child(lamp)

	# OTKAT identity appears as an in-world sign, not a flat screenshot overlay.
	_box("OTKATBrandSignBacking", Vector3(8.0, 3.2, 0.24), Vector3(0.0, 5.4, -10.8), dark_material(), false)
	_add_sign_text("OTKAT  •  PLAY MORE", Vector3(0.0, 5.45, -10.62), 0.0, Color("#f4cf55"))
