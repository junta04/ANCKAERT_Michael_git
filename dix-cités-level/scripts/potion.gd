class_name Potion

extends Area2D

var potion: Gift
var monster_global_position: Vector2

# Constructeur 
func _init(p_global_position: Vector2) -> void:
	potion = Gift.new(GameManager.current_level + 1, randi_range(0, 1))
	monster_global_position = p_global_position

func _ready() -> void:
	var gift = TextureRect.new()
	var path = "res://assets/images/objects/"
	var image_potion = load(path + "health.png" if potion.get_type() == Gift.type_enabled.health else path +"mana.png")


	gift.name = "Potion " + str(potion.get_value())
	gift.custom_minimum_size = Vector2(50,50)
	gift.texture = image_potion
	gift.expand_mode = TextureRect.SIZE_EXPAND_FILL
	gift.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	gift.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	global_position.x = monster_global_position.x + randf_range(-50, 50)
	global_position.y = monster_global_position.y + randf_range(0, 100)
	
	z_index = 10
	
	GameManager.create_collision(self, gift.name + " Collision")
	
	add_child(gift)
