extends Node2D

# Préchargez votre scène de mob 
var mob_scene = preload("res://scenes/noPlayer.tscn")
@onready var game_node = get_tree().get_first_node_in_group("Game")
@onready var infos_ally = %MarginContainer2

var monster: Monster
var current_score: int = 0
var current_level: int = 1

var width: int = 200
var height: int = 10
var red: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var green: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var black: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var blue: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var yellow: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var white: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)

func create_progressBar(p_bar: TextureProgressBar, p_color: Image, p_value: int, p_valueMax: int, p_character: bool) -> void:
	p_bar.min_value = 0
	p_bar.value = p_value/float(p_valueMax)
	p_bar.max_value = 100  
	
	p_bar.get_node_or_null("Label").text = str(p_value) + "/" + str(p_valueMax)

	# On la transforme en texture et on l'assigne à texture_under
	p_bar.texture_under = ImageTexture.create_from_image(black)
	p_bar.texture_progress = ImageTexture.create_from_image(p_color)


func add_Infos(p_character: Character, p_path_portrait: TextureRect, p_path_nameP, p_path_health, p_path_mana) -> void:
	var portrait: TextureRect = p_path_portrait
	portrait.texture=p_character.get_portrait()
	
	var nameP: Label = p_path_nameP
	nameP.text = p_character.get_character_name() + " - " + p_character.get_description() 
	
	var health: TextureProgressBar = p_path_health
	create_progressBar(health, green, p_character.get_health(), p_character.HEALTH_MAX, true)
	
	var mana: TextureProgressBar = p_path_mana
	create_progressBar(mana, blue, p_character.get_mana(), p_character.MANA_MAX, true)
	

func managedPanel() -> void:
	add_Infos(GameManager.selected_character, %HeroHBoxContainer/TextureRect, %HeroHBoxContainer/VBoxContainer2/Name, %HeroHBoxContainer/VBoxContainer2/Health, %HeroHBoxContainer/VBoxContainer2/Mana) 
	add_Infos(GameManager.selected_character.get_ally(), %AllyHBoxContainer/TextureRect, %AllyHBoxContainer/VBoxContainer2/Name, %AllyHBoxContainer/VBoxContainer2/Health, %AllyHBoxContainer/VBoxContainer2/Mana)
	
	var level: Label = %Niveau
	level.text = "Level " + str(current_level)
	
	var score: Label = %Score
	score.text = str(current_score)
	
	var mobs: VBoxContainer = %VBoxContainer4
	
	for i in range(GameManager.generated_mobs.size()):
		var vboxG = VBoxContainer.new()
		vboxG.name = "Mob" + str(i+1)
		vboxG.custom_minimum_size = Vector2(100, 50)
		vboxG.alignment = BoxContainer.ALIGNMENT_END
		
		var portrait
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
		
		# Création d'une nouvelle instance de HBoxContainer
		var vbox = VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
		vbox.name = "Bar"
		
		# Configuration de ses propriétés si besoin
		var label = Label.new()
		label.name = "Label"
		label.text = GameManager.generated_mobs[i].monster.get_description() + " " + str(i+1)
		label.add_theme_font_size_override("font_size", 12)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
		vbox.add_child(label)
		
		var health = TextureProgressBar.new()
		health.name = "Health"
		label = Label.new()
		label.name = "Label"
		health.add_child(label)
		create_progressBar(health, green, GameManager.generated_mobs[i].monster.get_health(), GameManager.generated_mobs[i].monster.HEALTH_MAX, false)
		health.size_flags_horizontal = Control.SIZE_SHRINK_END
	
		vbox.add_child(health)
		vbox.alignment = BoxContainer.ALIGNMENT_END
		
		var mana = TextureProgressBar.new()
		mana.name = "Mana"
		label = Label.new()
		label.name = "Label"
		mana.add_child(label)
		create_progressBar(mana, blue, GameManager.generated_mobs[i].monster.get_mana(), GameManager.generated_mobs[i].monster.MANA_MAX, false)
		mana.size_flags_horizontal = Control.SIZE_SHRINK_END
	
		vbox.add_child(mana)
		
		# Ajout du VBoxContainer en tant qu'enfant du VBoxContainer
		hboxM.add_child(vbox)
		vboxG.add_child(hboxM)
		mobs.add_child(vboxG)
		mobs.add_theme_constant_override("separation", 10)
	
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
		GameManager.i = i
		
		# Instanciation de la scène
		var new_mob = Mob.new()
			
		# Ajout au tableau
		GameManager.generated_mobs.append(new_mob)
		add_child(new_mob)
		

