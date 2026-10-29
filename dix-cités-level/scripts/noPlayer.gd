class_name PNJ

extends Competitor

var pos: float
var	screen_size
var source
var timer_fight: Timer
var timer_mana: Timer
var flag: bool
var is_done: bool

func search_near_target() -> PNJ:
	var near_target=GameManager.player.target
	var distance = global_position.distance_to(Vector2(0, 0))
	
	for mob in GameManager.generated_mobs:
		if mob.type.is_alive() and global_position.distance_to(mob.global_position)<distance:
			near_target=mob
	return near_target

func _on_timer_fight_timeout(p_character:Character = null) -> void:
	if p_character.is_alive():
		if p_character is Monster:
			is_done = p_character.fight(GameManager.all_allies, 0 if not GameManager.selected_character.is_ally_invocated() or not GameManager.selected_character.get_ally().is_cac() else 1)
		else:
			if GameManager.selected_character.is_ally_invocated():
				is_done = p_character.fight(GameManager.all_monsters, GameManager.generated_mobs.find(search_near_target()))
	
						
func _on_timer_mana_timeout(p_character) -> void:
	if p_character.is_alive():
		p_character.recover_mana()
	else:
		p_character.set_mana(0)
