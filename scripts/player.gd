extends CharacterBody3D

# Velocidade do olhar.
@export var mouse_sensitivity: float = 0.003
# Metros por segundo
@export var move_speed: float = 2.0

@export var throw_impulse: float = 12.0
@export var hold_follow_speed: float = 15.0

@export var sprint_speed: float = 5.5
@export var noise_radius: float = 8.0

var stamina: float = 100.0
var noise_timer: float = 0.0
var nucleos: int = 0
var saida_liberada: bool = false

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var held_object: RigidBody3D = null

@onready var stamina_bar: ProgressBar = $HUD/StaminaBar
@onready var head: Node3D = $Head
@onready var flashlight: SpotLight3D = $Head/Flashlight
@onready var nucleos_counter: Label = $HUD/CoreCounter
@onready var interact_ray: RayCast3D = $Head/InteractRay
@onready var hold_position: Marker3D = $Head/HoldPosition
@onready var flashlight_audio: AudioStreamPlayer = $FlashlightAudio

func _ready() -> void:
	# Esconde o cursor enquanto a fase está aberta.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var reactor := get_parent().get_node_or_null("Reactor/ReactorArea")
	if reactor:
		reactor.body_entered.connect(_on_reactor_area_body_entered)
	var exit_area := get_parent().get_node_or_null("Exit/ExitArea")
	if exit_area:
		exit_area.body_entered.connect(_on_exit_area_body_entered)


func _unhandled_input(event: InputEvent) -> void:
	# F liga e desliga o SpotLight que já está na cabeça.
	if event.is_action_pressed("flashlight"):
		flashlight.visible = not flashlight.visible
		flashlight_audio.play()
		return
	# Esc devolve o mouse para conseguir parar o jogo. Esc de novo prende outra vez.
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	# Click Esquerdo pega o objeto
	if event.is_action_pressed("grab"):
		if held_object == null:
			_try_grab()
		else:
			_throw_held()
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		# Impede a câmera de virar de ponta-cabeça.
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-80.0), deg_to_rad(80.0))
	


func _exit_tree() -> void:
	# Nas telas de vitória e derrota o cursor precisa aparecer de novo.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	# Shift só corre se estiver andando, no chão e ainda tiver estamina.
	# Com a tecla segurada e a barra vazia, ela não recarrega.
	var sprinting := Input.is_action_pressed("sprint") and direction and is_on_floor() and stamina > 0.0
	var speed := move_speed
	if sprinting:
		speed = sprint_speed
		stamina = maxf(stamina - 35.0 * delta, 0.0)
		_alert_nearby_enemy(delta)
	elif not Input.is_action_pressed("sprint"):
		stamina = minf(stamina + 25.0 * delta, 100.0)

	stamina_bar.value = stamina

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	move_and_slide()
	#Detecta a caixa pesada e empurra
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider is RigidBody3D and collider.is_in_group("heavy_prop"):
			if collider.has_method("push"):
				collider.push(-collision.get_normal())
	# Puxa o cilindro leve
	if held_object != null:
		var to_target := hold_position.global_position - held_object.global_position
		held_object.linear_velocity = to_target * hold_follow_speed
		held_object.angular_velocity = Vector3.ZERO
	if flashlight.visible:
		_alert_enemy_with_beam()


# Enquanto corre, avisa o robô se ele estiver perto. O método hear é do integrante 2.
func _alert_nearby_enemy(delta: float) -> void:
	noise_timer -= delta
	if noise_timer > 0.0:
		return
	var enemy := get_tree().get_first_node_in_group("enemy")
	if enemy == null or not enemy.has_method("hear"):
		return
	if global_position.distance_to(enemy.global_position) > noise_radius:
		return
	noise_timer = 0.5
	enemy.hear(global_position)

# Feixe no robô, sem parede na frente, pede perseguição. O alert() é do integrante 2.
func _alert_enemy_with_beam() -> void:
	var enemy := get_tree().get_first_node_in_group("enemy")
	if enemy == null or not enemy.has_method("alert"):
		return

	var origin := head.global_position
	var target: Vector3 = enemy.global_position + Vector3(0.0, 1.0, 0.0)
	var to_enemy := target - origin
	if to_enemy.length() > flashlight.spot_range:
		return
	if (-head.global_basis.z).angle_to(to_enemy) > deg_to_rad(flashlight.spot_angle):
		return

	var query := PhysicsRayQueryParameters3D.create(origin, target, 1)
	if not get_world_3d().direct_space_state.intersect_ray(query).is_empty():
		return

	enemy.alert()

#Função para pegar cilindro
func _try_grab() -> void:
	if not interact_ray.is_colliding():
		return
	var collider := interact_ray.get_collider()
	if collider is RigidBody3D and collider.is_in_group("light_prop"):
		held_object = collider
		held_object.gravity_scale = 0.0
		held_object.add_collision_exception_with(self)
#Função para jogar o cilindro
func _throw_held() -> void:
	if held_object == null:
		return
	held_object.remove_collision_exception_with(self)
	held_object.gravity_scale = 1.0
	held_object.linear_velocity = Vector3.ZERO
	held_object.apply_central_impulse(-head.global_basis.z * throw_impulse)
	held_object = null

func collect_nucleo() -> void:
	nucleos = mini(nucleos + 1, 3)
	nucleos_counter.text = "Núcleos %d/3" % nucleos
	
# Com 3 núcleos no reator, a porta some. Entrar na saída é o próximo tópico.
func _on_reactor_area_body_entered(body: Node3D) -> void:
	if body != self or nucleos < 3 or saida_liberada:
		return
	saida_liberada = true
	nucleos_counter.text = "Reator carregado"
	var door := get_parent().get_node_or_null("Exit/ExitDoor")
	if door:
		door.visible = false

func _on_exit_area_body_entered(body: Node3D) -> void:
	if body != self or not saida_liberada:
		return
	get_tree().call_deferred("change_scene_to_file", "res://scenes/victory.tscn")
