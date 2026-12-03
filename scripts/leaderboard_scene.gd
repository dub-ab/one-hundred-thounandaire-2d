extends PanelContainer

signal back_requested
signal run_details_requested(run_data: Dictionary)


@onready var rows := [
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent1,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent2,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent3,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent4,
    $MarginContainer/HBoxContainer/VBoxContainer/LeaderboardComponent5
]

func _ready() -> void:
    populate()


func populate() -> void:
    for row in rows:
        row.visible = false

    for i in range(GameManager.highscores.size()):
        rows[i].visible = true

        rows[i].setup(
            i + 1,
            GameManager.highscores[i]
        )

        rows[i].run_details_requested.connect(
            _on_run_details_requested
        )


func _on_back_button_pressed() -> void:
    back_requested.emit()

func _on_run_details_requested(run_data: Dictionary) -> void:
    run_details_requested.emit(run_data)
