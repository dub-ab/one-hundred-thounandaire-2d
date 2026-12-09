extends PanelContainer

##
# Game Over Screen
#
# Responsibilities:
#   • Display finalized run statistics.
#   • Expose user intent through signals.
#   • Remain agnostic about scene navigation.
#
# Non-Responsibilities:
#   • Resetting game state.
#   • Saving highscores.
#   • Scene switching.
#   • Determining leaderboard eligibility.
#
# Those concerns belong to AppRoot and GameManager.
##

# ------------------------------------------------------------------
# Signals
# ------------------------------------------------------------------

## Player wants to start another run.
signal game_over_back_requested

## Player wants to review run plot.
signal graph_requested

## Player wants to exit the application.
signal exit_requested


# ------------------------------------------------------------------
# UI References
# ------------------------------------------------------------------
@onready var game_over_label: Label = $GameOverMarginContainer/VBoxContainer/GameOverLabel

@onready var wealth_total_value: Label = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/WealthTotalHBoxContainer/WealthTotalValue
@onready var wealth_rate_value: Label = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/WealthRateHBoxContainer/WealthRateValue
@onready var spending_efficiency_value = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/SpendingEfficiency/SpendingEfficiencyValue
@onready var time_value: Label = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/TimeHBoxContainer/TimeValue

@onready var task_labels := [
    $GameOverMarginContainer/VBoxContainer/GridContainer/TaskRed,
    $GameOverMarginContainer/VBoxContainer/GridContainer/TaskOrange,
    $GameOverMarginContainer/VBoxContainer/GridContainer/TaskYellow,
    $GameOverMarginContainer/VBoxContainer/GridContainer/TaskGreen,
    $GameOverMarginContainer/VBoxContainer/GridContainer/TaskBlue,
    $GameOverMarginContainer/VBoxContainer/GridContainer/TaskGray,
    $GameOverMarginContainer/VBoxContainer/GridContainer/TaskViolet,
]
@onready var upgrade_labels := [
    $GameOverMarginContainer/VBoxContainer/GridContainer/UpgradeRed,
    $GameOverMarginContainer/VBoxContainer/GridContainer/UpgradeOrange,
    $GameOverMarginContainer/VBoxContainer/GridContainer/UpgradeYellow,
    $GameOverMarginContainer/VBoxContainer/GridContainer/UpgradeGreen,
    $GameOverMarginContainer/VBoxContainer/GridContainer/UpgradeBlue,
    $GameOverMarginContainer/VBoxContainer/GridContainer/UpgradeGray,
    $GameOverMarginContainer/VBoxContainer/GridContainer/UpgradeViolet,
]
@onready var speed_labels := [
    $GameOverMarginContainer/VBoxContainer/GridContainer/SpeedRed,
    $GameOverMarginContainer/VBoxContainer/GridContainer/SpeedOrange,
    $GameOverMarginContainer/VBoxContainer/GridContainer/SpeedYellow,
    $GameOverMarginContainer/VBoxContainer/GridContainer/SpeedGreen,
    $GameOverMarginContainer/VBoxContainer/GridContainer/SpeedBlue,
    $GameOverMarginContainer/VBoxContainer/GridContainer/SpeedGray,
    $GameOverMarginContainer/VBoxContainer/GridContainer/SpeedViolet,
]
@onready var manager_labels := [
    $GameOverMarginContainer/VBoxContainer/GridContainer/ManagerRed,
    $GameOverMarginContainer/VBoxContainer/GridContainer/ManagerOrange,
    $GameOverMarginContainer/VBoxContainer/GridContainer/ManagerYellow,
    $GameOverMarginContainer/VBoxContainer/GridContainer/ManagerGreen,
    $GameOverMarginContainer/VBoxContainer/GridContainer/ManagerBlue,
    $GameOverMarginContainer/VBoxContainer/GridContainer/ManagerGray,
    $GameOverMarginContainer/VBoxContainer/GridContainer/ManagerViolet,
]


# ------------------------------------------------------------------
# Lifecycle
# ------------------------------------------------------------------

##
# Populates the Game Over screen using either:
#   • The current completed run
#   • A historical leaderboard run
##
func _ready() -> void:
    var run: Dictionary

    if (
        GameManager.run_view_mode == GameManager.RunViewMode.LIVE
    ):
        run = GameManager.get_run_summary()
    else:
        run = GameManager.historic_run

    if GameManager.eligible_to_save:
        game_over_label.text = "WINNER"
        game_over_label.add_theme_color_override(
            "font_color",
            Color("ffdd44")
        )
    else:
        game_over_label.text = "Game Over"
        game_over_label.add_theme_color_override(
            "font_color",
            Color.WHITE
        )

    wealth_total_value.text = "$" + GameManager.format_money(
        run["wealth"]
    )

    wealth_rate_value.text = (
        "$%.2f/sec"
        % run["wealth_rate"]
    )

    spending_efficiency_value.text = "%.1f%%" % (
    (GameManager.GOAL_MONEY / max(run.total_spent, 1.0)) * 100.0
    )
    
    time_value.text = GameManager.format_time(
        run["time_ms"] / 1000.0
    )

    populate_grid(run)


##
# Populates the ROYGBIV analytics grid using
# either the current run analytics or the
# selected historical run analytics.
##
func populate_grid(
    run: Dictionary
) -> void:
    var summary := (
        GameManager.build_action_summary(
            run["analytics"]
        )
    )

    var task_counts = (
        summary[
            GameManager.ActionType.TASK_START
        ]
    )

    var upgrade_counts = (
        summary[
            GameManager.ActionType.TASK_PURCHASE
        ]
    )

    var speed_counts = (
        summary[
            GameManager.ActionType.SPEED_PURCHASE
        ]
    )

    var manager_counts = (
        summary[
            GameManager.ActionType.MANAGER_PURCHASE
        ]
    )

    for i in range(7):
        task_labels[i].text = str(
            task_counts[i]
        )

        upgrade_labels[i].text = str(
            upgrade_counts[i]
        )

        speed_labels[i].text = str(
            speed_counts[i]
        )

        if manager_counts[i] > 0:
            manager_labels[i].text = "✔"
        else:
            manager_labels[i].text = ""
# ------------------------------------------------------------------
# Button Handlers
# ------------------------------------------------------------------

##
# Notify AppRoot that the player wants
# to start a new run.
##
func _on_game_over_back_button_pressed() -> void:
    game_over_back_requested.emit()

##
# Notify AppRoot that the player wants
# to view the plot.
##
func _on_graph_button_pressed() -> void:
    graph_requested.emit()


##
# Notify AppRoot that the player wants
# to exit the application.
##
func _on_exit_button_pressed() -> void:
    exit_requested.emit()
