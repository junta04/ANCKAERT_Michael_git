extends Node2D

# Préchargez votre scène de mob 
var mob_scene = preload("res://scenes/noPlayer.tscn") 
var mob_type: Array[String] = ["Archer", "Guerrier", "Archer", "Guerrier", "Archer"]

var monster
var current_score: int = 0
var current_level: int = 1

func create_progressBar(p_bar: TextureProgressBar, p_color: Color, p_value: int, p_valueMax: int, p_character: bool) -> void:
	# 1. On crée le gradient
	var gradient = Gradient.new()
	gradient.colors = PackedColorArray([p_color, p_color]) # Une seule couleur sur tout le gradient
	
	# 2. On crée la texture de gradient
	var texture = GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 200 if p_character else 100
	texture.height = 25 if p_character else 15
	
	# 3. On l'applique à la barre
	p_bar.texture_progress = texture
	p_bar.min_value = 0
	p_bar.value = p_value/float(p_valueMax)*100
	p_bar.max_value = 100
	p_bar.get_node_or_null("Label").text = str(p_value)
	p_bar.get_node_or_null("Label").text += "/" + str(p_valueMax)
	p_bar.get_node_or_null("Label").add_theme_font_size_override("font_size", 14 if p_character else 10)
	p_bar.get_node_or_null("Label").size.x = 200 if p_character else 100
	p_bar.get_node_or_null("Label").size.y = 25 if p_character else 15
	p_bar.get_node_or_null("Label").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_bar.tint_under = Color.WHITE_SMOKE
	p_bar.tint_progress = p_color if p_bar.value >= 25 else Color.BROWN
	p_bar.size = Vector2(200.0,100.0)


func managedPanel() -> void:
	var portrait: TextureRect = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer1/TextureRect")
	portrait.texture=GameManager.selected_character.get_portrait()

	# On change la taille (en pixels, ex: 128 par 128)
	portrait.custom_minimum_size = Vector2(92, 92)
	
	# Pour forcer l'image à bien s'adapter à cette taille sans se déformer :
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	var nameP: Label = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer1/Label")
	nameP.text = GameManager.selected_character.get_character_name()
	nameP.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nameP.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nameP.add_theme_font_size_override("font_size", 14)
	
	var health: TextureProgressBar = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer2/Health")
	create_progressBar(health, Color.LIME_GREEN, GameManager.selected_character.get_health(), GameManager.selected_character.healthMax, true)
	
	var mana: TextureProgressBar = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer2/Mana")
	create_progressBar(mana, Color.ROYAL_BLUE, GameManager.selected_character.get_mana(), GameManager.selected_character.manaMax, true)
	
	var level: Label = get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer3/Niveau")
	level.text = "Level " + str(current_level)
	
	var score: Label = get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer3/Score")
	score.text = str(current_score)
	
	var mobs: VBoxContainer = get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer4")
	
	for i in range(GameManager.generated_mobs.size()):
		# 1. Création d'une nouvelle instance de HBoxContainer
		var vbox = VBoxContainer.new()
	
		# 2. (Optionnel) Configuration de ses propriétés si besoin
		vbox.name = "Mob" + str(i+1)
		vbox.custom_minimum_size = Vector2(50, 20)
		
		var label = Label.new()
		label.name = "Label"
		label.text = GameManager.generated_mobs[i].monster.get_character_name() + " " + GameManager.generated_mobs[i].monster.get_bio() + " " + str(i+1)
		label.add_theme_font_size_override("font_size", 12)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
		vbox.add_child(label)
		
		health = TextureProgressBar.new()
		health.name = "Health"
		label = Label.new()
		label.name = "Label"
		health.add_child(label)
		create_progressBar(health, Color.LIME_GREEN, GameManager.generated_mobs[i].monster.get_health(), GameManager.generated_mobs[i].monster.healthMax, false)
		health.size_flags_horizontal = Control.SIZE_SHRINK_END
	
		vbox.add_child(health)
		vbox.alignment = BoxContainer.ALIGNMENT_END
		
		# 3. Ajout du VBoxContainer en tant qu'enfant du VBoxContainer
		mobs.add_child(vbox)
		mobs.add_theme_constant_override("separation", 15)
	
	# Pour harmoniser l'espacement des composants
	var hbox: HBoxContainer = get_node_or_null("Control/MarginContainer/HBoxContainer")
	for child in hbox.get_children():
		if child.get_index() == 0:
			child.alignment = BoxContainer.ALIGNMENT_BEGIN
		if child.get_index() == 2:
			child.alignment = BoxContainer.ALIGNMENT_END
			
		child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		child.size.x = get_window().size.x / float(hbox.get_child_count())
	
	hbox.get_parent().size.x = get_window().size.x
	
	
func generated_Mobs() -> void:
	for i in range(5):
		monster = Gobelin.new("Gobelin", null, mob_type[i])
		
		# 1. Instanciation de la scène
		var new_mob = mob_scene.instantiate() as Mob
		
		# 2. Configuration des données AVANT d'entrer dans l'arbre (évite les bugs dans _ready)
		new_mob.setUp(monster, 200.0 + ((i-1) * 100.0))
		
		# 3. Ajout du mob à la scène game pour qu'il s'affiche et s'active (_ready s'exécute ici)
		# On cherche le conteneur de la scène de jeu via son groupe
		var game_node = get_tree().get_first_node_in_group("Game")
		if game_node:
			game_node.add_child(new_mob)
		
		# 4. Ajout au tableau
		GameManager.generated_mobs.append(new_mob)
		
func _ready():
	# Géénrer les mobs
	generated_Mobs()
	
	# Gestion du panneau des métadonnés
	managedPanel()
	
	#print_tree_pretty()
