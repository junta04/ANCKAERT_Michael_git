extends Node

# Préchargez votre scène de mob 
@onready var game_node = get_tree().get_first_node_in_group("Game")
@onready var infos_ally = %MarginContainer2
@onready var lines_container: VBoxContainer = %LinesContainer
@onready var sfx_sound: AudioStreamPlayer = %AudioStreamPlayer
@onready var help: CanvasItem = %Help
@onready var party: Node = %Party

const WIDTHMAX: int = 1920
const HEIGHTMAX: int = 1080

var width: int = 200
var height: int = 20
var size_font: int = 12
var red: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var green: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var black: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var blue: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var yellow: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
var white: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)

var is_scores_already_saved: bool = false
var is_help_showed: bool = false
var is_reloading: bool = false
var current_states
var states_enabled
var states: Array = ["Normal", "Gelé", "Brûlé", "Electrocuté", "Protégé", "Affaibli", "Soigné", "Mort"]
var state
var path_logos

# Méthode qui crée une barre de progression
func create_progressBar(p_bar: TextureProgressBar, p_color: Image, p_value: int, p_valueMax: int) -> void:
	p_bar.min_value = 0
	p_bar.value = p_value/float(p_valueMax)
	p_bar.max_value = 100 
	
	p_bar.custom_minimum_size = Vector2(width,height)
	p_bar.custom_maximum_size = Vector2(width,height)
	p_bar.size_flags_horizontal = Control.SIZE_FILL
	p_bar.size_flags_vertical = Control.SIZE_FILL
	
	p_bar.get_node_or_null("Label").text = str(p_value) + "/" + str(p_valueMax)
	p_bar.get_node_or_null("Label").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_bar.get_node_or_null("Label").set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p_bar.get_node_or_null("Label").add_theme_font_size_override("font_size", size_font)

	# On la transforme en texture et on l'assigne à texture_under
	p_bar.texture_under = ImageTexture.create_from_image(black)
	p_bar.texture_progress = ImageTexture.create_from_image(p_color)

# Méthode qui ajoute les infos d'un personnage dans la HUD
func add_Infos(p_character: Character, p_path_portrait: TextureRect, p_path_nameP, p_path_health, p_path_mana) -> void:
	var portrait: TextureRect = p_path_portrait
	portrait.texture=p_character.get_portrait()
	
	var nameP: Label = p_path_nameP
	nameP.text = p_character.get_character_name() + " - " + p_character.get_description()
	
	var health: TextureProgressBar = p_path_health
	create_progressBar(health, green, p_character.get_health(), p_character.HEALTH_MAX)
	
	var mana: TextureProgressBar = p_path_mana
	create_progressBar(mana, blue, p_character.get_mana(), p_character.MANA_MAX)
	
