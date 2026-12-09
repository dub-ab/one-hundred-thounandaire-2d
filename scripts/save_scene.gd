extends PanelContainer

@onready var selectors: Array = [
    $SaveSceneMargin/VBoxContainer/VBoxContainer/HBoxContainer/FirstCharacterSelector,
    $SaveSceneMargin/VBoxContainer/VBoxContainer/HBoxContainer/MiddleCharacterSelector,
    $SaveSceneMargin/VBoxContainer/VBoxContainer/HBoxContainer/LastCharacterSelector
]

@onready var wealth_total_value = $SaveSceneMargin/VBoxContainer/GridContainer2/WealthTotalHBoxContainer/WealthTotalValue
@onready var wealth_rate_value = $SaveSceneMargin/VBoxContainer/GridContainer2/WealthRateHBoxContainer/WealthRateValue
@onready var spending_efficiency_value = $SaveSceneMargin/VBoxContainer/GridContainer2/SpendingEfficiencyHBoxContainer/SpendingEfficiencyValue
@onready var time_value = $SaveSceneMargin/VBoxContainer/GridContainer2/TimeHBoxContainer/TimeValue


func _ready() -> void:
    var summary: Dictionary = GameManager.get_run_summary()

    wealth_total_value.text = "$ " + GameManager.format_money(
        summary["wealth"]
    )
    wealth_rate_value.text = (
        "$%.2f/sec"
        % summary["wealth_rate"]
    )

    var efficiency: float = (
        GameManager.GOAL_MONEY /
        max(summary["total_spent"], 1.0)
    ) * 100

    spending_efficiency_value.text = "%.1f%%" % efficiency
    
    time_value.text = GameManager.format_time(
        summary["time_ms"] / 1000.0
    )

    
func get_player_name() -> String:
    var result := ""

    for selector in selectors:
        result += selector.get_character()

    return result.strip_edges()


func _on_save_button_pressed() -> void:
    var player_name = get_player_name()
    
    print(player_name)
    
    GameManager.save_highscore(player_name)
