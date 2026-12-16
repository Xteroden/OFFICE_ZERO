extends CanvasLayer

var level := 1
var xp := 0
var upgrade_points := 0
var health := 100
var armor := 100
var xp_bar: ProgressBar
var health_bar: ProgressBar
var armor_bar: ProgressBar
var stats_label: Label
var xp_value_label: Label
var monitor_fps: Label
var monitor_frame: Label
var monitor_ram: Label
var monitor_objects: Label
var monitor_timer := 0.0

var move_vector := Vector2.ZERO
var look_delta := Vector2.ZERO
var jump_requested := false
var sprint_pressed := false
var fire_pressed := false
var aim_pressed := false
var look_touch_index := -1
var joystick_touch_index := -1
var joystick_center := Vector2.ZERO
var joystick_radius := 58.0
var joystick_knob: Control
var joystick_base: Control
var pause_overlay: Control

const PANEL := Color(0.025, 0.045, 0.065, 0.90)
const PANEL_LINE := Color(0.12, 0.62, 0.72, 0.72)
const CYAN := Color(0.24, 0.88, 0.96)
const MUTED := Color(0.58, 0.70, 0.77)
const WHITE := Color(0.94, 0.97, 1.0)

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    add_to_group("game_hud")
    _build_hud()
    _build_monitor()
    _refresh_stats()

func _process(delta: float) -> void:
    monitor_timer += delta
    if monitor_timer >= 0.25:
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
    if event is InputEventScreenTouch:
        if event.pressed:
            var size := get_viewport().get_visible_rect().size
            if event.position.x > size.x * 0.48 and event.position.y < size.y * 0.72 and look_touch_index == -1:
                look_touch_index = event.index
        elif event.index == look_touch_index:
            look_touch_index = -1
    elif event is InputEventScreenDrag and event.index == look_touch_index:
        look_delta += event.relative

func get_move_vector() -> Vector2:
    return move_vector

func consume_jump() -> bool:
    var result := jump_requested
    jump_requested = false
    return result

func consume_look_delta() -> Vector2:
    var result := look_delta
    look_delta = Vector2.ZERO
    return result

func is_sprint_pressed() -> bool:
    return sprint_pressed

