extends CharacterBody3D

# Velocidade do olhar.
@export var mouse_sensitivity: float = 0.003
# Metros por segundo. Ajuste no inspetor.
@export var move_speed: float = 2.0

@export var sprint_speed: float = 5.5
@export var noise_radius: float = 8.0

var stamina: float = 100.0
var noise_timer: float = 0.0

@onready var stamina_bar: ProgressBar = $HUD/StaminaBar

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var head: Node3D = $Head


func _ready() -> void:
	# Esconde o cursor enquanto a fase está aberta.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	# Esc devolve o mouse para conseguir parar o jogo. Esc de novo prende outra vez.
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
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