# Méthode qui gère le panneau principal
func managed_panel() -> void:
	add_Infos(GameManager.selected_character, %HeroHBoxContainer/MarginContainer/Portrait, %HeroHBoxContainer/VBoxContainer2/Name, %HeroHBoxContainer/VBoxContainer2/Health, %HeroHBoxContainer/VBoxContainer2/Mana) 
	add_Infos(GameManager.selected_character.get_ally(), %AllyHBoxContainer/MarginContainer/Portrait, %AllyHBoxContainer/VBoxContainer2/Name, %AllyHBoxContainer/VBoxContainer2/Health, %AllyHBoxContainer/VBoxContainer2/Mana)
	
	var level: Label = %Niveau
	level.text = "Level " + str(GameManager.current_level + 1)
	
	var score: Label = %Score
	score.text = str(GameManager.current_score)
	
	var mobs: VBoxContainer = %VBoxContainer4
	
	for i in range(GameManager.generated_mobs.size()):
		var container: MarginContainer = MarginContainer.new()
		container.name = "Container Mob" + str(i+1)
		container.custom_minimum_size = Vector2(WIDTHMAX/3.0, 70)
		container.add_theme_constant_override("margin_left", 20)
		container.add_theme_constant_override("margin_top", 20)
		container.add_theme_constant_override("margin_right", 20)
		container.add_theme_constant_override("margin_bottom", 0)
		
		var vboxG = VBoxContainer.new()
		vboxG.name = "Mob" + str(i+1)
		vboxG.custom_minimum_size = Vector2(WIDTHMAX/3.0, 70)
		vboxG.size_flags_horizontal=Control.SIZE_FILL
		vboxG.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		vboxG.alignment = BoxContainer.ALIGNMENT_BEGIN
		
		var portrait = TextureRect.new()
		var hboxM = HBoxContainer.new()
		hboxM.name = "Identity"
		portrait.name = "Portrait"
		portrait.custom_minimum_size = Vector2(120, 0)
		portrait.custom_maximum_size = Vector2(120, -1)
		portrait.texture=GameManager.generated_mobs[i].type.get_portrait()
		portrait.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		portrait.expand_mode = TextureRect.SIZE_EXPAND_FILL
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		hboxM.custom_minimum_size = Vector2(WIDTHMAX/3.0, 70)
		hboxM.alignment = BoxContainer.ALIGNMENT_END
		hboxM.add_child(portrait)
			
		var vbox = VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
		vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		vbox.name = "Bar"
		
		var label = Label.new()
		label.name = "Label"
		label.text = GameManager.generated_mobs[i].type.get_description() + " " + str(i+1)
		label.add_theme_font_size_override("font_size", size_font)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_x", 2)
		label.add_theme_constant_override("shadow_offset_y", 2)
	
		vbox.add_child(label)
		
		var health = TextureProgressBar.new()
		health.name = "Health"
		label = Label.new()
		label.name = "Label"
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_x", 2)
		label.add_theme_constant_override("shadow_offset_y", 2)
		health.add_child(label)
		create_progressBar(health, green, GameManager.generated_mobs[i].type.get_health(), GameManager.generated_mobs[i].type.HEALTH_MAX)
	
		vbox.add_child(health)
		
		var mana = TextureProgressBar.new()
		mana.name = "Mana"
		label = Label.new()
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_x", 2)
		label.add_theme_constant_override("shadow_offset_y", 2)
		label.name = "Label"
		mana.add_child(label)
		create_progressBar(mana, blue, GameManager.generated_mobs[i].type.get_mana(), GameManager.generated_mobs[i].type.MANA_MAX)
	
		vbox.add_child(mana)
		
		# Ajouter les états
		var h_states = HBoxContainer.new()
		h_states.alignment = BoxContainer.ALIGNMENT_CENTER
		h_states.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h_states.custom_minimum_size = Vector2(width, 30)
		h_states.name = "States"
				
		vbox.add_child(h_states)
		
		# Ajout du VBoxContainer en tant qu'enfant du VBoxContainer
		hboxM.add_child(vbox)
		vboxG.add_child(hboxM)
		vboxG.z_index=100
		container.add_child(vboxG)
		mobs.add_child(container)
		
		var background = %ColorRect
		background.texture = load("res://assets/images/background/background_game" + str(randi_range(1, 4)) + ".png")

