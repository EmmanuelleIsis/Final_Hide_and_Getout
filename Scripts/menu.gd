
extends Node2D

const LEVEL_ONE := "res://Scenes/level_one.tscn"


func _ready() -> void:
	$CanvasLayer/CenterContainer/MenuPanel/Content/PlayButton.pressed.connect(_on_play_pressed)
	$CanvasLayer/CenterContainer/MenuPanel/Content/ExitButton.pressed.connect(_on_exit_pressed)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(LEVEL_ONE)


func _on_exit_pressed() -> void:
	get_tree().quit()
