extends Node

##
# Unified insufficient-funds handler.
# Returns true if affordable, false if not.
##
func check_and_flash(button: Button, cost: float, tier: int) -> bool:
    if GameManager.money >= cost:
        return true

    await _flash(button, tier)
    return false


# helper to ensure originals are stored once
func _ensure_originals(button: Button) -> void:
    if button.has_meta("orig_styles") and button.has_meta("orig_colors"):
        return

    var orig_styles = {
        "normal": button.get_theme_stylebox("normal"),
        "hover": button.get_theme_stylebox("hover"),
        "pressed": button.get_theme_stylebox("pressed")
    }
    # duplicate to avoid shared references
    for k in orig_styles.keys():
        if orig_styles[k]:
            orig_styles[k] = orig_styles[k].duplicate()

    var orig_colors = {
        "font_color": button.get_theme_color("font_color"),
        "font_hover_color": button.get_theme_color("font_hover_color"),
        "font_pressed_color": button.get_theme_color("font_pressed_color")
    }

    button.set_meta("orig_styles", orig_styles)
    button.set_meta("orig_colors", orig_colors)
    # initialize flash token
    button.set_meta("flash_token", 0)

# the flash coroutine
func _flash(button: Button, _tier: int) -> void:
    AudioManager.play_negative_click()

    _ensure_originals(button)

    # increment token so each flash has a unique id
    var token = button.get_meta("flash_token") + 1
    button.set_meta("flash_token", token)

    # disable input to prevent spam for this button
    var was_disabled = button.disabled
    button.disabled = true

    # build red styleboxes from the stored originals (duplicate again to be safe)
    var orig_styles = button.get_meta("orig_styles")
    var red_normal = _make_red_stylebox(orig_styles["normal"].duplicate()) if orig_styles["normal"] else _make_red_stylebox(StyleBoxFlat.new())
    var red_hover = _make_red_stylebox(orig_styles["hover"].duplicate()) if orig_styles["hover"] else _make_red_stylebox(StyleBoxFlat.new())
    var red_pressed = _make_red_stylebox(orig_styles["pressed"].duplicate()) if orig_styles["pressed"] else _make_red_stylebox(StyleBoxFlat.new())

    # apply red overrides
    button.add_theme_color_override("font_color", Color.RED)
    button.add_theme_color_override("font_hover_color", Color.RED)
    button.add_theme_color_override("font_pressed_color", Color.RED)

    button.add_theme_stylebox_override("normal", red_normal)
    button.add_theme_stylebox_override("hover", red_hover)
    button.add_theme_stylebox_override("pressed", red_pressed)

    # await the flash duration

    await button.get_tree().create_timer(0.25).timeout

    # only restore if token still matches (prevents older flashes from stomping newer ones)
    if button.get_meta("flash_token") == token:
        var orig_colors = button.get_meta("orig_colors")
        if orig_colors["font_color"] != null:
            button.add_theme_color_override("font_color", orig_colors["font_color"])
        else:
            button.remove_theme_color_override("font_color")

        if orig_colors["font_hover_color"] != null:
            button.add_theme_color_override("font_hover_color", orig_colors["font_hover_color"])
        else:
            button.remove_theme_color_override("font_hover_color")

        if orig_colors["font_pressed_color"] != null:
            button.add_theme_color_override("font_pressed_color", orig_colors["font_pressed_color"])
        else:
            button.remove_theme_color_override("font_pressed_color")

        # restore styleboxes (use the stored duplicates)
        if orig_styles["normal"]:
            button.add_theme_stylebox_override("normal", orig_styles["normal"])
        else:
            button.remove_theme_stylebox_override("normal")

        if orig_styles["hover"]:
            button.add_theme_stylebox_override("hover", orig_styles["hover"])
        else:
            button.remove_theme_stylebox_override("hover")

        if orig_styles["pressed"]:
            button.add_theme_stylebox_override("pressed", orig_styles["pressed"])
        else:
            button.remove_theme_stylebox_override("pressed")

    # reenable button only if no newer flash has disabled it
    # if a newer flash started, it will re-disable and re-enable itself
    if button.get_meta("flash_token") == token:
        button.disabled = was_disabled


# small helper to tint a StyleBoxFlat red while preserving margins
func _make_red_stylebox(sb: StyleBox) -> StyleBox:
    var s = sb.duplicate()
    if s is StyleBoxFlat:
        s.bg_color = Color(0.12, 0.06, 0.06)
        s.border_color = Color(0.9, 0.2, 0.2)
    return s
