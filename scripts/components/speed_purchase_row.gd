extends VBoxContainer

##
# SpeedPurchaseRow
#
# Displays and processes task speed upgrades.
#
# Responsibilities:
#   • Display speed upgrade costs.
#   • Apply ROYGBIV theming.
#   • Validate available funds.
#   • Reduce task completion time.
#   • Increase future upgrade costs.
#   • Refresh button labels.
#
# Economy Model:
#   Speed upgrades reduce the task cycle duration.
#
#   Example:
#
#       Initial cycle duration: 1.50s
#
#       Buy #1 -> 1.35s
#       Buy #2 -> 1.22s
#       Buy #3 -> 1.10s
#
#   Smaller durations complete more often,
#   producing greater income over time.
#
# Unlike manager purchases, speed upgrades may be
# purchased repeatedly.
##
const InsufficientFeedback := preload(
    "res://globals/InsufficientFeedback.gd"
)

var insufficient: InsufficientFeedback = (
    InsufficientFeedback.new()
)

@onready var button_array: Array[Button] = [
    $PanelContainer/MarginContainer/SpeedPurchaseHBox/RedButton,
    $PanelContainer/MarginContainer/SpeedPurchaseHBox/OrangeButton,
    $PanelContainer/MarginContainer/SpeedPurchaseHBox/YellowButton,
    $PanelContainer/MarginContainer/SpeedPurchaseHBox/GreenButton,
    $PanelContainer/MarginContainer/SpeedPurchaseHBox/BlueButton,
    $PanelContainer/MarginContainer/SpeedPurchaseHBox/GrayButton,
    $PanelContainer/MarginContainer/SpeedPurchaseHBox/VioletButton,
]

##
# Initializes all speed purchase buttons.
#
# Connects button events, applies tier themes,
# and populates cost labels.
##
func initialize_row(task_data: Array) -> void:
    for i in range(button_array.size()):
        var button: Button = button_array[i]
        var task: Dictionary = task_data[i]

        button.pressed.connect(
            _on_pressed.bind(i)
        )

        button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

        apply_theme(button, task)
        refresh(button, i)

##
# Applies the ROYGBIV theme associated
# with the task tier.
##
func apply_theme(
    button: Button,
    task: Dictionary
) -> void:
    MyTheme.apply_augment_theme(
        button,
        int(task["tier"])
    )

##
# Handles player speed upgrade requests.
##
func _on_pressed(task_index: int) -> void:
    buy_speed(task_index)

##
# Purchases a speed upgrade.
#
# Effects:
#   • Deducts money.
#   • Reduces cycle duration.
#   • Raises future upgrade costs.
#   • Refreshes button display.
##
func buy_speed(task_index: int) -> void:
    var task: Dictionary = (
        GameManager.tasks[task_index]
    )

    var cost: float = (
        task["speed_upgrade_cost"]
    )

    var tier: int = (
        task["tier"]
    )

    if not await insufficient.check_and_flash(
        button_array[task_index],
        cost,
        tier
    ):
        return

    AudioManager.play_buy_click()

    GameManager.spend_money(cost)

    GameManager.record_action(
        GameManager.ActionType.SPEED_PURCHASE,
        tier,
        cost,
        {
            "task_name": task["name"]
        }
    
    )

    #
    # Reduce cycle duration by 10%.
    #
    task["speed"] *= 0.90

    #
    # Prevent impossible values.
    #
    task["speed"] = max(
        task["speed"],
        0.10
    )

    #
    # Increase next upgrade cost.
    #
    task["speed_upgrade_cost"] *= 1.15

    refresh(
        button_array[task_index],
        task_index
    )

##
# Refreshes displayed speed upgrade cost.
##
func refresh(
    button: Button,
    task_index: int
) -> void:
    var cost: float = (
        GameManager.tasks[task_index]
        ["speed_upgrade_cost"]
    )

    button.text = GameManager.format_money(cost)

    button.tooltip_text = (
        GameManager.get_speed_tooltip(GameManager.tasks[task_index])
    )
