extends Control

# Integrante 4. Tela inicial, no mesmo papel da title_screen da disciplina.
# O botão INICIAR troca para a fase:
# get_tree().change_scene_to_file("res://scenes/main.tscn")
# Depois disso, definir esta cena como cena principal em Projeto > Configurações.


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_how_to_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/how_to_play.tscn")
