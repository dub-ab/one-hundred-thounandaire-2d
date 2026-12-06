extends PanelContainer

signal leaderboard_back_requested
signal run_details_requested(run_data: Dictionary)

@onready var empty_label := $MarginContainer/HBoxContainer/VBoxContainer/EmptyLeaderboardLabel
@onready var reset_line_edit := $MarginContainer/ResetConfirmationPopup/ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ResetLineEdit
@onready var delete_button := $MarginContainer/ResetConfirmationPopup/ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/DeleteButton
@onready var reset_confirmation := $MarginContainer/ResetConfirmationPopup
@onready var color_rect := $MarginContainer/ResetConfirmationPopup/ColorRect
@onready var rows := [
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent1,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent2,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent3,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent4,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent5
]

func refresh_leaderboard() -> void:
    if GameManager.highscores.is_empty():
        print("No scores yet")
        empty_label.show()

        for row in rows:
            row.hide()

        return

    empty_label.hide()

func _ready() -> void:
    empty_label.visible = false
    empty_label.horizontal_alignment = 1
    empty_label.autowrap_mode = 3
    

    reset_confirmation.visible = false
    delete_button.disabled = true

    color_rect.anchors_preset = PRESET_FULL_RECT
    color_rect.color = Color(0, 0, 0, 1.0)
    color_rect.mouse_filter = Control.MOUSE_FILTER_STOP

    populate()
    refresh_leaderboard()


func populate() -> void:
    for row in rows:
        row.visible = false

    for i in range(GameManager.highscores.size()):
        rows[i].visible = true

        rows[i].setup(
            i + 1,
            GameManager.highscores[i]
        )
        if not rows[i].run_details_requested.is_connected(
            _on_run_details_requested
        ):
            rows[i].run_details_requested.connect(
                _on_run_details_requested
            )


func _on_leaderboard_back_button_pressed() -> void:
    leaderboard_back_requested.emit()

func _on_run_details_requested(run_data: Dictionary) -> void:
    run_details_requested.emit(run_data)


func _on_reset_button_pressed() -> void:
    reset_line_edit.clear()
    reset_line_edit.grab_focus()
    reset_confirmation.visible = true


func _on_cancel_button_pressed() -> void:
    reset_confirmation.visible = false
    reset_confirmation.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_reset_line_edit_text_changed(new_text: String) -> void:
    delete_button.disabled = (
        new_text.strip_edges() != "RESET"
    )


func _on_delete_button_pressed() -> void:
    GameManager.highscores.clear()

    GameManager.save_highscores_to_disk()

    populate()
    refresh_leaderboard()

    reset_confirmation.visible = false
    reset_confirmation.mouse_filter = Control.MOUSE_FILTER_IGNORE

    print("high scores cleared")
