extends PanelContainer

## Player wants to review run statistics.
signal run_details_requested(run_data: Dictionary)

@onready var rank_label = $HBoxContainer/RankLabel
@onready var initials_label = $HBoxContainer/InitialsLabel
@onready var score_label = $HBoxContainer/ScoreLabel
@onready var pps_label = $HBoxContainer/PPSLabel
@onready var time_label = $HBoxContainer/TimeLabel
@onready var date_label = $HBoxContainer/DateLabel


var run_data: Dictionary

func setup(
    rank: int,
    entry: Dictionary
) -> void:
    run_data = entry
    
    match rank:
        1:
            rank_label.text = "🥇"
        2:
            rank_label.text = "🥈"
        3:
            rank_label.text = "🥉"
        4:
            rank_label.text = "🎖️"
        5:
            rank_label.text = "🏅"

    initials_label.text = entry["initials"]

    score_label.text = GameManager.format_money(
        entry["score"]
    )

    pps_label.text = "%.2f" % entry["pps"]

    time_label.text = GameManager.format_time(
        entry["time_ms"] / 1000.0
    )

    date_label.text = entry["timestamp"].replace("T", " ").substr(0, 16)


func _on_details_button_pressed() -> void:
    print("i'm requesting run details but?")
    run_details_requested.emit(run_data)
