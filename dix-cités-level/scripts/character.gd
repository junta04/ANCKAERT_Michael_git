class_name  Character
extends Resource

# Nom affiché de l'objet
@export var character_name: String = ""

# Description visible dans l'inventaire
@export_multiline var description: String = ""

# Icône représentant l'objet dans l'interface
@export var portrait: Texture2D

# Caractéristiques: Force, Desctérité, Sagesse, Intellignece, Charisme
@export var stats: Array[int] = [10, 10, 10, 10, 10, 10]

# Vie du personnage
@export var health: int = 100

# Mana du personnage
@export var mana: int = 100

# Constructeur de la classe (optionnel)
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int] = [10, 10, 10, 10, 10, 10]) -> void:
	character_name = p_name
	portrait = p_portrait
	description = p_description
	stats = p_stats

# --- Getters ---
func get_character_name() -> String:
	return character_name

func get_portrait() -> Texture2D:
	return portrait

func get_bio() -> String:
	return description

func get_stats() -> Array[int]:
	return stats
	
func get_Health() -> int:
	return health
	
func get_mana() -> int:
	return mana

# --- Setters ---
func set_character_name(p_name: String) -> void:
	character_name = p_name

func set_portrait(p_portrait: Texture2D) -> void:
	portrait = p_portrait

func set_bio(p_description: String) -> void:
	description = p_description
	
func set_stats(p_stats:  Array[int]) -> void:
	stats = p_stats
	
func set_health(p_health:  int) -> void:
	health = p_health
	
func set_mana(p_mana:  int) -> void:
	mana = p_mana

# Méthode propre à l'objet
func use(target: Node) -> void:
	print("Vous petes : ", character_name)
