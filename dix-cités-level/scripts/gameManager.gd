extends Node2D

# Cette variable globale survivra au changement de scène
var selected_character: Character = null
var player = null
var friend= null
var all_monsters: Array[Character] = []
var all_allies: Array[Character] = []
var generated_mobs: Array[Mob] = []
var mob_type = {"Gobelin Archer" : GobelinArcher, "Gobelin Guerrier" : GobelinGuerrier, "Gnoll Guerrier" : Gnoll, "Gobelours Guerrier" : Gobelours}
var ally_type = {"Invoker" : Invoker, "Paladin" : Paladin, "Warrior" : Warrior}
var characters_name: Array[String] = ["Rodrigue", "Kim", "Sven", "Maya", "Bastien"]
var character_classes = {"Barbarian": Barbarian, "Clerc": Clerc, "Wizard":Wizard, "Archer":Archer, "Knight": Knight}
var i: int

func create_timer(p_node: Node,  p_name: String) -> Timer:
	var p_timer = Timer.new()
	p_timer.name = p_name
	p_node.add_child(p_timer)
	p_timer.start()
	return p_timer

func load_timer(p_timer: Timer, p_duration: float, p_one_shot: bool, p_function: Callable) -> void:
	# On définit sa durée en secondes 
	p_timer.wait_time = p_duration
	
	# On veut qu'il s'arrête tout seul ou pas après n secondes 
	p_timer.one_shot = p_one_shot
	
	# On connecte le signal "timeout" à une fonction de votre choix
	if not p_timer.timeout.is_connected(p_function):
		p_timer.timeout.connect(p_function)
	
func initialize_animation(p_animatedSprite2D: AnimatedSprite2D, p_animation: String, p_character: String, p_orientation: String, p_nb: int) -> void:
	for j in range(p_nb):
		p_animatedSprite2D.sprite_frames.set_frame(p_animation, j, load("res://assets/images/" + p_character + "_" + p_orientation + "_" + str(j+1) + ".png"))

func initialize_animation_auto(p_animatedSprite2D: AnimatedSprite2D, animation: String, character: String, orientation: String, p_nb: int) -> void:
	p_animatedSprite2D.scale = Vector2(0.311, 0.325)
	
	# S'assurer que l'animation existe dans le SpriteFrames
	if not p_animatedSprite2D.sprite_frames.has_animation(animation):
		p_animatedSprite2D.sprite_frames.add_animation(animation)
	
	for k in range(p_nb):
		var path = "res://assets/images/" + character + "_" + orientation + "_" + str(k+1) + ".png"

		var texture = load(path)
		
		if texture:
			# On récupère le nombre actuel de frames pour cette animation
			var current_frame_count = p_animatedSprite2D.sprite_frames.get_frame_count(animation)
			
			# On vérifie si la frame existe déjà à cet index
			if k >= current_frame_count:
				# Si elle n'existe pas encore, on l'ajoute
				p_animatedSprite2D.sprite_frames.add_frame(animation, texture)
			else:
				# Si elle existe déjà, on la met simplement à jour
				p_animatedSprite2D.sprite_frames.set_frame(animation, i, texture)




			
func alert(message: String) -> void:
	var dialogue = AcceptDialog.new()
	dialogue.title = "Alerte !"
	dialogue.dialog_text = message
	get_tree().current_scene.add_child(dialogue)
	dialogue.popup_centered()
	dialogue.confirmed.connect(func(): dialogue.queue_free())
