extends Area2D

@export var speed = 250
var screen_size

func _ready():
	screen_size = get_viewport_rect().size
	var character = "Kim"
	$AnimatedSprite2D.sprite_frames.set_frame("walk", 0, load("res://images/" + character + "_D_1.png"))
	$AnimatedSprite2D.sprite_frames.set_frame("walk", 1, load("res://images/" + character + "_D_2.png"))
	$AnimatedSprite2D.sprite_frames.set_frame("walk", 2, load("res://images/" + character + "_D_3.png"))
	
func _physics_process(delta):
	var velocity = Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
		
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed;
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
		
	position += (velocity * delta).round()
	position = position.clamp(Vector2.ZERO, screen_size)
	
	if velocity.x != 0:
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.flip_h = velocity.x < 0
	
