extends PanelContainer


@onready var btn_up = $VBoxContainer/Up
@onready var label = $VBoxContainer/Label
@onready var btn_down = $VBoxContainer/Down
@onready var repeat_timer: Timer = $RepeatTimer

var alphabet := [
    "A", "B", "C", "D", "E", "F", "G",
    "H", "I", "J", "K", "L", "M", "N",
    "O", "P", "Q", "R", "S", "T", "U",
    "V", "W", "X", "Y", "Z",
    "0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
    " "
]

var index := 0
var repeat_direction: int = 0

func get_character() -> String:
    return label.text

func _on_up_pressed() -> void:
    index -= 1

    if index < 0:
        index = alphabet.size() - 1

    label.text = alphabet[index]

func _on_down_pressed() -> void:
    index = (index + 1) % alphabet.size()
    label.text = alphabet[index]

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed:
        match event.button_index:
            MOUSE_BUTTON_WHEEL_UP:
                _on_up_pressed()

            MOUSE_BUTTON_WHEEL_DOWN:
                _on_down_pressed()

func _on_up_button_down() -> void:
    repeat_direction = -1

    _on_up_pressed()

    repeat_timer.start()

func _on_up_button_up() -> void:
    repeat_timer.stop()

func _on_down_button_down() -> void:
    repeat_direction = 1

    _on_down_pressed()

    repeat_timer.start()

func _on_down_button_up() -> void:
    repeat_timer.stop()

func _on_repeat_timer_timeout() -> void:
    match repeat_direction:
        -1:
            _on_up_pressed()

        1:
            _on_down_pressed()