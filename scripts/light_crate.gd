extends RigidBody3D

# Integrante 1. Cilindro/caixa leve espalhada pelo mapa.
# O jogador pega e arremessa. contact_monitor já está ligado para o sinal
# body_entered funcionar.
# Quando colidir com o chão (layer world), avisar o inimigo com global_position
# para ele mudar de PATROL para INVESTIGATE.
# Grupo light_prop: o ray do jogador só agarra corpos deste grupo.
@export var min_impact_speed: float = 0.3
@export var noise_cooldown: float = 0.6

var _cooldown_timer: float = 0.3 # evita disparar logo ao nascer no chão


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta


func _on_body_entered(body: Node) -> void:
	if _cooldown_timer > 0.0:
		return
	if not body.is_in_group("world"):
		return
	if linear_velocity.length() < min_impact_speed:
		return
		
	_cooldown_timer = noise_cooldown
	var enemy := get_tree().get_first_node_in_group("enemy")
	if enemy != null and enemy.has_method("hear"):
		$ImpactAudio.play()
		enemy.hear(global_position)
