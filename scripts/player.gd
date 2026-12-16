extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 7.8
const JUMP_VELOCITY := 4.5
const LOOK_SENSITIVITY := 0.0032

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera: Camera3D
var hud: Node

func _ready() -> void:
    camera = get_node_or_null("Camera3D") as Camera3D
    hud = get_tree().get_first_node_in_group("game_hud")
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _look(delta_pixels: Vector2) -> void:
    rotate_y(-delta_pixels.x * LOOK_SENSITIVITY)
    if camera:
        camera.rotate_x(-delta_pixels.y * LOOK_SENSITIVITY)
        camera.rotation.x = clamp(camera.rotation.x, -1.35, 1.35)

func _physics_process(delta: float) -> void:
    if hud == null or not is_instance_valid(hud):
        hud = get_tree().get_first_node_in_group("game_hud")

    if not is_on_floor():
        velocity.y -= gravity * delta

    var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var jump_now := Input.is_action_just_pressed("ui_accept")
    var sprinting := Input.is_key_pressed(KEY_SHIFT)

    if hud and hud.has_method("get_move_vector"):
        var touch_move: Vector2 = hud.get_move_vector()
        if touch_move.length() > 0.08:
            input_dir = touch_move
        jump_now = jump_now or hud.consume_jump()
        sprinting = sprinting or hud.is_sprint_pressed()
        var look_delta: Vector2 = hud.consume_look_delta()
        if look_delta.length_squared() > 0.0:
            _look(look_delta)

    if jump_now and is_on_floor():
        velocity.y = JUMP_VELOCITY

    var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
    var speed := RUN_SPEED if sprinting else WALK_SPEED
    if direction.length_squared() > 0.0:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED)
        velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED)

    move_and_slide()
