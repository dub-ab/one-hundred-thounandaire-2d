# splash_scene.gd
extends PanelContainer

# Declare custom signals for the parent to listen to
signal play_requested
signal leaderboard_requested


func _on_play_button_pressed() -> void:
    play_requested.emit()


func _on_leaderboard_button_pressed() -> void:
    leaderboard_requested.emit()
