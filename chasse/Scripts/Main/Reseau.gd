extends Node

const PORT := 7777
const MAX_CLIENTS := 8

func heberger() -> Error:
	var peer := ENetMultiplayerPeer.new()
	var erreur := peer.create_server(PORT, MAX_CLIENTS)
	if erreur == OK:
		print("Créé !")
		multiplayer.multiplayer_peer = peer
	return erreur
 
func rejoindre(adresse: String) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var erreur := peer.create_client(adresse, PORT)
	if erreur == OK:
		multiplayer.multiplayer_peer = peer
	return erreur
 
func quitter() -> void:
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
