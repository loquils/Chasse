extends Node

#Grid definition.
#The ground is 40 x 40, so 20 x 20 cells.
const CELL_SIZE := 2.0
const HALF_GRID := 10


#Building scenes definition.
const BuildingScenes := {
	"head": preload("res://Scenes/Buildings/head.tscn"),
	"wall": preload("res://Scenes/Buildings/wall.tscn"),
	"turret": preload("res://Scenes/Buildings/turret.tscn"),
}


@onready var Buildings: Node = $"../Buildings"
@onready var BuildingMultiplayerSpawner: MultiplayerSpawner = $"../BuildingMultiplayerSpawner"

#Occupied cells list.
var OccupiedCells = {}

#Provisory, Keys to press to instantiate buildings.
const BuildingKeys := {
	KEY_1: "head",
	KEY_2: "wall",
	KEY_3: "turret",
}


#Define the spawn function for building creation.
func _ready() -> void:
	BuildingMultiplayerSpawner.spawn_function = CreateBuilding


#Press 1, 2 or 3 to build under the mouse.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if not BuildingKeys.has(event.physical_keycode):
		return
	var camera := get_viewport().get_camera_3d()
	var mouse := get_viewport().get_mouse_position()
	var point = Plane(Vector3.UP, 0).intersects_ray(
		camera.project_ray_origin(mouse),
		camera.project_ray_normal(mouse))
	if point != null:
		var cell := Vector2i(floori(point.x / CELL_SIZE), floori(point.z / CELL_SIZE))
		RequestBuild.rpc_id(1, BuildingKeys[event.physical_keycode], cell)


#Any client asks, only the server decides.
@rpc("any_peer", "call_local", "reliable")
func RequestBuild(type: String, cell: Vector2i) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if id == Network.VillainId or not BuildingScenes.has(type):
		return
	if cell.x < -HALF_GRID or cell.x >= HALF_GRID or cell.y < -HALF_GRID or cell.y >= HALF_GRID:
		return
	if OccupiedCells.has(cell):
		print("[Information] Occupied cell ...")
		return
	var building := BuildingMultiplayerSpawner.spawn({
		"type": type,
		"cell": cell,
		"ownerId": id
		})
	OccupiedCells[cell] = building
	building.tree_exited.connect(func(): OccupiedCells.erase(cell))
	print("[Information] Building created : " + building.Name)


#Runs on every peer.
func CreateBuilding(data: Dictionary) -> Node:
	var building: Building = BuildingScenes[data.type].instantiate()
	building.position = Vector3(data.cell.x + 0.5, 0, data.cell.y + 0.5) * CELL_SIZE
	building.OwnerId = data.ownerId
	return building
