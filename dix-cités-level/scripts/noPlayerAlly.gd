class_name Friend

extends PNJ

var type:Ally
var anim_sprite: AnimatedSprite2D
var timer_animation: Timer
var current_action: int
var target: Competitor
var target_class: Monster

func reset() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(50, pos)
	nb_projectiles = 1
	flag=false
	type.reborn()
	z_index=1

func _on_timer_fight_timeout(p_character:Character = null) -> void:
	if GameManager.selected_character.is_ally_invocated():
		super._on_timer_fight_timeout(self.type)
		if is_done and not self.type.is_cac():
			launch_projectile(self, target, anim_sprite)

func _init() -> void:
	type = GameManager.selected_character.get_ally()
	pos=200.0

func _ready() ->void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(50, pos)
	target=GameManager.player.target
	
	# ajout de l'objet sprite2D
	anim_sprite = create_animated_sprite(self, type.get_character_name() + " Animated")
	
	# Chargement des animations
	preload_animation(type, anim_sprite)
	
	# Ajout d'une boite de collision
	create_collision(self, type.get_character_name() + " Collision")
	
	# On ajoute le timer pour l'action fight
	timer_fight = create_timer(self, type.get_character_name() + " timer_fight")
	load_timer(timer_fight, 1.0, false, _on_timer_fight_timeout.bind())
		
	# On ajoute le timer pour la récupération de la mana
	timer_mana = create_timer(self, type.get_character_name() + " timer_mana")
	load_timer(timer_mana, 1.0, false, _on_timer_mana_timeout.bind(type))
	
	# On lance le timer pour l'animation
	timer_animation = create_timer(self, type.character_name + " timer_animation")
	load_timer(timer_animation,1.0,false,_on_timer_animation_timeout.bind(anim_sprite))
	
	nb_projectiles = 1

	flag=false
	
	z_index=1
	
	
	GameManager.all_allies.append(type)
	GameManager.friend = self
	source = self
	
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
		
	z_index=int(global_position.y)
	
	current_action = actions.walk
	
	target = search_near_target()
	target_class = target.type
	
	if not type.is_alive():
		GameManager.selected_character.invocate_ally(false)	
		current_action = actions.wait
	else:
		var distance = global_position.distance_to(target.global_position) 
		var stop_distance = 100.0 + 0.0 if type.is_cac() else 50.0 * type.get_stats()[type.features.DEX] # Seuil en pixels pour s'arrêter près du joueur
		
		if (distance >= stop_distance and type.is_alive()) or not target.type.is_alive():
			global_position = global_position.move_toward(target.global_position, speed * delta)
			
			velocity = global_position.direction_to(target.global_position) * speed
			if not target.type.is_alive():
				current_action = actions.wait
			timer_fight.paused=true
		else:
			velocity = Vector2.ZERO
			current_action = actions.fight
			timer_fight.paused=false
			is_done=true

	# Gestion des animations en fonction de la vélocité réelle
	choice_animation(anim_sprite, current_action, target)
	move(velocity)
