extends Node3D

## OTKAT: Majestic — original open-world RPG/sandbox prototype.
## First slice: navigable district blockout, player controller and follow camera.

const PLAYER_SPEED := 7.0
const SPRINT_MULTIPLIER := 1.55
const WORLD_SIZE := 180.0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var status_label: Label3D

func _ready() -> void:
    _setup_input()
    _build_world()
    _build_player()
    _build_hud()

func _setup_input() -> void:
    var bindings := {
        "move_left": KEY_A,
        "move_right": KEY_D,
        "move_forward": KEY_W,
        "move_back": KEY_S
    }
    for action in bindings:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var key_event := InputEventKey.new()
        key_event.physical_keycode = bindings[action]
        InputMap.action_add_event(action, key_event)

func _build_world() -> void:
    var ground := get_node_or_null("Ground") as StaticBody3D
    if ground:
        var mesh := ground.get_node("Mesh") as MeshInstance3D
        var plane := PlaneMesh.new()
        plane.size = Vector2(WORLD_SIZE, WORLD_SIZE)
        mesh.mesh = plane
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.12, 0.17, 0.19)
        material.roughness = 0.95
        mesh.material_override = material
    # Original district blockout: streets, varied silhouettes and a central plaza.
    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) <= 1 or abs(z) <= 1:
                continue
            var height := 8.0 + float(abs(x * 13 + z * 7) % 8) * 2.2
            _make_building(Vector3(x * 19.0, height * 0.5, z * 19.0), Vector3(11.0, height, 11.0), (x + z) % 3)
    _make_building(Vector3(-25, 4, -10), Vector3(18, 8, 22), 1)
    _make_building(Vector3(28, 6, 12), Vector3(16, 12, 18), 2)
    _make_building(Vector3(0, 3, 54), Vector3(35, 6, 15), 0)

func _make_building(pos: Vector3, size: Vector3, style: int) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    add_child(body)
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    var material := StandardMaterial3D.new()
    var colors: Array[Color] = [
        Color(0.20, 0.25, 0.32),
        Color(0.31, 0.24, 0.22),
        Color(0.17, 0.28, 0.31)
    ]
    material.albedo_color = colors[posmod(style, colors.size())]
    material.roughness = 0.78
    mesh_instance.material_override = material
    body.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.1, 0)
    add_child(player)
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var visual := MeshInstance3D.new()
    visual.mesh = capsule
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.91, 0.72, 0.48)
    visual.material_override = material
    player.add_child(visual)
    var collision := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.42
    capsule_shape.height = 1.8
    collision.shape = capsule_shape
    player.add_child(collision)
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.4, 0)
    player.add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 2.2, 6.5)
    camera.rotation_degrees.x = -12
    camera.current = true
    camera_pivot.add_child(camera)

func _build_hud() -> void:
    status_label = Label3D.new()
    status_label.text = "OTKAT: MAJESTIC  |  WASD move · Shift sprint · Mouse look"
    status_label.position = Vector3(0, 3.2, 0)
    status_label.font_size = 32
    player.add_child(status_label)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        player.rotate_y(-event.relative.x * 0.0025)
        camera_pivot.rotate_x(-event.relative.y * 0.002)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-55), deg_to_rad(35))

func _physics_process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (player.transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    var speed := PLAYER_SPEED
    if Input.is_key_pressed(KEY_SHIFT):
        speed *= SPRINT_MULTIPLIER
    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed
    if not player.is_on_floor():
        player.velocity.y -= 24.0 * delta
    else:
        player.velocity.y = -0.5
    player.move_and_slide()
