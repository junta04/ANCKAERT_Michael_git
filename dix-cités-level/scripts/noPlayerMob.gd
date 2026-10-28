class_name Mob

extends PNJ

var monster: Monster
var type_name: = GameManager.mob_type.keys() # Récupère les clés du dictionnaire sous forme de tableau


func _init() -> void:
	var nb_random = randi_range(0, 3)
	var mob_random = type_name[0]
	monster=GameManager.mob_type[mob_random].new(mob_random.split(" ")[0] + " " + str(GameManager.i), load("res://assets/images/" + mob_random + ".png"), mob_random)
	pos=200.0 + ((GameManager.i-1) * 100.0)
	GameManager.all_monsters.append(monster)

func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(800, pos)
	
	# Ajout d'une boite de collision
	add_child(create_collision())
	
	# Chargement des animations
	preload_animation(monster, self.name)

	# ajout de l'objet sprite2D
	add_child(anim_sprite)
		
	# On ajoute le timer pour l'action fight
	timer_fight = GameManager.create_timer(self, monster.get_character_name() + " timer_fight")
	GameManager.load_timer(timer_fight, 1.0, false, _on_timer_fight_timeout.bind(monster))
		
	# On ajoute le timer pour la récupération de la mana
	timer_mana = GameManager.create_timer(self, monster.get_character_name() + " timer_mana")
	GameManager.load_timer(timer_fight, 1.0, false, _on_timer_mana_timeout.bind(monster))
	
	nb_projectiles = 1
	is_fighting = false
	flag=false
	
	z_index=1
	
	target=GameManager.player
	source = self
	
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
		
	z_index=int(global_position.y)
	
	if not GameManager.friend or not GameManager.selected_character.is_ally_invocated() or not GameManager.selected_character.get_ally().is_cac():
		target = GameManager.player  
	else:
		target =  GameManager.friend
	
	if not monster.is_alive():
		timer_fight.stop()
		timer_mana.stop()
		if not flag:
			find_child(name+"Collision", true, false).position.y += 75
			choice_animation(monster)
			flag=true
		GameManager.all_monsters.erase(monster)
	else:
		var distance = global_position.distance_to(target.global_position) 
		var stop_distance = 80.0 + 0.0 if monster.is_cac() else 50.0 * monster.get_stats()[monster.features.DEX] # Seuil en pixels pour s'arrêter près du joueur
		
		if distance > stop_distance and monster.is_alive():
			# 1. On déplace le monstre en douceur avec speed * delta
			global_position = global_position.move_toward(target.global_position, speed * delta)
			
			# 2. On calcule la vélocité pour l'animation et l'orientation
			velocity = global_position.direction_to(target.global_position) * speed
			is_fighting = false
			timer_fight.paused=true
		else:
			# 3. Arrivé à destination : on coupe la vélocité
			velocity = Vector2.ZERO
			is_fighting = true
			timer_fight.paused=false

		# Gestion des animations en fonction de la vélocité réelle
		choice_animation(monster)
		manage_animation()
		
		
