class_name  Competitor

extends Area2D

enum actions {walk, fight, wait, up, down, power, dead, shot, shotPower, freezed, burned}

var speed: float = 150.0
var nb_projectiles: int
var velocity: Vector2
var timer_projectile: Timer
var timer_sound: Timer
var nb_hits:  int
var last_position: Vector2
var target: Competitor

var	screen_size
var anim_sprite: AnimatedSprite2D
var timer_animation: Timer

var is_already_dead: bool
var is_already_burned: bool
var is_already_freezed: bool
var is_already_electrocuted: bool
var is_already_weakened: bool
var is_already_healed: bool
var is_already_protected: bool
var is_done: bool

var timer_counter:float

# Méthode qui crée un projectile et l'ajoute à la scène
func launch_projectile(p_source: Competitor, p_target: Competitor, p_anim_sprite: AnimatedSprite2D, p_is_shot_power: bool) -> void:
	var projectile = Projectile.new()

	projectile.name = "Projectile " + str(nb_projectiles) + " from " + p_source.type.character_name  + " to " + p_target.type.character_name
	projectile.setUp(p_source, p_target, p_anim_sprite, p_is_shot_power)
	
	get_parent().add_child(projectile)
	nb_projectiles = nb_projectiles + 1

# Méthode qui gère le mouvement du projectile
func move(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed
	return p_velocity
	
# Méthode qui crée un timer défini
func create_timer(p_node: Node,  p_name: String) -> Timer:
	var p_timer = Timer.new()
	p_timer.name = p_name
	p_node.add_child(p_timer)
	p_timer.start()
	return p_timer

# Méthode qui lance un timer défini
func load_timer(p_timer: Timer, p_duration: float, p_one_shot: bool, p_function: Callable) -> void:
	# On définit sa durée en secondes 
	p_timer.wait_time = p_duration
	
	# On veut qu'il s'arrête tout seul ou pas après n secondes 
	p_timer.one_shot = p_one_shot
	
	# On connecte le signal "timeout" à une fonction de votre choix
	if not p_timer.timeout.is_connected(p_function):
		p_timer.timeout.connect(p_function)	
		
# Méthode qui crée et ajoute l'animation au noeud passé en paramètre
func create_animated_sprite(p_node: Node,  p_name: String) -> AnimatedSprite2D:
	var p_animated_sprite = AnimatedSprite2D.new()
	p_animated_sprite.name = p_name
	p_node.add_child(p_animated_sprite)
	return p_animated_sprite

# Méthode qui précharge les animations
func preload_animation(p_character, p_anim_sprite, is_projectile: bool = false) -> void:
	# Création dynamique de l'animateSprite
	p_anim_sprite.sprite_frames = SpriteFrames.new() # On lui donne un nouveau SpriteFrames vide et unique
	
	var name_animation
	if p_character is Monster:
		name_animation = p_character.character_name.split(" ")[0] + "_" + p_character.description.split(" ")[1].substr(0, 1)
	else:
		name_animation = p_character.character_name
	
	if not is_projectile:
		initialize_animation_auto(p_anim_sprite, "walkR", name_animation, "D", 3)
		initialize_animation_auto(p_anim_sprite, "walkL", name_animation, "G", 3)
		initialize_animation_auto(p_anim_sprite, "fightR", name_animation, "FD", 3)
		initialize_animation_auto(p_anim_sprite, "fightL", name_animation, "FG", 3)
		initialize_animation_auto(p_anim_sprite, "power", name_animation, "P", 1)
		if p_character is not Monster:
			initialize_animation_auto(p_anim_sprite, "wait", name_animation, "W", 1)
			if p_character is not Ally:
				initialize_animation_auto(p_anim_sprite, "up", name_animation, "H", 2)
				initialize_animation_auto(p_anim_sprite, "down", name_animation, "B", 2)
		else:
			initialize_animation_auto(p_anim_sprite, "dead", name_animation, "M", 1)
	else:
		match p_character:
			_ when p_character is Wizard:
					initialize_animation_auto(p_anim_sprite, "shot", "Boule" , "S", 1)
					initialize_animation_auto(p_anim_sprite, "shotPower", "Boule" , "S", 1)
			_ when p_character is Clerc and is_projectile:
					initialize_animation_auto(p_anim_sprite, "shot", "Feu" , "S", 1)
					initialize_animation_auto(p_anim_sprite, "shotPower", "Feu" , "S", 1)
			_ when p_character is Archer:
					initialize_animation_auto(p_anim_sprite, "shot", "Flèche" , "S", 1)
					initialize_animation_auto(p_anim_sprite, "shotPower", "Flèche Glace" , "S", 1)
			_ when p_character is GobelinArcher:
					initialize_animation_auto(p_anim_sprite, "shot", "Flèche" , "S", 1)
					initialize_animation_auto(p_anim_sprite, "shotPower", "Flèche Feu" , "S", 1)
			_ when p_character is Invoker:
					initialize_animation_auto(p_anim_sprite, "shot", "Invocation", "S", 1)
					initialize_animation_auto(p_anim_sprite, "shotPower", "Invocation Phoenix", "S", 1)
			_ when p_character is Druid:
					initialize_animation_auto(p_anim_sprite, "shot", "Diamant" , "S", 1)
					initialize_animation_auto(p_anim_sprite, "shotPower", "Diamant" , "S", 1)
			_:
				print("Classe inconnue.")

# Méthode qui initialise une animation déterminée
func initialize_animation_auto(p_animatedSprite2D: AnimatedSprite2D, p_animation: String, p_character: String, p_orientation: String, p_nb: int) -> void:
	p_animatedSprite2D.scale = Vector2(0.311, 0.325)
	
	# S'assurer que l'animation existe dans le SpriteFrames
	if not p_animatedSprite2D.sprite_frames.has_animation(p_animation):
		p_animatedSprite2D.sprite_frames.add_animation(p_animation)
	for k in range(p_nb):
		var path = "res://assets/images/characters/" + p_character + "_" + p_orientation + "_" + str(k+1) + ".png"
		var texture = load(path)
		
		if texture:
			# On récupère le nombre actuel de frames pour cette animation
			var current_frame_count = p_animatedSprite2D.sprite_frames.get_frame_count(p_animation)
			
			# On vérifie si la frame existe déjà à cet index
			if k >= current_frame_count:
				# Si elle n'existe pas encore, on l'ajoute
				p_animatedSprite2D.sprite_frames.add_frame(p_animation, texture)
			else:
				# Si elle existe déjà, on la met simplement à jour
				p_animatedSprite2D.sprite_frames.set_frame(p_animation, k, texture)

# Méthode qui permet de choisir l'animation à jouer
func choice_animation(p_anim_sprite: AnimatedSprite2D, p_current_action, p_target: Competitor) -> void:
	p_anim_sprite.pause()

	match p_current_action:
		actions.walk:
			p_anim_sprite.animation = "walkR" if velocity.x > 0 else "walkL"
			if velocity.x == 0:
				p_anim_sprite.animation = "wait"
			p_anim_sprite.flip_h = velocity.x < 0 
		actions.up:
			p_anim_sprite.animation = "up" if velocity.y < 0 else "wait"
		actions.down:
			p_anim_sprite.animation = "down" if velocity.y > 0 else "wait"
		actions.wait:
			p_anim_sprite.animation = "wait"
		actions.fight:
			p_anim_sprite.animation = "fightR" if not p_target or p_target.global_position.x <= global_position.x else "fightL"
			p_anim_sprite.flip_h = p_target.global_position.x <= global_position.x if p_target else false
			if not GameManager.sfx_sound.playing:
				GameManager.sfx_sound.stream = preload("res://assets/sounds/fight.mp3")
				GameManager.sfx_sound.play()
		actions.power:
			p_anim_sprite.animation = "power"
			p_anim_sprite.flip_h = p_target.global_position.x <= global_position.x if p_target else false
			if not GameManager.sfx_sound.playing:
				GameManager.sfx_sound.stream = preload("res://assets/sounds/aura.mp3")
				GameManager.sfx_sound.play()
		actions.dead:
			p_anim_sprite.animation = "dead"
			p_anim_sprite.flip_h = p_target.last_position.x <= global_position.x if p_target else false
		actions.shot:
			p_anim_sprite.animation = "shot"
		actions.shotPower:
			p_anim_sprite.animation = "shotPower"
	p_anim_sprite.play()

# Traitement associé au timer d'animation
func _on_timer_animation_timeout(p_anim_sprite) -> void:
	p_anim_sprite.play()
	
# Traitement associé au timer du projectile
func _on_timer_projectile_timeout(p_anim_sprite) -> void:
	p_anim_sprite.stop()
	queue_free()
