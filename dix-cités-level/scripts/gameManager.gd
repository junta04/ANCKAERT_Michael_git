extends Node2D

# Cette variable globale survivra au changement de scène
var sfx_sound: AudioStreamPlayer
var player_name: String
var selected_character: Character
var player
var friend
var all_monsters: Array[Character] = []
var all_allies: Array[Character] = []
var generated_mobs: Array[Mob] = []
var generated_no_mobs: Array[Competitor] = []
var mob_type = {"Gobelin Archer" : GobelinArcher, "Gobelin Guerrier" : GobelinGuerrier, "Gnoll Guerrier" : Gnoll, "Gobelours Guerrier" : Gobelours}
var type_name
var type_monster
var ally_type = {"Invoker" : Invoker, "Paladin" : Paladin, "Warrior" : Warrior, "Bard" : Bard, "Druid" : Druid}
var characters_name: Array[String] = ["Rodrigue", "Kim", "Sven", "Maya", "Bastien"]
var character_classes = {"Barbarian": Barbarian, "Clerc": Clerc, "Wizard":Wizard, "Archer":Archer, "Knight": Knight}
var end_game: bool
var i: int

var current_score: int = 0
var current_level: int = -1


func alert(message: String) -> void:
	var dialogue = AcceptDialog.new()
	dialogue.title = "Alerte !"
	dialogue.dialog_text = message
	get_tree().current_scene.add_child(dialogue)
	dialogue.popup_centered()
	dialogue.confirmed.connect(func(): dialogue.queue_free())

func all_mobs_dead() -> bool:
	var all_die: bool = true
	for mob in GameManager.generated_mobs:
		if mob.type.is_alive():
			all_die = false
	return all_die


func create_collision(p_node: Node,  p_name: String) -> void:
	# Créer le nœud CollisionShape2D
	var collision_node = CollisionShape2D.new()
	collision_node.name =  p_name
		
	# Créer la ressource de forme (ex: un rectangle)
	var collision_shape = CapsuleShape2D.new()
	collision_shape.radius = 60.0 
	collision_shape.height = 150.0 
		
	# Assigner la forme au nœud de collision
	collision_node.shape = collision_shape
	
	p_node.add_child(collision_node)

func _ready() -> void:
	type_name = GameManager.mob_type.keys() # Récupère les clés du dictionnaire sous forme de tableau
	selected_character = null
	player = null
	friend= null
	all_monsters.clear()
	all_allies.clear()
	generated_mobs.clear()
	generated_no_mobs.clear()
	i = 1
	
