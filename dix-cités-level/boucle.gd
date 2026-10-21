extends Node

var wave_size: int = 8
var enemy_hp: int = 30

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(wave_size):
		print("Enemi ", i + 1, " : ", "BOSS" if i % 4 == 3 else "")
	print("Total ", (wave_size+(wave_size/4))*enemy_hp)
