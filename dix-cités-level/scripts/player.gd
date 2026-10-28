class_name Player

extends Competitor

@export var speed: float = 400.0
@export var character: Character

enum actions {walk, fight, wait, up, power, dead}

const MonScriptLibre = preload("res://scripts/projectile.gd")
var screen_size
var anim_sprite
var timer_animation: Timer
var timer_mana: Timer
var timer_projectile: Timer
var nb_hits:  int
var velocity: Vector2
var target: Mob
var projectile: Area2D
var current_action: int

func _init() -> void:
	character=GameManager.selected_character

func adapt_action(p_velocity: Vector2) -> Vector2:
	if Input.is_action_pressed("move_right"):
		p_velocity.x += 1
		current_action = actions.walk

	if Input.is_action_pressed("move_left"):
		p_velocity.x -= 1
		current_action = actions.walk
		
	if Input.is_action_pressed("move_down"):
		p_velocity.y += 1
		current_action = actions.wait

	if Input.is_action_pressed("move_up"):
		p_velocity.y -= 1
		current_action = actions.up
		
	# Action Fight
	if Input.is_action_just_pressed("fight"):
		current_action = actions.fight
		var targets = analyze_targets()
		var monsters: Array[Character]
		for the_target in targets:
			monsters.append(the_target.monster)
		var is_done = character.fight(monsters, GameManager.all_monsters.find(target.monster))
		if is_done:
			if not character.is_cac():
				launch_projectile(self, target, anim_sprite, target.monster.character_name, GameManager.selected_character)
			nb_hits = nb_hits + 1

	# Action Pouvoir déclenché
	if Input.is_action_just_pressed("trigger_power"):
		if character.get_mana() >= int(character.MANA_MAX/2.0):
			current_action = actions.power
			var targets = analyze_targets()
			var current_mana = character.get_mana()
			var is_done = character.trigger_power(GameManager.all_monsters)
			if is_done and not character.is_cac() and current_mana != character.MANA_MAX:
				for mob in targets:
					for i in range(5):
						launch_projectile(self, mob, anim_sprite, mob.monster.character_name, GameManager.selected_character)
						await get_tree().create_timer(0.2).timeout

	return p_velocity.normalized()
			
func move(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed;
	return p_velocity

func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)

func choice_animation(_p_character: Character=null) -> void:
	match current_action:
		actions.walk:
			anim_sprite.animation = "walkR" if velocity.x > 0 else "walkL" if velocity.x < 0 else "wait"
			anim_sprite.flip_h = velocity.x < 0
		actions.up:
			anim_sprite.animation = "up"
		actions.wait:
			anim_sprite.animation = "wait"
		actions.fight:
			anim_sprite.animation = "fightR" if not target or target.global_position.x <= global_position.x else "fightL"
			anim_sprite.flip_h = target.global_position.x <= global_position.x if target else false
		actions.power:
			anim_sprite.animation = "power"
	
	if not anim_sprite.is_playing():					
		# On lance le timer pour l'animation'
		timer_animation = GameManager.create_timer(self, character.character_name + " timer_animation")
		GameManager.load_timer(timer_animation, 1.0, true, _on_timer_animation_timeout)
		anim_sprite.play()
	
func _on_timer_animation_timeout() -> void:
	anim_sprite.stop()
	current_action = actions.wait
		
func _on_timer_mana_timeout() -> void:
	GameManager.selected_character.recover_mana()
 		
func analyze_targets() -> Array[Mob]:
	var targets: Array[Mob]=[]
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
		
		if current_action == actions.fight or current_action == actions.power and mob.monster.is_alive():
			add_monster=true
		
		if add_monster:
			targets.append(mob)
	return targets

func search_near_target() -> PNJ:
	var near_target=GameManager.player.target
	var distance = global_position.distance_to(Vector2(0, 0))
	
	for mob in GameManager.generated_mobs:
		if mob.monster.is_alive() and global_position.distance_to(mob.global_position)<distance:
			near_target=mob
	return near_target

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
			ally.set_description("Guerrier")

	# On initialise toutes les animations du personnage
	GameManager.initialize_animation(anim_sprite,"walkR", character.character_name, "D", 3)
	GameManager.initialize_animation(anim_sprite,"walkL", character.character_name, "G", 3)
	GameManager.initialize_animation(anim_sprite,"fightR", character.character_name, "FD", 1)
	GameManager.initialize_animation(anim_sprite,"fightL", character.character_name, "FG", 1)
	GameManager.initialize_animation(anim_sprite,"wait", character.character_name, "W", 1)
	GameManager.initialize_animation(anim_sprite,"power", character.character_name, "P", 1)
	GameManager.initialize_animation(anim_sprite,"up", character.character_name, "H", 1)
	
	# On lance le timer pour la récupération de la mana
	timer_mana = GameManager.create_timer(self, character.character_name + " timer_mana")
	GameManager.load_timer(timer_mana,2.0,false,_on_timer_mana_timeout)
			
	nb_projectiles = 1
	nb_hits = 1
		
	current_action = actions.wait
	GameManager.player = self
	GameManager.all_allies.append(character)
		
func _physics_process(delta):
	velocity = Vector2.ZERO
	
	z_index=int(global_position.y)
	
	if GameManager.selected_character.is_alive():
		# On calcule d'abord la direction avec les touches du clavier
		velocity = await adapt_action(velocity)
		
		# Ensuite on choisit l'animation et le flip avec la vélocité calculée
		choice_animation(GameManager.selected_character)
		
		# On réoriente
		velocity = move(velocity)
		
		# On déplace le joueur
		manage_speed(velocity, delta)
		
		target = search_near_target()

	else:
		timer_mana.stop()
		get_tree().quit(0)
