extends Node2D

# Préchargez votre scène de mob 
var mob_scene = preload("res://scenes/noPlayer.tscn") 

var type_name: = GameManager.mob_type.keys() # Récupère les clés du dictionnaire sous forme de tableau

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
	texture.width = 200 if p_character else 120
	texture.height = 25 if p_character else 10
	
	# 3. On l'applique à la barre
	p_bar.texture_progress = texture
	p_bar.min_value = 0
	p_bar.value = 100
	p_bar.max_value = 100  
	p_bar.get_node_or_null("Label").text = str(p_value) + "/" + str(p_valueMax)
	p_bar.get_node_or_null("Label").add_theme_font_size_override("font_size", 14 if p_character else 10)
	p_bar.get_node_or_null("Label").size.x = 200 if p_character else 120
	p_bar.get_node_or_null("Label").size.y = 25 if p_character else 10
	p_bar.get_node_or_null("Label").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_bar.get_node_or_null("Label").vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	# On crée une image de 1x1 pixel remplie de blanc
	var img = Image.create(p_bar.get_node_or_null("Label").size.x, p_bar.get_node_or_null("Label").size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color.BLACK)
	
	# 2. On la transforme en texture et on l'assigne à texture_under
	p_bar.texture_under = ImageTexture.create_from_image(img)
	img.fill(p_color)
	p_bar.texture_progress = ImageTexture.create_from_image(img)
	p_bar.size = Vector2(200.0,100.0)

func managedPanel() -> void:
	var portrait: TextureRect = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer1/TextureRect")
	portrait.texture=GameManager.selected_character.get_portrait()

	# On change la taille (en pixels, ex: 128 par 128)
	portrait.custom_minimum_size = Vector2(92, 92)
	
	# Pour forcer l'image à bien s'adapter à cette taille sans se déformer :
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	var nameP: Label = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer2/Name")
	nameP.text = GameManager.selected_character.get_character_name() + "\n" + GameManager.selected_character.get_description() 
	nameP.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nameP.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	nameP.add_theme_font_size_override("font_size", 14)
	
	var health: TextureProgressBar = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer2/Health")
	create_progressBar(health, Color.LIME_GREEN, GameManager.selected_character.get_health(), GameManager.selected_character.HEALTH_MAX, true)
	
	var mana: TextureProgressBar = get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer2/Mana")
	create_progressBar(mana, Color.ROYAL_BLUE, GameManager.selected_character.get_mana(), GameManager.selected_character.MANA_MAX, true)
	
	var level: Label = get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer3/Niveau")
	level.text = "Level " + str(current_level)
	
	var score: Label = get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer3/Score")
	score.text = str(current_score)
	
	var mobs: VBoxContainer = get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer4")
	
	for i in range(GameManager.generated_mobs.size()):
		var vboxG = VBoxContainer.new()
		vboxG.name = "Mob" + str(i+1)
		vboxG.custom_minimum_size = Vector2(100, 50)
		vboxG.alignment = BoxContainer.ALIGNMENT_END
		
		var hboxM = HBoxContainer.new()
		hboxM.name = "Identity"
		portrait = TextureRect.new()
		portrait.name = "Portrait"
		portrait.custom_minimum_size = Vector2(50, 50)
		portrait.texture=GameManager.generated_mobs[i].monster.get_portrait()
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hboxM.custom_minimum_size = Vector2(100, 50)
		hboxM.alignment = BoxContainer.ALIGNMENT_END
		hboxM.add_child(portrait)
		
		# 1. Création d'une nouvelle instance de HBoxContainer
		var vbox = VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
		vbox.name = "Bar"
		
		# 2. (Optionnel) Configuration de ses propriétés si besoin
		var label = Label.new()
		label.name = "Label"
		label.text = GameManager.generated_mobs[i].monster.get_description() + " " + str(i+1)
		label.add_theme_font_size_override("font_size", 12)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
		vbox.add_child(label)
		
		health = TextureProgressBar.new()
		health.name = "Health"
		label = Label.new()
		label.name = "Label"
		health.add_child(label)
		create_progressBar(health, Color.LIME_GREEN, GameManager.generated_mobs[i].monster.get_health(), GameManager.generated_mobs[i].monster.HEALTH_MAX, false)
		health.size_flags_horizontal = Control.SIZE_SHRINK_END
	
		vbox.add_child(health)
		vbox.alignment = BoxContainer.ALIGNMENT_END
		
		# 3. Ajout du VBoxContainer en tant qu'enfant du VBoxContainer
		hboxM.add_child(vbox)
		vboxG.add_child(hboxM)
		mobs.add_child(vboxG)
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
	for i in range(1):
		var nb_random = randi_range(0, 0)
		var mob_random = type_name[nb_random]
		
		monster = GameManager.mob_type[mob_random].new(mob_random.split(" ")[0] + " " + str(i+1), load("res://assets/images/" + mob_random + ".png"), mob_random)

		# Instanciation de la scène
		var new_mob = mob_scene.instantiate() as Mob
		new_mob.name = "NoPlayer" + str(i+1)
		
		# Configuration des données AVANT d'entrer dans l'arbre (évite les bugs dans _ready)
		GameManager.all_monsters.append(monster)
		new_mob.setUp(monster, 200.0 + ((i-1) * 100.0))
		
		# Créer le nœud CollisionShape2D
		var collision_node = new_mob.find_child("CollisionShape2D")
		collision_node.name =  "NoPlayer" + str(i+1) + "Collision"
		
		# Créer la ressource de forme (ex: un rectangle)
		var collision_shape = CapsuleShape2D.new()
		collision_shape.radius = 60.0 
		collision_shape.height = 150.0 
		
		# Assigner la forme au nœud de collision
		collision_node.shape = collision_shape
			
		# Ajout du mob à la scène game pour qu'il s'affiche et s'active (_ready s'exécute ici)
		# On cherche le conteneur de la scène de jeu via son groupe
		var game_node = get_tree().get_first_node_in_group("Game")
		if game_node:
			game_node.add_child(new_mob)
		
		# Ajout au tableau
		GameManager.generated_mobs.append(new_mob)
		
