class_name Projectile

extends Area2D

@export var speed: float = 800.0
var velocity = Vector2.ZERO
var screen_size
var anim_sprite
var target

func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)

func manage_animation(p_velocity: Vector2) -> Vector2:
	anim_sprite.animation = "shot"
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed
		anim_sprite.play()
	else:
		anim_sprite.stop()
		remove_child(anim_sprite)
		queue_free()
	return p_velocity

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position=get_tree().get_first_node_in_group("player").global_position
	global_position.x += 70 if GameManager.character_direction == "walkR" else -70
	global_position.y -= 40

	# Récupération automatique du joueur via son groupe
	target = GameManager.current_target
	
	# Création dynamique de l'animateSprite
	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.sprite_frames = SpriteFrames.new() # On lui donne un nouveau SpriteFrames vide et unique
	
	var the_character = GameManager.selected_character
	
	match the_character:
		_ when the_character is Wizard:
				GameManager.initialize_animation_auto(anim_sprite, "shot", "Boule" , "S", 1)
		_ when the_character is Clerc:
				GameManager.initialize_animation_auto(anim_sprite, "shot", "Feu" , "S", 1)
		_ when the_character is Archer:
				GameManager.initialize_animation_auto(anim_sprite, "shot", "Flèche" , "S", 1)

	# On l'ajoute comme enfant du Mob dans l'arbre
	add_child(anim_sprite)
	
	# Gestion de la rotation des projectiles
	var direction = global_position.direction_to(target.global_position)
	rotation = direction.angle()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	
	
	var distanceMob = global_position.distance_to(GameManager.current_target.global_position) 

	var stop_distance = 0.0
		
	if distanceMob > stop_distance:
		# 1. On déplace le monstre en douceur avec speed * delta
		global_position = global_position.move_toward(GameManager.current_target.global_position, speed * delta)
			
		# 2. On calcule la vélocité pour l'animation et l'orientation
		velocity = global_position.direction_to(GameManager.current_target.global_position) * speed
	else:
		# 3. Arrivé à destination : on coupe la vélocité
		velocity = Vector2.ZERO
		
		
	manage_animation(velocity)
