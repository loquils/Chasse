extends Control

@onready var MountButton = $MainPanelC/MainMenuPanelC/MenuVBoxC/HostMarginC/HostButton
@onready var JoinButton = $MainPanelC/MainMenuPanelC/MenuVBoxC/JoinHBoxC/JoinMarginC/JoinButton
@onready var OptionsButton = $MainPanelC/MainMenuPanelC/MenuVBoxC/UtilsHBoxC/OptionsMarginC/OptionsButton

@onready var IpEntry = $MainPanelC/MainMenuPanelC/MenuVBoxC/JoinHBoxC/JoinIpMarginC/Ip

signal host_demand
signal join_demand(ip: String)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

#Trigger signal on host button pressed.
func _on_host_button_pressed() -> void:
	host_demand.emit()

#Trigger signal on join button pressed.
func _on_join_button_pressed() -> void:
	var ip: String = IpEntry.text
	join_demand.emit(ip)
