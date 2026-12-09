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
	if not is_on_floor():
		velocity.y -= gravity * delta

	if not patrol_points.is_empty() and nav_agent.is_navigation_finished():
		patrol_index = (patrol_index + 1) % patrol_points.size()
		nav_agent.target_position = patrol_points[patrol_index].global_position

	_move_along_path(patrol_speed, delta)
	move_and_slide()
	_update_motor_audio()


func _move_along_path(speed: float, delta: float) -> void:
	if nav_agent.is_navigation_finished():
		velocity.x = 0.0
		velocity.z = 0.0
		return

	var next_pos := nav_agent.get_next_path_position()
	var direction := Vector3(next_pos.x - global_position.x, 0.0, next_pos.z - global_position.z)
	if direction.length() > 0.01:
		direction = direction.normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		# Em 3D na Godot, a frente do nó aponta para -Z, por isso usamos -direction.
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, 8.0 * delta)
	else:
		velocity.x = 0.0
		velocity.z = 0.0


func _update_motor_audio() -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if horizontal_speed > 0.1:
		if motor_audio.stream != null and not motor_audio.playing:
			motor_audio.play()
	else:
		if motor_audio.playing:
			motor_audio.stop()


func _on_detection_area_body_entered(body: Node3D) -> void:
	pass
