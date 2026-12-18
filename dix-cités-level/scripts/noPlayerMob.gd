class_name Mob

extends PNJ

var type: Monster
var timer_burned: Timer
var timer_freezed: Timer
var timer_electrocuted: Timer
var timer_weakened: Timer
var current_action: int
var who_killed_me: Competitor
var target_class = Character 
var count: int
var gifts: Array[Potion]

# Méthode qui initialise les récompenses que portent les mobs
func create_objects() -> void:
	var potion 
	
	for i in self.type.get_nb_gifts():
		potion = Potion.new(global_position)
		potion.name = "Gift " + str(i+1)
		gifts.append(potion)
		get_parent().add_child(potion)

# Méthode qui vérifie si le mob est éléctrocuté
func check_electrocuted(p_state: bool, p_delta) -> void:
	if p_state:
		if is_already_electrocuted:
			if int(timer_counter*60)%60==0:
				var fraction = (20-self.type.get_stats()[self.type.features.CON])/20.0
				var damage = ceil(12*fraction)
				self.type.set_mana(clamp(self.type.get_mana() - damage, 0, self.type.MANA_MAX))				
			timer_counter -= p_delta # On décrémente avec le temps écoulé

			if timer_counter <= 0.0:
				_on_timer_electrocuted_timeout()
				is_already_electrocuted = false
		else:
			timer_counter = 5.0
			is_already_electrocuted = true

# Méthode qui vérifie si le mob est brûlé
func check_burned(p_state: bool, p_delta) -> void:
	if p_state:
		if is_already_burned:
			if int(timer_counter*60)%60==0:
				var damage = int(4*((20-self.type.get_stats()[self.type.features.CON])/20.0))
				self.type.set_health(clamp(self.type.get_health() - damage, 0, self.type.HEALTH_MAX))
			
			timer_counter -= p_delta # On décrémente avec le temps écoulé

			if timer_counter <= 0.0:
				_on_timer_burned_timeout()
				is_already_burned = false
		else:
			timer_counter = 3.0
			is_already_burned = true	

# Méthode qui vérifie si le mob est eelé
func check_freezed(p_state: bool, p_delta)  -> void:
	if p_state:
		if is_already_freezed:
			timer_counter -= p_delta # On décrémente avec le temps écoulé
			
			if timer_counter <= 0.0:
				_on_timer_freezed_timeout()
				is_already_freezed = false
		else:
			timer_counter = 3.0
			is_already_freezed = true

# Méthode qui vérifie si le mob est affaibli
func check_weakened(p_state: bool, p_delta)  -> void:
	if p_state:
		if is_already_weakened:
			if int(timer_counter*60)%60==0:
				var damage = int(4*((20-self.type.get_stats()[self.type.features.CON])/20.0))
				self.type.set_mana(clamp(self.type.get_mana() - damage, 0, self.type.MANA_MAX))
			
			timer_counter -= p_delta # On décrémente avec le temps écoulé
			
			if timer_counter <= 0.0:
				_on_timer_freezed_timeout()
				is_already_weakened = false
		else:
			timer_counter = 3.0
			is_already_weakened= true

# Méthode qui traite les actions liées au timer fight
func _on_timer_fight_timeout() -> void:
	if not is_already_protected:
		var current_mana = self.type.get_mana()
		super._on_timer_fight_timeout()
		if is_done and not self.type.is_cac():
			if current_mana >= int(self.type.MANA_MAX/2.0):
				launch_projectile(self, target, anim_sprite, true)
			else:
				launch_projectile(self, target, anim_sprite, false)

# Méthode qui traite les actions liées au timer burned
func _on_timer_burned_timeout() -> void:
	self.type.set_state(self.type.states_enabled.normal, true)
	self.type.set_state(self.type.states_enabled.burned, false)

# Méthode qui traite les actions liées au timer freezed
func _on_timer_freezed_timeout() -> void:
	self.type.set_state(self.type.states_enabled.normal, true)
	self.type.set_state(self.type.states_enabled.freezed, false)

# Méthode qui traite les actions liées au timer electrocuted
func _on_timer_electrocuted_timeout() -> void:
	self.type.set_state(self.type.states_enabled.normal, true)
	self.type.set_state(self.type.states_enabled.electrocuted, false)

# Méthode qui traite les actions liées au timer weakened
func _on_timer_weakened_timeout() -> void:
	self.type.set_state(self.type.states_enabled.normal, true)
	self.type.set_state(self.type.states_enabled.weakened, false)

