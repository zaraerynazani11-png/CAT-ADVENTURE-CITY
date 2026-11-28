extends Control




func _on_play_again_button_pressed() -> void:
	get_tree().change_scene_to_file("res://SCENE/game.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
