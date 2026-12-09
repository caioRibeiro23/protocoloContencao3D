extends CharacterBody3D

# Integrante 2. Máquina de estados do robô de contenção + pathfinding.
# enum State { PATROL, INVESTIGATE, CHASE }
# PATROL: percorre os Marker3D de Laboratory/PatrolPoints com NavigationAgent3D.
# INVESTIGATE: recebe a posição de um barulho (caixa leve no chão, ou corrida
# perto), vai até o ponto, espera 3 segundos e volta para PATROL.
# CHASE: se o jogador estiver no campo de visão e o VisionRayCast não encontrar
# parede no layer world, aumenta a velocidade (export chase_speed) e persegue
# a posição atual. Sem linha de visão por 4 segundos, volta para PATROL.
# DetectionArea: ao encostar no jogador, dispara a derrota.
# O NavigationMesh da fase ainda não está assado. Assar em Laboratory/NavigationRegion3D.
# MotorAudio: som contínuo de motor/passos, espacializado. O arquivo fica em assets/audio.


signal player_caught

enum State { PATROL, INVESTIGATE, CHASE }

@export var patrol_speed: float = 2.2
@export var chase_speed: float = 4.2
@export var vision_range: float = 10.0
@export var vision_angle_deg: float = 70.0
@export var investigate_wait_time: float = 3.0
@export var lose_sight_time: float = 4.0

var current_state: State = State.PATROL
var patrol_points: Array[Marker3D] = []
var patrol_index: int = 0
var player: CharacterBody3D = null
var wait_timer: float = 0.0
var lose_sight_timer: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var vision_ray: RayCast3D = $VisionRayCast
@onready var motor_audio: AudioStreamPlayer3D = $MotorAudio


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	var points_node := get_parent().get_node_or_null("PatrolPoints")
	if points_node != null:
		for child in points_node.get_children():
			if child is Marker3D:
				patrol_points.append(child)
	if not patrol_points.is_empty():
		nav_agent.target_position = patrol_points[0].global_position


func _physics_process(delta: float) -> void:
	pass


func _on_detection_area_body_entered(body: Node3D) -> void:
	pass