# Méthode qui génère les mobs à afficher par niveau
func generated_mobs() -> void:	
	GameManager.generated_mobs.clear()
	GameManager.all_monsters.clear()
	GameManager.i = 1
	var nb_mob = GameManager.current_level % 8 + 1
	for i in range(nb_mob):
		# Instanciation de la scène
		var new_mob = Mob.new()
		new_mob.name = "NoPlayer" + str(GameManager.i)	
		# Ajout au tableau
		GameManager.generated_mobs.append(new_mob)
		var nb_random = randi_range(0, 3)
		var mob_random = GameManager.type_name[nb_random]
		GameManager.type_monster = GameManager.mob_type[mob_random].new(mob_random.split(" ")[0] + " " + str(GameManager.i), load("res://assets/images/characters/" + mob_random + ".png"), mob_random)
		GameManager.type_monster.set_damage(GameManager.type_monster.get_damage() * (GameManager.current_level+1))
		GameManager.type_monster.HEALTH_MAX += 15 * GameManager.current_level + 1
		GameManager.type_monster.set_health(GameManager.type_monster.HEALTH_MAX)
		GameManager.type_monster.MANA_MAX += 15 * GameManager.current_level + 1
		GameManager.all_monsters.append(GameManager.type_monster)
		new_mob.type = GameManager.type_monster
		get_node_or_null("Party").add_child(new_mob)
		GameManager.i += 1
	GameManager.player.target = GameManager.generated_mobs[0]

# Méthode qui permet de générer l'allié du personnage
func generated_friend() -> void:
	GameManager.friend = Friend.new()
	GameManager.friend.name = "NoPlayer" + str(GameManager.i)
	GameManager.friend.type = GameManager.selected_character.get_ally()
	GameManager.friend.type.set_damage(GameManager.friend.type.get_damage() * GameManager.current_level)
	GameManager.friend.type.HEALTH_MAX += 10 * GameManager.current_level
	GameManager.friend.type.MANA_MAX += 10 * GameManager.current_level
	get_node_or_null("Party").add_child(GameManager.friend)
	
# Méthode qui met à jour une barre de progression
func update_bar(p_bar: TextureProgressBar, p_value: int, p_valueMAX: int, p_limite: bool) -> void:
	if p_bar.value >= 0:
		p_bar.value = p_value/float(p_valueMAX)*100
		p_bar.get_node_or_null("Label").text = str(p_value) + "/" + str(p_valueMAX) if p_value < p_valueMAX or p_limite else " MAX "
		if p_limite:
			p_bar.texture_progress = ImageTexture.create_from_image(green if p_bar.value >= 50 else yellow if p_bar.value >= 25 else red)
		else:
			p_bar.texture_progress = ImageTexture.create_from_image(blue if p_bar.value < 100  else white)
			p_bar.get_node_or_null("Label").add_theme_color_override("font_color", Color("#ff0000") if p_value == p_valueMAX else Color.WHITE)

# Méthode qui met à jour les infos d'un personnage
func update_Infos(p_character: Character, p_path_nameP) -> void:
	var nameP: Label = p_path_nameP
	nameP.text = p_character.get_character_name() + " - " + p_character.get_description()		

# Méthode qui met à jour les états d'un personnage
func update_states(p_h_states, p_character) -> void:
	current_states = p_character.get_states()
	states_enabled = p_character.states_enabled
	
	for child in p_h_states.get_children():
		child.queue_free()
		
	if not current_states[states_enabled.normal]:
		path_logos = "res://assets/images/logos/"
		if not current_states[states_enabled.dead]:
			if current_states[states_enabled.freezed]:
				p_h_states.add_child(create_logo(path_logos + "freeze.png", "Freeze"))
			if current_states[states_enabled.burned]:
				p_h_states.add_child(create_logo(path_logos + "burn.png", "Burn"))
			if current_states[states_enabled.electrocuted]:
				p_h_states.add_child(create_logo(path_logos + "volt.png", "Volt"))
			if current_states[states_enabled.protected]:
				p_h_states.add_child(create_logo(path_logos + "protect.png", "Protect"))
			if current_states[states_enabled.healed]:
				p_h_states.add_child(create_logo(path_logos + "heal.png", "Heal"))
			if current_states[states_enabled.weakened]:
				p_h_states.add_child(create_logo(path_logos + "weak.png", "Weak"))
		else:
			p_h_states.add_child(create_logo(path_logos + "dead.png", "Dead"))

