extends CharacterBody3D
class_name MallHunter

signal caught_survivor
signal hunter_defeated

var hunt_speed := 5.6
var patrol_speed := 2.4
var detection_range := 19.0
const CATCH_RANGE := 1.55
const GRAVITY := 18.0

var target: HideAndSeekPlayer
var state := "patrol"
var patrol_points: Array[Vector3] = [Vector3(-22, 0, -15), Vector3(22, 0, -15), Vector3(22, 0, 15), Vector3(-22, 0, 15)]
var patrol_index := 0
var search_position := Vector3.ZERO
var search_time := 0.0
var avoid_direction := 1.0
var avoid_timer := 0.0
var frozen_time := 0.0
var bagged_time := 0.0
var lure_time := 0.0
var lure_position := Vector3.ZERO
var health := 100
var footstep_player: AudioStreamPlayer3D
var footstep_timer := 0.0

func _ready() -> void:
	_build_hunter()
	_build_hunter_footsteps()

func _build_hunter() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 2.05
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 1.02
	add_child(collision)

	var visual := Node3D.new()
	visual.name = "HunterCharacterVisual"
	add_child(visual)
	_add_hunter_capsule(visual, "LongCoat", 0.43, 1.35, Vector3(0, 1.02, 0), Color("#492f3c"))
	_add_hunter_box(visual, "ChestHarness", Vector3(0.72, 0.55, 0.48), Vector3(0, 1.18, -0.025), Color("#302b32"))
	_add_hunter_box(visual, "LeftShoulderArmor", Vector3(0.34, 0.28, 0.52), Vector3(-0.43, 1.38, 0), Color("#59404a"))
	_add_hunter_box(visual, "RightShoulderArmor", Vector3(0.34, 0.28, 0.52), Vector3(0.43, 1.38, 0), Color("#59404a"))
	_add_hunter_capsule(visual, "LeftSleeve", 0.14, 0.78, Vector3(-0.52, 0.94, 0), Color("#392d36"))
	_add_hunter_capsule(visual, "RightSleeve", 0.14, 0.78, Vector3(0.52, 0.94, 0), Color("#392d36"))
	_add_hunter_box(visual, "LeftBoot", Vector3(0.32, 0.3, 0.48), Vector3(-0.22, 0.16, -0.04), Color("#171b20"))
	_add_hunter_box(visual, "RightBoot", Vector3(0.32, 0.3, 0.48), Vector3(0.22, 0.16, -0.04), Color("#171b20"))
	_add_hunter_sphere(visual, "Hood", 0.42, Vector3(0, 1.83, 0.015), Color("#25242d"))
	_add_hunter_box(visual, "PorcelainMask", Vector3(0.54, 0.34, 0.12), Vector3(0, 1.72, -0.35), Color("#c5c1b2"))
	_add_hunter_box(visual, "MaskLowerShadow", Vector3(0.34, 0.09, 0.035), Vector3(0, 1.61, -0.425), Color("#292a2d"))
	_add_hunter_sphere(visual, "LeftEyeGlow", 0.065, Vector3(-0.14, 1.76, -0.43), Color("#d84d48"), true)
	_add_hunter_sphere(visual, "RightEyeGlow", 0.065, Vector3(0.14, 1.76, -0.43), Color("#d84d48"), true)
	_add_hunter_box(visual, "Belt", Vector3(0.82, 0.12, 0.5), Vector3(0, 0.57, 0), Color("#202226"))
	_add_hunter_box(visual, "BackCanister", Vector3(0.34, 0.62, 0.28), Vector3(0, 1.15, 0.36), Color("#263c3b"))

	var eye := OmniLight3D.new()
	eye.position = Vector3(0, 1.75, -0.55)
	eye.light_color = Color("#d65b54")
	eye.light_energy = 0.45
	eye.omni_range = 2.8
	add_child(eye)

func _hunter_material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.76
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.5
	return material

func _add_hunter_box(parent: Node3D, part_name: String, size: Vector3, local_pos: Vector3, color: Color) -> void:
	var visual := MeshInstance3D.new()
	visual.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.material_override = _hunter_material(color)
	visual.position = local_pos
	parent.add_child(visual)

func _add_hunter_sphere(parent: Node3D, part_name: String, radius: float, local_pos: Vector3, color: Color, glow: bool = false) -> void:
	var visual := MeshInstance3D.new()
	visual.name = part_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	visual.mesh = mesh
	visual.material_override = _hunter_material(color, glow)
	visual.position = local_pos
	parent.add_child(visual)

func _add_hunter_capsule(parent: Node3D, part_name: String, radius: float, height: float, local_pos: Vector3, color: Color) -> void:
	var visual := MeshInstance3D.new()
	visual.name = part_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	visual.mesh = mesh
	visual.material_override = _hunter_material(color)
	visual.position = local_pos
	parent.add_child(visual)

