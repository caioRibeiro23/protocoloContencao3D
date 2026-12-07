extends RigidBody3D

# Integrante 1. Cilindro/caixa leve espalhada pelo mapa.
# O jogador pega e arremessa. contact_monitor já está ligado para o sinal
# body_entered funcionar.
# Quando colidir com o chão (layer world), avisar o inimigo com global_position
# para ele mudar de PATROL para INVESTIGATE.
# Grupo light_prop: o ray do jogador só agarra corpos deste grupo.


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node) -> void:
	pass # Replace with function body.
