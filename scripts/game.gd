extends Node3D

var player: CharacterBody3D
var hud: CanvasLayer

func _ready() -> void:
    _setup_atmosphere()
    _build_city()
    _build_hud()
    _build_player()

func _setup_atmosphere() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.10, 0.25, 0.40)
    sky_material.sky_horizon_color = Color(0.48, 0.62, 0.70)
    sky_material.ground_bottom_color = Color(0.07, 0.09, 0.10)
    sky_material.ground_horizon_color = Color(0.32, 0.39, 0.42)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.34, 0.43, 0.50)
    environment.ambient_light_energy = 0.82
    environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
    environment.ssr_enabled = false
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.glow_enabled = true
    environment.glow_intensity = 0.28
    environment.glow_strength = 0.55
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.19, 0.27, 0.32)
    environment.fog_density = 0.0035
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_color = Color(0.72, 0.83, 0.92)
    sun.light_energy = 1.35
    sun.light_angular_distance = 0.7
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
    _add_city_details()

func _add_city_details() -> void:
    for side in [-1.0, 1.0]:
        var sidewalk := MeshInstance3D.new()
        var sidewalk_mesh := BoxMesh.new()
        sidewalk_mesh.size = Vector3(5.0, 0.24, 190.0)
        sidewalk.mesh = sidewalk_mesh
        sidewalk.position = Vector3(side * 13.0, -0.13, -38.0)
        var pavement := StandardMaterial3D.new()
        pavement.albedo_color = Color(0.34, 0.37, 0.38)
        pavement.roughness = 0.92
        sidewalk.material_override = pavement
        add_child(sidewalk)
        var curb := MeshInstance3D.new()
        var curb_mesh := BoxMesh.new()
        curb_mesh.size = Vector3(0.28, 0.42, 190.0)
        curb.mesh = curb_mesh
        curb.position = Vector3(side * 10.45, 0.02, -38.0)
        curb.material_override = pavement
        add_child(curb)

    for z in range(-112, 38, 22):
        for side in [-1.0, 1.0]:
            var pole := MeshInstance3D.new()
            var pole_mesh := CylinderMesh.new()
            pole_mesh.top_radius = 0.055
            pole_mesh.bottom_radius = 0.085
            pole_mesh.height = 6.2
            pole.mesh = pole_mesh
            pole.position = Vector3(side * 11.8, 3.1, float(z))
            var metal := StandardMaterial3D.new()
            metal.albedo_color = Color(0.12, 0.16, 0.18)
            metal.metallic = 0.72
            metal.roughness = 0.34
            pole.material_override = metal
            add_child(pole)
            var arm := MeshInstance3D.new()
            var arm_mesh := BoxMesh.new()
            arm_mesh.size = Vector3(1.0, 0.07, 0.10)
            arm.mesh = arm_mesh
            arm.position = Vector3(side * 11.35, 6.05, float(z))
            arm.material_override = metal
            add_child(arm)
            var lamp := MeshInstance3D.new()
            var lamp_mesh := BoxMesh.new()
            lamp_mesh.size = Vector3(0.34, 0.12, 0.25)
            lamp.mesh = lamp_mesh
            lamp.position = Vector3(side * 10.9, 5.98, float(z))
            var lamp_mat := StandardMaterial3D.new()
            lamp_mat.albedo_color = Color(0.72, 0.84, 0.90)
            lamp_mat.emission_enabled = true
            lamp_mat.emission = Color(0.48, 0.70, 0.90)
            lamp_mat.emission_energy_multiplier = 0.65
            lamp.material_override = lamp_mat
            add_child(lamp)

    var marking_mat := StandardMaterial3D.new()
    marking_mat.albedo_color = Color(0.78, 0.80, 0.76)
    marking_mat.roughness = 0.82
    for i in range(7):
        var stripe := MeshInstance3D.new()
        var stripe_mesh := BoxMesh.new()
        stripe_mesh.size = Vector3(1.15, 0.025, 5.2)
        stripe.mesh = stripe_mesh
        stripe.position = Vector3(-5.4 + i * 1.8, 0.015, 13.0)
        stripe.material_override = marking_mat
        add_child(stripe)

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

    # Temporary visible operative model; replaceable with a detailed character asset.
    var body := MeshInstance3D.new()
    var body_mesh := CapsuleMesh.new()
    body_mesh.radius = 0.32
    body_mesh.height = 1.55
    body.mesh = body_mesh
    body.position.y = 0.02
    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_color = Color(0.12, 0.17, 0.19)
    body_mat.roughness = 0.86
    body.material_override = body_mat
    player.add_child(body)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.19
    head_mesh.height = 0.38
    head.mesh = head_mesh
    head.position.y = 0.91
    var head_mat := StandardMaterial3D.new()
    head_mat.albedo_color = Color(0.48, 0.39, 0.32)
    head_mat.roughness = 0.92
    head.material_override = head_mat
    player.add_child(head)

    var camera_arm := SpringArm3D.new()
    camera_arm.name = "CameraArm"
    camera_arm.position = Vector3(0, 1.35, 0)
    camera_arm.spring_length = 4.2
    camera_arm.margin = 0.18
    camera_arm.collision_mask = 1
    player.add_child(camera_arm)

    var camera := Camera3D.new()
    camera.position = Vector3.ZERO
    camera.current = true
    camera.fov = 76.0
    camera_arm.add_child(camera)

    player.set_script(load("res://scripts/player.gd"))
    add_child(player)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    hud.name = "HUD"
    hud.set_script(load("res://scripts/hud.gd"))
    add_child(hud)
