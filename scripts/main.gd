extends Node3D

# Integrante 3. Fluxo da fase, não o controlador nem a IA.
# O jogador começa na sala segura, coleta 3 núcleos nas alas, deposita no
# Reactor e escapa pela Exit. Três alas ainda são só Marker3D (AlaNorte,
# AlaLeste, AlaOeste): o laboratório modular (CSGBox3D ou malhas) fica para construir.
# A geometria atual é só a sala segura, um corredor curto e a malha de navegação
# sem bake.
# Vitória: 3 núcleos no reator e o jogador em ExitArea -> scenes/victory.tscn.
# Derrota: inimigo encosta no jogador -> scenes/game_over.tscn.
# Núcleos de exemplo: um EnergyCore na sala. CoreSpawn2 e CoreSpawn3 marcam os outros.
# Quando a tela inicial existir de fato, a cena principal do projeto passa a ser
# res://scenes/title_screen.tscn.


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
