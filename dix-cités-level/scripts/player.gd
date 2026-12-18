class_name Player

extends Competitor

const MON_SCRIPT_LIBRE = preload("res://scripts/projectile.gd")

var collision: CollisionShape2D
var timer_mana: Timer
var current_action: int
var type: Character
var stop_distance: float
var distance: float

# Méthode qui permet d'adapter les actions du joueur
func adapt_action(p_velocity: Vector2) -> Vector2:
	# Action move right
	if Input.is_action_pressed("move_right"):
		p_velocity.x += 1
		current_action = actions.walk

	# Action move left
	if Input.is_action_pressed("move_left"):
		p_velocity.x -= 1
		current_action = actions.walk

	# Action move down
	if Input.is_action_pressed("move_down"):
		p_velocity.y += 1
		current_action = actions.down

	# Action move up
	if Input.is_action_pressed("move_up"):
		p_velocity.y -= 1
		current_action = actions.up
		
	# Action Fight
	if Input.is_action_just_pressed("fight"):
		if distance <= stop_distance and type.is_alive() and not GameManager.all_mobs_dead():
				current_action = actions.fight
				var targets = analyze_targets()
				var monsters: Array[Character]
				for the_target in targets:
					monsters.append(the_target.type)
				
				is_done = type.fight(monsters, GameManager.all_monsters.find(target.type), GameManager.all_allies)
				if is_done:
					if not type.is_cac():
						launch_projectile(self, target, anim_sprite, false)
					nb_hits = nb_hits + 1

	# Action Pouvoir déclenché
	if Input.is_action_just_pressed("trigger_power"):
		if distance <= stop_distance and type.is_alive() and not GameManager.all_mobs_dead():
				if type.get_mana() >= int(type.MANA_MAX/2.0):
					var current_mana = type.get_mana()
					var targets = analyze_targets()
					is_done = type.trigger_power(GameManager.all_monsters, targets.find(target))
					if self.type is Druid:
						self.type.set_state(self.type.states_enabled.healed, true)
					if is_done:
						if current_mana != type.MANA_MAX:
							current_action = actions.fight
							if not type.is_cac():
								for mob in targets:
									for i in range(3):
										if mob.type.is_alive():
											launch_projectile(self, mob, anim_sprite, true)
											await get_tree().create_timer(0.2).timeout
						else:
							current_action = actions.power
							
	return p_velocity.normalized()

# Méthode qui gère la vitesse du personnage
func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)

# Méthode qui analyse la distance de la cible à attaquer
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

# Méthode qui recherche la cible la plus proche
func search_near_target() -> PNJ:
	var near_target=GameManager.player.target
	var min_distance = global_position.distance_to(Vector2(0, 0))
	
	for mob in GameManager.generated_mobs:
		if mob.type.is_alive() and global_position.distance_to(mob.global_position)<min_distance:
			near_target=mob
	return near_target
	
# Méthode qui vérifie si le personnage est soigné
func check_healed(p_state: bool, p_delta) -> void:
	if p_state:
		if is_already_healed:
			if int(timer_counter*60)%60==0:
				var damage = int(4*((20-self.type.get_stats()[self.type.features.SAG])/20.0))
				self.type.set_health(clamp(self.type.get_health() + damage, 0, self.type.HEALTH_MAX))
				self.type.get_ally().set_health(clamp(self.type.get_health() + damage, 0, self.type.HEALTH_MAX))
			
			timer_counter -= p_delta # On décrémente avec le temps écoulé

			if timer_counter <= 0.0:
				_on_timer_healed_timeout()
				is_already_healed = false
		else:
			timer_counter = 3.0
			is_already_healed = true	

# Méthode qui vérifie si le personnage est protégé
func check_protected(p_state: bool, p_delta)  -> void:
	if p_state:
		if is_already_freezed:
			timer_counter -= p_delta # On décrémente avec le temps écoulé
			
			if timer_counter <= 0.0:
				_on_timer_protected_timeout()
				is_already_freezed = false
		else:
			timer_counter = 3.0
			is_already_freezed = true	

