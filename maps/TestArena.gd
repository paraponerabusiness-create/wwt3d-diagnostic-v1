# res://maps/TestArena.gd
extends Node3D

@onready var victory_panel: PanelContainer = $UI/VictoryPanel
@onready var defeat_panel: PanelContainer = $UI/DefeatPanel
@onready var status_label: Label = $UI/TopBar/StatusLabel
@onready var hint_label: Label = $UI/TopBar/HintLabel

func _ready() -> void:
	victory_panel.visible = false
	defeat_panel.visible = false
	GameManager.state_changed.connect(_on_state_changed)
	GameManager.start_match()
	status_label.text = "WORLD WAR TACTIC 3D – Prototype jouable"
	hint_label.text = "Toucher unité = sélectionner  |  Toucher sol/ennemi = ordonner"

func _on_state_changed(new_state: int) -> void:
	match new_state:
		GameManager.State.VICTORY:
			victory_panel.visible = true
			status_label.text = "VICTOIRE"
		GameManager.State.DEFEAT:
			defeat_panel.visible = true
			status_label.text = "DEFAITE"

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()
