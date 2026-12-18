extends Control

@onready var sfx_sound: AudioStreamPlayer = $AudioStreamPlayer

# Liste des 5 ressources de personnages
var characters: Array[Character] = []

# Méthode qui gère la sélection du personnage
func _on_button_pressed(p_selected_character: Character) -> void:
	var name_player: LineEdit = %Name
	GameManager.selected_character = p_selected_character
	if name_player.text == "":
		GameManager.player_name = name_player.placeholder_text
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	queue_free()

# Méthode qui gère la saisie du pseudo du joueur
func _on_line_edit_text_changed(new_text: String) -> void:
	GameManager.player_name = new_text

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

# Méthode qui initialise les fiches de présentation des personnages
func initialise_characters() -> void:
	var type_name: = GameManager.character_classes.keys() # Récupère les clés du dictionnaire sous forme de tableau
	var type_stats: Array[String] = ["FOR", "DEX", "CON", "INT", "SAG", "CHA"]
	
	# Créer les profils des différents personnages
	for i in GameManager.characters_name.size():
		characters.append(GameManager.character_classes[type_name[i]].new(GameManager.characters_name[i], load("res://assets/images/characters/" + GameManager.characters_name[i] + ".png"), type_name[i]))
		
	# Affecter les valeurs des stats des personnages
	for i in characters.size():
		for j in characters[i].get_stats().size():
			get_node_or_null("CenterContainer/HBoxContainer/MarginContainer" + str(i+1) + "/CharacterSlot" + str(i+1) + "/MarginContainer/GridContainer/"+type_stats[j]).text = str(characters[i].get_stats()[j])

# Méthode qui installe le bouton de sélection de chaque personnage
func setup_character_buttons() -> void:
	# On parcourt nos personnages pour configurer l'interface
	for i in range(characters.size()):
		var char_data = characters[i]
		
		# Création des boutons
		var slot_path = "CenterContainer/HBoxContainer/MarginContainer" + str(i + 1) + "/CharacterSlot" + str(i + 1) + "/Button"
		var button = get_node_or_null(slot_path)
		
		if button:
			button.text = "Choisir"
			# On connecte le clic du bouton en passant l'index ou la donnée du personnage
			button.pressed.connect(_on_button_pressed.bind(char_data))

# Méthode qui initialise le panneau d'affichage du Menu
func _ready() -> void:
	# Générer dynamiquement les boutons en fonction des 5 ressources
	initialise_characters()
	setup_character_buttons()
	sfx_sound.stream = preload("res://assets/sounds/choice.mp3")
	sfx_sound.play()