# Méthode qui crée un portrait de personnage
func create_logo(_path, p_name) -> TextureRect:
	var logo = TextureRect.new()
	logo.name = p_name
	logo.custom_minimum_size = Vector2(30,30)
	logo.texture = load(_path)
	logo.expand_mode = TextureRect.SIZE_EXPAND_FILL
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	logo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return logo

# Méthode qui paramètre les couleurs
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

# Méthode qui permet de lancer un nouveau niveau
func launch_new_level() -> void:
	sfx_sound.stream = preload("res://assets/sounds/new_level.mp3")
	sfx_sound.play()
	
	GameManager.current_level += 1
	
	GameManager.player.type.set_health(GameManager.selected_character.get_health() + 10 * GameManager.current_level + 1)
	GameManager.player.type.HEALTH_MAX += 10 * GameManager.current_level + 1
		
	GameManager.player.type.set_mana(GameManager.selected_character.get_mana() + 10 * GameManager.current_level + 1)
	GameManager.player.type.MANA_MAX += 10 * GameManager.current_level + 1
	
	GameManager.player.type.set_damage(GameManager.player.type.get_damage() * (GameManager.current_level+1))
	
	# Générer les mobs
	generated_mobs()
	
	# Générer l'allié
	generated_friend()
	
	# Gestion du panneau des métadonnés
	managed_panel()
	
# Méthode qui permet de calculer les XP d'un niveau
func calculate_xp():
	# XP pour les monstres tués
	for monster in GameManager.all_monsters:
		GameManager.current_score += monster.get_xp() * (GameManager.current_level + 1)
		
	# XP pour l'état de l'allié
	GameManager.current_score += int(100 * (GameManager.current_level + 1) * GameManager.friend.type.get_health()/GameManager.friend.type.HEALTH_MAX)
	GameManager.current_score += int(100 * (GameManager.current_level + 1) * GameManager.friend.type.get_mana()/GameManager.friend.type.MANA_MAX)
	
	# XP pour l'état du joueur
	GameManager.current_score += int(150 * (GameManager.current_level + 1) * GameManager.player.type.get_health()/GameManager.player.type.HEALTH_MAX)
	GameManager.current_score += int(150 * (GameManager.current_level + 1) * GameManager.player.type.get_mana()/GameManager.player.type.MANA_MAX)

# Méthode qui permet de convertir le fichier en un tableau exploitable
func parser_text_in_scores(content_text: String) -> Array:
	var list_scores = []
	
	# 1. Découper le grand String en un tableau de lignes
	var lines = content_text.split("\n")
	
	# 2. Parcourir chaque ligne
	for line in lines:
		# Nettoyer les espaces superflus ou les retours chariot cachés (\r)
		var line_pure = line.strip_edges()
		
		# Ignorer les lignes vides
		if line_pure.is_empty():
			continue
			
		# 3. Découper la ligne à chaque point-virgule ";"
		var elements = line_pure.split(";")
		
		# 4. Vérifier qu'on a bien nos 4 informations
		if elements.size() >= 4:
			var score_entry = {
				"player_name": elements[0],
				"character_name": elements[1],
				"score": elements[2].to_int(),    # Conversion en entier
				"level": elements[3].to_int()     # Conversion en entier
				}

			# Ajouter au tableau
			list_scores.append(score_entry)
			
	return list_scores

# Méthode qui permet de définir les 10 meilleurs scores
func get_top_10_scores(list_scores: Array) -> Array:
	# 1. Trier le tableau du score le plus élevé au plus faible
	list_scores.sort_custom(func(a, b): return a["score"] > b["score"])
	
	# 2. Garder uniquement les 10 premiers éléments (ou tout le tableau s'il y a moins de 10 entrées)
	if list_scores.size() > 10:
		return list_scores.slice(0, 10) # De l'index 0 à 9 inclus
		
	return list_scores

