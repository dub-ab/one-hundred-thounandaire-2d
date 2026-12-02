# MyTheme.gd (AutoLoad)
extends Node

##
# Applies the unified application theme.
# Call this from payout_button.gd, speed_button.gd, manager_button.gd.
##
func apply_augment_theme(button: Button, tier: int) -> void:
    var colors: Dictionary = GameManager.TASK_COLORS[tier]

    var base: Color = colors["button"]

    var hover: Color
    if tier == 3:
        hover = base.darkened(0.10)
    else:
        hover = base.lightened(0.15)
        
    var pressed: Color = base.darkened(0.15)
    var border: Color = colors["border"]
    var font: Color = colors["text"]

    # Build a base stylebox with border width
    var base_style := StyleBoxFlat.new()
    base_style.set_border_width_all(3)
    base_style.border_color = border

    # Normal
    var normal_style := base_style.duplicate()
    normal_style.bg_color = base

    # Hover
    var hover_style := base_style.duplicate()
    hover_style.bg_color = hover

    # Pressed
    var pressed_style := base_style.duplicate()
    pressed_style.bg_color = pressed

    button.custom_minimum_size = Vector2(80, 40)

    button.add_theme_stylebox_override("normal", normal_style)
    button.add_theme_stylebox_override("hover", hover_style)
    button.add_theme_stylebox_override("pressed", pressed_style)
    button.add_theme_color_override("font_color", font)


func apply_taskrow_theme(start_button: Button, bar: ProgressBar, tier: int) -> void:
    var colors: Dictionary = GameManager.TASK_COLORS[tier]

    # --- Button ---
    var base: Color = colors["button"]

    var hover: Color
    if tier == 3:
        hover = base.darkened(0.10)
    else:
        hover = base.lightened(0.15)

    var pressed: Color = base.darkened(0.15)
    var border: Color = colors["border"]
    var font: Color = colors["text"]

    var normal_style := StyleBoxFlat.new()
    normal_style.bg_color = base
    normal_style.border_color = border
    normal_style.set_border_width_all(3)

    var hover_style := StyleBoxFlat.new()
    hover_style.bg_color = hover
    hover_style.border_color = border

    var pressed_style := StyleBoxFlat.new()
    pressed_style.bg_color = pressed
    pressed_style.border_color = border

    start_button.add_theme_stylebox_override("normal", normal_style)
    start_button.add_theme_stylebox_override("hover", hover_style)
    start_button.add_theme_stylebox_override("pressed", pressed_style)
    start_button.add_theme_color_override("font_color", font)

    # --- ProgressBar background ---
    var bg := StyleBoxFlat.new()
    bg.bg_color = colors["bg"]
    bg.border_color = colors["border"]
    bg.set_border_width_all(3)
    bar.add_theme_stylebox_override("background", bg)

    # --- ProgressBar fill ---
    var fg := StyleBoxFlat.new()
    fg.bg_color = colors["fg"]
    fg.border_color = Color.WHITE
    bar.add_theme_stylebox_override("fill", fg)
