extends Area2D

@export var speed: float = 400.0

var screen_size

func initialize_direction(animation: String, character: String, orientation: String) -> void:
	for i in range(3):
		$AnimatedSprite2D.sprite_frames.set_frame(animation, i, load("res://images/" + character + "_" + orientation + "_" + str(i+1) + ".png"))

func adapt_velocity(p_velocity: Vector2) -> Vector2:
	if Input.is_action_pressed("move_right"):
		p_velocity.x += 1
	
	if Input.is_action_pressed("move_left"):
		p_velocity.x -= 1
		
	return p_velocity
		
func manage_animation(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed;
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
	return p_velocity

func manage_speed(p_velocity: Vector2, p_delta: float) -> void:
	position += (p_velocity * p_delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)

func choice_animation(velocity: Vector2) -> void:
	if velocity.x != 0:
		$AnimatedSprite2D.animation = "walkR" if velocity.x > 0 else "walkL"
		$AnimatedSprite2D.flip_h = velocity.x < 0
	else: $AnimatedSprite2D.animation = "walkR"

func _ready():
	screen_size = get_viewport_rect().size
	global_position = Vector2(50.0,200.0)
	var character_selected: String = GameManager.selected_character.character_name
	
	initialize_direction("walkR", character_selected, "D")
	initialize_direction("walkL", character_selected, "G")
	
func _physics_process(delta):
	var velocity = Vector2.ZERO
	
	velocity=adapt_velocity(velocity)
	velocity=manage_animation(velocity)
	manage_speed(velocity, delta)
	choice_animation(velocity)
	
