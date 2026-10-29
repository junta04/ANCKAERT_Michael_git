extends Node2D

# Cette variable globale survivra au changement de scène
var selected_character: Character = null
var player = null
var friend= null
var all_monsters: Array[Character] = []
var all_allies: Array[Character] = []
var generated_mobs: Array[Mob] = []
var mob_type = {"Gobelin Archer" : GobelinArcher, "Gobelin Guerrier" : GobelinGuerrier, "Gnoll Guerrier" : Gnoll, "Gobelours Guerrier" : Gobelours}
var ally_type = {"Invoker" : Invoker, "Paladin" : Paladin, "Warrior" : Warrior}
var characters_name: Array[String] = ["Rodrigue", "Kim", "Sven", "Maya", "Bastien"]
var character_classes = {"Barbarian": Barbarian, "Clerc": Clerc, "Wizard":Wizard, "Archer":Archer, "Knight": Knight}
var i: int

				
func alert(message: String) -> void:
	var dialogue = AcceptDialog.new()
	dialogue.title = "Alerte !"
	dialogue.dialog_text = message
	get_tree().current_scene.add_child(dialogue)
	dialogue.popup_centered()
	dialogue.confirmed.connect(func(): dialogue.queue_free())
