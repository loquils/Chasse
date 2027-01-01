extends Node3D
 
const PlayerScene = preload("res://Scenes/Players/player.tscn")
 
@onready var Players: Node = $Players
@onready var PlayerSpawner: MultiplayerSpawner = $PlayerMultiplayerSpawner

#Create player on each client.
#The server 
func _ready() -> void:
	PlayerSpawner.spawn_function = CreatePlayer
	if multiplayer.is_server():
		multiplayer.peer_disconnected.connect(RemovePlayer)
		#Deferred: the level must be sent to clients before the players.
		#deferred call the method at the end of frame, so just after the ready.
		SpawnPlayers.call_deferred()


#Only called on server side.
func SpawnPlayers() -> void:
	var ids := Network.get_player_ids()
	for i in ids.size():
		PlayerSpawner.spawn({
			"id": ids[i],
			"isVillain": ids[i] == Network.VillainId,
			"position": Vector3(i * 3.0 - 10.0, 0, 0),
		})

#Instanciate the payer scene in the Level, define the client id as the player authority.
#Define the player name as the Id, and the position as the player position.
#Define here the color, red if player is villain, blue else.
func CreatePlayer(data: Dictionary) -> Node:
	var player := PlayerScene.instantiate()
	player.name = str(data.id)
	player.position = data.position
	player.set_multiplayer_authority(data.id)
 
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.RED if data.isVillain else Color.BLUE
	player.get_node("MeshInstance3D").material_override = material
	return player


#Remove the instance of player given in parameter.
func RemovePlayer(id: int) -> void:
	var player := Players.get_node_or_null(str(id))
	if player:
		player.queue_free()
