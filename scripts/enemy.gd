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
# Desvio das caixas: só vira para uma direção sem caixa e sem parede.
@export var avoid_distance: float = 1.5
@export var avoid_radius: float = 0.4

var current_state: State = State.PATROL
var patrol_points: Array[Marker3D] = []
var patrol_index: int = 0
var player: CharacterBody3D = null
var wait_timer: float = 0.0
var lose_sight_timer: float = 0.0
var has_caught_player: bool = false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var anim_time: float = 0.0
var last_pos: Vector3 = Vector3.ZERO
var stuck_timer: float = 0.0
var sidestep_sign: float = 1.0
var _avoid_shape := SphereShape3D.new()
var _avoid_side: float = 1.0

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var vision_ray: RayCast3D = $VisionRayCast
@onready var motor_audio: AudioStreamPlayer3D = $MotorAudio
@onready var visual_root: Node3D = $VisualRoot
@onready var torso_pivot: Node3D = $VisualRoot/TorsoPivot
@onready var head_pivot: Node3D = $VisualRoot/TorsoPivot/HeadPivot
@onready var left_arm_pivot: Node3D = $VisualRoot/TorsoPivot/LeftArmPivot
@onready var right_arm_pivot: Node3D = $VisualRoot/TorsoPivot/RightArmPivot
@onready var left_leg_pivot: Node3D = $VisualRoot/LeftLegPivot
@onready var right_leg_pivot: Node3D = $VisualRoot/RightLegPivot
@onready var left_shin_pivot: Node3D = $VisualRoot/LeftLegPivot/ShinPivot
@onready var right_shin_pivot: Node3D = $VisualRoot/RightLegPivot/ShinPivot


func _ready() -> void:
	last_pos = global_position
	_avoid_shape.radius = avoid_radius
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

	match current_state:
		State.PATROL:
			_state_patrol(delta)
		State.INVESTIGATE:
			_state_investigate(delta)
		State.CHASE:
			_state_chase(delta)

	last_pos = global_position
	move_and_slide()
	_update_stuck_recovery(delta)
	_update_motor_audio()
	_update_procedural_animation(delta)


func _state_patrol(delta: float) -> void:
	if not patrol_points.is_empty():
		var target := patrol_points[patrol_index].global_position
		var flat_dist := Vector2(global_position.x - target.x, global_position.z - target.z).length()
		if nav_agent.is_navigation_finished() or flat_dist <= 0.8:
			patrol_index = (patrol_index + 1) % patrol_points.size()
			nav_agent.target_position = patrol_points[patrol_index].global_position

	_move_along_path(patrol_speed, delta)


func _state_investigate(delta: float) -> void:
	if nav_agent.is_navigation_finished():
		velocity.x = 0.0
		velocity.z = 0.0
		wait_timer -= delta
		if wait_timer <= 0.0:
			_return_to_patrol()
	else:
		_move_along_path(patrol_speed, delta)


func _state_chase(delta: float) -> void:
	if player == null:
		_return_to_patrol()
		return

	nav_agent.target_position = player.global_position
	if _can_see_player():
		lose_sight_timer = lose_sight_time
	else:
		lose_sight_timer -= delta
		if lose_sight_timer <= 0.0:
			_return_to_patrol()
			return

	_move_along_path(chase_speed, delta)


func _enter_chase() -> void:
	current_state = State.CHASE
	lose_sight_timer = lose_sight_time
	if player != null:
		nav_agent.target_position = player.global_position


func alert() -> void:
	_enter_chase()


func _can_see_player() -> bool:
	if player == null:
		return false

	var flat_to_player := Vector3(player.global_position.x - global_position.x, 0.0, player.global_position.z - global_position.z)
	if flat_to_player.length() > vision_range:
		return false

	if flat_to_player.length() > 0.01:
		var forward := -global_transform.basis.z
		var flat_forward := Vector3(forward.x, 0.0, forward.z).normalized()
		if flat_forward.angle_to(flat_to_player.normalized()) > deg_to_rad(vision_angle_deg * 0.5):
			return false

	# VisionRayCast usa só a máscara world (layer 1): se colidir, há uma parede no caminho.
	vision_ray.target_position = vision_ray.to_local(player.global_position + Vector3(0.0, 1.0, 0.0))
	vision_ray.force_raycast_update()
	return not vision_ray.is_colliding()


func _return_to_patrol() -> void:
	current_state = State.PATROL
	if not patrol_points.is_empty():
		nav_agent.target_position = patrol_points[patrol_index].global_position


func hear(sound_position: Vector3) -> void:
	if current_state == State.CHASE:
		return
	current_state = State.INVESTIGATE
	nav_agent.target_position = sound_position
	wait_timer = investigate_wait_time


func _move_along_path(speed: float, delta: float) -> void:
	if nav_agent.is_navigation_finished():
		velocity.x = 0.0
		velocity.z = 0.0
		return

	var next_pos := nav_agent.get_next_path_position()
	var direction := Vector3(next_pos.x - global_position.x, 0.0, next_pos.z - global_position.z)
	if direction.length() > 0.01:
		direction = direction.normalized()
		direction = _avoid_props(direction)
		if stuck_timer > 0.2:
			var side := Vector3(-direction.z, 0.0, direction.x) * sidestep_sign
			direction = (direction + side * 0.85).normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		# Em 3D na Godot, a frente do nó aponta para -Z, por isso usamos -direction.
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, 8.0 * delta)
	else:
		velocity.x = 0.0
		velocity.z = 0.0


