extends CanvasLayer

var level := 1
var xp := 0
var upgrade_points := 0
var health := 100
var armor := 100

func _ready() -> void:
    var label := Label.new()
    label.position = Vector2(24, 20)
    label.add_theme_font_size_override("font_size", 22)
    label.text = "OFFICE ZERO   |   HP 100   ARM 100\nLEVEL 1   XP 0/100   POINTS 0\nAMMO  ∞"
    add_child(label)

func add_xp(amount: int) -> void:
    xp += amount
    while level < 50 and xp >= level * 100:
        xp -= level * 100
        level += 1
        upgrade_points += 3