# Méthode qui permet d'afficher les 10 meilleurs scores
func show_top_10(top_scores: Array) -> void:
	# 1. Nettoyer les anciennes lignes affichées
	for child in lines_container.get_children():
		child.queue_free()
	

	var panel_line: PanelContainer = create_panel()
	panel_line.add_child(create_label("CLASSEMENT", 400, HORIZONTAL_ALIGNMENT_CENTER) )
	lines_container.add_child(panel_line)
			
	# 2. Parcourir le tableau et créer l'affichage pour chaque score
	for i in range(top_scores.size()):
		var data = top_scores[i]
		
		panel_line = create_panel()
		
		# Création d'une ligne horizontale pour structurer les infos
		var line_hbox = HBoxContainer.new()
		
		# Création et configuration du texte
		line_hbox.add_child(create_label("#" + str(i+1), 30, HORIZONTAL_ALIGNMENT_LEFT))
		line_hbox.add_child(create_label(data["player_name"], 100, HORIZONTAL_ALIGNMENT_LEFT))
		line_hbox.add_child(create_label(data["character_name"], 100, HORIZONTAL_ALIGNMENT_LEFT))
		line_hbox.add_child(create_label("Niveau " + str(data["level"]), 80, HORIZONTAL_ALIGNMENT_LEFT))
		line_hbox.add_child(create_label(str(data["score"]) + " pts", 80, HORIZONTAL_ALIGNMENT_RIGHT))
		
		line_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		panel_line.add_child(line_hbox)
		
		lines_container.add_child(panel_line)

# Méthode qui crée un panneau
func create_panel() -> PanelContainer:
	# Création d'un conteneur avec panneau pour gérer l'arrière-plan
	var panel_line = PanelContainer.new()

	# Création du StyleBoxFlat pour définir la couleur de fond
	var style_bg = StyleBoxFlat.new()
	style_bg.bg_color = Color.LIGHT_SLATE_GRAY # Votre couleur d'arrière-plan
	style_bg.corner_radius_top_left = 4 # Optionnel : arrondir un peu les coins
	style_bg.corner_radius_top_right = 4
	style_bg.corner_radius_bottom_left = 4
	style_bg.corner_radius_bottom_right = 4

	# Appliquer le style au PanelContainer
	panel_line.add_theme_stylebox_override("panel", style_bg)
	
	return panel_line

# Méthode qui crée une étiquette
func create_label(p_text: String, p_width: int, p_alignement: HorizontalAlignment) -> Label:
	var lbl = Label.new()
	lbl.text = p_text
	lbl.custom_minimum_size.x = p_width
	lbl.custom_maximum_size.x = p_width
	lbl.horizontal_alignment = p_alignement

	return lbl

# Méthode qui gère la mise en pause de la partie
func set_party_paused(party_node: Node, paused: bool) -> void:
	if paused:
		party_node.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		party_node.process_mode = Node.PROCESS_MODE_INHERIT

# Méthode qui gère les actions avec mise en pause éventuelle
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quit", false):
		GameManager.player.timer_mana.stop()
		GameManager.generated_mobs.clear()
		GameManager.all_monsters.clear()
		GameManager.all_allies.clear()
		GameManager.generated_no_mobs.clear()
		GameManager.current_level = -1
		GameManager.current_score = 0
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file("res://scenes/menu.tscn")

	elif event.is_action_pressed("f1", false):
		is_help_showed = not is_help_showed
		help.visible = is_help_showed
		set_party_paused(party, is_help_showed)
		get_viewport().set_input_as_handled()

# Méthode qui déclare le comportement initial
func _ready():
	help.process_mode = Node.PROCESS_MODE_ALWAYS
	
	# On crée une image de 1x1 pixel remplie de blanc
	create_color()
	
	launch_new_level() 
	
	is_scores_already_saved = false
	GameManager.end_game = false
	GameManager.sfx_sound = sfx_sound

