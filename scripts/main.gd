extends Node3D


func _ready() -> void:
	var enemy := get_tree().get_first_node_in_group("enemy")
	if enemy != null and enemy.has_signal("player_caught"):
		enemy.player_caught.connect(_on_enemy_player_caught)


func _on_enemy_player_caught() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/game_over.tscn")
