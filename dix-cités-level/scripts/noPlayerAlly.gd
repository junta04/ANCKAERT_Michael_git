class_name Friend

extends PNJ

var ally:Ally

func reset() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(50, pos)
	nb_projectiles = 1
	is_fighting = false
	flag=false
	ally.reborn()
	z_index=1

func _init() -> void:
	ally = GameManager.selected_character.get_ally()
	pos=200.0

func _ready() ->void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(50, pos)
	
	# Ajout d'une boite de collision
	add_child(create_collision())
	
	# Chargement des animations
	preload_animation(ally, self.name)

	# ajout de l'objet sprite2D
	add_child(anim_sprite)
	
	# On ajoute le timer pour l'action fight
	timer_fight = GameManager.create_timer(self, ally.get_character_name() + " timer_fight")
	GameManager.load_timer(timer_fight, 1.0, false, _on_timer_fight_timeout.bind(ally))
		
	# On ajoute le timer pour la récupération de la mana
	timer_mana = GameManager.create_timer(self, ally.get_character_name() + " timer_mana")
	GameManager.load_timer(timer_fight, 1.0, false, _on_timer_mana_timeout.bind(ally))
	
	nb_projectiles = 1
	is_fighting = false
	flag=false
	
	z_index=1
	
	target=GameManager.player.target
	GameManager.all_allies.append(ally)
	GameManager.friend = self
	source = self
	
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
		
	z_index=int(global_position.y)
	
	target = search_near_target()
	
	if not ally.is_alive():
		GameManager.selected_character.invocate_ally(false)	
	else:
		var distance = global_position.distance_to(target.global_position) 
		var stop_distance = 100.0 + 0.0 if ally.is_cac() else 50.0 * ally.get_stats()[ally.features.DEX] # Seuil en pixels pour s'arrêter près du joueur
		
		if (distance >= stop_distance and ally.is_alive()) or not target.monster.is_alive():
			global_position = global_position.move_toward(target.global_position, speed * delta)
			
			velocity = global_position.direction_to(target.global_position) * speed
			is_fighting = false
			timer_fight.paused=true
		else:
			velocity = Vector2.ZERO
			is_fighting = true
			timer_fight.paused=false

		# Gestion des animations en fonction de la vélocité réelle
		choice_animation(ally)
		manage_animation()
