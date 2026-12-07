extends CharacterBody3D

# Integrante 1. Controlador em primeira pessoa.
# Movimento WASD relativo à câmera (move_forward, move_back, move_left, move_right),
# olhar com o mouse, gravidade e move_and_slide em _physics_process.
# Corrida (sprint): acelera por alguns segundos, gasta a barra HUD/StaminaBar
# e faz ruído se o inimigo estiver perto.
# Lanterna (flashlight): liga/desliga o SpotLight3D Flashlight. Se o feixe
# apontar para o inimigo, ele deve entrar em perseguição.
# Clique esquerdo (grab): o InteractRay pega um RigidBody3D leve, segura em
# HoldPosition e arremessa. Caixa pesada não é agarrada; o corpo empurra
# aplicando impulso no contato (CharacterBody3D não empurra RigidBody sozinho).


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
