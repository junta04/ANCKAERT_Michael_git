class_name File

extends Resource

var player_name: String
var character_name: String
var score: int
var level: int

func _init(_p_player_name: String = "", _p_character_name: String = "", _p_score: int = 0, _p_level: int = 0) -> void:
	player_name = _p_player_name
	character_name = _p_character_name
	score = _p_score
	level = _p_level

# --- SAUVEGARDER DES DONNÉES ---
func save_data() -> void:
	# Ouvre le fichier en mode ÉCRITURE ("WRITE")
	# Crée le fichier s'il n'existe pas, ou l'écrase s'il existe déjà.
	var file = FileAccess.open("res://podium.txt", FileAccess.READ_WRITE)
	
	if file:
		# Déplace le curseur tout à la fin du fichier pour ne pas écraser l'existant
		file.seek_end()
		file.store_string("\n" + to_sting())
		print("Sauvegarde réussie !")
	else:
		# En cas d'erreur, on peut récupérer la cause exacte
		print("Erreur lors de l'enrgistrement' : ", FileAccess.get_open_error())


# --- CHARGER DES DONNÉES ---
func load_data() -> String:
	# Vérifie d'abord si le fichier existe
	if not FileAccess.file_exists("res://podium.txt"):
		print("Aucun fichier trouvé.")
		return ""
	
	# Ouvre le fichier en mode LECTURE ("READ")
	var file = FileAccess.open("res://podium.txt", FileAccess.READ)
	var content = ""
	
	if file:
		content = file.get_as_text()
		print("Chargement réussi !")
		
	return content
	
func to_sting() -> String:
	return player_name + ";" + character_name + ";" + str(level) + ";" + str(score)
