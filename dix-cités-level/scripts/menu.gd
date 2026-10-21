extends Control

# Liste des 5 ressources de personnages
@export var characters: Array[Character] = []

func _on_button_pressed(p_selected_character: Character) -> void:
	GameManager.selected_character = p_selected_character
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func initialise_characters() -> void:
	var characters_name: Array[String] = ["Rodrigue", "Kim", "Sven", "Maya", "Bastien"]
	var character_classes = {"Barbarian": Barbarian, "Clerc": Clerc, "Wizard":Wizard, "Archer":Archer, "Knight": Knight}
	var type_name: = character_classes.keys() # Récupère les clés du dictionnaire sous forme de tableau
	var type_stats: Array[String] = ["FOR", "DEX", "CON", "INT", "SAG", "CHA"]
	
	# Créer les profils des différents personnages
	for i in characters_name.size():
		characters.append(character_classes[type_name[i]].new(characters_name[i], load("res://images/" + characters_name[i] + ".png"), ""))

	# Affecter les valeurs des stats des personnages
	for i in characters.size():
		for j in characters[i].get_stats().size():
			get_node_or_null("CenterContainer/HBoxContainer/CharacterSlot" + str(i+1) + "/GridContainer/"+type_stats[j]).text = str(characters[i].get_stats()[j])


func setup_character_buttons() -> void:
	# On parcourt nos personnages pour configurer l'interface
	for i in range(characters.size()):
		var char_data = characters[i]
		
		# Création des boutons
		var slot_path = "CenterContainer/HBoxContainer/CharacterSlot" + str(i + 1) + "/Button"
		var button = get_node_or_null(slot_path)
		
		if button:
			button.text = "Choisir " + characters[i].character_name
			# On connecte le clic du bouton en passant l'index ou la donnée du personnage
			button.pressed.connect(_on_button_pressed.bind(char_data))

func _ready() -> void:
	# Générer dynamiquement les boutons en fonction des 5 ressources
	initialise_characters()
	setup_character_buttons()
