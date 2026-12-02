# audio_manager.gd

extends Node

## Centralized audio manager.
##
## Responsibilities:
## - Play UI and gameplay sound effects
## - Play looping background music
## - Control Music and SFX audio buses
## - Provide a simple API for settings controls

const BUS_MUSIC := "Music"
const BUS_SFX := "SFX"

## Startup slider value.
##
## Should match the default value configured on the
## Music and SFX sliders in the Settings panel.
const DEFAULT_VOLUME_PERCENT := 10.0

## Current music volume percentage.
##
## Range:
##     0 to 100
var music_volume_percent: float = DEFAULT_VOLUME_PERCENT

## Current sound effects volume percentage.
##
## Range:
##     0 to 100
var sfx_volume_percent: float = DEFAULT_VOLUME_PERCENT

## Current music enabled state.
var music_enabled: bool = true

## Current sound effects enabled state.
var sfx_enabled: bool = true

@onready var player_task: AudioStreamPlayer = $TaskPlayer
@onready var player_buy: AudioStreamPlayer = $BuyPlayer
@onready var player_music: AudioStreamPlayer = $MusicPlayer
@onready var player_negative: AudioStreamPlayer = $NegativePlayer
@onready var task_complete: AudioStreamPlayer = $CompletePlayer

var snd_task_click: AudioStreamWAV = preload("res://audio/snd_task_click.wav")
var snd_buy_click: AudioStream = preload("res://audio/snd_buy_click.wav")
var snd_background_loop: AudioStream = preload("res://audio/snd_background_loop.ogg")
var snd_negative_click: AudioStreamWAV = preload("res://audio/dingCling-negative.wav")
var snd_task_complete: AudioStreamWAV = preload("res://audio/snd_task_complete.wav")


func _ready() -> void:
    # Route audio players to buses.
    player_music.bus = BUS_MUSIC

    player_task.bus = BUS_SFX
    player_buy.bus = BUS_SFX
    player_negative.bus = BUS_SFX
    task_complete.bus = BUS_SFX

    # Verify audio buses exist.
    _validate_bus(BUS_MUSIC)
    _validate_bus(BUS_SFX)

    # Match the default Settings slider values.
    set_music_volume(DEFAULT_VOLUME_PERCENT)
    set_sfx_volume(DEFAULT_VOLUME_PERCENT)

    # Start looping background music.
    snd_background_loop.loop = true
    player_music.stream = snd_background_loop
    player_music.play()


## Plays the standard task-click sound.
func play_task_click() -> void:
    player_task.stream = snd_task_click
    player_task.play()


## Plays the task completion sound.
func play_task_complete() -> void:
    task_complete.stream = snd_task_complete
    task_complete.volume_db = 0   # +10
    task_complete.play()


## Plays the successful purchase sound.
func play_buy_click() -> void:
    player_buy.stream = snd_buy_click
    player_buy.volume_db = -6
    player_buy.play()


## Plays the negative / invalid-action sound.
func play_negative_click() -> void:
    player_negative.stream = snd_negative_click
    player_negative.play()


## Enables or disables all music routed through
## the Music bus.
##
## Intended to be called by the Music checkbox.
func set_music_enabled(enabled: bool) -> void:
    var bus := AudioServer.get_bus_index(BUS_MUSIC)

    if bus == -1:
        push_warning("Audio bus '%s' not found." % BUS_MUSIC)
        return

    music_enabled = enabled

    AudioServer.set_bus_mute(bus, !enabled)


## Adjusts Music bus volume.
##
## Input range:
##     0   = silent
##     100 = full volume
##
## This function updates both:
## - the persisted music volume state
## - the actual Music audio bus volume
func set_music_volume(percent: float) -> void:
    var bus := AudioServer.get_bus_index(BUS_MUSIC)

    if bus == -1:
        push_warning("Audio bus '%s' not found." % BUS_MUSIC)
        return

    percent = clampf(percent, 0.0, 100.0)

    # Store the current setting.
    music_volume_percent = percent

    # Prevent linear_to_db(0.0).
    var linear: float = max(percent / 100.0, 0.001)

    AudioServer.set_bus_volume_db(
        bus,
        linear_to_db(linear)
    )


## Enables or disables all sound effects routed through
## the SFX bus.
##
## Intended to be called by the SFX checkbox.
func set_sfx_enabled(enabled: bool) -> void:
    var bus := AudioServer.get_bus_index(BUS_SFX)

    if bus == -1:
        push_warning("Audio bus '%s' not found." % BUS_SFX)
        return

    sfx_enabled = enabled

    AudioServer.set_bus_mute(bus, !enabled)


## Adjusts SFX bus volume.
##
## Input range:
##     0   = silent
##     100 = full volume
##
## A value of 50 is roughly half perceived output.
##
## Intended to be called by the SFX slider.
func set_sfx_volume(percent: float) -> void:
    var bus := AudioServer.get_bus_index(BUS_SFX)

    if bus == -1:
        push_warning("Audio bus '%s' not found." % BUS_SFX)
        return

    percent = clampf(percent, 0.0, 100.0)

    sfx_volume_percent = percent

    var linear: float = max(percent / 100.0, 0.001)

    AudioServer.set_bus_volume_db(
        bus,
        linear_to_db(linear)
    )

## Returns true if the specified audio bus exists.
func has_bus(bus_name: String) -> bool:
    return AudioServer.get_bus_index(bus_name) != -1


## Emits a warning if a required bus has not been
## configured in the audio bus layout.
func _validate_bus(bus_name: String) -> void:
    if not has_bus(bus_name):
        push_warning(
            "Required audio bus '%s' does not exist." % bus_name
        )

##
# Plays the currently selected SFX at the
# current SFX bus volume.
#
# Used by the Settings panel so the player
# can hear the configured volume level.
##
func play_sfx_preview() -> void:
    play_buy_click()
