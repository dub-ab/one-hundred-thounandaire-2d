extends PanelContainer

## Player wants to review run statistics.
signal run_details_requested(run_data: Dictionary)

@onready var rank_label = $MarginContainer/HBoxContainer/RankLabel
@onready var initials_label = $MarginContainer/HBoxContainer/InitialsLabel
@onready var wealth_total_label = $MarginContainer/HBoxContainer/WealthTotalLabel
@onready var wealth_rate_label = $MarginContainer/HBoxContainer/WealthRateLabel
@onready var spending_efficiency_label = $MarginContainer/HBoxContainer/SpendingEfficiencyLabel
@onready var time_label = $MarginContainer/HBoxContainer/TimeLabel
@onready var date_label = $MarginContainer/HBoxContainer/DateLabel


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

    wealth_total_label.text = "$" + GameManager.format_money(
        entry["wealth"]
    )

    wealth_rate_label.text = "$%.2f" % entry["wealth_rate"] + "/sec"

    spending_efficiency_label.text = "%.1f%%" % (
    (GameManager.GOAL_MONEY / max(entry["total_spent"], 1.0)) * 100.0
    )


    time_label.text = GameManager.format_time(
        entry["time_ms"] / 1000.0
    )

    date_label.text = entry["timestamp"].replace("T", " ").substr(0, 16)


func _on_details_button_pressed() -> void:
    run_details_requested.emit(run_data)
