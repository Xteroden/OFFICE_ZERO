extends Node3D

var player: CharacterBody3D
var hud: CanvasLayer

func _ready() -> void:
    _setup_atmosphere()
    _build_city()
    _build_player()
    _build_hud()

func _setup_atmosphere() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.025, 0.045, 0.065)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.34, 0.43, 0.50)
    environment.ambient_light_energy = 0.65
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.glow_enabled = true
    environment.glow_intensity = 0.35
    environment.glow_strength = 0.55
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.19, 0.27, 0.32)
    environment.fog_density = 0.006
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_color = Color(0.72, 0.83, 0.92)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 65.0
    add_child(sun)

func _build_city() -> void:
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(220, 220)
    ground.mesh = plane
    var ground_material := ShaderMaterial.new()
    ground_material.shader = load("res://shaders/ground.gdshader")
    ground.material_override = ground_material
    add_child(ground)

    # Physical road surface: the player must always have a solid floor.
    var floor_body := StaticBody3D.new()
    floor_body.position.y = -0.5
    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = Vector3(220, 1, 220)
    floor_collision.shape = floor_shape
    floor_body.add_child(floor_collision)
    add_child(floor_body)

    for i in range(-4, 5):
        _building(Vector3(i * 22, 0, -42), Vector3(15, randf_range(18, 34), 12))
        _building(Vector3(i * 22, 0, 42), Vector3(15, randf_range(14, 28), 12))
    _building(Vector3(0, 0, -82), Vector3(42, 30, 20), Color(0.24, 0.29, 0.31))
    _building(Vector3(0, 0, -82), Vector3(34, 34, 14), Color(0.17, 0.22, 0.25))

func _building(pos: Vector3, size: Vector3, tint: Color = Color(0.48, 0.49, 0.46)) -> void:
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    body.mesh = mesh
    body.position = pos + Vector3(0, size.y / 2.0, 0)
    var material := ShaderMaterial.new()
    material.shader = load("res://shaders/building.gdshader")
    material.set_shader_parameter("concrete_color", tint)
    body.material_override = material
    add_child(body)

    var solid := StaticBody3D.new()
    solid.position = body.position
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    solid.add_child(collision)
    add_child(solid)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0, 2, 8)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.height = 1.8
    capsule.radius = 0.35
    collision.shape = capsule
    player.add_child(collision)
    var camera := Camera3D.new()
    camera.position.y = 0.65
    camera.current = true
    camera.fov = 82.0
    player.add_child(camera)
    player.set_script(load("res://scripts/player.gd"))
    add_child(player)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    hud.set_script(load("res://scripts/hud.gd"))
    add_child(hud)
