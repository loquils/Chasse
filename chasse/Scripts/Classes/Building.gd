class_name Building
extends Node3D

@export var MaxHealth : int = 100
@export var UpgradeCost : int = 50

@export var Level = 1
@export var Health = 0
@export var OwnerId = 0

@export var Name = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Health = MaxHealth


#Server only. The spawner removes the building on every client.
func TakeDamage(amount: int) -> void:
	if not multiplayer.is_server():
		return
	Health -= amount
	if Health <= 0:
		queue_free()
