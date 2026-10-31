class_name Mob

extends PNJ

var type: Monster
var anim_sprite: AnimatedSprite2D
var timer_animation: Timer
var current_action: int
var who_killed_me: Competitor
var target_class = Character 

func _on_timer_fight_timeout() -> void:
	var current_mana = self.type.get_mana()
	super._on_timer_fight_timeout()
	if is_done and not self.type.is_cac():
		if current_mana >= int(self.type.MANA_MAX/2.0):
			launch_projectile(self, target, anim_sprite, true)
		else:
			launch_projectile(self, target, anim_sprite, false)

func _init() -> void:
	pos=200.0 + ((GameManager.i-1) * 100.0)

func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(1400, pos)
	speed *= type.get_stats()[type.features.DEX]/10.0
	target=GameManager.player
		
	# ajout de l'objet sprite2D
	anim_sprite = create_animated_sprite(self, type.get_character_name() + " Animated")
	
	# Chargement des animations
	preload_animation(type, anim_sprite)
	
	# Ajout d'une boite de collision
	create_collision(self, type.get_character_name() + " Collision")
	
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
	current_action = actions.walk
	flag=false
	
	z_index=1
	
	source = self
	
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
	
	if distance > stop_distance and type.is_alive():
		# 1. On déplace le monstre en douceur avec speed * delta
		global_position = global_position.move_toward(target.global_position, speed * delta)
		
		# 2. On calcule la vélocité pour l'animation et l'orientation
		velocity = global_position.direction_to(target.global_position) * speed
		timer_fight.paused=true
	else:
		if not type.is_alive():
			type.set_mana(0)
			timer_fight.stop()
			timer_mana.stop()
			current_action = actions.dead
			target = who_killed_me
			last_position = target.global_position
			if not flag:
				find_child(type.character_name+" Collision", true, false).position.y += 75
				flag=true
		else:
			# 3. Arrivé à destination : on coupe la vélocité
			velocity = Vector2.ZERO
			current_action = actions.fight if self.type.get_mana() != self.type.MANA_MAX else actions.power
			timer_fight.paused=false

	# Gestion des animations en fonction de la vélocité réelle
	choice_animation(anim_sprite, current_action, target)
	move(velocity)
		
		
