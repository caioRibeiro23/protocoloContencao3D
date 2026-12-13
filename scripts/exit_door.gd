extends StaticBody3D
## Porta de saída (Laboratory/Exit/ExitDoor).
## Pode abrir de duas formas: chamar open(), ou apenas esconder o nó (visible = false).
## Nos dois casos a colisão é desligada junto, para não sobrar barreira invisível.


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)


func open() -> void:
	visible = false


func _on_visibility_changed() -> void:
	$CollisionShape3D.set_deferred("disabled", not visible)
