extends RefCounted
class_name OtkatCharacterCosmetics
## Original offline character outfit palette and accessory system.

const SKINS := [
	{"id":"survivor_default","name":"Полевой выживший","value":0,"rarity":"common","body":"#e8bf57","vest":"#b28a3d","trim":"#d5b34e","gear":"#37433d","helmet":"#d3ae42","visor":"#273c42","accessory":"none"},
	{"id":"survivor_urban","name":"Городской призрак","value":180,"rarity":"uncommon","body":"#8c969b","vest":"#48535e","trim":"#c3cbd0","gear":"#303941","helmet":"#59646b","visor":"#15232b","accessory":"visor"},
	{"id":"survivor_neon","name":"Неоновый беглец","value":420,"rarity":"rare","body":"#54c8c0","vest":"#17434a","trim":"#65f0df","gear":"#1d3039","helmet":"#243f55","visor":"#101c30","accessory":"antenna"},
	{"id":"survivor_ember","name":"Пепельный рейдер","value":520,"rarity":"epic","body":"#d18a63","vest":"#552b2c","trim":"#e6a14e","gear":"#32272a","helmet":"#713b32","visor":"#24191e","accessory":"scarf"},
	{"id":"survivor_void","name":"Страж пустоты","value":850,"rarity":"epic","body":"#b5a2d8","vest":"#352c4e","trim":"#a88be0","gear":"#211d31","helmet":"#4b3b69","visor":"#14111f","accessory":"horns"},
	{"id":"survivor_gold","name":"Золотой трикстер","value":1400,"rarity":"legendary","body":"#f0d47a","vest":"#8b6428","trim":"#ffe9a3","gear":"#3e3423","helmet":"#d7a93d","visor":"#332719","accessory":"crown"}
]

static func get_skins() -> Array:
	return SKINS.duplicate(true)

static func get_skin(skin_id: String) -> Dictionary:
	for skin in SKINS:
		if str(skin.id) == skin_id:
			return skin.duplicate(true)
	return {}

static func apply_to(player: Node, skin_id: String) -> bool:
	var skin := get_skin(skin_id)
	if skin.is_empty():
		skin = get_skin("survivor_default")
	var visual := player.get_node_or_null("SurvivorVisual") as MeshInstance3D
	if visual == null:
		return false
	_set_part(visual, "SurvivorVisual", str(skin.body))
	_set_part(visual, "FieldVest", str(skin.vest))
	_set_part(visual, "LeftShoulderPad", str(skin.trim))
	_set_part(visual, "RightShoulderPad", str(skin.trim))
	_set_part(visual, "LeftArm", str(skin.gear))
	_set_part(visual, "RightArm", str(skin.gear))
	_set_part(visual, "Helmet", str(skin.helmet))
	_set_part(visual, "HelmetVisor", str(skin.visor))
	_set_part(visual, "Backpack", str(skin.gear))
	_set_part(visual, "ChestPatch", str(skin.trim))
	var old_accessory := visual.get_node_or_null("CosmeticAccessory")
	if old_accessory:
		visual.remove_child(old_accessory)
		old_accessory.queue_free()
	_add_accessory(visual, str(skin.accessory), str(skin.trim), str(skin.helmet))
	return true

static func _set_part(root: Node, part_name: String, color_hex: String) -> void:
	var target: MeshInstance3D
	if part_name == "SurvivorVisual":
		target = root as MeshInstance3D
	else:
		target = root.get_node_or_null(part_name) as MeshInstance3D
	if target == null:
		return
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color_hex)
	material.roughness = 0.72
	target.material_override = material

static func _add_accessory(root: Node3D, accessory: String, accent_hex: String, helmet_hex: String) -> void:
	if accessory == "none":
		return
	var holder := Node3D.new()
	holder.name = "CosmeticAccessory"
	root.add_child(holder)
	var accent := _material(accent_hex)
	var dark := _material(helmet_hex)
	match accessory:
		"visor":
			_add_box(holder, "UrbanFaceShield", Vector3(0.39, 0.17, 0.055), Vector3(0, 0.53, -0.245), accent)
		"antenna":
			var rod := CylinderMesh.new()
			rod.top_radius = 0.018
			rod.bottom_radius = 0.028
			rod.height = 0.34
			var antenna := MeshInstance3D.new()
			antenna.name = "SignalAntenna"
			antenna.mesh = rod
			antenna.material_override = accent
			antenna.position = Vector3(0.18, 1.08, 0.02)
			holder.add_child(antenna)
			_add_sphere(holder, "SignalTip", 0.055, Vector3(0.18, 1.26, 0.02), dark)
		"scarf":
			_add_box(holder, "NeckScarf", Vector3(0.58, 0.2, 0.48), Vector3(0, 0.34, 0.02), accent)
			_add_box(holder, "ScarfTail", Vector3(0.18, 0.46, 0.1), Vector3(0.2, -0.03, 0.24), dark)
		"horns":
			for side in [-1.0, 1.0]:
				var horn_mesh := ConeMesh.new()
				horn_mesh.bottom_radius = 0.095
				horn_mesh.height = 0.28
				var horn := MeshInstance3D.new()
				horn.name = "VoidHorn"
				horn.mesh = horn_mesh
				horn.material_override = accent
				horn.position = Vector3(side * 0.2, 1.02, 0.02)
				horn.rotation.z = side * -0.38
				holder.add_child(horn)
		"crown":
			_add_box(holder, "CrownBand", Vector3(0.5, 0.09, 0.42), Vector3(0, 0.98, 0), accent)
			for x in [-0.17, 0.0, 0.17]:
				_add_sphere(holder, "CrownPoint", 0.07, Vector3(x, 1.12, 0), dark)

static func _material(color_hex: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color_hex)
	material.metallic = 0.22
	material.roughness = 0.46
	return material

static func _add_box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = mesh
	visual.material_override = material
	visual.position = pos
	parent.add_child(visual)

static func _add_sphere(parent: Node3D, node_name: String, radius: float, pos: Vector3, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = mesh
	visual.material_override = material
	visual.position = pos
	parent.add_child(visual)
