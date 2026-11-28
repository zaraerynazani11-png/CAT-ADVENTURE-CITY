extends Node2D

var total_fish: int = 6
var collected_fish: int = 0

func _ready() -> void:
	var fishes = get_tree().get_nodes_in_group("fish")
	total_fish = fishes.size()
	
	for fish in fishes:
		fish.tree_exited.connect(_on_fish_collected)


func _on_fish_collected() -> void:
	if not is_inside_tree():
		return
	collected_fish += 1
	if collected_fish >= total_fish:
		get_tree().change_scene_to_file("res://SCENE/win_screen.tscn")

func win_game() -> void:
	print("Congrats! You have won and collected all the fishes!")
	get_tree().paused = true
