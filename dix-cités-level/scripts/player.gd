class_name Player

extends Area2D

@export var speed: float = 400.0
@export var character: Character

var screen_size
var is_fighting: bool
var timer_action: Timer
var timer_mana: Timer
var nb_projectiles: int

func _init(_character: Character = null) -> void:
	character=_character

func adapt_velocity(p_velocity: Vector2) -> Vector2:
	if Input.is_action_pressed("move_right"):
		p_velocity.x += 1
		GameManager.last_direction="walkR"
	
	if Input.is_action_pressed("move_left"):
		p_velocity.x -= 1
		GameManager.last_direction="walkL"
		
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
		$AnimatedSprite2D.animation = GameManager.last_direction
		GameManager.character_direction = GameManager.last_direction
		$AnimatedSprite2D.flip_h = velocity.x < 0
	else:
		if is_fighting:
			$AnimatedSprite2D.animation = "fightR" if GameManager.last_direction == "walkR" else "fightL"
		else:
			$AnimatedSprite2D.animation = "wait" if velocity.y == 0 else GameManager.last_direction
			
	
		
func _on_timer_fight_timeout() -> void:
	is_fighting = false
	remove_child(timer_action)
	
func _on_timer_mana_timeout() -> void:
	GameManager.selected_character.recover_mana()
 
func launch_projectile(target: Mob) -> void:
	var game_node = get_tree().get_first_node_in_group("Game")
	GameManager.current_target = target
	var projectile: Area2D = Projectile.new()
	projectile.name = "Projectile " + str(nb_projectiles) + " " + str(target.monster.character_name)
	game_node.add_child(projectile)

func search_targets() -> Array[Character]:
	var targets: Array[Character]
	var the_character= GameManager.selected_character
	var distance
	var add_monster:bool
		
	for mob in GameManager.generated_mobs:
		distance = global_position.distance_to(mob.global_position) 
		add_monster = false
		match the_character:
			_ when the_character is Archer and distance <= 80.0 * the_character.get_stats()[the_character.features.DEX]:
				add_monster=true
			_ when the_character is Barbarian and distance <= 80.0:
				add_monster=true
			_ when the_character is Clerc and distance <= 80.0 * the_character.get_stats()[the_character.features.CHA]:
				add_monster=true
			_ when the_character is Knight and distance <= 8.0 * the_character.get_stats()[the_character.features.DEX]:
				add_monster=true
			_ when the_character is Wizard:
				add_monster=true
		
		if add_monster:
			targets.append(mob.monster)
			if not the_character.is_cac() and the_character.get_mana() >= the_character.get_damage():
					launch_projectile(mob)
					nb_projectiles = nb_projectiles + 1
	return targets

func _ready():
	screen_size = get_viewport_rect().size
	global_position = Vector2(50.0,350.0)
	var character_selected_name: String = GameManager.selected_character.character_name
	GameManager.last_direction = "wait"
	GameManager.character_direction = "walkR"
	
	# On initialise toutes les animations du personnage
	GameManager.initialize_animation($AnimatedSprite2D,"walkR", character_selected_name, "D", 3)
	GameManager.initialize_animation($AnimatedSprite2D,"walkL", character_selected_name, "G", 3)
	GameManager.initialize_animation($AnimatedSprite2D,"fightR", character_selected_name, "FD", 1)
	GameManager.initialize_animation($AnimatedSprite2D,"fightL", character_selected_name, "FG", 1)
	GameManager.initialize_animation($AnimatedSprite2D,"wait", character_selected_name, "W", 1)
	
	# On lance le timer pour la récupération de la mana
	timer_mana = Timer.new()
	timer_mana.name = "timer_mana"
	timer_mana=GameManager.load_timer(timer_mana,1.0,false,_on_timer_mana_timeout)
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_mana)

	# Pour le lancer immédiatement
	timer_mana.start()
	
	nb_projectiles = 1
		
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
			GameManager.selected_character.fight(search_targets())
				
			is_fighting = true
			timer_action = Timer.new() if timer_action == null else timer_action
			#timer_action.name = "timer_action"
			timer_action=GameManager.load_timer(timer_action,0.5,true,_on_timer_fight_timeout)
			
			# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
			if timer_action == null:
				add_child(timer_action)
	
				# Pour le lancer immédiatement
				timer_action.start()
	
		# Action Pouvoir déclenché
		if Input.is_action_just_pressed("trigger_power"):
			GameManager.selected_character.trigger_power(GameManager.all_monsters)
			
	# Fermeture sur ESC
	if Input.is_action_just_pressed("quit"):
		get_tree().quit(0)
