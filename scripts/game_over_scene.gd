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
signal continue_requested

## Player wants to review run statistics.
signal graph_requested

## Player wants to exit the application.
signal exit_requested


# ------------------------------------------------------------------
# UI References
# ------------------------------------------------------------------
@onready var game_over_label: Label = $GameOverMarginContainer/VBoxContainer/GameOverLabel

@onready var time_value: Label = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/TimeHBoxContainer/TimeValue
@onready var score_value: Label = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/ScoreHBoxContainer/ScoreValue
@onready var spent_value: Label = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/SpentHBoxContainer/SpentValue
@onready var efficiency_value: Label = \
    $GameOverMarginContainer/VBoxContainer/GridContainer2/EfficiencyHBoxContainer/EfficiencyValue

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
        GameManager.run_view_mode
        == GameManager.RunViewMode.HISTORICAL
    ):
        run = GameManager.selected_run
    else:
        run = GameManager.get_run_summary()

    if GameManager.eligible_to_save:
        game_over_label.text = "WINNER"
        game_over_label.add_theme_color_override(
            "font_color",
            Color("9988ff")
        )
    else:
        game_over_label.text = "Game Over"
        game_over_label.add_theme_color_override(
            "font_color",
            Color.WHITE
        )

    score_value.text = GameManager.format_money(
        run["score"]
    )

    time_value.text = GameManager.format_time(
        run["time_ms"] / 1000.0
    )

    spent_value.text = GameManager.format_money(
        run["total_spent"]
    )

    efficiency_value.text = (
        "%.2f points/sec"
        % run["pps"]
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

        manager_labels[i].text = str(
            manager_counts[i]
        )
# ------------------------------------------------------------------
# Button Handlers
# ------------------------------------------------------------------

##
# Notify AppRoot that the player wants
# to start a new run.
##
func _on_continue_button_pressed() -> void:
    continue_requested.emit()


##
# Notify AppRoot that the player wants
# to view detailed statistics.
##
func _on_graph_button_pressed() -> void:
    graph_requested.emit()


##
# Notify AppRoot that the player wants
# to exit the application.
##
func _on_exit_button_pressed() -> void:
    exit_requested.emit()
