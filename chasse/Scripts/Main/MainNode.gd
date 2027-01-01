extends Node

#Preload level scene.
const LevelScene := preload("res://Scenes/Niveau/level.tscn")

#Menu variable definition.
@onready var MainMenuCLayer: CanvasLayer = $MainMenuCLayer
@onready var MainMenu: Control = $MainMenuCLayer/MainMenu

@onready var LobbyMenuCLayer: CanvasLayer = $LobbyMenuCLayer
@onready var LobbyMenu: Control = $LobbyMenuCLayer/LobbyMenu

#World definition variable definition.
@onready var World = $World


#Connect basic multiplayer signal for UI.
func _ready() -> void:
	multiplayer.connected_to_server.connect(MainMenuCLayer.hide)
	multiplayer.connection_failed.connect(_return_menu)
	multiplayer.server_disconnected.connect(_return_menu)
	MainMenu.host_demand.connect(_on_host)
	MainMenu.join_demand.connect(_on_join)
	LobbyMenu.start_requested.connect(_on_start_requested)


func _process(delta: float) -> void:
	print(Network.VillainId)


#On host pressed, instanciate multiplayer, + create Level in World node.
func _on_host() -> void:
	var erreur := Network.host()
	if erreur != OK:
		push_error("Impossible d'héberger : %s" % error_string(erreur))
		return
	# Seul le serveur ajoute le niveau, le NiveauSpawner le copie chez les clients
	#World.add_child(LevelScene.instantiate(), true)
	#MainMenuCLayer.hide()
	_show_lobby()
 

#On join pressed, join multiplayer game on choosen ip.
func _on_join(ip: String) -> void:
	var erreur := Network.join(ip)
	if erreur != OK:
		push_error("Impossible de rejoindre : %s" % error_string(erreur))


#Go back to menu, clean level scene.
func _return_menu():
	Network.quit()
	for child in World.get_children():
		child.queue_free()
	LobbyMenuCLayer.hide()
	MainMenuCLayer.show()


#Hide MainMenu and show Lobby menu
func _show_lobby() -> void:
	MainMenuCLayer.hide()
	LobbyMenuCLayer.show()
	LobbyMenu.refresh()


#Press escape to go back to menu
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not MainMenu.visible:
		_return_menu()


#On button start pressed.
#Stop connection on Host, start game and spawn level in world.
func _on_start_requested() -> void:
	if not multiplayer.is_server():
		return
	multiplayer.multiplayer_peer.refuse_new_connections = true
	StartGame.rpc()
	World.add_child(LevelScene.instantiate(), true)


#Start the game and define the villain player id.
@rpc("authority", "call_local", "reliable")
func StartGame() -> void:
	Network.VillainId = Network.get_player_ids().pick_random()
	LobbyMenuCLayer.hide()
