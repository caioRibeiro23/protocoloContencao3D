extends RigidBody3D

# Integrante 1. Caixa pesada que abre caminho.
# Massa alta e rotação travada na cena. Não entra no grab.
# O jogador empurra com o corpo: no contato, aplicar impulso neste RigidBody.
# Grupo heavy_prop.
@export var push_force: float = 250.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func push(direction: Vector3) -> void:
	var flat_dir := Vector3(direction.x, 0.0, direction.z).normalized()
	if flat_dir != Vector3.ZERO:
		apply_central_force(flat_dir * push_force)
