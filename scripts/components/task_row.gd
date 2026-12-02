# task_row.gd
extends HBoxContainer

## 
# The TaskRow script represents a single production row
#
# Responsibilities
# - Runs task production cycles.
# - Advances progress bars.
# - Awards money on completion.
# - Auto-restarts when a manager is owned.
# - Emits structured economy events into GameState.
#
# Time Authority
# - Action.gd owns elapsed run time.
# - TaskRow never tracks run time.
# - TaskRow requests current run time when
#   analytics events must be recorded.
#
# Analytics
# 
# Completion events:
#
# {
#     "time": 85.342,
#     "type": "task_completed",
#     "color": "red",
#     "money": 56700.0,
#     "payout": 42.0
# }
##

signal task_started(tier: int)

var task_index: int
var task_data: Dictionary
var running: bool = false # task progress flag
var progress: float = 0.0 # amount of work done
var elapsed: float = 0 # internal progress timer


@onready var start_button: Button = $StartButton
@onready var progress_bar: ProgressBar = $ProgressBar


func initialize_task(index: int, data: Dictionary) -> void:
    task_index = index
    task_data = data
    
    # Set the button text to the task name (or tier number/abbreviation)
    start_button.text = str(task_data["payout"])
    
    # Optional: Apply your GameManager theme colors directly to the button/progress bar based on tier
    if GameManager.TASK_COLORS.has(task_data["tier"]):
        var colors = GameManager.TASK_COLORS[task_data["tier"]]
        
        # Style the start button using theme overrides
        var btn_style = StyleBoxFlat.new()
        btn_style.bg_color = colors["button"]
        btn_style.border_color = colors["border"]
        btn_style.corner_radius_top_left = 4
        btn_style.corner_radius_top_right = 4
        btn_style.corner_radius_bottom_right = 4
        btn_style.corner_radius_bottom_left = 4
        start_button.add_theme_stylebox_override("normal", btn_style)
        start_button.add_theme_color_override("font_color", colors["text"])
        
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    apply_theme()
    refresh_ui()


func _ready() -> void:
    progress_bar.min_value = 0.0
    progress_bar.max_value = 1.0
    progress_bar.value = 0.0


func _process(delta: float) -> void:
    if GameManager.is_game_over:
        running = false
        progress_bar.value = 0.0
        start_button.disabled = true

        return
    
    if GameManager.is_game_paused:
        return

    if task_data["owned"] and not running:
        start_task()

        
    if not running:
        return

    elapsed += delta

    var progress_ratio: float = (
        elapsed / float(task_data["speed"])
    )

    progress_bar.value = clamp(progress_ratio, 0.0, 1.0)

            
    if progress_ratio >= 1.0:
        complete_task()


# player manually starts task production
func _on_start_button_pressed() -> void:
    AudioManager.play_task_click()

    task_started.emit(task_data["tier"])
    
    start_task()


func apply_theme():
    var tier: int = int(task_data["tier"])
    
    MyTheme.apply_taskrow_theme(
        start_button,
        progress_bar,
        tier
    )


func refresh_ui():
    start_button.text = str(task_data["payout"])


func start_task() -> void:
    if running:
        return
    
    running = true
    elapsed = 0.0
    
    progress_bar.value = 0.0
    
    start_button.disabled = true


func complete_task() -> void:
    running = false
    progress = 0.0
    progress_bar.value = 0.0
    start_button.disabled = false
    
    # Reward money via GameManager!
    GameManager.earn_money(task_data["payout"])
    AudioManager.play_task_complete()
    
    # refresh ui
    refresh_ui()
