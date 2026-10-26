class_name PNJ

extends Area2D

var speed: float = 100.0
var velocity
var pos: float
var target
var source
var allies: Array[Character]
var anim_sprite
var timer_fight: Timer
var timer_mana: Timer
var timer_projectile: Timer
var nb_projectiles: int
var projectile: Area2D
var is_fighting: bool

func manage_animation() -> Vector2:
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		anim_sprite.play()
	else:
		anim_sprite.stop()
	return velocity
	
func preload_animation(p_character) -> void:
	GameManager.initialize_animation_auto(anim_sprite, "walkR", p_character.character_name.split(" ")[0] + "_" + p_character.description.split(" ")[1].substr(0, 1), "D", 3)
	GameManager.initialize_animation_auto(anim_sprite, "walkL", p_character.character_name.split(" ")[0]  + "_" + p_character.description.split(" ")[1].substr(0, 1), "G", 3)
	GameManager.initialize_animation_auto(anim_sprite, "fightR", p_character.character_name.split(" ")[0] + "_" + p_character.description.split(" ")[1].substr(0, 1), "FD", 1)
	GameManager.initialize_animation_auto(anim_sprite, "fightL", p_character.character_name.split(" ")[0]  + "_" + p_character.description.split(" ")[1].substr(0, 1), "FG", 1)
	if p_character as Ally:
		GameManager.initialize_animation_auto(anim_sprite, "wait", p_character.character_name.split(" ")[0]  + "_" + p_character.description.split(" ")[1].substr(0, 1), "W", 1)
	if p_character as Monster:
		GameManager.initialize_animation_auto(anim_sprite, "dead", p_character.character_name.split(" ")[0]  + "_" + p_character.description.split(" ")[1].substr(0, 1), "M", 1)
	
func choice_animation(p_character) -> void:
	if velocity.x != 0:
		anim_sprite.animation = "walkR" if velocity.x>0 else "walkL"
		anim_sprite.flip_h = velocity.x < 0
	else:
		if source is Friend:
			anim_sprite.animation = "wait"
	if is_fighting:
		anim_sprite.animation = "fightR" if target.global_position.x <= global_position.x else "fightL"
		anim_sprite.flip_h = target.global_position.x <= global_position.x	 
		
	if not p_character.is_alive():
		if source is Mob:
			anim_sprite.animation = "dead"
		anim_sprite.flip_h = true if target.global_position.x <= global_position.x else false
	
func launch_projectile(p_target,p_character) -> void:
	choice_animation(p_character)
	projectile = Projectile.new()
	projectile.name = "Projectile " + str(nb_projectiles) + " " + str(GameManager.selected_character.character_name)
	projectile.setUp(self, p_target.find_child("PlayerCollision"), self.monster, anim_sprite)
	get_parent().add_child(projectile)
	
func _on_timer_projectile_timeout(p_character) -> void:
	launch_projectile(target, p_character)
	remove_child(timer_projectile)

func _on_timer_fight_timeout(p_character) -> void:
	if p_character.get_mana() >= p_character.get_damage():
		p_character.fight(allies)
		GameManager.player.target=self
	
		if not p_character.is_cac():
			timer_projectile = Timer.new()
			timer_projectile.name = p_character.get_character_name() + " timer_projectile"
			timer_projectile = GameManager.load_timer(timer_projectile,0.5,true, _on_timer_projectile_timeout.bind(p_character))
			add_child(timer_projectile)
			timer_projectile.start()
			nb_projectiles = nb_projectiles + 1
			
func _on_timer_mana_timeout(p_character) -> void:
	p_character.recover_mana()	
