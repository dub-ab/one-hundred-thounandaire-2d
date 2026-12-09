extends Control

##
# AppRoot
#
# Responsibilities:
#   • Host the currently active scene.
#   • Handle scene transitions.
#   • Connect scene-level UI signals.
#   • Display global UI (settings panel).
#   • Respond to GameManager state transitions.
#
# Non-Responsibilities:
#   • Economy calculations.
#   • Task execution.
#   • Win/loss determination.
#   • Leaderboard eligibility calculations.
#
# Those responsibilities belong to GameManager.
##


# ------------------------------------------------------------------
# Scene Host References
# ------------------------------------------------------------------

@onready var scene_container = \
    $MainVBox/SceneHost/CurrentSceneContainer

@onready var settings_panel = $SettingsPanel
@onready var game_pause_label = $SettingsPanel/MarginContainer/SettingsVBox/GamePauseLabel
@onready var loading_overlay: PanelContainer = $LoadingOverlay
@onready var loading_label: Label = $LoadingOverlay/CenterContainer/LoadingPanel/LoadingLabel


# ------------------------------------------------------------------
# Settings UI References
# ------------------------------------------------------------------

@onready var music_volume = \
    $SettingsPanel/MarginContainer/SettingsVBox/MusicVolume
@onready var sfx_volume = \
    $SettingsPanel/MarginContainer/SettingsVBox/SfxVolume

@onready var music_checkbox = \
    $SettingsPanel/MarginContainer/SettingsVBox/MusicCheckBox

@onready var sfx_checkbox = \
    $SettingsPanel/MarginContainer/SettingsVBox/SfxCheckBox


# ------------------------------------------------------------------
# Scene Registry
# ------------------------------------------------------------------

const SCENE_PATHS := {
    "splash": "res://scenes/splash_scene.tscn",
    "action": "res://scenes/action_scene.tscn",
    "game_over": "res://scenes/game_over_scene.tscn",
    "statistics": "res://scenes/statistics_scene.tscn",
    "save": "res://scenes/save_scene.tscn",
    "leaderboard": "res://scenes/leaderboard_scene.tscn"
}

func _show_loading(message: String) -> void:
    loading_label.text = message
    loading_overlay.visible = true


func _hide_loading() -> void:
    loading_overlay.hide()


# ------------------------------------------------------------------
# Lifecycle
# ------------------------------------------------------------------

func _ready() -> void:
    # Listen for global game-state transitions.
    GameManager.game_over_reached.connect(
        _on_game_over_reached
    )
    GameManager.highscore_saved.connect(
        _on_highscore_saved
    )
    _initialize_audio_settings()

    game_pause_label.visible = false

    _hide_loading()

    # Initial scene.
    switch_scene("splash")


# ------------------------------------------------------------------
# Initialization
# ------------------------------------------------------------------

##
# Synchronize settings controls with AudioManager.
##
func _initialize_audio_settings() -> void:
    music_checkbox.button_pressed = \
        AudioManager.music_enabled

    music_volume.value = \
        AudioManager.music_volume_percent

    sfx_checkbox.button_pressed = \
        AudioManager.sfx_enabled

    sfx_volume.value = \
        AudioManager.sfx_volume_percent


# ------------------------------------------------------------------
# Scene Management
# ------------------------------------------------------------------

##
# Replace the currently hosted scene.
##
func switch_scene(scene_key: String) -> void:
    if not SCENE_PATHS.has(scene_key):
        push_error(
            "Unknown scene key: %s" % scene_key
        )
        return

    # Remove previous scene.
    for child in scene_container.get_children():
        child.queue_free()

    var scene_resource = load(
        SCENE_PATHS[scene_key]
    )

    if scene_resource == null:
        push_error(
            "Unable to load scene: %s" %
            SCENE_PATHS[scene_key]
        )
        return

    var new_scene = scene_resource.instantiate()

    scene_container.add_child(new_scene)

    _connect_scene_signals(
        scene_key,
        new_scene
    )


