extends Node2D

# Cette variable globale survivra au changement de scène
@export var selected_character: Character
@export var generated_mobs: Array[Mob] = []
@export var mob_type = {"Gobelin Archer" : GobelinArcher, "Gobelin Guerrier" : GobelinGuerrier, "Gnoll Guerrier" : Gnoll, "Gobelours Guerrier" : Gobelours}
@export	var characters_name: Array[String] = ["Rodrigue", "Kim", "Sven", "Maya", "Bastien"]
@export	var character_classes = {"Barbarian": Barbarian, "Clerc": Clerc, "Wizard":Wizard, "Archer":Archer, "Knight": Knight}
	
