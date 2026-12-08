extends Control


func _ready() -> void:
	AudioManager.play("spider_song")


func _on_play_sfx_pressed() -> void:
	AudioManager.play("hit")


func _on_change_spider_pressed() -> void:
	AudioManager.change("spider_song")


func _on_change_uke_pressed() -> void:
	AudioManager.change("uke_song")
