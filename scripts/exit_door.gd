extends StaticBody3D
## Porta de saída (Laboratory/Exit/ExitDoor).
## O jogador (integrante 1) chama open() quando os 3 núcleos estiverem no reator.


func open() -> void:
	visible = false
	$CollisionShape3D.set_deferred("disabled", true)
