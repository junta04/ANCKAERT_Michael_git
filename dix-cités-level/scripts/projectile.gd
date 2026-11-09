class_name Projectile

extends PNJ

var anim_sprite: AnimatedSprite2D
var target_collision: CollisionShape2D
var character: Character
var timer_animation: Timer
var sprite_source: AnimatedSprite2D
var direction: Vector2
var distance: float
var current_action: int
var name_target: String
var is_shot_power: bool


func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)


func setUp(p_source: Competitor, p_target: Competitor, p_animation: AnimatedSprite2D, p_is_shot_power: bool) -> void:
	source = p_source
	sprite_source = p_animation
	global_position = p_source.global_position
	name_target = p_target.type.character_name
	target_collision = p_target.find_child(p_target.type.character_name + " Collision", true, false)
	character = p_source.type
	target = p_target
	is_shot_power = p_is_shot_power

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	speed = 3000.0

	var posX = source.type.get_pos().x # adapter en fonction de la direction
	var posY = source.type.get_pos().y # adapter en fonction de la taille du personnage
	
	global_position.x += posX if sprite_source.animation == "fightR" or sprite_source.animation == "wait" else - posX
	global_position.y -= posY
	
	# Création dynamique de l'animateSprite
	anim_sprite = create_animated_sprite(self, self.name + " Animated")

	# Chargement des animations
	preload_animation(character,anim_sprite, true)
	
	# Ajout d'une boite de collision
	GameManager.create_collision(self, self.name  + " Collision")
	
	z_index=50
	
func _physics_process(delta: float) -> void:
	if target_collision:
		velocity = Vector2.ZERO
		
		current_action = actions.shot if not is_shot_power else actions.shotPower
		
		distance = global_position.distance_to(target_collision.global_position) 

		var stop_distance = 0.0
		
		if distance > stop_distance:
			# 1. On déplace le projectile en douceur avec speed * delta
			global_position = global_position.move_toward(target_collision.global_position, speed * delta)
				
			# 2. On calcule la vélocité pour l'animation et l'orientation
			velocity = global_position.direction_to(target_collision.global_position) * speed
			
			move(velocity)
		
			direction = global_position.direction_to(target_collision.global_position)
			rotation = direction.angle()

			choice_animation(anim_sprite, self.current_action, target)
		else:
			# 3. Arrivé à destination : on coupe la vélocité
			get_parent().remove_child(self)
			queue_free()
	else:
		print(source.type.character_name)
