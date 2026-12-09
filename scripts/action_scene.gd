# action_scene.gd

##
# Main gameplay scene.
#
# Responsibilities:
#   • Display player score and elapsed time.
#   • Initialize task and purchase rows.
#   • Coordinate gameplay signals.
#   • Refresh HUD elements.
#
# Notes:
#   • GameManager owns the simulation state.
#   • GameManager owns elapsed run time.
#   • GameManager owns analytics collection.
#   • ActionScene displays state and responds to UI events.
##
extends PanelContainer


# ------------------------------------------------------------------
# CONSTANTS
# ------------------------------------------------------------------

const InsufficientFeedback := preload(
    "res://globals/InsufficientFeedback.gd"
)


# ------------------------------------------------------------------
# NODE REFERENCES
# ------------------------------------------------------------------

@onready var clock_value: Label = $ActionMarginContainer/HBoxContainer/PanelContainer/MarginContainer/HUDVBox/ClockVBox/ClockValue

@onready var score_value: Label = $ActionMarginContainer/HBoxContainer/PanelContainer/MarginContainer/HUDVBox/ScoreVBox/ScoreValue

@onready var efficiency_value: Label = $ActionMarginContainer/HBoxContainer/PanelContainer/MarginContainer/HUDVBox/EfficiencyVBox/EfficiencyValue

@onready var percent_value: Label = $ActionMarginContainer/HBoxContainer/PanelContainer/MarginContainer/HUDVBox/GoalVBox/PercentValue

@onready var goal_progress: Control = $ActionMarginContainer/HBoxContainer/PanelContainer/MarginContainer/HUDVBox/GoalVBox/GoalProgress


## Array of 7 task rows in ROYGBIV order.
@onready var task_rows := [
    $ActionMarginContainer/HBoxContainer/VBoxContainer/TasksVBox/RedTaskRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/TasksVBox/OrangeTaskRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/TasksVBox/YellowTaskRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/TasksVBox/GreenTaskRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/TasksVBox/BlueTaskRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/TasksVBox/GrayTaskRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/TasksVBox/VioletTaskRow
]

@onready var augment_rows := [
    $ActionMarginContainer/HBoxContainer/VBoxContainer/HBoxContainer/AugmentVBox/TaskPurchaseRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/HBoxContainer/AugmentVBox/SpeedPurchaseRow,
    $ActionMarginContainer/HBoxContainer/VBoxContainer/HBoxContainer/AugmentVBox/ManagerPurchaseRow
]


# ------------------------------------------------------------------
# MEMBER VARIABLES
# ------------------------------------------------------------------

var insufficient: InsufficientFeedback = (
    InsufficientFeedback.new()
)


# ------------------------------------------------------------------
# GODOT CALLBACKS
# ------------------------------------------------------------------

##
# Initializes UI and subscribes to signals.
##
func _ready() -> void:
    # Subscribe to money updates.
    GameManager.money_updated.connect(
        _on_money_updated
    )

    update_score_display(
        GameManager.money
    )

    # Initialize HUD.
    clock_value.text = "00:00.000"

    score_value.text = (
        "$" +
        GameManager.format_money(
            GameManager.money
        )
    )

    efficiency_value.text = "$0.00/s"

    # Subscribe to task-start events.
    for row in task_rows:
        row.task_started.connect(
            _on_task_started
        )

    initialize_task_rows()
    initialize_augment_rows()


##
# Updates HUD information every frame.
##
func _process(
    delta: float
) -> void:
    if GameManager.is_game_over:
        return

    if GameManager.is_game_paused:
        return

    GameManager.update_clock(delta)

    # --------------------------------------------------------------
    # Time
    # --------------------------------------------------------------

    clock_value.text = (
        GameManager.format_time(
            GameManager.elapsed_time
        )
    )

    # --------------------------------------------------------------
    # Efficiency (Points Per Second)
    # --------------------------------------------------------------

    var wps: float = 0.0

    if GameManager.elapsed_time > 0.0:
        wps = (
            GameManager.money /
            GameManager.elapsed_time
        )

    efficiency_value.text = (
        "$%.2f/s" % wps
    )

    # --------------------------------------------------------------
    # Goal Progress
    # --------------------------------------------------------------

    var goal_progress_pct: float = (
        GameManager.money /
        GameManager.GOAL_MONEY
    ) * 100.0

    percent_value.text = (
        "%.2f%%" % goal_progress_pct
    )

    goal_progress.set_progress(
        GameManager.money /
        GameManager.GOAL_MONEY
    )

    GameManager.check_end_game_condition()


# ------------------------------------------------------------------
# SIGNAL HANDLERS
# ------------------------------------------------------------------

##
# Refreshes score label whenever money changes.
##
func _on_money_updated(
    new_amount: float
) -> void:
    update_score_display(
        new_amount
    )


##
# Handles a task-start request from a TaskRow.
##
func _on_task_started(
    tier: int
) -> void:
    GameManager.start_clock()
    
    GameManager.record_action(
        GameManager.ActionType.TASK_START,
        tier,
        0.0
    )


# ------------------------------------------------------------------
# INITIALIZATION
# ------------------------------------------------------------------

##
# Initializes all task rows using GameManager task data.
##
func initialize_task_rows() -> void:
    for i in range(task_rows.size()):
        var row = task_rows[i]

        if row == null:
            continue

        var task_data = (
            GameManager.tasks[i]
        )

        if row.has_method(
            "initialize_task"
        ):
            row.initialize_task(
                i,
                task_data
            )


##
# Initializes all purchase rows.
##
func initialize_augment_rows() -> void:
    for row in augment_rows:
        if row == null:
            continue

        if row.has_method(
            "initialize_row"
        ):
            row.initialize_row(
                GameManager.DEFAULT_TASKS
            )


# ------------------------------------------------------------------
# UI HELPERS
# ------------------------------------------------------------------

##
# Updates the score display.
##
func update_score_display(
    amount: float
) -> void:
    score_value.text = (
        "$" +
        GameManager.format_money(
            amount
        )
    )
