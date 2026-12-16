extends CanvasLayer

signal fire_pressed
signal aim_changed(value: bool)

var level := 1
var xp := 0
var upgrade_points := 0
var health := 100
var armor := 100
var xp_bar: ProgressBar
var health_bar: ProgressBar
var armor_bar: ProgressBar
var health_value_label: Label
var armor_value_label: Label
var stats_label: Label
var xp_value_label: Label
var monitor_fps: Label
var monitor_frame: Label
var monitor_ram: Label
var monitor_objects: Label
var monitor_timer := 0.0
var debug_label: Label
var player_velocity := Vector3.ZERO
var player_found := false

var move_vector := Vector2.ZERO
var joystick_finger := -1
var look_finger := -1
var look_last := Vector2.ZERO
var look_delta := Vector2.ZERO
var jump_requested := false
var aim_enabled := false
var sprint_enabled := false
var joystick_base: Vector2
var joystick_knob: Control
var aim_button: Button
var action_buttons: Array[Control] = []
var action_button_callbacks: Array[Callable] = []
var action_touch_finger := -1
var action_touch_callback: Callable = Callable()

const PANEL := Color(0.025, 0.045, 0.065, 0.90)
const PANEL_LINE := Color(0.12, 0.62, 0.72, 0.72)
const CYAN := Color(0.24, 0.88, 0.96)
const MUTED := Color(0.58, 0.70, 0.77)
const WHITE := Color(0.94, 0.97, 1.0)

func _ready() -> void:
    _build_hud()
    _build_monitor()
    _refresh_stats()

func _process(delta: float) -> void:
    if is_instance_valid(debug_label):
        debug_label.text = "HUD %s  TOUCH %s  MOVE %+.2f / %+.2f  VEL %+.2f / %+.2f" % [
            "OK" if player_found else "NO PLAYER",
            "ACTIVE" if joystick_finger != -1 else "—",
            move_vector.x, move_vector.y, player_velocity.x, player_velocity.z
        ]
    monitor_timer += delta
    if monitor_timer < 0.25:
        return
    monitor_timer = 0.0
    var fps := Engine.get_frames_per_second()
    var frame_ms := 1000.0 / maxf(float(fps), 1.0)
    var ram_mb := float(OS.get_static_memory_usage()) / 1048576.0
    var objects := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
    if is_instance_valid(monitor_fps):
        monitor_fps.text = "%d" % fps
        monitor_frame.text = "%.1f ms" % frame_ms
        monitor_ram.text = "%.0f MB" % ram_mb
        monitor_objects.text = "%d" % objects

func _input(event: InputEvent) -> void:
    var screen := get_viewport().get_visible_rect().size
    if screen.x <= 0.0 or screen.y <= 0.0:
        return

    if event is InputEventScreenTouch:
        if event.pressed:
            # Handle action buttons directly in the touch input path. This avoids
            # relying on Control mouse emulation for Android multi-touch.
            var button_index := _action_button_index_at(event.position)
            if button_index >= 0 and action_touch_finger == -1:
                action_touch_finger = event.index
                action_touch_callback = action_button_callbacks[button_index]
                get_viewport().set_input_as_handled()
                return
            # Capture one finger anywhere in the lower-left control zone.
            if joystick_finger == -1 and event.position.x < screen.x * 0.48 and event.position.y > screen.y * 0.38:
                joystick_finger = event.index
                joystick_base = Vector2(102.0, screen.y - 110.0)
                _update_joystick(event.position)
            elif look_finger == -1 and event.position.x >= screen.x * 0.48 and event.position.y > screen.y * 0.18 and not _is_action_button_at(event.position):
                look_finger = event.index
                look_last = event.position
        else:
            if event.index == action_touch_finger:
                action_touch_finger = -1
                if action_touch_callback.is_valid():
                    action_touch_callback.call()
                action_touch_callback = Callable()
                get_viewport().set_input_as_handled()
                return
            if event.index == joystick_finger:
                joystick_finger = -1
                move_vector = Vector2.ZERO
                _reset_joystick()
            if event.index == look_finger:
                look_finger = -1

    elif event is InputEventScreenDrag:
        if event.index == joystick_finger:
            _update_joystick(event.position)
        elif event.index == look_finger:
            look_delta += event.position - look_last
            look_last = event.position

func _action_button_index_at(position: Vector2) -> int:
    for i in range(action_buttons.size()):
        var control := action_buttons[i]
        if is_instance_valid(control) and control.get_global_rect().has_point(position):
            return i
    return -1

func _is_action_button_at(position: Vector2) -> bool:
    return _action_button_index_at(position) >= 0

func _update_joystick(position: Vector2) -> void:
    var offset := position - joystick_base
    if offset.length() > 56.0:
        offset = offset.normalized() * 56.0
    move_vector = Vector2(offset.x / 56.0, offset.y / 56.0)
    if joystick_knob:
        joystick_knob.position = Vector2(38, 38) + offset

func _reset_joystick() -> void:
    if joystick_knob:
        joystick_knob.position = Vector2(38, 38)

func get_move_vector() -> Vector2:
    return move_vector