func _build_monitor() -> void:
    var root := get_child(0) as Control
    if root == null:
        return
    var panel := _panel(root, Rect2(0, 18, 452, 62), 12)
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

    var status := _panel(root, Rect2(22, 18, 286, 104))
    var status_col := VBoxContainer.new()
    status_col.add_theme_constant_override("separation", 3)
    status.add_child(status_col)
    var title_row := HBoxContainer.new()
    title_row.add_child(_label("OFFICE", 18, WHITE))
    title_row.add_child(_label(" ZERO", 18, CYAN))
    status_col.add_child(title_row)
    stats_label = _label("OPERATIVE  //  LEVEL 01", 10, MUTED)
    status_col.add_child(stats_label)
    var xp_row := HBoxContainer.new()
    xp_row.add_child(_label("EXPERIENCE", 9, MUTED))
    xp_row.add_spacer(false)
    xp_value_label = _label("0 / 100", 9, CYAN)
    xp_row.add_child(xp_value_label)
    status_col.add_child(xp_row)
    xp_bar = _bar(status_col, CYAN, 250)

    var mission := _panel(root, Rect2(0, 18, 238, 66))
    mission.anchor_left = 1.0
    mission.anchor_right = 1.0
    mission.offset_left = -260
    mission.offset_right = -22
    var mission_col := VBoxContainer.new()
    mission_col.add_child(_label("CURRENT OBJECTIVE", 9, MUTED))
    mission_col.add_child(_label("REACH THE COMPLEX", 14, WHITE))
    mission.add_child(mission_col)

    var vitals := _panel(root, Rect2(22, 0, 270, 94))
    vitals.anchor_top = 1.0
    vitals.anchor_bottom = 1.0
    vitals.offset_top = -112
    vitals.offset_bottom = -18
    var vital_col := VBoxContainer.new()
    vital_col.add_theme_constant_override("separation", 4)
    vitals.add_child(vital_col)
    var hp_row := HBoxContainer.new()
    hp_row.add_child(_label("HEALTH", 9, MUTED))
    hp_row.add_spacer(false)
    hp_row.add_child(_label("100", 10, WHITE))
    vital_col.add_child(hp_row)
    health_bar = _bar(vital_col, Color(0.22, 0.86, 0.61), 238)
    var armor_row := HBoxContainer.new()
    armor_row.add_child(_label("ARMOR", 9, MUTED))
    armor_row.add_spacer(false)
    armor_row.add_child(_label("100", 10, WHITE))
    vital_col.add_child(armor_row)
    armor_bar = _bar(vital_col, CYAN, 238)

    var weapon := _panel(root, Rect2(0, 0, 196, 78))
    weapon.anchor_left = 1.0
    weapon.anchor_top = 0.0
    weapon.anchor_right = 1.0
    weapon.anchor_bottom = 0.0
    weapon.offset_left = -218
    weapon.offset_top = 96
    weapon.offset_right = -22
    weapon.offset_bottom = 174
    var weapon_col := VBoxContainer.new()
    weapon_col.add_child(_label("WEAPON", 8, MUTED))
    weapon_col.add_child(_label("ASSAULT RIFLE", 14, WHITE))
    weapon_col.add_child(_label("∞  AMMO", 10, CYAN))
    weapon.add_child(weapon_col)

    var pause := _make_button(root, "Ⅱ", Vector2(-72, 18), true, 48)
    pause.pressed.connect(_toggle_pause)

    _build_joystick(root)
    _make_action_button(root, "JUMP", Vector2(-96, -190), 62, func(): jump_requested = true)
    _make_action_button(root, "SPRINT", Vector2(-174, -112), 54, func(): sprint_pressed = true, func(): sprint_pressed = false)
    _make_action_button(root, "FIRE", Vector2(-24, -110), 68, func(): fire_pressed = true, func(): fire_pressed = false)
    _make_action_button(root, "AIM", Vector2(-104, -270), 54, func(): aim_pressed = true, func(): aim_pressed = false)

    var help := _label("ПОВОРАЧИВАЙ КАМЕРУ ПРАВОЙ ЧАСТЬЮ ЭКРАНА", 8, MUTED)
    help.anchor_left = 0.5
    help.anchor_right = 0.5
    help.anchor_top = 1.0
    help.anchor_bottom = 1.0
    help.offset_left = -130
    help.offset_right = 130
    help.offset_top = -22
    help.offset_bottom = -8
    help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(help)

func _build_joystick(root: Control) -> void:
    joystick_base = Control.new()
    joystick_base.position = Vector2(30, -184)
    joystick_base.anchor_top = 1.0
    joystick_base.anchor_bottom = 1.0
    joystick_base.size = Vector2(132, 132)
    joystick_base.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(joystick_base)

    var base_panel := Panel.new()
    base_panel.position = Vector2(7, 7)
    base_panel.size = Vector2(118, 118)
    var base_style := StyleBoxFlat.new()
    base_style.bg_color = Color(0.04, 0.07, 0.09, 0.48)
    base_style.border_color = Color(0.85, 0.92, 0.96, 0.48)
    base_style.set_border_width_all(2)
    base_style.set_corner_radius_all(59)
    base_panel.add_theme_stylebox_override("panel", base_style)
    base_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    joystick_base.add_child(base_panel)

    joystick_knob = Panel.new()
    joystick_knob.position = Vector2(42, 42)
    joystick_knob.size = Vector2(48, 48)
    var knob_style := StyleBoxFlat.new()
    knob_style.bg_color = Color(0.72, 0.82, 0.87, 0.48)
    knob_style.border_color = Color(0.95, 0.98, 1.0, 0.85)
    knob_style.set_border_width_all(2)
    knob_style.set_corner_radius_all(24)
    joystick_knob.add_theme_stylebox_override("panel", knob_style)
    joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    joystick_base.add_child(joystick_knob)
    joystick_base.gui_input.connect(_on_joystick_input)

