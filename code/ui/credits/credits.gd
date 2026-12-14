extends Control

class_name CreditsMenu

signal exit_pressed
signal video_finished
signal skip_pressed

const CREDITS_VIDEO: VideoStream = preload("res://assets/videos/final_credits.ogv")

@onready var video_player: HoldToSkipVideoPlayer = $VideoPlayer
@onready var exit_button: Button = $exitButton


func _ready() -> void:
	exit_button.hide()
	exit_button.pressed.connect(_on_exit_button_pressed)
	video_player.finished.connect(_on_video_finished)
	video_player.skipped.connect(_on_video_skipped)


func play_video() -> bool:
	exit_button.hide()
	video_player.stop()
	video_player.stream = CREDITS_VIDEO
	video_player.paused = false
	video_player.play()
	await get_tree().process_frame
	if not video_player.is_playing():
		push_error("Credits video failed to start: %s" % CREDITS_VIDEO.resource_path)
		return false
	return true


func _on_video_finished() -> void:
	exit_button.show()
	video_finished.emit()


func _on_video_skipped() -> void:
	video_player.stop()
	skip_pressed.emit()


func _on_exit_button_pressed() -> void:
	video_player.stop()
	exit_pressed.emit()