func update_health(p_bar: TextureProgressBar, p_value: int, p_valueMax: int) -> void:
	p_bar.value = p_value/float(p_valueMax)*100
	
	# On crée une image de 1x1 pixel remplie de blanc
	var img = Image.create(p_bar.get_node_or_null("Label").size.x, p_bar.get_node_or_null("Label").size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color.INDIAN_RED)
	p_bar.texture_progress = p_bar.texture_progress if p_bar.value >= 25 else ImageTexture.create_from_image(img)
	p_bar.get_node_or_null("Label").text = str(p_value) + "/" + str(p_valueMax)
		
func update_mana(p_bar: TextureProgressBar, p_value: int, p_valueMax: int) -> void:
	p_bar.value = p_value/float(p_valueMax)*100
	p_bar.get_node_or_null("Label").text = str(p_value) + "/" + str(p_valueMax)


func _ready():
	# Géénrer les mobs
	generated_Mobs()
	
	# Gestion du panneau des métadonnés
	managedPanel()
	
	print_tree_pretty()
	
	
func _process(_delta):
	# Mise à jour de la barre de vie du personnage
	var game_node = get_tree().get_first_node_in_group("Game")
	var health: TextureProgressBar = game_node.get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer2/Health")
	
	if health.value > 0:
		update_health(health, GameManager.selected_character.get_health(), GameManager.selected_character.HEALTH_MAX) # Remplacer 1 par les PV du personnage
	
	var mana: TextureProgressBar = game_node.get_node_or_null("Control/MarginContainer/HBoxContainer/HBoxContainer/VBoxContainer2/Mana")
		
	if mana.value >= 0:
		update_mana(mana, GameManager.selected_character.get_mana(), GameManager.selected_character.MANA_MAX)
		
	# Mise à jour des barres des Mobs
	for i in range(GameManager.generated_mobs.size()):
		health = game_node.get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer4/Mob" + str(i+1) + "/Identity/Bar/Health")
		update_health(health, GameManager.generated_mobs[i].monster.get_health(), GameManager.generated_mobs[i].monster.HEALTH_MAX)
		
	# Relancer une partie