func update_bar(p_bar: TextureProgressBar, p_value: int, p_valueMAX: int, p_limite: bool) -> void:
	if p_bar.value >= 0:
		p_bar.value = p_value/float(p_valueMAX)*100
		p_bar.get_node_or_null("Label").text = str(p_value) + "/" + str(p_valueMAX)
		if p_limite:
			p_bar.texture_progress = ImageTexture.create_from_image(green if p_bar.value >= 50 else yellow if p_bar.value >= 25 else red)
		else:
			p_bar.texture_progress = ImageTexture.create_from_image(blue if p_bar.value < 100  else white)

func create_color() -> void:
	red.fill(Color.RED)
	green.fill(Color.LIME_GREEN)
	black.fill(Color.BLACK)
	blue.fill(Color.DODGER_BLUE)
	yellow.fill(Color.YELLOW)
	white.fill(Color.WHITE_SMOKE)
	red.resize(width, height)
	green.resize(width, height)
	blue.resize(width, height)
	yellow.resize(width, height)
	black.resize(width, height)
	white.resize(width, height)

func _ready():
	# On crée une image de 1x1 pixel remplie de blanc
	create_color()
	
	# Géénrer les mobs
	generated_Mobs()
	
	# Gestion du panneau des métadonnés
	managedPanel()
	
	infos_ally.hide()
	
	#print_tree_pretty()
	
func _process(_delta):
	# Mise à jour des barres du héros
	var health_hero: TextureProgressBar = %HeroHBoxContainer/VBoxContainer2/Health
	update_bar(health_hero, GameManager.selected_character.get_health(), GameManager.selected_character.HEALTH_MAX, true)

	var mana_hero: TextureProgressBar = %HeroHBoxContainer/VBoxContainer2/Mana
	update_bar(mana_hero, GameManager.selected_character.get_mana(), GameManager.selected_character.MANA_MAX, false)

	# Mise à jour des barres de l'allié
	var health_ally: TextureProgressBar = %AllyHBoxContainer/VBoxContainer2/Health
	update_bar(health_ally, GameManager.selected_character.get_ally().get_health(), GameManager.selected_character.get_ally().HEALTH_MAX, true)

	var mana_ally: TextureProgressBar = %AllyHBoxContainer/VBoxContainer2/Mana
	update_bar(mana_ally, GameManager.selected_character.get_ally().get_mana(), GameManager.selected_character.get_ally().MANA_MAX, false)

	# Mise à jour des barres des Mobs
	var bar: TextureProgressBar
	for i in range(GameManager.generated_mobs.size()):
		bar = game_node.get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer4/Mob" + str(i+1) + "/Identity/Bar/Health")
		update_bar(bar, GameManager.generated_mobs[i].monster.get_health(), GameManager.generated_mobs[i].monster.HEALTH_MAX, true)
		bar = game_node.get_node_or_null("Control/MarginContainer/HBoxContainer/VBoxContainer4/Mob" + str(i+1) + "/Identity/Bar/Mana")
		update_bar(bar, GameManager.generated_mobs[i].monster.get_mana(), GameManager.generated_mobs[i].monster.MANA_MAX, false)
	
	# Vérifier l'affichage de l'allié
	if GameManager.selected_character.is_ally_invocated():
		infos_ally.show()
	else:
		infos_ally.hide()
	
	# Relancer une partie
	