func _on_joystick_input(event: InputEvent) -> void:
    var center := joystick_base.size * 0.5
    if event is InputEventScreenTouch:
        if event.pressed:
            joystick_touch_index = event.index
            _update_joystick(event.position - center)
        elif event.index == joystick_touch_index:
            joystick_touch_index = -1
            move_vector = Vector2.ZERO
            joystick_knob.position = Vector2(42, 42)
    elif event is InputEventScreenDrag and event.index == joystick_touch_index:
        _update_joystick(event.position - center)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _update_joystick(event.position - center)
        else:
            move_vector = Vector2.ZERO
            joystick_knob.position = Vector2(42, 42)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _update_joystick(event.position - center)

func _update_joystick(offset: Vector2) -> void:
    var clamped := offset.limit_length(joystick_radius)
    move_vector = Vector2(clamped.x / joystick_radius, clamped.y / joystick_radius)
    joystick_knob.position = Vector2(42, 42) + clamped * 0.62

func _make_button(root: Control, caption: String, offset: Vector2, right: bool, diameter: int) -> Button:
    var button := Button.new()
    button.text = caption
    button.size = Vector2(diameter, diameter)
    button.anchor_left = 1.0 if right else 0.0
    button.anchor_right = 1.0 if right else 0.0
    button.anchor_top = 1.0 if caption != "Ⅱ" else 0.0
    button.anchor_bottom = 1.0 if caption != "Ⅱ" else 0.0
    button.position = offset
    _style_round_button(button, diameter)
    root.add_child(button)
    return button

func _make_action_button(root: Control, caption: String, offset: Vector2, diameter: int, down: Callable, up: Callable = Callable()) -> void:
    var button := _make_button(root, caption, offset, true, diameter)
    button.button_down.connect(down)
    if up.is_valid():
        button.button_up.connect(up)

func _style_round_button(button: Button, diameter: int) -> void:
    button.add_theme_font_size_override("font_size", 10)
    button.add_theme_color_override("font_color", WHITE)
    button.add_theme_color_override("font_hover_color", WHITE)
    button.add_theme_color_override("font_pressed_color", CYAN)
    for state in ["normal", "hover", "pressed"]:
        var style := StyleBoxFlat.new()
        style.bg_color = Color(0.06, 0.10, 0.13, 0.70) if state != "pressed" else Color(0.10, 0.32, 0.38, 0.92)
        style.border_color = Color(0.86, 0.94, 0.98, 0.72)
        style.set_border_width_all(2)
        style.set_corner_radius_all(diameter / 2)
        style.content_margin_left = 2
        style.content_margin_right = 2
        style.content_margin_top = 2
        style.content_margin_bottom = 2
        button.add_theme_stylebox_override(state, style)

func _toggle_pause() -> void:
    if pause_overlay and is_instance_valid(pause_overlay):
        pause_overlay.queue_free()
        pause_overlay = null
        get_tree().paused = false
        return
    get_tree().paused = true
    pause_overlay = Control.new()
    pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(pause_overlay)
    var shade := ColorRect.new()
    shade.color = Color(0.01, 0.025, 0.04, 0.82)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_overlay.add_child(shade)
    var panel := _panel(pause_overlay, Rect2(0, 0, 280, 190), 18)
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.anchor_top = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -140
    panel.offset_right = 140
    panel.offset_top = -95
    panel.offset_bottom = 95
    var col := VBoxContainer.new()
    col.add_child(_label("PAUSED", 22, WHITE))
    col.add_child(_label("OFFICE ZERO", 10, CYAN))
    var resume := Button.new()
    resume.text = "ПРОДОЛЖИТЬ"
    resume.pressed.connect(_toggle_pause)
    col.add_child(resume)
    panel.add_child(col)

func add_xp(amount: int) -> void:
    xp += amount
    while level < 50 and xp >= level * 100:
        xp -= level * 100
        level += 1
        upgrade_points += 3
    _refresh_stats()

func _refresh_stats() -> void:
    if is_instance_valid(stats_label):
        stats_label.text = "OPERATIVE  //  LEVEL %02d  //  POINTS %d" % [level, upgrade_points]
    if is_instance_valid(xp_bar):
        xp_bar.max_value = level * 100
        xp_bar.value = xp
    if is_instance_valid(xp_value_label):
        xp_value_label.text = "%d / %d" % [xp, level * 100]
    if is_instance_valid(health_bar):
        health_bar.value = health
    if is_instance_valid(armor_bar):
        armor_bar.value = armor
