extends CharacterBody3D

const WALK_SPEED := 5.0
const RUN_SPEED := 7.2
const JUMP_VELOCITY := 4.5
const LOOK_SENSITIVITY := 0.003

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var hud: Node
var camera: Camera3D
var camera_arm: SpringArm3D
var aiming := false
var hud_connected := false

func _ready() -> void:
    camera_arm = get_node_or_null("CameraArm") as SpringArm3D
    camera = camera_arm.get_node_or_null("Camera3D") if camera_arm else find_child("Camera3D", true, false) as Camera3D
    _connect_hud()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * LOOK_SENSITIVITY)
        if camera_arm:
            camera_arm.rotation.x = clamp(camera_arm.rotation.x - event.relative.y * LOOK_SENSITIVITY, -0.75, 0.55)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _connect_hud() -> void:
    if hud_connected:
        return
    var scene_root := get_parent()
    if scene_root:
        hud = scene_root.get_node_or_null("HUD")
        if hud == null:
            for child in scene_root.get_children():
                if child.has_method("get_move_vector"):
                    hud = child
                    break
    if hud:
        if hud.has_signal("fire_pressed"):
            hud.fire_pressed.connect(_on_fire_pressed)
        if hud.has_signal("aim_changed"):
            hud.aim_changed.connect(_on_aim_changed)
        hud_connected = true

func _physics_process(delta: float) -> void:
    if not hud_connected:
        _connect_hud()

    if not is_on_floor():
        velocity.y -= gravity * delta

    var move_input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var jump_now := Input.is_action_just_pressed("ui_accept")

    if hud and is_instance_valid(hud):
        if hud.has_method("get_move_vector"):
            var touch_move: Vector2 = hud.get_move_vector()
            if touch_move.length() > 0.05:
                move_input = touch_move
        if hud.has_method("consume_jump") and hud.consume_jump():
            jump_now = true
        if hud.has_method("consume_look_delta"):
            var look_delta: Vector2 = hud.consume_look_delta()
            if look_delta.length_squared() > 0.0:
                rotate_y(-look_delta.x * LOOK_SENSITIVITY)
                if camera_arm:
                    camera_arm.rotation.x = clamp(camera_arm.rotation.x - look_delta.y * LOOK_SENSITIVITY, -0.75, 0.55)

    if jump_now and is_on_floor():
        velocity.y = JUMP_VELOCITY

    var input_3d := Vector3(move_input.x, 0.0, move_input.y)
    if input_3d.length_squared() > 1.0:
        input_3d = input_3d.normalized()
    var direction := global_transform.basis * input_3d
    direction.y = 0.0
    direction = direction.normalized()

    var touch_sprint := hud.is_sprinting() if hud and is_instance_valid(hud) and hud.has_method("is_sprinting") else false
    var speed := RUN_SPEED if (Input.is_key_pressed(KEY_SHIFT) or touch_sprint) else WALK_SPEED
    if aiming:
        speed *= 0.72

    if direction.length_squared() > 0.0001:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, speed * 4.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, speed * 4.0 * delta)

    move_and_slide()
    if hud and is_instance_valid(hud) and hud.has_method("set_player_debug"):
        hud.set_player_debug(velocity, hud_connected)

func _on_fire_pressed() -> void:
    pass

func _on_aim_changed(value: bool) -> void:
    aiming = value
    if camera:
        camera.fov = 58.0 if aiming else 82.0
