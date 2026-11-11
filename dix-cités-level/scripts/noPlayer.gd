class_name PNJ

extends Competitor

var pos: float
var	screen_size
var source
var timer_fight: Timer
var timer_power: Timer
var timer_mana: Timer
var is_already_dead: bool
var is_already_burned: bool
var is_already_freezed: bool
var is_already_electrocuted: bool
var is_done: bool

func search_near_target(p_source_target: Competitor, _people: Array) -> Competitor:
	var near_target = p_source_target
	var distance = global_position.distance_to(p_source_target.global_position)
	
	for character in _people:
		if character.type.is_alive() and global_position.distance_to(character.global_position)<distance:
			if GameManager.player.type.is_ally_invocated():
				near_target=character
	return near_target

func _on_timer_fight_timeout() -> void:
	if self.type.is_alive():
		var targets: Array = []
		var allies: Array = []
		var current_target
		if self is Friend:
			targets = GameManager.all_monsters
			allies = GameManager.all_allies
			current_target = GameManager.generated_mobs.find(search_near_target(target, GameManager.generated_mobs))
		else:
			targets = GameManager.all_allies
			allies = GameManager.all_monsters
			current_target = GameManager.generated_no_mobs.find(search_near_target(target, GameManager.generated_no_mobs))
		if self.type.get_mana() >= int(self.type.MANA_MAX/2.0):
			self.type.trigger_power(targets, current_target, allies)
		else:
			if self.type is Monster:
				is_done = self.type.fight(targets, current_target, allies)
			else:
				if GameManager.selected_character.is_ally_invocated():
					is_done = self.type.fight(targets, current_target, allies)
			
func _on_timer_mana_timeout() -> void:
	if self.type.is_alive():
		self.type.recover_mana()
	else:
		self.type.set_mana(0)