# Méthode qui initilaise les paramètres du mob
func _init() -> void:
	pos=200.0 + ((GameManager.i-1) * 100.0)

# Méthode qui prépare le mob pour son entrée dans la scène
func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(1400, pos)
	speed *= type.get_stats()[type.features.DEX]/10.0
	if GameManager.current_level % 8 == 0:
		speed += 150 * GameManager.current_level
	else:
		speed += 10 * GameManager.current_level
	target=GameManager.player
		
	# ajout de l'objet sprite2D
	anim_sprite = create_animated_sprite(self, type.get_character_name() + " Animated")
	
	# Chargement des animations
	preload_animation(type, anim_sprite)
	
	# Ajout d'une boite de collision
	GameManager.create_collision(self, type.get_character_name() + " Collision")
	
	# On ajoute le timer pour l'action fight
	timer_fight = create_timer(self, type.get_character_name() + " timer_fight")
	load_timer(timer_fight, 0.5, false, _on_timer_fight_timeout)
		
	# On ajoute le timer pour la récupération de la mana
	timer_mana = create_timer(self, type.get_character_name() + " timer_mana")
	load_timer(timer_mana, 0.5, false, _on_timer_mana_timeout)

	# On lance le timer pour l'animation
	timer_animation = create_timer(self, type.character_name + " timer_animation")
	load_timer(timer_animation,2.0,false,_on_timer_animation_timeout.bind(anim_sprite))
	
	nb_projectiles = 1
	current_action = actions.walk
	self.type.get_states()[self.type.states_enabled.normal] = true
	is_already_dead=false
	is_already_freezed=false
	is_already_burned=false
	is_already_weakened=false
		
	z_index=1
	
	source = self

# Méthode qui gère les actions du mob
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
		
	z_index=int(global_position.y)
	
	current_action = actions.walk
	
	if type.is_alive():
		if not GameManager.player.type.is_ally_invocated():
			target = GameManager.player
		else:
			target = GameManager.friend
			var other_target = search_near_target(target, GameManager.generated_no_mobs)
			if target != other_target:
				target = other_target

		target_class = target.type
		who_killed_me = target

	var distance = global_position.distance_to(target.global_position) 
	var stop_distance = 100.0 + 0.0 if type.is_cac() else 50.0 * type.get_stats()[type.features.DEX] # Seuil en pixels pour s'arrêter près du joueur
	
	var normal = self.type.get_states()[self.type.states_enabled.normal]
	var freezed = self.type.get_states()[self.type.states_enabled.freezed]
	var burned = self.type.get_states()[self.type.states_enabled.burned]
	var electrocuted = self.type.get_states()[self.type.states_enabled.electrocuted]
	var weakened = self.type.get_states()[self.type.states_enabled.weakened]
	
	check_electrocuted(electrocuted, delta)
	check_burned(burned, delta)
	check_freezed(freezed, delta)
	check_weakened(weakened, delta)
			
	if distance > stop_distance and type.is_alive():
		if normal or burned or electrocuted:
			# On déplace le monstre avec speed * delta
			global_position = global_position.move_toward(target.global_position, speed * delta)
			
			# On calcule la vélocité pour l'animation et l'orientation
			velocity = global_position.direction_to(target.global_position) * speed
			timer_fight.paused=true
			
			# Gestion de la vélocité réelle
			choice_animation(anim_sprite, current_action, target)
			move(velocity)	
	else:
		if not type.is_alive():
			self.type.get_states()[self.type.states_enabled.dead] = true
			self.type.get_states()[self.type.states_enabled.normal] = false
			type.set_mana(0)
			timer_fight.stop()
			timer_mana.stop()
			current_action = actions.dead
			target = who_killed_me
			last_position = target.global_position
			if not is_already_dead:
				GameManager.sfx_sound.stream = preload("res://assets/sounds/death.mp3")
				GameManager.sfx_sound.play()
				find_child(type.character_name+" Collision", true, false).position.y += 75
				create_objects()
				is_already_dead=true
		else:
			if normal or burned or electrocuted or weakened:
				# Arrivé à destination : on coupe la vélocité
				velocity = Vector2.ZERO
				current_action = actions.fight if self.type.get_mana() != self.type.MANA_MAX else actions.power
				timer_fight.paused=false
		
		if not freezed:
			# Gestion de la vélocité réelle
			choice_animation(anim_sprite, current_action, target)
			
	# Ici on garde une marge en pixels 
	position.x = clamp(position.x, 50.0, screen_size.x - 50.0)
	position.y = clamp(position.y, 70.0, screen_size.y - 70.0)
