class_name  Competitor

extends Area2D

var nb_projectiles

func launch_projectile(p_source: Competitor, p_target: Competitor, p_anime_sprite: AnimatedSprite2D, p_name_target: String, p_type_source: Character) -> void:
	p_source.choice_animation(p_type_source)
	var projectile = Projectile.new()
	projectile.name = "Projectile " + str(nb_projectiles) + " " + str(p_name_target)
	projectile.setUp(p_source, p_target.find_child(p_target.name + "Collision", true, false),p_type_source, p_anime_sprite)
	get_parent().add_child(projectile)
	nb_projectiles = nb_projectiles + 1
