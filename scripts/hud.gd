extends CanvasLayer

@onready var core_counter: Label = $CoreCounter
@onready var stamina_bar: ProgressBar = $StaminaBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_cores(0, 3)
	set_stamina(100.0)

func set_stamina(value: float) -> void:
	stamina_bar.value = clampf(value, 0.0, stamina_bar.max_value)
	
func set_cores(count: int, total: int = 3) -> void:
	core_counter.text = "Núcleos %d/%d" % [count, total]
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