# Varre uma esfera do tamanho do robô à frente. A máscara diz o que conta como obstáculo:
# 8 = props (caixas), 9 = props + mundo (paredes, pilares).
func _sweep_hits(dir: Vector3, mask: int) -> bool:
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = _avoid_shape
	params.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(0.0, 0.6, 0.0))
	params.motion = dir * avoid_distance
	params.collision_mask = mask
	params.exclude = [get_rid()]
	var result := get_world_3d().direct_space_state.cast_motion(params)
	return result.size() >= 2 and result[0] < 1.0


# Se há caixa no caminho, procura o menor desvio que esteja livre de caixa E de parede.
# Se nenhum lado servir, segue reto (o recuo por travamento resolve). Nunca vira para
# um lado bloqueado. Perto do destino não desvia, para conseguir chegar na caixa que
# fez barulho.
func _avoid_props(direction: Vector3) -> Vector3:
	var to_target := Vector2(nav_agent.target_position.x - global_position.x, nav_agent.target_position.z - global_position.z)
	if to_target.length() < avoid_distance + 0.3:
		return direction
	if not _sweep_hits(direction, 8):
		return direction
	var angles: Array[float] = [20.0, 40.0, 60.0, 80.0]
	for i in angles.size():
		var angle: float = deg_to_rad(angles[i])
		for j in 2:
			var side: float = _avoid_side if j == 0 else -_avoid_side
			var candidate: Vector3 = direction.rotated(Vector3.UP, angle * side)
			if not _sweep_hits(candidate, 9):
				_avoid_side = side
				return candidate
	return direction


func _update_stuck_recovery(delta: float) -> void:
	var desired_speed := Vector2(velocity.x, velocity.z).length()
	if desired_speed < 0.2 or nav_agent.is_navigation_finished():
		stuck_timer = 0.0
		return

	var moved := Vector2(global_position.x - last_pos.x, global_position.z - last_pos.z).length()
	if moved < 0.35 * delta:
		stuck_timer += delta
		if stuck_timer >= 1.2:
			stuck_timer = 0.0
			sidestep_sign = -sidestep_sign
			if current_state == State.PATROL and not patrol_points.is_empty():
				patrol_index = (patrol_index + 1) % patrol_points.size()
				nav_agent.target_position = patrol_points[patrol_index].global_position
			elif current_state == State.INVESTIGATE:
				_return_to_patrol()
	else:
		stuck_timer = maxf(stuck_timer - delta * 2.0, 0.0)


func _update_motor_audio() -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if horizontal_speed > 0.1:
		if motor_audio.stream != null and not motor_audio.playing:
			motor_audio.play()
	else:
		if motor_audio.playing:
			motor_audio.stop()


func _update_procedural_animation(delta: float) -> void:
	if visual_root == null:
		return

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var is_chasing := current_state == State.CHASE
	var blend_speed := 10.0 * delta

	if horizontal_speed > 0.1:
		anim_time += delta * (3.2 + horizontal_speed * 1.45)
		var swing := sin(anim_time)
		var leg_amp := 0.55 if is_chasing else 0.38
		var arm_amp := 0.5 if is_chasing else 0.3

		visual_root.position.y = lerpf(visual_root.position.y, absf(swing) * 0.05, blend_speed)
		torso_pivot.rotation.x = lerpf(torso_pivot.rotation.x, -0.22 if is_chasing else -0.07, blend_speed)
		torso_pivot.rotation.z = lerpf(torso_pivot.rotation.z, swing * 0.04, blend_speed)
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, 0.16 if is_chasing else 0.05, blend_speed)

		left_leg_pivot.rotation.x = lerpf(left_leg_pivot.rotation.x, swing * leg_amp, blend_speed)
		right_leg_pivot.rotation.x = lerpf(right_leg_pivot.rotation.x, -swing * leg_amp, blend_speed)
		left_shin_pivot.rotation.x = lerpf(left_shin_pivot.rotation.x, -maxf(0.0, -swing) * 0.55, blend_speed)
		right_shin_pivot.rotation.x = lerpf(right_shin_pivot.rotation.x, -maxf(0.0, swing) * 0.55, blend_speed)

		var arm_forward := 0.35 if is_chasing else 0.12
		left_arm_pivot.rotation.x = lerpf(left_arm_pivot.rotation.x, arm_forward - swing * arm_amp, blend_speed)
		right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, arm_forward + swing * arm_amp, blend_speed)
	else:
		anim_time += delta * 2.0
		var breath := sin(anim_time)

		visual_root.position.y = lerpf(visual_root.position.y, 0.0, blend_speed)
		torso_pivot.rotation.x = lerpf(torso_pivot.rotation.x, -0.04 + breath * 0.02, blend_speed)
		torso_pivot.rotation.z = lerpf(torso_pivot.rotation.z, 0.0, blend_speed)
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, 0.04 - breath * 0.03, blend_speed)

		left_leg_pivot.rotation.x = lerpf(left_leg_pivot.rotation.x, 0.0, blend_speed)
		right_leg_pivot.rotation.x = lerpf(right_leg_pivot.rotation.x, 0.0, blend_speed)
		left_shin_pivot.rotation.x = lerpf(left_shin_pivot.rotation.x, 0.0, blend_speed)
		right_shin_pivot.rotation.x = lerpf(right_shin_pivot.rotation.x, 0.0, blend_speed)
		left_arm_pivot.rotation.x = lerpf(left_arm_pivot.rotation.x, 0.08 + breath * 0.03, blend_speed)
		right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, 0.08 - breath * 0.03, blend_speed)


func _on_detection_area_body_entered(body: Node3D) -> void:
	if has_caught_player:
		return
	if body.is_in_group("player"):
		has_caught_player = true
		print("Jogador capturado!")
		player_caught.emit()
