extends Node3D

# Integrante 3. Fluxo da fase, não o controlador nem a IA.
# O jogador começa na sala segura, coleta 3 núcleos nas alas, deposita no
# Reactor e escapa pela Exit. Três alas ainda são só Marker3D (AlaNorte,
# AlaLeste, AlaOeste): o laboratório modular (CSGBox3D ou malhas) fica para construir.
# A geometria atual é só a sala segura, um corredor curto e a malha de navegação
# sem bake.
# Vitória: 3 núcleos no reator e o jogador em ExitArea -> scenes/victory.tscn.
# Derrota: inimigo encosta no jogador -> scenes/game_over.tscn.
# Núcleos de exemplo: um EnergyCore na sala. CoreSpawn2 e CoreSpawn3 marcam os outros.
# Quando a tela inicial existir de fato, a cena principal do projeto passa a ser
# res://scenes/title_screen.tscn.


func _ready() -> void:
	var enemy := get_tree().get_first_node_in_group("enemy")
	if enemy != null and enemy.has_signal("player_caught"):
		enemy.player_caught.connect(_on_enemy_player_caught)


func _on_enemy_player_caught() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/game_over.tscn")
