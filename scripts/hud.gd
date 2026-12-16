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
        "fps":
            monitor_fps = value
        "ms":
            monitor_frame = value
        "MB":
            monitor_ram = value
        "count":
            monitor_objects = value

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
    weapon.anchor_top = 1.0
    weapon.anchor_right = 1.0
    weapon.anchor_bottom = 1.0
    weapon.offset_left = -218
    weapon.offset_top = -96
    weapon.offset_right = -22
    weapon.offset_bottom = -18
    var weapon_col := VBoxContainer.new()
    weapon_col.add_child(_label("EQUIPPED  //  PRIMARY", 8, MUTED))
    weapon_col.add_child(_label("ASSAULT RIFLE", 14, WHITE))
    weapon_col.add_child(_label("∞  RESERVE AMMO", 10, CYAN))
    weapon.add_child(weapon_col)

    var reticle := Control.new()
    reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    reticle.position = Vector2(-13, -13)
    reticle.size = Vector2(26, 26)
    reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(reticle)
    for data in [
        [Vector2(12, 0), Vector2(2, 7)],
        [Vector2(12, 19), Vector2(2, 7)],
        [Vector2(0, 12), Vector2(7, 2)],
        [Vector2(19, 12), Vector2(7, 2)],
        [Vector2(11, 11), Vector2(4, 4)]
    ]:
        var mark := ColorRect.new()
        mark.position = data[0]
        mark.size = data[1]
        mark.color = CYAN
        reticle.add_child(mark)

    # Touch-control mockup only; touch actions are not wired yet.
    _touch_disc(root, Vector2(40, -160), "MOVE", false, 72)
    _touch_disc(root, Vector2(-100, -154), "FIRE", true, 64)
    _touch_disc(root, Vector2(-42, -224), "AIM", true, 52)
    _touch_disc(root, Vector2(-42, -84), "JUMP", true, 52)

func _touch_disc(root: Control, offset: Vector2, caption: String, right_side: bool, diameter: float) -> void:
    var disc := PanelContainer.new()
    disc.size = Vector2(diameter, diameter)
    disc.anchor_left = 1.0 if right_side else 0.0
    disc.anchor_right = 1.0 if right_side else 0.0
    disc.anchor_top = 1.0
    disc.anchor_bottom = 1.0
    disc.position = offset
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.04, 0.10, 0.14, 0.58)
    style.border_color = Color(CYAN, 0.66)
    style.set_border_width_all(1)
    style.set_corner_radius_all(int(diameter / 2.0))
    disc.add_theme_stylebox_override("panel", style)
    var label := _label(caption, 9, WHITE)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    disc.add_child(label)
    root.add_child(disc)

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
