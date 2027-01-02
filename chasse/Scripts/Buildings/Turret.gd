class_name Turret
extends Building
 
#Test definition turret
@export var damage := 10
@export var attack_range := 8.0

func _ready() -> void:
	Name = "Turret"
