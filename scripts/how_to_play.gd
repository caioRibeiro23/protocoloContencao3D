extends Control

# Tela "Como Jogar". Aberta pelo botão COMO JOGAR da tela inicial.


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
