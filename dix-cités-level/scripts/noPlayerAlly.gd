class_name Friend

extends PNJ

var type:Ally
var current_action: int
var target_class: Monster

# Méthode qui réinitilise l'allié du personnage
func reset() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(850, pos)
	nb_projectiles = 1
	is_already_dead=false
	type.reborn()
	z_index=1

# Méthode qui crée l'allié du personnage
func initialize_ally(p_portrait, p_name, p_description) -> void:
	type.set_portrait(load(p_portrait))
	type.set_character_name(p_name)
	type.set_description(p_description)

# Méthode qui gère le traitement du timer fight
func _on_timer_fight_timeout() -> void:
	if GameManager.selected_character.is_ally_invocated():
		var current_mana = self.type.get_mana()
		super._on_timer_fight_timeout()
		if is_done and not self.type.is_cac():
			if current_mana >= int(self.type.MANA_MAX/2.0):
				launch_projectile(self, target, anim_sprite, true)
			else:
				launch_projectile(self, target, anim_sprite, false)

# Méthode qui initilise l'allié du personnage
func _init() -> void:
	type = GameManager.selected_character.get_ally()
	pos=200.0

# Méthode qui prépare le personnage
func _ready() ->void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(50, pos)
	target=GameManager.player.target
	speed *= type.get_stats()[type.features.DEX]/10.0
	speed += 10 * GameManager.current_level
	
	# On initialise l'allié
	match GameManager.selected_character.get_ally():
		_ when type is Invoker:
			initialize_ally("res://assets/images/characters/Eusebus.png", "Eusebus", "Invocateur")
		_ when type is Paladin:
			initialize_ally("res://assets/images/characters/Phaen.png", "Phaen", "Paladin")
		_ when type is Warrior:
			initialize_ally("res://assets/images/characters/Oswald.png", "Oswald", "Guerrier")
		_ when type is Bard:
			initialize_ally("res://assets/images/characters/Mareva.png", "Mareva", "Barde")
		_ when type is Druid:
			initialize_ally("res://assets/images/characters/Solaris.png", "Solaris", "Druide")
				
	# ajout de l'objet sprite2D
	anim_sprite = create_animated_sprite(self, type.get_character_name() + " Animated")
	
	# Chargement des animations
	preload_animation(type, anim_sprite)
	
	# Ajout d'une boite de collision
	GameManager.create_collision(self, type.get_character_name() + " Collision")
	
	# On ajoute le timer pour l'action fight
	timer_fight = create_timer(self, type.get_character_name() + " timer_fight")
	load_timer(timer_fight, 1.0, false, _on_timer_fight_timeout)
		
	# On ajoute le timer pour la récupération de la mana
	timer_mana = create_timer(self, type.get_character_name() + " timer_mana")
	load_timer(timer_mana, 1.0, false, _on_timer_mana_timeout)
	
	# On lance le timer pour l'animation
	timer_animation = create_timer(self, type.character_name + " timer_animation")
	load_timer(timer_animation,2.0,false,_on_timer_animation_timeout.bind(anim_sprite))
	
	nb_projectiles = 1

	is_already_dead=false
	
	z_index=1
	
	GameManager.all_allies.append(type)
	GameManager.friend = self
	GameManager.generated_no_mobs.append(self)
	self.tree_exited.connect(func(): GameManager.generated_no_mobs.erase(self))
	source = self

# Méthode qui gère les actions de l'allié du personnage
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
		
	z_index=int(global_position.y)
	
	current_action = actions.walk
	
	target = search_near_target(target, GameManager.generated_mobs)
	target_class = target.type
	
	if not type.is_alive() or !GameManager.selected_character.is_ally_invocated():
		GameManager.selected_character.invocate_ally(false)	
		current_action = actions.wait
	else:
		var distance = global_position.distance_to(target.global_position) 
		var stop_distance = 125.0 + 0.0 if type.is_cac() else 60.0 * type.get_stats()[type.features.DEX] # Seuil en pixels pour s'arrêter près du joueur
		
		if (distance > stop_distance and type.is_alive()) or not target.type.is_alive():
			target = GameManager.player.target
			global_position = global_position.move_toward(target.global_position, speed * delta)
			
			velocity = global_position.direction_to(target.global_position) * speed
			current_action = actions.wait if global_position == target.global_position and GameManager.all_mobs_dead() else actions.walk
			timer_fight.paused=true
		else:
			velocity = Vector2.ZERO
			current_action = actions.fight if self.type.get_mana() != self.type.MANA_MAX else actions.power
			timer_fight.paused=false
			is_done=true

	# Gestion des animations en fonction de la vélocité réelle
	choice_animation(anim_sprite, current_action, target)
	move(velocity)
	
	# Ici on garde une marge en pixels 
	position.x = clamp(position.x, 50.0, screen_size.x - 50.0)
	position.y = clamp(position.y, 70.0, screen_size.y - 70.0)