func is_sprinting() -> bool:
    return sprint_enabled

func set_player_debug(value: Vector3, found: bool) -> void:
    player_velocity = value
    player_found = found

func consume_look_delta() -> Vector2:
    var result := look_delta
    look_delta = Vector2.ZERO
    return result

func consume_jump() -> bool:
    var result := jump_requested
    jump_requested = false
    return result

func _build_monitor() -> void:
    var root := get_child(0) as Control
    var panel := _panel(root, Rect2(0, 16, 452, 62), 12)
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.offset_left = -226
    panel.offset_right = 226
    var row := HBoxContainer.new()
    row.alignment = BoxContainer.ALIGNMENT_CENTER
    row.add_theme_constant_override("separation", 20)
    panel.add_child(row)
    row.add_child(_label("PERFORMANCE", 9, MUTED))
    _add_metric(row, "FPS", "—", "fps")
    _add_metric(row, "FRAME", "—", "ms")
    _add_metric(row, "RAM", "—", "MB")
    _add_metric(row, "OBJECTS", "—", "count")

func _add_metric(parent: Control, caption: String, initial: String, metric: String) -> void:
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 0)
    column.add_child(_label(caption, 8, MUTED))
    var value := _label(initial, 13, CYAN)
    column.add_child(value)
    parent.add_child(column)
    match metric:
        "fps": monitor_fps = value
        "ms": monitor_frame = value
        "MB": monitor_ram = value
        "count": monitor_objects = value

func _panel(parent: Control, rect: Rect2, radius: int = 13) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.position = rect.position
    panel.size = rect.size
    var style := StyleBoxFlat.new()
    style.bg_color = PANEL
    style.border_color = PANEL_LINE
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    style.content_margin_left = 13
    style.content_margin_right = 13
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    panel.add_theme_stylebox_override("panel", style)
    parent.add_child(panel)
    return panel

func _label(text_value: String, size: int, color: Color = WHITE) -> Label:
    var label := Label.new()
    label.text = text_value
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    return label

func _bar(parent: Control, color: Color, width: float = 190.0) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.custom_minimum_size = Vector2(width, 8)
    bar.min_value = 0
    bar.max_value = 100
    bar.value = 100
    bar.show_percentage = false
    var background := StyleBoxFlat.new()
    background.bg_color = Color(0.10, 0.15, 0.19, 1)
    background.set_corner_radius_all(4)
    var fill := StyleBoxFlat.new()
    fill.bg_color = color
    fill.set_corner_radius_all(4)
    bar.add_theme_stylebox_override("background", background)
    bar.add_theme_stylebox_override("fill", fill)
    parent.add_child(bar)
    return bar

func _build_hud() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)

    var status := _panel(root, Rect2(18, 16, 260, 96))
    var status_col := VBoxContainer.new()
    status_col.add_theme_constant_override("separation", 2)
    status.add_child(status_col)
    var title_row := HBoxContainer.new()
    title_row.add_child(_label("OFFICE", 17, WHITE))
    title_row.add_child(_label(" ZERO", 17, CYAN))
    status_col.add_child(title_row)
    stats_label = _label("OPERATIVE // LEVEL 01 // POINTS 0", 9, MUTED)
    status_col.add_child(stats_label)
    var xp_row := HBoxContainer.new()
    xp_row.add_child(_label("EXPERIENCE", 8, MUTED))
    xp_row.add_spacer(false)
    xp_value_label = _label("0 / 100", 8, CYAN)
    xp_row.add_child(xp_value_label)
    status_col.add_child(xp_row)
    xp_bar = _bar(status_col, CYAN, 226)

    var mission := _panel(root, Rect2(0, 16, 220, 62))
    mission.anchor_left = 1.0
    mission.anchor_right = 1.0
    mission.offset_left = -238
    mission.offset_right = -18
    var mission_col := VBoxContainer.new()
    mission_col.add_child(_label("CURRENT OBJECTIVE", 8, MUTED))
    mission_col.add_child(_label("REACH THE COMPLEX", 13, WHITE))
    mission.add_child(mission_col)

    var vitals := _panel(root, Rect2(18, 122, 248, 78))
    var vital_col := VBoxContainer.new()
    vital_col.add_theme_constant_override("separation", 3)
    vitals.add_child(vital_col)
    var health_row := HBoxContainer.new()
    health_row.add_child(_label("HEALTH", 9, MUTED))
    health_row.add_spacer(false)
    health_value_label = _label("100", 9, WHITE)
    health_row.add_child(health_value_label)
    vital_col.add_child(health_row)
    health_bar = _bar(vital_col, Color(0.22, 0.86, 0.61), 218)
    var armor_row := HBoxContainer.new()
    armor_row.add_child(_label("ARMOR", 9, MUTED))
    armor_row.add_spacer(false)
    armor_value_label = _label("100", 9, WHITE)
    armor_row.add_child(armor_value_label)
    vital_col.add_child(armor_row)
    armor_bar = _bar(vital_col, CYAN, 218)

    var weapon := _panel(root, Rect2(0, 0, 190, 62))
    weapon.anchor_left = 1.0
    weapon.anchor_top = 1.0
    weapon.anchor_right = 1.0
    weapon.anchor_bottom = 1.0
    weapon.offset_left = -208
    weapon.offset_top = -88
    weapon.offset_right = -18
    weapon.offset_bottom = -18
    var weapon_col := VBoxContainer.new()
    weapon_col.add_child(_label("EQUIPPED // PRIMARY", 8, MUTED))
    weapon_col.add_child(_label("ASSAULT RIFLE", 13, WHITE))
    weapon_col.add_child(_label("∞  RESERVE AMMO", 9, CYAN))
    weapon.add_child(weapon_col)

    var reticle := Control.new()
    reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    reticle.position = Vector2(-13, -13)
    reticle.size = Vector2(26, 26)
    reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(reticle)
    for data in [[Vector2(12, 0), Vector2(2, 7)], [Vector2(12, 19), Vector2(2, 7)], [Vector2(0, 12), Vector2(7, 2)], [Vector2(19, 12), Vector2(7, 2)], [Vector2(11, 11), Vector2(4, 4)]]:
        var mark := ColorRect.new()
        mark.position = data[0]
        mark.size = data[1]
        mark.color = CYAN
        reticle.add_child(mark)

    _build_joystick(root)
    _make_button(root, "FIRE", Vector2(-92, -174), 82, _on_fire)
    aim_button = _make_button(root, "AIM", Vector2(-252, -206), 60, _on_aim)
    _make_button(root, "JUMP", Vector2(-176, -252), 64, func(): jump_requested = true)
    _make_button(root, "RELOAD", Vector2(-176, -166), 58, func(): pass)
    _make_button(root, "SPRINT", Vector2(-92, -270), 62, _on_sprint)

