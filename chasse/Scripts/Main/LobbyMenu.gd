extends Control

signal start_requested


@onready var PlayerList = $LobbyPanelC/VBoxC/PlayersItemList
@onready var StartButton = $LobbyPanelC/VBoxC/StartButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.peer_connected.connect(func(_id): refresh.call_deferred())
	multiplayer.peer_disconnected.connect(func(_id): refresh.call_deferred())


#Triggered on start button pressed, emit start signal.
func _on_start_button_pressed() -> void:
	start_requested.emit()


func refresh() -> void:
	PlayerList.clear()
	for id in Network.get_player_ids():
		var label := "Player %d" % id
		if id == 1:
			label += " (host)"
		if id == multiplayer.get_unique_id():
			label += " (you)"
		PlayerList.add_item(label)
	StartButton.visible = multiplayer.is_server()