# Méthode qui gère le signal d'entrée pour la récupération des compétences
func _on_area_entered(p_area: Area2D) -> void:
	if p_area is Potion:
		var value = p_area.potion.get_value()
		match p_area.potion.get_type():
			Gift.type_enabled.health:
				self.type.set_health(clamp(self.type.get_health() + value, 0, self.type.HEALTH_MAX))
				self.get_child(0).modulate = Color.LIME_GREEN
				await get_tree().create_timer(0.3).timeout
				self.get_child(0).modulate = Color.WHITE
			Gift.type_enabled.mana:
				self.type.set_mana(clamp(self.type.get_mana() + value, 0, self.type.MANA_MAX))
				self.get_child(0).modulate = Color.CORNFLOWER_BLUE
				await get_tree().create_timer(0.3).timeout
				self.get_child(0).modulate = Color.WHITE
		p_area.queue_free()

# Méthode qui traite le timer de la récupération de la mana
func _on_timer_mana_timeout() -> void:
	if not GameManager.all_mobs_dead():
		GameManager.selected_character.recover_mana()

# Méthode qui traite le timer du soin
func _on_timer_healed_timeout() -> void:
	self.type.set_state(self.type.states_enabled.normal, true)
	self.type.set_state(self.type.states_enabled.healed, false)
	self.type.get_ally().set_state(self.type.get_ally().states_enabled.normal, true)
	self.type.get_ally().set_state(self.type.get_ally().states_enabled.healed, false)

# Méthode qui traite le timer de la protection
func _on_timer_protected_timeout() -> void:
	self.type.set_state(self.type.states_enabled.normal, true)
	self.type.set_state(self.type.states_enabled.protected, false)

# Méthode qui initialise les paramètres du personnage
func _init() -> void:
	type=GameManager.selected_character
	speed= 200.0

# Méthode qui prépare l'entrée du personnage dans la scène
func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(50.0,screen_size.y/2.0)
	
	speed *= type.get_stats()[type.features.DEX]/10.0
	speed += 10 * GameManager.current_level
	
	anim_sprite = $PlayerAnimated
	anim_sprite.name = type.character_name + " Animated"
	collision = $PlayerCollision
	collision.name = type.character_name + " Collision"
	
	# Chargement des animations
	preload_animation(type, anim_sprite)
	
	# On lance le timer pour l'animation
	timer_animation = create_timer(self, type.character_name + " timer_animation")
	load_timer(timer_animation,1.0,false,_on_timer_animation_timeout.bind(anim_sprite))
	
	# On lance le timer pour la récupération de la mana
	timer_mana = create_timer(self, type.character_name + " timer_mana")
	load_timer(timer_mana,1.0,false,_on_timer_mana_timeout)
				
	nb_projectiles = 1
	nb_hits = 1
	
	is_already_healed=false
	is_already_protected=false
	
	current_action = actions.wait
	GameManager.all_allies.append(type)
	GameManager.player = self
	GameManager.generated_no_mobs.append(self)
	self.tree_exited.connect(func(): GameManager.generated_no_mobs.erase(self))

# Méthode qui gère la dynamique du joueur
func _physics_process(delta) -> void:
	if not GameManager.end_game:
		velocity = Vector2.ZERO
		GameManager.player = self
		
		z_index=int(global_position.y)
		
		var healed = self.type.get_states()[self.type.states_enabled.healed]
		var protected = self.type.get_states()[self.type.states_enabled.protected]
		
		check_healed(healed, delta)
		check_protected(protected, delta)
		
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

	# Ici on garde une marge en pixels 
	position.x = clamp(position.x, 50.0, screen_size.x - 50.0)
	position.y = clamp(position.y, 70.0, screen_size.y - 70.0)
