extends Area3D

# Integrante 3. Núcleo de energia coletável. São 3 no total.
# Quando o jogador entrar na área, somar no contador da HUD e remover o núcleo.
# Depositar no Reactor (área na sala segura) é o que libera a porta de saída.
# Grupo energy_core. Layer de física interactable.


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	set_deferred("monitoring", false)
	visible = false
	body.collect_nucleo()
	if has_node("PickupAudio") and $PickupAudio.stream != null:
		$PickupAudio.play()
		await $PickupAudio.finished
	queue_free()
