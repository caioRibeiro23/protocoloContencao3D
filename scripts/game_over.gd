extends Control

# Integrante 4. Derrota, quando o inimigo captura o jogador.
# Tentar de novo: get_tree().change_scene_to_file("res://scenes/main.tscn")
# Menu: get_tree().change_scene_to_file("res://scenes/title_screen.tscn")


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$RestartButton.grab_focus()


func _on_restart_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
