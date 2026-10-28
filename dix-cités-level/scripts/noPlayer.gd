class_name PNJ

extends Competitor

var speed: float = 100.0
var velocity
var pos: float
var	screen_size
var target
var source
var anim_sprite
var timer_fight: Timer
var timer_mana: Timer
var timer_projectile: Timer
var projectile: Area2D
var is_fighting: bool
var flag: bool

func create_collision() -> CollisionShape2D:
	# Créer le nœud CollisionShape2D
	var collision_node = CollisionShape2D.new()
	collision_node.name =  "NoPlayer" + str(GameManager.i) + "Collision"
		
	# Créer la ressource de forme (ex: un rectangle)
	var collision_shape = CapsuleShape2D.new()
	collision_shape.radius = 60.0 
	collision_shape.height = 150.0 
		
	# Assigner la forme au nœud de collision
	collision_node.shape = collision_shape
	
	return collision_node

func manage_animation() -> Vector2:
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		anim_sprite.play()
	else:
		anim_sprite.stop()
	return velocity
	
func preload_animation(p_character, p_name) -> void:
	# Création dynamique de l'animateSprite
	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.name = p_name+ "Animation"
	anim_sprite.sprite_frames = SpriteFrames.new() # On lui donne un nouveau SpriteFrames vide et unique
	
	var name_animation
	if p_character is Monster:
		name_animation = p_character.character_name.split(" ")[0] + "_" + p_character.description.split(" ")[1].substr(0, 1)
	else:
		name_animation = p_character.character_name
	
	GameManager.initialize_animation_auto(anim_sprite, "walkR", name_animation, "D", 3)
	GameManager.initialize_animation_auto(anim_sprite, "walkL", name_animation, "G", 3)
	GameManager.initialize_animation_auto(anim_sprite, "fightR", name_animation, "FD", 1)
	GameManager.initialize_animation_auto(anim_sprite, "fightL", name_animation, "FG", 1)
	if p_character as Ally:
		GameManager.initialize_animation_auto(anim_sprite, "wait", name_animation, "W", 1)
	if p_character as Monster:
		GameManager.initialize_animation_auto(anim_sprite, "dead", name_animation, "M", 1)
	
func choice_animation(p_character:Character) -> void:
	if velocity.x != 0:
		anim_sprite.animation = "walkR" if velocity.x>0 else "walkL"
		anim_sprite.flip_h = velocity.x < 0
	else:
		if source is Friend:
			anim_sprite.animation = "wait"
	if is_fighting:
		anim_sprite.animation = "fightR" if target.global_position.x >= global_position.x else "fightL"
		anim_sprite.flip_h = target.global_position.x <= global_position.x

	if not p_character.is_alive():
		if source is Mob:
			anim_sprite.animation = "dead"
		anim_sprite.flip_h = true if target.global_position.x <= global_position.x else false
	
func search_near_target() -> PNJ:
	var near_target=GameManager.player.target
	var distance = global_position.distance_to(Vector2(0, 0))
	
	for mob in GameManager.generated_mobs:
		if mob.monster.is_alive() and global_position.distance_to(mob.global_position)<distance:
			near_target=mob
	return near_target

func _on_timer_projectile_timeout(p_character) -> void:
	launch_projectile(self, target, anim_sprite, GameManager.selected_character.character_name, p_character)
	timer_projectile.queue_free()
	nb_projectiles = nb_projectiles + 1

func _on_timer_fight_timeout(p_character) -> void:
	if p_character.get_mana() >= p_character.get_damage():
		var is_done
		if p_character is Monster:
			is_done = p_character.fight(GameManager.all_allies, 0 if not GameManager.selected_character.is_ally_invocated() or not GameManager.selected_character.get_ally().is_cac() else 1)
		else:
			if GameManager.selected_character.is_ally_invocated():
				is_done = p_character.fight(GameManager.all_monsters, GameManager.generated_mobs.find(search_near_target()))
			
		if is_done and not p_character.is_cac():
			timer_projectile = GameManager.create_timer(self, p_character.get_character_name() + " timer_projectile")
			GameManager.load_timer(timer_projectile,0.2,true, _on_timer_projectile_timeout.bind(p_character))
						
func _on_timer_mana_timeout(p_character) -> void:
	if p_character.is_alive():
		p_character.recover_mana()
	else:
		p_character.set_mana(0)
