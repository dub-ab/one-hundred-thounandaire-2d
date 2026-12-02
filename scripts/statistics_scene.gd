extends Control

signal back_requested
signal exit_requested

@onready var tau_plot = $MarginContainer/VBoxContainer/MyPlot


func get_active_analytics() -> Array:
    if (
        GameManager.run_view_mode
        == GameManager.RunViewMode.HISTORICAL
    ):
        return GameManager.selected_run["analytics"]

    return GameManager.analytics


## Converts GameManager.score_history into
## a Tau Plot SHARED_X_CONTINUOUS dataset.
func build_score_dataset() -> TauPlot.Dataset:
    var x_values := PackedFloat64Array()
    var y_values := PackedFloat64Array()

    var history: Array

    if (GameManager.run_view_mode == GameManager.RunViewMode.HISTORICAL):
        history = GameManager.selected_run["score_history"]
    else:
        history = GameManager.score_history

    for point in history:
        x_values.append(float(point["time"]))
        y_values.append(float(point["score"]))

    return TauPlot.Dataset.make_per_series_x_continuous(
        PackedStringArray(["Score"]),
        [x_values],
        [y_values]
    )

func get_marker_events() -> Array[Dictionary]:
    var markers: Array[Dictionary] = []

    for event in get_active_analytics():
        var action = event["action"]

        if (
            action == GameManager.ActionType.TASK_PURCHASE
            or action == GameManager.ActionType.SPEED_PURCHASE
            or action == GameManager.ActionType.MANAGER_PURCHASE
        ):
            markers.append(event)

    return markers


func _ready() -> void:
    print("StatisticsScene ready")

    
    var markers := get_marker_events()

    print("Marker count: ", markers.size())

    # for marker in markers:
    #     print(marker)

    var dataset := build_score_dataset()

    var x_axis := TauAxisConfig.new()
    x_axis.title = "Time (sec)"
    x_axis.type = TauAxisConfig.Type.CONTINUOUS
    x_axis.include_zero_in_domain = true

    var y_axis := TauAxisConfig.new()
    y_axis.title = "Score"

    var line_cfg := TauLineConfig.new()
    line_cfg.interpolation_modes = [
        # setpoint holds its value until the next change.
        TauLineConfig.InterpolationMode.STEP_AFTER,
        # room temperature moves slowly and never jumps.
        TauLineConfig.InterpolationMode.SMOOTH_MONOTONE,
        # outdoor temperature is unknown between two readings:
        # a straight segment says all you know.
        TauLineConfig.InterpolationMode.LINEAR,
    ]

    var pane := TauPaneConfig.new()
    pane.y_left_axis = y_axis
    pane.overlays = [line_cfg]

    var config := TauXYConfig.new()
    config.x_axis = x_axis
    config.panes = [pane]

    var bindings: Array[TauXYSeriesBinding] = []

    for i in range(dataset.get_series_count()):
        var binding := TauXYSeriesBinding.new()

        binding.series_id = dataset.get_series_id_by_index(i)
        binding.pane_index = 0
        binding.overlay_type = TauXYSeriesBinding.PaneOverlayType.LINE
        binding.y_axis_id = TauPlot.AxisId.LEFT

        bindings.append(binding)

    tau_plot.title = "Score vs Time"
    tau_plot.plot_xy(dataset, config, bindings)

func _on_back_button_pressed() -> void:
    print("BACK BUTTON")
    back_requested.emit()


func _on_exit_button_pressed() -> void:
    print("EXIT BUTTON")
    exit_requested.emit()
