extends StaticBody3D

# Grade que prende um núcleo de energia.
# Fica fechada até que TODOS OS OUTROS núcleos tenham sido coletados.
# Posicione o nó no chão, no centro do núcleo que quer prender.

@export var half_size: float = 1.3   # metade do lado da grade (m)
@export var height: float = 2.4
@export var bar_spacing: float = 0.3
@export var bar_thickness: float = 0.07
@export var group_radius: float = 2.0   # núcleo a até essa distância conta como "o preso"
@export var auto_snap_to_core: bool = true   # se não houver núcleo por perto, vai para o núcleo mais próximo do jogador

var _opened: bool = false
var _check_timer: float = 0.0
var _visual: Node3D
var _shapes: Array[CollisionShape3D] = []


func _ready() -> void:
	add_to_group("world")
	if auto_snap_to_core:
		_snap_to_core()
	collision_layer = 1
	collision_mask = 0
	for child in get_children():
		if child is CollisionShape3D:
			_shapes.append(child)
	if _shapes.is_empty():
		_build_collision()   # cena sem formas: cria pelo tamanho exportado
	_build_visual()
	call_deferred("_check_placement")


func _physics_process(delta: float) -> void:
	if _opened:
		return
	_check_timer -= delta
	if _check_timer > 0.0:
		return
	_check_timer = 0.2
	var cores := get_tree().get_nodes_in_group("energy_core")
	if cores.is_empty():
		return
	var has_caged_core: bool = false
	for core in cores:
		if core is Node3D and not core.is_queued_for_deletion():
			var flat := Vector2(core.global_position.x - global_position.x, core.global_position.z - global_position.z)
			if flat.length() > group_radius:
				return   # ainda existe outro núcleo no mapa
			has_caged_core = true
	if has_caged_core:
		open()


# Se a grade não estiver sobre nenhum núcleo, centraliza no núcleo mais próximo
# do jogador no início (na fase, o da Ala Norte).
func _snap_to_core() -> void:
	var cores := get_tree().get_nodes_in_group("energy_core")
	var origin := Vector2(global_position.x, global_position.z)
	for core in cores:
		if core is Node3D and origin.distance_to(Vector2(core.global_position.x, core.global_position.z)) <= group_radius:
			return   # já está sobre um núcleo
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var ref := Vector2(player.global_position.x, player.global_position.z) if player != null else origin
	var best: Node3D = null
	var best_dist: float = INF
	for core in cores:
		if core is Node3D:
			var d := ref.distance_to(Vector2(core.global_position.x, core.global_position.z))
			if d < best_dist:
				best_dist = d
				best = core
	if best != null:
		global_position = Vector3(best.global_position.x, global_position.y, best.global_position.z)


func _check_placement() -> void:
	for core in get_tree().get_nodes_in_group("energy_core"):
		if core is Node3D:
			var flat := Vector2(core.global_position.x - global_position.x, core.global_position.z - global_position.z)
			if flat.length() <= group_radius:
				return
	push_warning("CoreCage em %s não tem nenhum núcleo a até %.1f m. Posicione a grade sobre o núcleo da Ala Norte (0, 0, -18.5)." % [global_position, group_radius])


func open() -> void:
	if _opened:
		return
	_opened = true
	for cs in _shapes:
		cs.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(_visual, "position:y", height + 0.3, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_visual.hide)


func _build_collision() -> void:
	var t: float = 0.1
	var full: float = half_size * 2.0 + t
	var walls: Array = [
		[Vector3(full, height, t), Vector3(0.0, height * 0.5, -half_size)],
		[Vector3(full, height, t), Vector3(0.0, height * 0.5, half_size)],
		[Vector3(t, height, full), Vector3(-half_size, height * 0.5, 0.0)],
		[Vector3(t, height, full), Vector3(half_size, height * 0.5, 0.0)],
	]
	for w in walls:
		var shape := BoxShape3D.new()
		shape.size = w[0]
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.position = w[1]
		add_child(cs)
		_shapes.append(cs)


func _build_visual() -> void:
	_visual = Node3D.new()
	add_child(_visual)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.68, 0.7, 0.73)
	mat.metallic = 0.75
	mat.roughness = 0.35
	mat.emission_enabled = true
	mat.emission = Color(0.3, 0.32, 0.35)   # brilho fraco para ler como metal no escuro
	mat.emission_energy_multiplier = 0.35

	var bar_mesh := BoxMesh.new()
	bar_mesh.size = Vector3(bar_thickness, height, bar_thickness)
	bar_mesh.material = mat
	var count: int = maxi(1, int(round(half_size * 2.0 / bar_spacing)))
	var step: float = half_size * 2.0 / count
	for i in count + 1:
		var o: float = -half_size + i * step
		_add_mesh(bar_mesh, Vector3(o, height * 0.5, -half_size))
		_add_mesh(bar_mesh, Vector3(o, height * 0.5, half_size))
		_add_mesh(bar_mesh, Vector3(-half_size, height * 0.5, o))
		_add_mesh(bar_mesh, Vector3(half_size, height * 0.5, o))

	var rail: float = bar_thickness
	var long_len: float = half_size * 2.0 + bar_thickness
	var rail_ns := BoxMesh.new()
	rail_ns.size = Vector3(long_len, rail, rail)
	rail_ns.material = mat
	var rail_ew := BoxMesh.new()
	rail_ew.size = Vector3(rail, rail, long_len)
	rail_ew.material = mat
	for y in [0.15, height * 0.5, height - 0.05]:
		_add_mesh(rail_ns, Vector3(0.0, y, -half_size))
		_add_mesh(rail_ns, Vector3(0.0, y, half_size))
		_add_mesh(rail_ew, Vector3(-half_size, y, 0.0))
		_add_mesh(rail_ew, Vector3(half_size, y, 0.0))


func _add_mesh(mesh: Mesh, pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	_visual.add_child(mi)
