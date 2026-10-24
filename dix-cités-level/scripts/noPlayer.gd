class_name Mob

extends Area2D

@export var speed: float = 100.0
@export var monster: Monster
@export var target: Area2D
@export var pos: float

var screen_size
var anim_sprite
var allies: Array[Character]
var is_fighting: bool
var flag: bool
var timer_fight: Timer
var timer_mana: Timer
var timer_projectile: Timer
var nb_projectiles: int
var projectile: Area2D
var game_node
var velocity

func setUp(_mob: Character, _pos: float) -> void:
	monster=_mob
	pos=_pos

func manage_animation(p_velocity: Vector2) -> Vector2:
	if p_velocity.length() > 0:
		p_velocity = p_velocity.normalized() * speed
		anim_sprite.play()
	else:
		anim_sprite.stop()
	return p_velocity

func choice_animation(p_velocity: Vector2) -> void:
	if p_velocity.x != 0:
		anim_sprite.animation = GameManager.last_direction
		GameManager.character_direction = GameManager.last_direction
		anim_sprite.flip_h = p_velocity.x < 0
	else:
		if is_fighting:
			anim_sprite.animation = "fightR" if GameManager.last_direction == "walkR" else "fightL"
		else:
			anim_sprite.animation = GameManager.character_direction
			
	if not monster.is_alive():
		anim_sprite.animation = "dead"		
	
func launch_projectile(p_target: Player) -> void:
	choice_animation(velocity)
	projectile = Projectile.new()
	projectile.name = "Projectile " + str(nb_projectiles) + " " + str(GameManager.selected_character.character_name)
	projectile.setUp(self, p_target.find_child("CollisonShape2D"), self.monster, anim_sprite)
	game_node.add_child(projectile)
	
func _on_timer_projectile_timeout() -> void:
	launch_projectile(target)
	remove_child(timer_projectile)

func _on_timer_fight_timeout() -> void:
	if monster.get_mana() >= monster.get_damage():
		monster.fight(allies)
	
		if not monster.is_cac():
			timer_projectile = Timer.new()
			timer_projectile.name = "timer_projectile"
			timer_projectile = GameManager.load_timer(timer_projectile,0.5,true, _on_timer_projectile_timeout)
			add_child(timer_projectile)
			timer_projectile.start()
			nb_projectiles = nb_projectiles + 1
	
func _on_timer_mana_timeout() -> void:
	monster.recover_mana()	

func _ready() -> void:
	screen_size = get_viewport_rect().size
	global_position = Vector2(800, pos)
	GameManager.last_direction = "walkL"
	GameManager.character_direction = "walkL"
	
	# Récupération automatique du joueur via son groupe
	target = get_tree().get_first_node_in_group("player")
	
	# Création dynamique de l'animateSprite
	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.name = self.name + "Animation"
	anim_sprite.sprite_frames = SpriteFrames.new() # On lui donne un nouveau SpriteFrames vide et unique
	
	GameManager.initialize_animation_auto(anim_sprite, "walkR", monster.character_name.split(" ")[0] + "_" + monster.description.split(" ")[1].substr(0, 1), "D", 3)
	GameManager.initialize_animation_auto(anim_sprite, "walkL", monster.character_name.split(" ")[0]  + "_" + monster.description.split(" ")[1].substr(0, 1), "G", 3)
	GameManager.initialize_animation_auto(anim_sprite, "fightR", monster.character_name.split(" ")[0] + "_" + monster.description.split(" ")[1].substr(0, 1), "FD", 1)
	GameManager.initialize_animation_auto(anim_sprite, "fightL", monster.character_name.split(" ")[0]  + "_" + monster.description.split(" ")[1].substr(0, 1), "FG", 1)
	GameManager.initialize_animation_auto(anim_sprite, "dead", monster.character_name.split(" ")[0]  + "_" + monster.description.split(" ")[1].substr(0, 1), "M", 1)
	
	# On l'ajoute comme enfant du Mob dans l'arbre
	add_child(anim_sprite)
	
	allies.append(GameManager.selected_character)
	
	timer_fight = Timer.new()
	timer_fight=GameManager.load_timer(timer_fight, 1.0, false, _on_timer_fight_timeout)
	timer_fight.name = monster.get_character_name()
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_fight)
	
	timer_fight.start()
	is_fighting = false
	
	# On lance le timer pour la récupération de la mana
	timer_mana = Timer.new()
	timer_mana.name = "timer_mana"
	timer_mana=GameManager.load_timer(timer_mana,1.0,false,_on_timer_mana_timeout)
	
	# On l'ajoute à la scène en tant qu'enfant pour qu'il s'exécute
	add_child(timer_mana)

	# Pour le lancer immédiatement
	timer_mana.start()
	
	game_node = get_tree().get_first_node_in_group("Game")
	nb_projectiles = 1
	flag=false
	
func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	
	if target:
		if not monster.is_alive():
			timer_fight.stop()
			if not flag:
				find_child(name+"Collision").position.y += 75
				flag=true
		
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
		choice_animation(velocity)
		velocity = manage_animation(velocity)
		
		
