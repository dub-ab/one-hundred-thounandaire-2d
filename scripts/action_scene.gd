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

@onready var score_label: Label = (
    $ActionMarginContainer/VBoxContainer/HUDHBox/ScoreLabel
)

@onready var clock_label: Label = (
    $ActionMarginContainer/VBoxContainer/HUDHBox/ClockLabel
)


## Array of 7 task rows in ROYGBIV order.
@onready var task_rows := [
    $ActionMarginContainer/VBoxContainer/TasksVBox/RedTaskRow,
    $ActionMarginContainer/VBoxContainer/TasksVBox/OrangeTaskRow,
    $ActionMarginContainer/VBoxContainer/TasksVBox/YellowTaskRow,
    $ActionMarginContainer/VBoxContainer/TasksVBox/GreenTaskRow,
    $ActionMarginContainer/VBoxContainer/TasksVBox/BlueTaskRow,
    $ActionMarginContainer/VBoxContainer/TasksVBox/GrayTaskRow,
    $ActionMarginContainer/VBoxContainer/TasksVBox/VioletTaskRow
]

@onready var augment_rows := [
    $ActionMarginContainer/VBoxContainer/AugmentVBox/TaskPurchaseRow,
    $ActionMarginContainer/VBoxContainer/AugmentVBox/SpeedPurchaseRow,
    $ActionMarginContainer/VBoxContainer/AugmentVBox/ManagerPurchaseRow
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
func _process(delta: float) -> void:
    if GameManager.is_game_over:
        return

    if GameManager.is_game_paused:
        return

    GameManager.update_clock(delta)

    clock_label.text = (
        "Time: " +
        GameManager.format_time(
            GameManager.elapsed_time
        )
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
    score_label.text = (
        "Score: $" +
        GameManager.format_money(
            amount
        )
    )