extends PanelContainer

@onready var selectors: Array = [
    $SaveSceneMargin/VBoxContainer/VBoxContainer/HBoxContainer/FirstCharacterSelector,
    $SaveSceneMargin/VBoxContainer/VBoxContainer/HBoxContainer/MiddleCharacterSelector,
    $SaveSceneMargin/VBoxContainer/VBoxContainer/HBoxContainer/LastCharacterSelector
]

@onready var time_value = $SaveSceneMargin/VBoxContainer/GridContainer2/TimeHBoxContainer/TimeValue
@onready var score_value = $SaveSceneMargin/VBoxContainer/GridContainer2/ScoreHBoxContainer/ScoreValue
@onready var spent_value = $SaveSceneMargin/VBoxContainer/GridContainer2/SpentHBoxContainer/SpentValue
@onready var efficiency_value = $SaveSceneMargin/VBoxContainer/GridContainer2/EfficiencyHBoxContainer/EfficiencyValue


func _ready() -> void:
    var summary := GameManager.get_run_summary()
    
    time_value.text = GameManager.format_time(
        summary["time_ms"] / 1000.0
    )
    score_value.text = GameManager.format_money(
        summary["score"]
    )
    spent_value.text = GameManager.format_money(
        summary["total_spent"]
    )
    efficiency_value.text = (
        "%.2f points/sec"
        % summary["pps"]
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
