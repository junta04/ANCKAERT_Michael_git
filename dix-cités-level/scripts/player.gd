class_name Player

extends Area2D

@export var speed: float = 400.0
@export var character: Character

var screen_size
var is_fighting: bool
var timer_action: Timer
var timer_mana: Timer
var last_direction: String 

func _init(_character: Character = null) -> void:
	character=_character

func initialize_animation(p_animation: String, p_character: String, p_orientation: String, p_nb: int) -> void:
	for i in range(p_nb):
		$AnimatedSprite2D.sprite_frames.set_frame(p_animation, i, load("res://assets/images/" + p_character + "_" + p_orientation + "_" + str(i+1) + ".png"))

func adapt_velocity(p_velocity: Vector2) -> Vector2:
	if Input.is_action_pressed("move_right"):
		p_velocity.x += 1
		last_direction="walkR"
	
	if Input.is_action_pressed("move_left"):
		p_velocity.x -= 1
		last_direction="walkL"
		
	if Input.is_action_pressed("move_down"):
		p_velocity.y += 1

	if Input.is_action_pressed("move_up"):
		p_velocity.y -= 1
		
	return p_velocity.normalized()
		
		
func manage_animation(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed;
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
	return p_velocity

func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)

func choice_animation(velocity: Vector2) -> void:
	if velocity.x != 0:
		$AnimatedSprite2D.animation = last_direction
		$AnimatedSprite2D.flip_h = velocity.x < 0
	else:
		if is_fighting:
			$AnimatedSprite2D.animation = "fightR" if last_direction == "walkR" else "fightL"
		else:
			$AnimatedSprite2D.animation = "wait" if velocity.y == 0 else last_direction
		
func _on_timer_fight_timeout() -> void:
	is_fighting = false
	
func _on_timer_mana_timeout() -> void:
	GameManager.selected_character.recover_mana()
 
func _ready():
	screen_size = get_viewport_rect().size
	global_position = Vector2(50.0,350.0)
	var character_selected_name: String = GameManager.selected_character.character_name
	
	# On initialise toutes les animations du personnage
	initialize_animation("walkR", character_selected_name, "D", 3)
	initialize_animation("walkL", character_selected_name, "G", 3)
	initialize_animation("fightR", character_selected_name, "FD", 1)
	initialize_animation("fightL", character_selected_name, "FG", 1)
	initialize_animation("wait", character_selected_name, "W", 1)
	
	# On lance le timer pour la récupération de la mana
	timer_mana=GameManager.load_timer(timer_mana,1.0,false,_on_timer_mana_timeout)
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_mana)

	# Pour le lancer immédiatement
	timer_mana.start()
	
func _physics_process(delta):
	var velocity = Vector2.ZERO
	
	if GameManager.selected_character.is_alive():
		# On calcule d'abord la direction avec les touches du clavier
		velocity = adapt_velocity(velocity)
		
		# Ensuite on choisit l'animation et le flip avec la vélocité calculée
		choice_animation(velocity)
		
		# On gère la lecture (play/stop)
		velocity = manage_animation(velocity)
		
		# On déplace le joueur
		manage_speed(velocity, delta)
		
		# Action Fight
		if Input.is_action_just_pressed("fight"):
			GameManager.selected_character.fight(GameManager.all_monsters)
			is_fighting = true
			timer_action=GameManager.load_timer(timer_action,0.5,true,_on_timer_fight_timeout)
			# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
			add_child(timer_action)
	
			# Pour le lancer immédiatement
			timer_action.start()
	
		# Action Pouvoir déclenché
		if Input.is_action_just_pressed("trigger_power"):
			GameManager.selected_character.trigger_power(GameManager.all_monsters)
			
	# Fermeture sur ESC
	if Input.is_action_just_pressed("quit"):
		get_tree().quit(0)
