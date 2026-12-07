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


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_detection_area_body_entered(body: Node3D) -> void:
	pass # Replace with function body.
