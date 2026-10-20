extends Area2D

@export var speed: float = 300.0
@export var monsters: Array[Monster] = []
@export var target: Area2D

var screen_size

func initialize_direction(animation: String, character: String, orientation: String) -> void:
	for i in range(3):
		$AnimatedSprite2D.sprite_frames.set_frame(animation, i, load("res://images/" + character + "_" + orientation + "_" + str(i+1) + ".png"))

func manage_animation(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
	return p_velocity

func choice_animation(p_velocity: Vector2) -> void:
	if p_velocity.x != 0:
		$AnimatedSprite2D.animation = "walkR" if p_velocity.x > 0 else "walkL"
		$AnimatedSprite2D.flip_h = p_velocity.x < 0
	else: 
		$AnimatedSprite2D.animation = "walkR"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(800.0, 200.0)

	# Récupération automatique du joueur via son groupe
	target = get_tree().get_first_node_in_group("player")

	initialize_direction("walkR", "Gobelin_A", "D")
	initialize_direction("walkL", "Gobelin_A", "G")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var velocity = Vector2.ZERO
	
	if target:
		var distance = global_position.distance_to(target.global_position)
		var stop_distance = 10.0 # Seuil en pixels pour s'arrêter près du joueur
		
		if distance > stop_distance:
			# 1. On déplace le monstre en douceur avec speed * delta
			global_position = global_position.move_toward(target.global_position, speed * delta)
			
			# 2. On calcule la vélocité pour l'animation et l'orientation
			velocity = global_position.direction_to(target.global_position) * speed
		else:
			# 3. Arrivé à destination : on se cale pile sur le joueur et on coupe la vélocité
			global_position = target.global_position
			velocity = Vector2.ZERO
	
	# Gestion des animations en fonction de la vélocité réelle
	velocity = manage_animation(velocity)
	choice_animation(velocity)
