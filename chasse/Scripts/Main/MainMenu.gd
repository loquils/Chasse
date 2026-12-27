extends Control

@onready var MountButton = $MainPanelC/MainMenuPanelC/MenuVBoxC/MountMarginC/MountButton
@onready var JoinButton = $MainPanelC/MainMenuPanelC/MenuVBoxC/JoinHBoxC/JoinMarginC/JoinButton
@onready var OptionsButton = $MainPanelC/MainMenuPanelC/MenuVBoxC/UtilsHBoxC/OptionsMarginC/OptionsButton

@onready var IpEntry = $MainPanelC/MainMenuPanelC/MenuVBoxC/JoinHBoxC/JoinIpMarginC/Ip

signal mount_demand
signal join_demand(ip: String)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _on_mount_button_pressed() -> void:
	mount_demand.emit()

func _on_join_button_pressed() -> void:
	var ip: String = IpEntry.text
	join_demand.emit(ip)
