extends Node3D

var player: CharacterBody3D
var hud: CanvasLayer

func _ready() -> void:
    _build_city()
    _build_player()
    _build_hud()

func _build_city() -> void:
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(220, 220)
    ground.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.20, 0.22, 0.21)
    ground.material_override = mat
    add_child(ground)

    # The visual floor needs a matching physics body, otherwise the player falls forever.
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
    _building(Vector3(0, 0, -82), Vector3(42, 30, 20))
    _building(Vector3(0, 0, -82), Vector3(34, 34, 14), Color(0.34, 0.35, 0.34))

func _building(pos: Vector3, size: Vector3, tint: Color = Color(0.48, 0.49, 0.46)) -> void:
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    body.mesh = mesh
    body.position = pos + Vector3(0, size.y / 2.0, 0)
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    body.material_override = material
    add_child(body)

    # Add matching collision so buildings are solid in the world.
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
    player.add_child(camera)
    player.set_script(load("res://scripts/player.gd"))
    add_child(player)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    hud.set_script(load("res://scripts/hud.gd"))
    add_child(hud)