##
# Connect scene-specific signals.
##
func _connect_scene_signals(
    scene_key: String,
    scene: Node
) -> void:
    match scene_key:
        "splash":
            if scene.has_signal(
                "play_requested"
            ):
                scene.play_requested.connect(
                    func():
                        GameManager.reset_game()
                        switch_scene("action")
                )

            if scene.has_signal(
                "leaderboard_requested"
            ):
                scene.leaderboard_requested.connect(
                    func():
                        GameManager.load_highscores()
                        switch_scene("leaderboard")
                )
            if scene.has_signal(
                "exit_requested"
            ):
                scene.exit_requested.connect(
                    _on_exit_requested
                )

        "game_over":
            if scene.has_signal(
                "game_over_back_requested"
            ):
                scene.game_over_back_requested.connect(
                    _on_game_over_back_requested
                )

            if scene.has_signal(
                "graph_requested"
            ):
                scene.graph_requested.connect(
                    _on_graph_requested
                )

            if scene.has_signal(
                "exit_requested"
            ):
                scene.exit_requested.connect(
                    _on_exit_requested
                )
        
        "statistics":
            if scene.has_signal(
                "back_requested"
            ):
                scene.back_requested.connect(
                    _on_statistics_back_requested
                )
            if scene.has_signal(
                "exit_requested"
            ):
                scene.exit_requested.connect(
                    _on_exit_requested
                )
        
        "leaderboard":
            if scene.has_signal("leaderboard_back_requested"):
                scene.leaderboard_back_requested.connect(
                    _on_leaderboard_back_requested
                )
            if scene.has_signal("run_details_requested"):
                scene.run_details_requested.connect(
                    func(run_data: Dictionary):
                        GameManager.historic_run = run_data
                        GameManager.run_view_mode = (
                            GameManager.RunViewMode.HISTORICAL
                        )
                        
                        switch_scene(
                            "game_over"
                        )
                )
                

# ------------------------------------------------------------------
# GameManager Event Handlers
# ------------------------------------------------------------------

##
# Respond to the end of a run.
#
# GameManager determines:
#   • final score
#   • final time
#   • save eligibility
#
# AppRoot determines:
#   • which screen appears next
##
func _on_game_over_reached(
    final_wealth: float,
    final_time: float,
) -> void:
    GameManager.eligible_to_save = GameManager.is_eligible_to_save(final_wealth, final_time)
    
    if GameManager.eligible_to_save:
        switch_scene("save")
    else:
        GameManager.run_view_mode = GameManager.RunViewMode.LIVE
        switch_scene("game_over")


# ------------------------------------------------------------------
# Game Over Screen Event Handlers
# ------------------------------------------------------------------
func _on_highscore_saved() -> void:
    switch_scene("game_over")

    
##
# Player wants to start another run.
##
func _on_game_over_back_requested() -> void:
    GameManager.reset_game()

    switch_scene("leaderboard")

func _on_leaderboard_back_requested() -> void:
    GameManager.reset_game()

    switch_scene("splash")

##
# Player wants to see statistics.
##
func _on_stats_requested() -> void:
    switch_scene("statistics")


func _on_statistics_back_requested() -> void:
    switch_scene("game_over")


func _on_graph_requested() -> void:
    _show_loading(
        "Calculating Wealth Trajectory..."
    )

    await get_tree().create_timer(2.5).timeout


    switch_scene("statistics")

    
    _hide_loading()

##
# Player wants to exit.
##
func _on_exit_requested() -> void:
    get_tree().quit()


# ------------------------------------------------------------------
# Settings Panel
# ------------------------------------------------------------------

func _on_settings_button_pressed() -> void:
    GameManager.is_game_paused = true

    if GameManager.is_game_paused and GameManager.clock_started:
        game_pause_label.visible = true
    settings_panel.visible = true


func _on_x_button_pressed() -> void:
    GameManager.is_game_paused = false
    $SettingsPanel/MarginContainer/SettingsVBox/GamePauseLabel.visible = false
    settings_panel.visible = false


func _on_close_button_pressed() -> void:
    GameManager.is_game_paused = false
    $SettingsPanel/MarginContainer/SettingsVBox/GamePauseLabel.visible = false
    settings_panel.visible = false


# ------------------------------------------------------------------
# Audio Settings
# ------------------------------------------------------------------

func _on_music_check_box_pressed() -> void:
    AudioManager.set_music_enabled(
        music_checkbox.button_pressed
    )


func _on_music_volume_value_changed(
    value: float
) -> void:
    AudioManager.set_music_volume(value)


func _on_sfx_check_box_pressed() -> void:
    AudioManager.set_sfx_enabled(
        sfx_checkbox.button_pressed
    )


func _on_sfx_volume_value_changed(
    value: float
) -> void:
    AudioManager.set_sfx_volume(value)

    AudioManager.play_task_complete()
