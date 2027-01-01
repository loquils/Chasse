extends Node

const PORT := 7777
const MAX_CLIENTS := 8

#Villain player id, set by the server on game start.
var VillainId := 0

#Mount the multiplayer game
func host() -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(PORT, MAX_CLIENTS)
	if error == OK:
		print("Créé !")
		multiplayer.multiplayer_peer = peer
	return error
 
#Join a multiplayer game
func join(adresse: String) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(adresse, PORT)
	if error == OK:
		multiplayer.multiplayer_peer = peer
	return error
 
#Leave the multiplayer peering.
func quit() -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()

#Get all players ids.
func get_player_ids() -> Array:
	var ids := Array(multiplayer.get_peers())
	ids.append(multiplayer.get_unique_id())
	ids.sort()
	return ids
