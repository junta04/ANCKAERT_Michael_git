extends Node2D

# Cette variable globale survivra au changement de scène
@export var selected_character: Character
@export var all_monsters: Array[Character] = []
@export var generated_mobs: Array[Mob] = []
@export var mob_type = {"Gobelin Archer" : GobelinArcher, "Gobelin Guerrier" : GobelinGuerrier, "Gnoll Guerrier" : Gnoll, "Gobelours Guerrier" : Gobelours}
@export	var characters_name: Array[String] = ["Rodrigue", "Kim", "Sven", "Maya", "Bastien"]
@export	var character_classes = {"Barbarian": Barbarian, "Clerc": Clerc, "Wizard":Wizard, "Archer":Archer, "Knight": Knight}


func load_timer(p_timer: Timer, p_duration: float, p_one_shot: bool, p_function: Callable) -> Timer:
	# On instancie le nœud Timer
	p_timer = Timer.new()
	
	# On définit sa durée en secondes 
	p_timer.wait_time = p_duration
	
	# On veut qu'il s'arrête tout seul ou pas après n secondes 
	p_timer.one_shot = p_one_shot
	
	# On connecte le signal "timeout" à une fonction de votre choix
	p_timer.timeout.connect(p_function)
	
	return p_timer