# Méthode qui délare le traitement exécuté à chaque trame
func _process(_delta):
	
	# Mise à jour des barres du héros
	update_Infos(GameManager.selected_character, %HeroHBoxContainer/VBoxContainer2/Name)
	var health_hero: TextureProgressBar = %HeroHBoxContainer/VBoxContainer2/Health
	update_bar(health_hero, GameManager.selected_character.get_health(), GameManager.selected_character.HEALTH_MAX, true)

	var mana_hero: TextureProgressBar = %HeroHBoxContainer/VBoxContainer2/Mana
	update_bar(mana_hero, GameManager.selected_character.get_mana(), GameManager.selected_character.MANA_MAX, false)

	state = %HeroStates
	update_states(state, GameManager.selected_character)

	# Mise à jour des barres de l'allié
	update_Infos(GameManager.selected_character.get_ally(), %AllyHBoxContainer/VBoxContainer2/Name)
	var health_ally: TextureProgressBar = %AllyHBoxContainer/VBoxContainer2/Health
	update_bar(health_ally, GameManager.selected_character.get_ally().get_health(), GameManager.selected_character.get_ally().HEALTH_MAX, true)

	var mana_ally: TextureProgressBar = %AllyHBoxContainer/VBoxContainer2/Mana
	update_bar(mana_ally, GameManager.selected_character.get_ally().get_mana(), GameManager.selected_character.get_ally().MANA_MAX, false)

	state = %AllyStates
	update_states(state, GameManager.selected_character.get_ally())

	# Mise à jour des barres des Mobs
	var bar: TextureProgressBar
	for i in range(GameManager.generated_mobs.size()):
		var label = game_node.get_node_or_null("Party/HUD/MarginContainer/HBoxContainer/VBoxContainer4/Container Mob" + str(i+1) + "/Mob" + str(i+1) + "/Identity/Bar/Label")
		update_Infos(GameManager.generated_mobs[i].type, label)
		bar = game_node.get_node_or_null("Party/HUD/MarginContainer/HBoxContainer/VBoxContainer4/Container Mob" + str(i+1) + "/Mob" + str(i+1) + "/Identity/Bar/Health")
		update_bar(bar, GameManager.generated_mobs[i].type.get_health(), GameManager.generated_mobs[i].type.HEALTH_MAX, true)
		bar = game_node.get_node_or_null("Party/HUD/MarginContainer/HBoxContainer/VBoxContainer4/Container Mob" + str(i+1) + "/Mob" + str(i+1) + "/Identity/Bar/Mana")
		update_bar(bar, GameManager.generated_mobs[i].type.get_mana(), GameManager.generated_mobs[i].type.MANA_MAX, false)
		
		state = game_node.get_node_or_null("Party/HUD/MarginContainer/HBoxContainer/VBoxContainer4/Container Mob" + str(i+1) + "/Mob" + str(i+1) + "/Identity/Bar/States")
		update_states(state, GameManager.generated_mobs[i].type)
		
	# Vérifier l'affichage de l'allié
	if GameManager.selected_character.is_ally_invocated():
		infos_ally.show()
		GameManager.friend.show()
	else:
		infos_ally.hide()
		GameManager.friend.hide()
		GameManager.friend.reset()
	
	# Relancer une partie
	if GameManager.all_mobs_dead() and GameManager.generated_mobs.size() > 0 and not is_reloading:
			await get_tree().create_timer(3.0).timeout
			GameManager.end_game = true
			is_reloading = true
			calculate_xp()
			Engine.get_main_loop().reload_current_scene()
	else:
		GameManager.end_game = false
		
	# Enregistrer le score dans le fichier
	if not GameManager.selected_character.is_alive():
		if not is_scores_already_saved:
			var file = File.new(GameManager.player_name, GameManager.selected_character.character_name, GameManager.current_level + 1 , GameManager.current_score)
			file.save_data()
			show_top_10(get_top_10_scores(parser_text_in_scores(file.load_data())))
			is_scores_already_saved = true
			
