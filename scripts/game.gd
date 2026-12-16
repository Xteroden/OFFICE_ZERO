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
    _build_complex_details()

func _build_complex_details() -> void:
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.10, 0.30, 0.38, 0.78)
    glass.metallic = 0.42
    glass.roughness = 0.16
    glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

    var frame := StandardMaterial3D.new()
    frame.albedo_color = Color(0.055, 0.085, 0.10)
    frame.metallic = 0.78
    frame.roughness = 0.28

    var lit_glass := StandardMaterial3D.new()
    lit_glass.albedo_color = Color(0.42, 0.62, 0.68)
    lit_glass.emission_enabled = true
    lit_glass.emission = Color(0.10, 0.22, 0.28)
    lit_glass.emission_energy_multiplier = 0.35
    lit_glass.roughness = 0.22

    # Recessed glass facade and structural mullions on the main entrance side.
    for row in range(5):
        for column in range(9):
            var x := -16.0 + float(column) * 4.0
            var y := 7.0 + float(row) * 4.1
            var pane := MeshInstance3D.new()
            var pane_mesh := BoxMesh.new()
            pane_mesh.size = Vector3(2.85, 2.45, 0.12)
            pane.mesh = pane_mesh
            pane.position = Vector3(x, y, -71.82)
            pane.material_override = lit_glass if (row + column) % 4 == 0 else glass
            add_child(pane)

            var mullion := MeshInstance3D.new()
            var mullion_mesh := BoxMesh.new()
            mullion_mesh.size = Vector3(0.075, 2.55, 0.16)
            mullion.mesh = mullion_mesh
            mullion.position = Vector3(x - 1.48, y, -71.72)
            mullion.material_override = frame
            add_child(mullion)

    # Monumental entrance portal, canopy and glass doors.
    for side in [-1.0, 1.0]:
        var column := MeshInstance3D.new()
        var column_mesh := BoxMesh.new()
        column_mesh.size = Vector3(0.72, 5.2, 0.82)
        column.mesh = column_mesh
        column.position = Vector3(side * 4.1, 2.6, -71.15)
        column.material_override = frame
        add_child(column)

    var canopy := MeshInstance3D.new()
    var canopy_mesh := BoxMesh.new()
    canopy_mesh.size = Vector3(10.0, 0.32, 3.4)
    canopy.mesh = canopy_mesh
    canopy.position = Vector3(0, 5.25, -69.9)
    canopy.material_override = frame
    add_child(canopy)

    var canopy_light := MeshInstance3D.new()
    var light_mesh := BoxMesh.new()
    light_mesh.size = Vector3(8.8, 0.06, 2.6)
    canopy_light.mesh = light_mesh
    canopy_light.position = Vector3(0, 5.06, -69.9)
    var light_material := StandardMaterial3D.new()
    light_material.albedo_color = Color(0.55, 0.78, 0.86)
    light_material.emission_enabled = true
    light_material.emission = Color(0.35, 0.62, 0.78)
    light_material.emission_energy_multiplier = 1.1
    canopy_light.material_override = light_material
    add_child(canopy_light)

    for side in [-1.0, 1.0]:
        var door := MeshInstance3D.new()
        var door_mesh := BoxMesh.new()
        door_mesh.size = Vector3(3.75, 3.65, 0.16)
        door.mesh = door_mesh
        door.position = Vector3(side * 1.92, 1.95, -71.0)
        door.material_override = glass
        add_child(door)

    # Broad stone entrance stairs.
    var stair_material := StandardMaterial3D.new()
    stair_material.albedo_color = Color(0.34, 0.39, 0.41)
    stair_material.roughness = 0.88
    for step in range(4):
        var stair := MeshInstance3D.new()
        var stair_mesh := BoxMesh.new()
        stair_mesh.size = Vector3(13.0, 0.22, 0.72)
        stair.mesh = stair_mesh
        stair.position = Vector3(0, 0.11 + float(step) * 0.22, -67.5 - float(step) * 0.68)
        stair.material_override = stair_material
        add_child(stair)

    # Security bollards and low planters frame the approach.
    var bollard_material := StandardMaterial3D.new()
    bollard_material.albedo_color = Color(0.12, 0.17, 0.19)
    bollard_material.metallic = 0.72
    for side in [-1.0, 1.0]:
        for i in range(4):
            var bollard := MeshInstance3D.new()
            var bollard_mesh := CylinderMesh.new()
            bollard_mesh.top_radius = 0.16
            bollard_mesh.bottom_radius = 0.20
            bollard_mesh.height = 0.95
            bollard.mesh = bollard_mesh
            bollard.position = Vector3(side * (6.2 + float(i % 2) * 1.0), 0.48, -59.0 - float(i) * 2.0)
            bollard.material_override = bollard_material
            add_child(bollard)

        var planter := MeshInstance3D.new()
        var planter_mesh := BoxMesh.new()
        planter_mesh.size = Vector3(2.2, 0.8, 5.5)
        planter.mesh = planter_mesh
        planter.position = Vector3(side * 8.3, 0.4, -63.0)
        planter.material_override = stair_material
        add_child(planter)

        var shrub := MeshInstance3D.new()
        var shrub_mesh := SphereMesh.new()
        shrub_mesh.radius = 1.05
        shrub_mesh.height = 1.25
        shrub.mesh = shrub_mesh
        shrub.position = Vector3(side * 8.3, 1.2, -63.0)
        var leaf_material := StandardMaterial3D.new()
        leaf_material.albedo_color = Color(0.12, 0.25, 0.19)
        leaf_material.roughness = 1.0
        shrub.material_override = leaf_material
        add_child(shrub)

    # Illuminated OFFICE ZERO identification panel.
    var sign := MeshInstance3D.new()
    var sign_mesh := BoxMesh.new()
    sign_mesh.size = Vector3(8.0, 1.25, 0.12)
    sign.mesh = sign_mesh
    sign.position = Vector3(0, 8.0, -71.68)
    var sign_material := StandardMaterial3D.new()
    sign_material.albedo_color = Color(0.035, 0.12, 0.16)
    sign_material.emission_enabled = true
    sign_material.emission = Color(0.04, 0.30, 0.38)
    sign_material.emission_energy_multiplier = 0.65
    sign.material_override = sign_material
    add_child(sign)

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
