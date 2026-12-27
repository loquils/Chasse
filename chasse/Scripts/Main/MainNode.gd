extends Node

@onready var MainMenu:CanvasLayer = $MainMenuCLayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.connected_to_server.connect(MainMenu.hide)
	multiplayer.connection_failed.connect(_return_menu)
	multiplayer.server_disconnected.connect(_return_menu)
	$MainMenuCLayer/MainMenu.mount_demand.connect(_on_mount)
	$MainMenuCLayer/MainMenu.join_demand.connect(_on_join)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mount() -> void:
	var erreur := Reseau.heberger()
	if erreur != OK:
		push_error("Impossible d'héberger : %s" % error_string(erreur))
		return
	# Seul le serveur ajoute le niveau, le NiveauSpawner le copie chez les clients
	#niveau.add_child(NIVEAU.instantiate(), true)
	#menu.hide()
 
func _on_join(ip: String) -> void:
	var erreur := Reseau.rejoindre(ip)
	if erreur != OK:
		push_error("Impossible de rejoindre : %s" % error_string(erreur))



func _return_menu():
	MainMenu.show()
