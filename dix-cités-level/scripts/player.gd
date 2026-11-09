class_name Player

extends Competitor

var character: Character

const MonScriptLibre = preload("res://scripts/projectile.gd")
var screen_size
var anim_sprite: AnimatedSprite2D
var collision: CollisionShape2D
var timer_animation: Timer
var timer_mana: Timer
var current_action: int
var type= Character
var stop_distance: float
var distance: float

func adapt_action(p_velocity: Vector2) -> Vector2:
	if Input.is_action_pressed("move_right"):
		p_velocity.x += 1
		current_action = actions.walk

	if Input.is_action_pressed("move_left"):
		p_velocity.x -= 1
		current_action = actions.walk
		
	if Input.is_action_pressed("move_down"):
		p_velocity.y += 1
		current_action = actions.down

	if Input.is_action_pressed("move_up"):
		p_velocity.y -= 1
		current_action = actions.up
		
	# Action Fight
	if Input.is_action_just_pressed("fight"):
		if distance <= stop_distance and character.is_alive() and not GameManager.all_mobs_dead():
				current_action = actions.fight
				var targets = analyze_targets()
				var monsters: Array[Character]
				for the_target in targets:
					monsters.append(the_target.type)
				var is_done = character.fight(monsters, GameManager.all_monsters.find(target.type), GameManager.all_allies)
				if is_done:
					if not character.is_cac():
						launch_projectile(self, target, anim_sprite, false)
					nb_hits = nb_hits + 1

	# Action Pouvoir déclenché
	if Input.is_action_just_pressed("trigger_power"):
		if distance <= stop_distance and character.is_alive() and not GameManager.all_mobs_dead():
				if character.get_mana() >= int(character.MANA_MAX/2.0):
					var current_mana = character.get_mana()
					var targets = analyze_targets()
					var is_done = character.trigger_power(GameManager.all_monsters, targets.find(target))
					if is_done:
						if current_mana != character.MANA_MAX:
							current_action = actions.fight
							if not character.is_cac():
								for mob in targets:
									for i in range(5):
										if mob.type.is_alive():
											launch_projectile(self, mob, anim_sprite, true)
											await get_tree().create_timer(0.2).timeout
						else:
							current_action = actions.power
							
	return p_velocity.normalized()
			
func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)
	
func analyze_targets() -> Array[Mob]:
	var targets: Array[Mob]=[]
	var the_character= GameManager.selected_character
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
		
		if current_action == actions.fight or current_action == actions.power and mob.type.is_alive():
			add_monster=true
		
		if add_monster:
			targets.append(mob)
	return targets

func search_near_target() -> PNJ:
	var near_target=GameManager.player.target
	var min_distance = global_position.distance_to(Vector2(0, 0))
	
	for mob in GameManager.generated_mobs:
		if mob.type.is_alive() and global_position.distance_to(mob.global_position)<min_distance:
			near_target=mob
	return near_target

func _on_area_entered(area: Area2D) -> void:
	if area is Potion:
		var value = area.potion.get_value()
		match area.potion.get_type():
			Gift.type_enabled.health:
				self.character.set_health(clamp(self.character.get_health() + value, 0, self.character.HEALTH_MAX))
				self.get_child(0).modulate = Color.LIME_GREEN
				await get_tree().create_timer(0.3).timeout
				self.get_child(0).modulate = Color.WHITE
			Gift.type_enabled.mana:
				self.character.set_mana(clamp(self.character.get_mana() + value, 0, self.character.MANA_MAX))
				self.get_child(0).modulate = Color.CORNFLOWER_BLUE
				await get_tree().create_timer(0.3).timeout
				self.get_child(0).modulate = Color.WHITE
		get_parent().remove_child(area)


func _on_timer_mana_timeout() -> void:
	if not GameManager.all_mobs_dead():
		GameManager.selected_character.recover_mana()

func _init() -> void:
	character=GameManager.selected_character
	speed= 200.0

func _ready():
	screen_size = get_viewport_rect().size
	global_position = Vector2(50.0,350.0)
	
	speed *= character.get_stats()[character.features.DEX]/10.0
	speed += 10 * GameManager.current_level
	
	anim_sprite = $PlayerAnimated
	anim_sprite.name = character.character_name + " Animated"
	collision = $PlayerCollision
	collision.name = character.character_name + " Collision"
	
	# Chargement des animations
	preload_animation(character, anim_sprite)
	
	# On lance le timer pour l'animation
	timer_animation = create_timer(self, character.character_name + " timer_animation")
	load_timer(timer_animation,1.0,false,_on_timer_animation_timeout.bind(anim_sprite))
	
	# On lance le timer pour la récupération de la mana
	timer_mana = create_timer(self, character.character_name + " timer_mana")
	load_timer(timer_mana,1.0,false,_on_timer_mana_timeout)
			
	nb_projectiles = 1
	nb_hits = 1
		
	current_action = actions.wait
	GameManager.all_allies.append(character)
	GameManager.player = self
	GameManager.generated_no_mobs.append(self)
	self.tree_exited.connect(func(): GameManager.generated_no_mobs.erase(self))
	type = GameManager.selected_character
		
func _physics_process(delta):
	if not GameManager.end_game:
		velocity = Vector2.ZERO
		GameManager.player = self
		
		z_index=int(global_position.y)
		
		if GameManager.selected_character.is_alive():
			# On calcule d'abord la direction avec les touches du clavier
			velocity = await adapt_action(velocity)
				
			# On réoriente
			velocity = move(velocity)
			
			# On déplace le joueur
			manage_speed(velocity, delta)
			
			target = search_near_target()
			
			distance = global_position.distance_to(target.global_position) 
			stop_distance = 150.0 + 0.0 if type.is_cac() else 70.0 * type.get_stats()[type.features.DEX] # Seuil en pixels pour s'arrêter près du joueur
		
			choice_animation(anim_sprite, self.current_action, target)
		else:
			timer_mana.stop()
			timer_animation.stop()
			get_tree().quit(0)

	# Ici on garde une marge en pixels 
	position.x = clamp(position.x, 50.0, screen_size.x - 50.0)
	position.y = clamp(position.y, 70.0, screen_size.y - 70.0)
