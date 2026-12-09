extends VBoxContainer

##
# ManagerPurchaseRow
#
# Displays and processes manager purchases.
#
# Responsibilities:
#   • Display manager costs.
#   • Apply ROYGBIV theming.
#   • Validate available funds.
#   • Unlock task automation.
#   • Disable completed purchases.
#   • Refresh button labels.
#
# Economy Model:
#   Managers are binary upgrades.
#
#   A manager may only be purchased once.
#
#   Before Purchase:
#       Player manually starts production.
#
#   After Purchase:
#       The task automatically restarts
#       production when a cycle completes.
#
# Unlike task and speed upgrades, managers
# do not have levels and do not scale.
##
const InsufficientFeedback := preload(
    "res://globals/InsufficientFeedback.gd"
)

var insufficient: InsufficientFeedback = (
    InsufficientFeedback.new()
)

##
# Stores manager purchase buttons in
# ROYGBIV order.
##
@onready var button_array: Array[Button] = [
    $PanelContainer/MarginContainer/ManagerPurchaseHBox/RedButton,
    $PanelContainer/MarginContainer/ManagerPurchaseHBox/OrangeButton,
    $PanelContainer/MarginContainer/ManagerPurchaseHBox/YellowButton,
    $PanelContainer/MarginContainer/ManagerPurchaseHBox/GreenButton,
    $PanelContainer/MarginContainer/ManagerPurchaseHBox/BlueButton,
    $PanelContainer/MarginContainer/ManagerPurchaseHBox/GrayButton,
    $PanelContainer/MarginContainer/ManagerPurchaseHBox/VioletButton,
]

##
# Initializes all manager purchase buttons.
#
# Connects purchase signals, applies tier
# themes, and displays current manager costs.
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
# with a task tier.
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
# Handles manager purchase requests.
##
func _on_pressed(task_index: int) -> void:
    buy_manager(task_index)

##
# Purchases a manager.
#
# Effects:
#   • Deducts money.
#   • Enables task automation.
#   • Disables further purchases.
#   • Refreshes button state.
##
func buy_manager(task_index: int) -> void:
    var task: Dictionary = (
        GameManager.tasks[task_index]
    )

    #
    # Already purchased.
    #
    if task.get("owned", false):
        return

    var cost: float = (
        task["manager_cost"]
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
        
        GameManager.ActionType.MANAGER_PURCHASE,
        tier,
        cost,
        {
            "task_name": task["name"]
        }
    )

    #
    # Enable automation.
    #
    task["owned"] = true

    refresh(
        button_array[task_index],
        task_index
    )

##
# Refreshes the manager button display.
#
# Purchased managers show Owned
# and may no longer be purchased.
##
func refresh(
    button: Button,
    task_index: int
) -> void:
    var task: Dictionary = (
        GameManager.tasks[task_index]
    )

    if task.get("owned", false):
        button.text = "Owned"
        button.disabled = true
        return

    button.text = GameManager.format_money(
        task["manager_cost"]
    )

    button.tooltip_text = (
        GameManager.get_manager_tooltip(task)
    )