func _build_joystick(root: Control) -> void:
    var base := PanelContainer.new()
    base.position = Vector2(32, -180)
    base.anchor_top = 1.0
    base.anchor_bottom = 1.0
    base.size = Vector2(140, 140)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.10, 0.11, 0.12, 0.42)
    style.border_color = Color(0.82, 0.86, 0.88, 0.52)
    style.set_border_width_all(2)
    style.set_corner_radius_all(70)
    base.add_theme_stylebox_override("panel", style)
    base.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(base)
    joystick_knob = Panel.new()
    joystick_knob.position = Vector2(38, 38)
    joystick_knob.size = Vector2(64, 64)
    var knob_style := StyleBoxFlat.new()
    knob_style.bg_color = Color(0.62, 0.67, 0.70, 0.56)
    knob_style.border_color = Color(0.94, 0.96, 0.97, 0.82)
    knob_style.set_border_width_all(2)
    knob_style.set_corner_radius_all(32)
    joystick_knob.add_theme_stylebox_override("panel", knob_style)
    joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    base.add_child(joystick_knob)

func _make_button(root: Control, caption: String, offset: Vector2, diameter: int, callback: Callable) -> Button:
    var button := Button.new()
    button.text = caption
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.size = Vector2(diameter, diameter)
    button.add_theme_font_size_override("font_size", 10)
    button.add_theme_color_override("font_color", WHITE)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.02, 0.06, 0.08, 0.58)
    normal.border_color = Color(CYAN, 0.82)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(diameter / 2)
    var pressed := normal.duplicate()
    pressed.bg_color = Color(0.12, 0.48, 0.55, 0.90)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", normal)
    button.add_theme_stylebox_override("pressed", pressed)
    button.pressed.connect(callback)
    root.add_child(button)
    action_buttons.append(button)
    action_button_callbacks.append(callback)
    return button

func _on_sprint() -> void:
    sprint_enabled = not sprint_enabled

func _on_fire() -> void:
    fire_pressed.emit()

func _on_aim() -> void:
    aim_enabled = not aim_enabled
    aim_changed.emit(aim_enabled)
    if aim_button:
        aim_button.text = "AIM ON" if aim_enabled else "AIM"

func set_health(value: int) -> void:
    health = clampi(value, 0, 100)
    _refresh_stats()

func set_armor(value: int) -> void:
    armor = clampi(value, 0, 100)
    _refresh_stats()

func add_xp(amount: int) -> void:
    xp += amount
    while level < 50 and xp >= level * 100:
        xp -= level * 100
        level += 1
        upgrade_points += 3
    _refresh_stats()

func _refresh_stats() -> void:
    if is_instance_valid(stats_label):
        stats_label.text = "OPERATIVE // LEVEL %02d // POINTS %d" % [level, upgrade_points]
    if is_instance_valid(xp_bar):
        xp_bar.max_value = level * 100
        xp_bar.value = xp
    if is_instance_valid(xp_value_label):
        xp_value_label.text = "%d / %d" % [xp, level * 100]
    if is_instance_valid(health_bar):
        health_bar.value = health
    if is_instance_valid(armor_bar):
        armor_bar.value = armor
    if is_instance_valid(health_value_label):
        health_value_label.text = str(health)
    if is_instance_valid(armor_value_label):
        armor_value_label.text = str(armor)
