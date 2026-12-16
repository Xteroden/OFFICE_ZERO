extends CharacterBody3D

const SPEED := 5.0
const JUMP_VELOCITY := 4.5
const LOOK_SENSITIVITY := 0.003
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var look_sensitivity := 0.0025
var hud: Node
var camera: Camera3D
var aiming := false
var hud_connected := false

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    camera = get_node_or_null("Camera3D")
    _connect_hud()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * look_sensitivity)
        if camera:
            camera.rotate_x(-event.relative.y * look_sensitivity)
            camera.rotation.x = clamp(camera.rotation.x, -1.45, 1.45)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _connect_hud() -> void:
    if hud_connected:
        return
    hud = get_parent().get_node_or_null("HUD")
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

    var jump_now := Input.is_action_just_pressed("ui_accept")
    var move_input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if hud:
        if hud.has_method("consume_jump") and hud.consume_jump():
            jump_now = true
        if hud.has_method("get_move_vector"):
            var touch_move: Vector2 = hud.get_move_vector()
            if touch_move.length() > 0.08:
                move_input = touch_move
        if hud.has_method("consume_look_delta"):
            var look_delta: Vector2 = hud.consume_look_delta()
            if look_delta.length_squared() > 0.0:
                rotate_y(-look_delta.x * LOOK_SENSITIVITY)
                if camera:
                    camera.rotate_x(-look_delta.y * LOOK_SENSITIVITY)
                    camera.rotation.x = clamp(camera.rotation.x, -1.45, 1.45)

    if jump_now and is_on_floor():
        velocity.y = JUMP_VELOCITY

    var direction := (transform.basis * Vector3(move_input.x, 0, move_input.y)).normalized()
    var current_speed := SPEED
    if aiming:
        current_speed *= 0.72
    if direction:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
    else:
        velocity.x = move_toward(velocity.x, 0, current_speed)
        velocity.z = move_toward(velocity.z, 0, current_speed)
    move_and_slide()

func _on_fire_pressed() -> void:
    # Weapon firing will be connected when the combat system is added.
    pass

func _on_aim_changed(value: bool) -> void:
    aiming = value
    if camera:
        camera.fov = 58.0 if aiming else 82.0
