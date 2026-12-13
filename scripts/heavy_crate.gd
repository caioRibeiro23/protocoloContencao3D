extends RigidBody3D

# Integrante 1. Caixa pesada que abre caminho.
# Massa alta e rotação travada na cena. Não entra no grab.
# O jogador empurra com o corpo: no contato, aplicar impulso neste RigidBody.
# Grupo heavy_prop.
@export var push_force: float = 250.0

# Anti-prisão: depois de empurrada o bastante e com o jogador já do outro lado dela,
# a caixa trava no lugar. Assim não dá para empurrá-la de volta contra a porta
# e ficar trancado dentro da sala.
@export var lock_min_travel: float = 1.4
@export var lock_player_margin: float = 0.9

var _spawn_position: Vector3
var _player: Node3D = null
var _locked: bool = false


func _ready() -> void:
	_spawn_position = global_position
	_player = get_tree().get_first_node_in_group("player") as Node3D


func _physics_process(_delta: float) -> void:
	if _locked or _player == null:
		return
	var travel := global_position - _spawn_position
	travel.y = 0.0
	if travel.length() < lock_min_travel:
		return
	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	# Jogador além da caixa, no sentido em que ela foi empurrada: já passou por ela.
	if to_player.dot(travel.normalized()) > lock_player_margin:
		_locked = true
		set_deferred("freeze", true)


func push(direction: Vector3) -> void:
	if _locked:
		return
	var flat_dir := Vector3(direction.x, 0.0, direction.z).normalized()
	if flat_dir != Vector3.ZERO:
		apply_central_force(flat_dir * push_force)
