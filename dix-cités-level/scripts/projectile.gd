class_name Projectile

extends Area2D

@export var speed: float = 1000.0
var velocity = Vector2.ZERO
var screen_size
var anim_sprite
var target
var character: Character
var source
var sprite_source
var distance

func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)

func manage_animation(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		anim_sprite.animation = "shot"
		p_velocity = p_velocity.normalized() * speed
		anim_sprite.play()
	else:
		anim_sprite.stop()
		queue_free()

	return p_velocity

func setUp(p_source: Area2D, p_target: CollisionShape2D, p_character: Character, p_animation: AnimatedSprite2D) -> void:
	sprite_source = p_animation
	global_position = p_source.global_position
	target = p_target
	character= p_character

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var posX = -70 if character is Monster else 70 # adapter en fonction de la direction
	var posY = -20 if character is Monster else 40 # adapter en fonction de la taille du personnage
	screen_size = get_viewport_rect().size
	global_position.x += posX if sprite_source.animation == "fightR" or sprite_source.animation == "wait" else - posX
	global_position.y -= posY
	
	# Création dynamique de l'animateSprite
	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.sprite_frames = SpriteFrames.new() # On lui donne un nouveau SpriteFrames vide et unique
	
	match character:
		_ when character is Wizard:
				GameManager.initialize_animation_auto(anim_sprite, "shot", "Boule" , "S", 1)
		_ when character is Clerc:
				GameManager.initialize_animation_auto(anim_sprite, "shot", "Feu" , "S", 1)
		_ when character is Archer or character is GobelinArcher:
				GameManager.initialize_animation_auto(anim_sprite, "shot", "Flèche" , "S", 1)

	# On l'ajoute comme enfant du Mob dans l'arbre
	add_child(anim_sprite)

	# Gestion de la rotation des projectiles
	distance = global_position.direction_to(target.global_position)
	rotation = distance.angle()

func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	
	distance = global_position.distance_to(target.global_position) 

	var stop_distance = 0.0
	
	if distance > stop_distance:
		
		# 1. On déplace le projectile en douceur avec speed * delta
		global_position = global_position.move_toward(target.global_position, speed * delta)
			
		# 2. On calcule la vélocité pour l'animation et l'orientation
		velocity = global_position.direction_to(target.global_position) * speed
		
		velocity=manage_animation(velocity)
	
		distance = global_position.direction_to(target.global_position)
		rotation = distance.angle()
	else:
		# 3. Arrivé à destination : on coupe la vélocité
		velocity = Vector2.ZERO
		queue_free()
