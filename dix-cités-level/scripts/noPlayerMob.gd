class_name Mob

extends PNJ

var monster: Monster
var type_name: = GameManager.mob_type.keys() # Récupère les clés du dictionnaire sous forme de tableau
var screen_size
var flag: bool
var game_node


func _init() -> void:
	var nb_random = randi_range(0, 3)
	var mob_random = type_name[2]
	monster=GameManager.mob_type[mob_random].new(mob_random.split(" ")[0] + " " + str(GameManager.i+1), load("res://assets/images/" + mob_random + ".png"), mob_random)
	pos=200.0 + ((GameManager.i-1) * 100.0)
	GameManager.all_monsters.append(monster)
	name = "NoPlayer" + str(GameManager.i+1)
	target=GameManager.player


func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(800, pos)
	
	# Créer le nœud CollisionShape2D
	var collision_node = CollisionShape2D.new()
	collision_node.name =  "NoPlayer" + str(GameManager.i+1) + "Collision"
		
	# Créer la ressource de forme (ex: un rectangle)
	var collision_shape = CapsuleShape2D.new()
	collision_shape.radius = 60.0 
	collision_shape.height = 150.0 
		
	# Assigner la forme au nœud de collision
	collision_node.shape = collision_shape
	
	add_child(collision_node)
	
	# Création dynamique de l'animateSprite
	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.name = self.name + "Animation"
	anim_sprite.sprite_frames = SpriteFrames.new() # On lui donne un nouveau SpriteFrames vide et unique
	
	# Chargement des animations
	preload_animation(monster)

	# On l'ajoute comme enfant du Mob dans l'arbre
	add_child(anim_sprite)
	
	allies.append(GameManager.selected_character)
	
	timer_fight = Timer.new()
	timer_fight=GameManager.load_timer(timer_fight, 1.0, false, _on_timer_fight_timeout.bind(monster))
	timer_fight.name = monster.get_character_name() + " timer_fight"
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_fight)
	
	timer_fight.start()
	is_fighting = false
	
	# On lance le timer pour la récupération de la mana
	timer_mana = Timer.new()
	timer_mana.name = monster.get_character_name() + " timer_mana"
	timer_mana=GameManager.load_timer(timer_mana,1.0,false,_on_timer_mana_timeout.bind(monster))
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_mana)

	# Pour le lancer immédiatement
	timer_mana.start()
	
	nb_projectiles = 1
	flag=false
	
	z_index=1
	
	source = self
	
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
		
	z_index=int(global_position.y)
	
	if not monster.is_alive():
		timer_fight.stop()
		if not flag:
			find_child(name+"Collision", true, false).position.y += 75
			choice_animation(monster)
			flag=true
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
		
		
