
extends Node2D

const LEVEL_ONE := "res://Scenes/level_one.tscn"

@onready var play_button: Button = $CanvasLayer/CenterContainer/MenuPanel/Content/PlayButton
@onready var exit_button: Button = $CanvasLayer/CenterContainer/MenuPanel/Content/ExitButton

var level_one_scene: PackedScene = null
var level_loading := false
var level_ready := false


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

	play_button.grab_focus()

	# Begin loading immediately in the background.
	var error := ResourceLoader.load_threaded_request(
		LEVEL_ONE,
		"PackedScene",
		true
	)

	if error != OK:
		push_error("Failed to start loading level: %s" % LEVEL_ONE)
		play_button.disabled = true
		return

	level_loading = true
	play_button.text = "LOADING..."


func _process(_delta: float) -> void:
	if not level_loading or level_ready:
		return

	var progress: Array = []

	var status := ResourceLoader.load_threaded_get_status(
		LEVEL_ONE,
		progress
	)

	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if not progress.is_empty():
				var percentage := int(progress[0] * 100.0)
				play_button.text = "LOADING... %d%%" % percentage

		ResourceLoader.THREAD_LOAD_LOADED:
			level_one_scene = ResourceLoader.load_threaded_get(
				LEVEL_ONE
			) as PackedScene

			if level_one_scene == null:
				push_error("Level failed to load as PackedScene.")
				play_button.disabled = true
				level_loading = false
				return

			level_ready = true
			level_loading = false

			play_button.disabled = false
			play_button.text = "PLAY"

		ResourceLoader.THREAD_LOAD_FAILED:
			push_error("Failed to load level: %s" % LEVEL_ONE)
			play_button.disabled = true
			level_loading = false

		ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("Invalid level resource: %s" % LEVEL_ONE)
			play_button.disabled = true
			level_loading = false


func _on_play_pressed() -> void:
	if not level_ready or level_one_scene == null:
		return

	play_button.disabled = true
	play_button.text = "ENTERING..."

	var error := get_tree().change_scene_to_packed(level_one_scene)

	if error != OK:
		push_error("Could not open level. Error: %d" % error)
		play_button.disabled = false
		play_button.text = "PLAY"


func _on_exit_pressed() -> void:
	get_tree().quit()