func _physics_process(delta: float) -> void:
	frozen_time = maxf(0.0, frozen_time - delta)
	bagged_time = maxf(0.0, bagged_time - delta)
	lure_time = maxf(0.0, lure_time - delta)
	if frozen_time > 0.0:
		velocity = Vector3.ZERO
		return
	if lure_time > 0.0:
		_move_toward(lure_position, patrol_speed * 1.25, delta)
		if global_position.distance_to(lure_position) < 1.1:
			lure_time = 0.0
			state = "investigate"
			search_position = lure_position
			search_time = 2.5
		return
	if not is_instance_valid(target):
		return
	var target_pos := target.global_position
	var distance := global_position.distance_to(target_pos)
	if target.disguised:
		if distance < 3.0:
			state = "investigate"
			search_position = target.disguise_anchor
			search_time = 3.5
		else:
			_patrol(delta)
			return
	var effective_detection_range := detection_range
	if target.is_crouching:
		effective_detection_range = 10.0
	elif target.is_sprinting:
		effective_detection_range = 25.0
	if not target.disguised and distance <= effective_detection_range and _can_see_target():
		state = "chase"
		search_position = target_pos
	elif state == "chase":
		state = "investigate"
		search_time = 4.0

	if target.disguised and distance <= 1.45:
		caught_survivor.emit()
		return

	_update_hunter_footsteps(delta)
	match state:
		"chase":
			var speed := hunt_speed * (0.55 if bagged_time > 0.0 else 1.0)
			_move_toward(target_pos, speed, delta)
			if distance <= CATCH_RANGE:
				caught_survivor.emit()
		"investigate":
			_move_toward(search_position, patrol_speed, delta)
			search_time -= delta
			if search_time <= 0.0 or global_position.distance_to(search_position) < 1.0:
				state = "patrol"
		_:
			_patrol(delta)

func _build_hunter_footsteps() -> void:
	footstep_player = AudioStreamPlayer3D.new()
	footstep_player.name = "HunterHeavyFootsteps"
	footstep_player.volume_db = -2.0
	footstep_player.max_distance = 34.0
	var rate := 11025
	var count := 2425
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(rate)
		var envelope := exp(-t * 17.0)
		var thump := sin(TAU * 62.0 * t) * 0.72
		var metal := sin(TAU * 245.0 * t) * 0.28
		var scrape := sin(TAU * 930.0 * t) * 0.12
		bytes.encode_s16(i * 2, int(clampf((thump + metal + scrape) * envelope * 24000.0, -32768.0, 32767.0)))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	footstep_player.stream = stream
	add_child(footstep_player)

func _update_hunter_footsteps(delta: float) -> void:
	var planar_speed := Vector2(velocity.x, velocity.z).length()
	if planar_speed < 0.8 or frozen_time > 0.0:
		return
	footstep_timer -= delta
	if footstep_timer <= 0.0:
		footstep_timer = 0.34 if state == "chase" else 0.58
		footstep_player.pitch_scale = randf_range(0.94, 1.04)
		footstep_player.volume_db = 0.0 if state == "chase" else -5.0
		footstep_player.play()

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(0, health - maxi(amount, 0))
	if health <= 0:
		hunter_defeated.emit()

func hear_noise(point: Vector3, radius: float) -> void:
	if global_position.distance_to(point) <= radius and lure_time <= 0.0:
		state = "investigate"
		search_position = point
		search_time = 3.0

func investigate_position(point: Vector3, duration: float) -> void:
	lure_position = point
	lure_time = duration
	state = "investigate"

func apply_freeze(duration: float) -> void:
	frozen_time = maxf(frozen_time, duration)

func apply_bag(duration: float) -> void:
	bagged_time = maxf(bagged_time, duration)

func _can_see_target() -> bool:
	var origin := global_position + Vector3.UP * 1.15
	var target_height := 0.72 if target.is_crouching else 1.0
	var destination := target.global_position + Vector3.UP * target_height
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.get("collider") == target

func _patrol(delta: float) -> void:
	var point := patrol_points[patrol_index]
	if global_position.distance_to(point) < 1.2:
		patrol_index = (patrol_index + 1) % patrol_points.size()
		point = patrol_points[patrol_index]
	_move_toward(point, patrol_speed, delta)

func _move_toward(point: Vector3, speed: float, delta: float) -> void:
	avoid_timer = maxf(0.0, avoid_timer - delta)
	var flat := point - global_position
	flat.y = 0.0
	if flat.length() < 0.12:
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		var direction := flat.normalized()
		var origin := global_position + Vector3.UP * 0.9
		var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 1.6)
		query.exclude = [get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			if avoid_timer <= 0.0:
				avoid_direction *= -1.0
				avoid_timer = 0.85
			direction = (direction + Vector3(direction.z, 0, -direction.x) * avoid_direction * 1.15).normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		look_at(global_position + direction, Vector3.UP)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.2
	move_and_slide()
