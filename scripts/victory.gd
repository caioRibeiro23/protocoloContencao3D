extends Control

# Integrante 4. Vitória, depois de depositar os 3 núcleos e sair pela porta.
# Menu: get_tree().change_scene_to_file("res://scenes/title_screen.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
