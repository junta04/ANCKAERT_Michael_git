class_name Mob

extends PNJ

var type: Monster
var type_name: = GameManager.mob_type.keys() # Récupère les clés du dictionnaire sous forme de tableau
var anim_sprite: AnimatedSprite2D
var timer_animation: Timer
var current_action: int
var who_killed_me: Competitor
var target: Competitor
var target_class = Character 


func _on_timer_fight_timeout(p_character:Character = null) -> void:
	super._on_timer_fight_timeout(self.type)
	if is_done and not p_character.is_cac():
		launch_projectile(self, target, anim_sprite)

func _init() -> void:
	var nb_random = randi_range(0, 3)
	var mob_random = type_name[0]
	type=GameManager.mob_type[mob_random].new(mob_random.split(" ")[0] + " " + str(GameManager.i), load("res://assets/images/" + mob_random + ".png"), mob_random)
	pos=200.0 + ((GameManager.i-1) * 100.0)
	GameManager.all_monsters.append(type)

func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(800, pos)
	target=GameManager.player
	
	# ajout de l'objet sprite2D
	anim_sprite = create_animated_sprite(self, type.get_character_name() + " Animated")
	
	# Chargement des animations
	preload_animation(type, anim_sprite)
	
	# Ajout d'une boite de collision
	create_collision(self, type.get_character_name() + " Collision")
	
	# On ajoute le timer pour l'action fight
	timer_fight = create_timer(self, type.get_character_name() + " timer_fight")
	load_timer(timer_fight, 1.0, false, _on_timer_fight_timeout.bind(type))
		
	# On ajoute le timer pour la récupération de la mana
	timer_mana = create_timer(self, type.get_character_name() + " timer_mana")
	load_timer(timer_mana, 1.0, false, _on_timer_mana_timeout.bind(type))

	# On lance le timer pour l'animation
	timer_animation = create_timer(self, type.character_name + " timer_animation")
	load_timer(timer_animation,1.0,false,_on_timer_animation_timeout.bind(anim_sprite))
	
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
		if not GameManager.friend or not GameManager.selected_character.is_ally_invocated() or not GameManager.selected_character.get_ally().is_cac():
			target = GameManager.player
		else:
			target =  GameManager.friend
		target_class = target.type
		who_killed_me = target

	var distance = global_position.distance_to(target.global_position) 
	var stop_distance = 80.0 + 0.0 if type.is_cac() else 50.0 * type.get_stats()[type.features.DEX] # Seuil en pixels pour s'arrêter près du joueur
	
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
			current_action = actions.fight
			timer_fight.paused=false

	# Gestion des animations en fonction de la vélocité réelle
	choice_animation(anim_sprite, current_action, target)
	move(velocity)
		
		
