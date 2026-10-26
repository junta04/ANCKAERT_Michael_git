class_name Player

extends Area2D

@export var speed: float = 400.0
@export var character: Character
	
var screen_size
var anim_sprite
var is_walking: bool
var is_waiting: bool
var is_fighting: bool
var timer_action: Timer
var timer_mana: Timer
var nb_projectiles: int
var nb_hits:  int
var velocity: Vector2
var target: Mob
var projectile: Area2D

func _init(_character: Character = null) -> void:
	character=_character

func adapt_action(p_velocity: Vector2) -> Vector2:
	is_waiting = true

	if Input.is_action_pressed("move_right"):
		p_velocity.x += 1
		is_fighting = false
		is_waiting = false
		is_walking = true

	if Input.is_action_pressed("move_left"):
		p_velocity.x -= 1
		is_fighting = false
		is_waiting = false
		is_walking = true
		
	if Input.is_action_pressed("move_down"):
		p_velocity.y += 1
		is_fighting = false
		is_waiting = false		
		is_walking = true

	if Input.is_action_pressed("move_up"):
		p_velocity.y -= 1
		is_waiting = false
		is_fighting = false
		is_walking = true

	# Action Fight
	if Input.is_action_just_pressed("fight"):
		is_fighting = true
		is_waiting = false
		is_walking = false
		GameManager.selected_character.fight(search_targets())
		timer_action=GameManager.load_timer(timer_action,0.5,true,_on_timer_fight_timeout)
		nb_hits = nb_hits + 1
		
		# Pour le lancer immédiatement
		timer_action.start()
	
	# Action Pouvoir déclenché
	if Input.is_action_just_pressed("trigger_power"):
		is_fighting = true
		is_waiting = false
		is_walking = false
		GameManager.selected_character.trigger_power(GameManager.all_monsters)
		GameManager.selected_character.invocate_ally()
			
		
	return p_velocity.normalized()
			
func manage_animation(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed;
		anim_sprite.play()
	else:
		anim_sprite.stop()
	return p_velocity

func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)

func choice_animation(p_velocity: Vector2) -> void:
	if p_velocity.x != 0:
		anim_sprite.animation = "walkR" if p_velocity.x>0 else "walkL"
		anim_sprite.flip_h = p_velocity.x < 0
	else:
		anim_sprite.animation = "wait"
	if is_fighting:
		anim_sprite.animation = "fightR" if not target or target.global_position.x <= global_position.x else "fightL"
		anim_sprite.flip_h = target.global_position.x <= global_position.x if target else false
		
func _on_timer_fight_timeout() -> void:
	is_fighting = false
	
func _on_timer_mana_timeout() -> void:
	GameManager.selected_character.recover_mana()
	if GameManager.selected_character.is_ally_invocated():
		GameManager.selected_character.get_ally().recover_mana()
 
func launch_projectile(p_target: Mob) -> void:
	target=p_target
	choice_animation(velocity)
	projectile = Projectile.new()
	projectile.name = "Projectile " + str(nb_projectiles) + " " + str(p_target.monster.character_name)
	projectile.setUp(self, p_target.find_child(p_target.name + "Collision", true, false), self.character, anim_sprite)
	get_parent().add_child(projectile)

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
			_ when the_character is Clerc and distance <= 50.0 * the_character.get_stats()[the_character.features.CHA]:
				add_monster=true
			_ when the_character is Knight and distance <= 10.0 * the_character.get_stats()[the_character.features.DEX]:
				add_monster=true
			_ when the_character is Wizard and distance <= 100.0 * the_character.get_stats()[the_character.features.INT]:
				add_monster=true
		
		if is_walking or is_waiting:
			add_monster=false
		
		if add_monster:
			targets.append(mob.monster)
			if not the_character.is_cac() and the_character.get_mana() >= the_character.get_damage():
					launch_projectile(mob)
					nb_projectiles = nb_projectiles + 1
	return targets

func _ready():
	screen_size = get_viewport_rect().size
	global_position = Vector2(50.0,350.0)
	
	anim_sprite = $PlayerAnimated
	character = GameManager.selected_character
	
	# On initialise l'allié
	var ally = GameManager.selected_character.get_ally() as Ally
	match GameManager.selected_character.get_ally():
		_ when ally is Invoker:
			ally.set_portrait(load("res://assets/images/Eusebus.png"))
			ally.set_character_name("Eusebus")
			ally.set_description("Invocateur")
		_ when ally is Paladin:
			ally.set_portrait(load("res://assets/images/Phaen.png"))
			ally.set_character_name("Phaen")
			ally.set_description("Paladin")
		_ when ally is Warrior:
			ally.set_portrait(load("res://assets/images/Oswald.png"))
			ally.set_character_name("Oswald")
			ally.set_description("Warrior")

	# On initialise toutes les animations du personnage
	GameManager.initialize_animation(anim_sprite,"walkR", character.character_name, "D", 3)
	GameManager.initialize_animation(anim_sprite,"walkL", character.character_name, "G", 3)
	GameManager.initialize_animation(anim_sprite,"fightR", character.character_name, "FD", 1)
	GameManager.initialize_animation(anim_sprite,"fightL", character.character_name, "FG", 1)
	GameManager.initialize_animation(anim_sprite,"wait", character.character_name, "W", 1)
	
	# On lance le timer pour la récupération de la mana
	timer_mana = Timer.new()
	timer_mana.name = "timer_mana"
	timer_mana=GameManager.load_timer(timer_mana,2.0,false,_on_timer_mana_timeout)
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_mana)

	# Pour le lancer immédiatement
	timer_mana.start()
	
	timer_action = Timer.new()
	timer_action.name = "timer_action"
	add_child(timer_action)
	
	nb_projectiles = 1
	nb_hits = 1
		
	GameManager.player = self
	
func _physics_process(delta):
	velocity = Vector2.ZERO
	
	z_index=int(global_position.y)
	
	if GameManager.selected_character.is_alive():
		# On calcule d'abord la direction avec les touches du clavier
		velocity = adapt_action(velocity)
		
		# Ensuite on choisit l'animation et le flip avec la vélocité calculée
		choice_animation(velocity)
		
		# On gère la lecture (play/stop)
		velocity = manage_animation(velocity)
		
		# On déplace le joueur
		manage_speed(velocity, delta)
		
	else:
		get_tree().quit(0)


	# Fermeture sur ESC
	if Input.is_action_just_pressed("quit"):
		get_tree().quit(0)
