class_name Mob

extends Area2D

@export var speed: float = 100.0
@export var monster: Monster
@export var target: Area2D
@export var pos: float

var screen_size
var anim_sprite
var allies: Array[Character]
var timer_fight: Timer
var timer_mana: Timer

func setUp(_mob: Character, _pos: float) -> void:
	monster=_mob
	pos=_pos

func initialize_animation(animation: String, character: String, orientation: String, p_nb: int) -> void:
	anim_sprite.scale = Vector2(0.311, 0.325)
	
	# S'assurer que l'animation existe dans le SpriteFrames
	if not anim_sprite.sprite_frames.has_animation(animation):
		anim_sprite.sprite_frames.add_animation(animation)
	
	for i in range(p_nb):
		var path = "res://assets/images/" + character + "_" + orientation + "_" + str(i+1) + ".png"
		var texture = load(path)
		
		if texture:
			# On récupère le nombre actuel de frames pour cette animation
			var current_frame_count = anim_sprite.sprite_frames.get_frame_count(animation)
			
			# On vérifie si la frame existe déjà à cet index
			if i >= current_frame_count:
				# Si elle n'existe pas encore, on l'ajoute
				anim_sprite.sprite_frames.add_frame(animation, texture)
			else:
				# Si elle existe déjà, on la met simplement à jour
				anim_sprite.sprite_frames.set_frame(animation, i, texture)

func manage_animation(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed
		anim_sprite.play()
	else:
		anim_sprite.stop()
	return p_velocity

func choice_animation(p_velocity: Vector2) -> void:
	if p_velocity.x != 0:
		anim_sprite.animation = "walkR" if p_velocity.x > 0 else "walkL"
		anim_sprite.flip_h = p_velocity.x < 0
	else:
		anim_sprite.animation = "walkR" if monster.get_health() > 0 else "dead"

func _on_timer_fight_timeout() -> void:
	monster.fight(allies)
	
func _on_timer_mana_timeout() -> void:
	monster.recover_mana()	

func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(800, pos)
	
	# Récupération automatique du joueur via son groupe
	target = get_tree().get_first_node_in_group("player")
	
	# Création dynamique de l'animateSprite
	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.sprite_frames = SpriteFrames.new() # On lui donne un nouveau SpriteFrames vide et unique
	
	initialize_animation("walkR", monster.character_name.split(" ")[0] + "_" + monster.description.split(" ")[1].substr(0, 1), "D", 3)
	initialize_animation("walkL", monster.character_name.split(" ")[0]  + "_" + monster.description.split(" ")[1].substr(0, 1), "G", 3)
	initialize_animation("dead", monster.character_name.split(" ")[0]  + "_" + monster.description.split(" ")[1].substr(0, 1), "M", 1)
	
	# On l'ajoute comme enfant du Mob dans l'arbre
	add_child(anim_sprite)
	
	allies.append(GameManager.selected_character)
	
	timer_fight=GameManager.load_timer(timer_fight,1.0,false,_on_timer_fight_timeout)
	timer_fight.name = monster.get_character_name()
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_fight)
	
	timer_fight.start()
	
	# On lance le timer pour la récupération de la mana
	timer_mana=GameManager.load_timer(timer_mana,1.0,false,_on_timer_mana_timeout)
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_mana)

	# Pour le lancer immédiatement
	timer_mana.start()
	
	
func _physics_process(delta: float) -> void:
	var velocity = Vector2.ZERO
	
	if target:
		if not monster.is_alive():
			timer_fight.stop()
		
		var distance = global_position.distance_to(target.global_position)
		var stop_distance = 20.0 # Seuil en pixels pour s'arrêter près du joueur
		
		if distance > stop_distance and monster.is_alive():
			# 1. On déplace le monstre en douceur avec speed * delta
			global_position = global_position.move_toward(target.global_position, speed * delta)
			
			# 2. On calcule la vélocité pour l'animation et l'orientation
			velocity = global_position.direction_to(target.global_position) * speed
			timer_fight.paused=true
		else:
			# 3. Arrivé à destination : on coupe la vélocité
			velocity = Vector2.ZERO
			timer_fight.paused=false

		
			
		# Gestion des animations en fonction de la vélocité réelle
		choice_animation(velocity)
		velocity = manage_animation(velocity)
		
