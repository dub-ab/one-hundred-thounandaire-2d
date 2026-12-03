extends VBoxContainer

##
# TaskPurchaseRow
#
# Displays and processes task ownership purchases.
#
# Responsibilities:
#   • Display purchase costs for each ROYGBIV task tier.
#   • Apply ROYGBIV theming to purchase buttons.
#   • Validate available funds before purchase.
#   • Increase task payout when purchased.
#   • Increase the next purchase cost.
#   • Refresh button labels after purchases.
#
# Economy Model:
#   Purchasing a task increases the task's payout by the
#   configured payout_increment amount.
#
# Example:
#
#   Red:
#       payout = 1
#       payout_increment = 1
#
#       Buy #1 -> payout = 2
#       Buy #2 -> payout = 3
#       Buy #3 -> payout = 4
#
#   Orange:
#       payout = 4
#       payout_increment = 4
#
#       Buy #1 -> payout = 8
#       Buy #2 -> payout = 12
#       Buy #3 -> payout = 16
#
# Task ownership upgrades are progressive and may be
# purchased repeatedly.
##


const InsufficientFeedback := preload(
    "res://globals/InsufficientFeedback.gd"
)

var insufficient: InsufficientFeedback = (
    InsufficientFeedback.new()
)


@onready var button_array: Array[Button] = [
    $PanelContainer/MarginContainer/TaskPurchaseHBox/RedButton,
    $PanelContainer/MarginContainer/TaskPurchaseHBox/OrangeButton,
    $PanelContainer/MarginContainer/TaskPurchaseHBox/YellowButton,
    $PanelContainer/MarginContainer/TaskPurchaseHBox/GreenButton,
    $PanelContainer/MarginContainer/TaskPurchaseHBox/BlueButton,
    $PanelContainer/MarginContainer/TaskPurchaseHBox/GrayButton,
    $PanelContainer/MarginContainer/TaskPurchaseHBox/VioletButton,
]


##
# Initializes all task purchase buttons.
#
# Connects signals, applies tier color themes,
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
# Handles player purchase requests.
##
func _on_pressed(task_index: int) -> void:
    buy_task(task_index)

##
# Purchases one additional ownership level
# for the selected task.
#
# Effects:
#   • Deducts money.
#   • Increases payout.
#   • Raises future purchase cost.
#   • Refreshes button label.
##
func buy_task(task_index: int) -> void:
    var task: Dictionary = (
        GameManager.tasks[task_index]
    )

    var cost: float = (
        task["payout_upgrade_cost"]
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
        GameManager.ActionType.TASK_PURCHASE,
        tier,
        cost,
        {
            "task_name": task["name"]
        }
    
    )

    #
    # Increase production value.
    #
    task["payout"] += task["payout_increment"]

    #
    # Increase next purchase cost.
    #
    task["payout_upgrade_cost"] *= 1.10

    refresh(
        button_array[task_index],
        task_index
    )

##
# Refreshes the displayed purchase cost.
##
func refresh(
    button: Button,
    task_index: int
) -> void:
    var cost: float = (
        GameManager.tasks[task_index]
        ["payout_upgrade_cost"]
    )

    button.text = GameManager.format_money(cost)

    button.tooltip_text = (
        GameManager.get_payout_tooltip(GameManager.tasks[task_index])
    )
