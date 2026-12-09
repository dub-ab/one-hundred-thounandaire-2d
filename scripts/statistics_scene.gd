extends Control

##
# StatisticsScene
#
# Displays a graphical representation of a completed run.
#
# Responsibilities:
#   • Plot wealth growth versus elapsed time.
#   • Support both live and historical run viewing.
#   • Build TauPlot datasets from wealth history.
#   • Extract analytics events for future chart markers.
#   • Provide scene navigation controls.
#
# View Modes:
#   LIVE
#       Displays analytics and wealth history from the
#       currently completed run.
#
#   HISTORICAL
#       Displays analytics and wealth history from a
#       leaderboard entry stored in
#       GameManager.selected_run.
#
# Notes:
#   • Wealth history drives the line chart.
#   • Analytics are currently used to identify marker
#     events (upgrades, managers, etc.).
#   • Future versions may overlay these events directly
#     on the chart.
##

##
# Return to the originating screen.
##
signal back_requested

##
# Exit the application.
##
signal exit_requested


# ------------------------------------------------------------------
# NODE REFERENCES
# ------------------------------------------------------------------

@onready var tau_plot: TauPlot = (
    $MarginContainer/VBoxContainer/MyPlot
)


# ------------------------------------------------------------------
# DATA HELPERS
# ------------------------------------------------------------------

##
# Returns the analytics data associated with the
# currently selected run mode.
#
# LIVE:
#   GameManager.analytics
#
# HISTORICAL:
#   GameManager.selected_run["analytics"]
#
# Returns:
#   Array of analytics event dictionaries.
##
func get_active_analytics() -> Dictionary:
    if (
        GameManager.run_view_mode
        == GameManager.RunViewMode.HISTORICAL
    ):
        return GameManager.historic_run

    return GameManager.live_run


##
# Builds the wealth curve plus analytics
# scatter series.
#
# Series:
#   • Wealth
#   • Managers
#   • Speed
#   • Payout
##
func build_wealth_dataset() -> TauPlot.Dataset:
    var wealth_x := PackedFloat64Array()
    var wealth_y := PackedFloat64Array()

    var history: Array = []

    if (
        GameManager.run_view_mode
        == GameManager.RunViewMode.HISTORICAL
    ):
        history = (
            GameManager.score_history
        )
    else:
        history = (
            GameManager.score_history
        )

    for point: Dictionary in history:
        wealth_x.append(
            float(point["time"])
        )

        wealth_y.append(
            float(point["wealth"])
        )

    var manager_events := (
        get_events_by_action(
            GameManager.ActionType.MANAGER_PURCHASE
        )
    )

    var speed_events := (
        get_events_by_action(
            GameManager.ActionType.SPEED_PURCHASE
        )
    )

    var payout_events := (
        get_events_by_action(
            GameManager.ActionType.TASK_PURCHASE
        )
    )

    return TauPlot.Dataset.make_per_series_x_continuous(
        PackedStringArray([
            "Wealth",
            "Managers",
            "Speed",
            "Payout"
        ]),
        [
            wealth_x,
            manager_events["x"],
            speed_events["x"],
            payout_events["x"]
        ],
        [
            wealth_y,
            manager_events["y"],
            speed_events["y"],
            payout_events["y"]
        ]
    )

    
##
# Builds scatter plot coordinates for a
# specific analytics action type.
#
# Returns:
# {
#     "x": PackedFloat64Array,
#     "y": PackedFloat64Array
# }
##
func get_events_by_action(
    action_type: int
) -> Dictionary:
    var x := PackedFloat64Array()
    var y := PackedFloat64Array()

    var analytics: Array = get_active_analytics()["analytics"]
    
    for event: Dictionary in analytics:
        if event["action"] != action_type:
            x.append(float(event["time"]))

            y.append(float(event["wealth"]))

    return {
        "x": x,
        "y": y
    }

    
##
# Extracts analytics events suitable for future
# graph markers or chart annotations.
#
# Included Events:
#   • Task Purchase
#   • Speed Purchase
#   • Manager Purchase
#
# Returns:
#   Array of analytics event dictionaries.
##
func get_marker_events() -> Array[Dictionary]:
    var markers: Array[Dictionary] = []

    for event: Dictionary in get_active_analytics():
        var action: int = (
            event["action"]
        )

        if (
            action
            == GameManager.ActionType.TASK_PURCHASE
            or action
            == GameManager.ActionType.SPEED_PURCHASE
            or action
            == GameManager.ActionType.MANAGER_PURCHASE
        ):
            markers.append(event)

    return markers


# ------------------------------------------------------------------
# LIFECYCLE
# ------------------------------------------------------------------
func format_time_tick(label: String) -> String:
    var total_seconds := int(float(label))
    @warning_ignore("integer_division")
    var minutes := total_seconds / 60
    var seconds := total_seconds % 60

    return "%d:%02d" % [
        minutes,
        seconds
    ]
##
# Builds and renders the statistics chart.
#
# Initialization Steps:
#   1. Build score and manager datasets.
#   2. Configure chart axes.
#   3. Configure line and scatter overlays.
#   4. Bind each series to its overlay.
#   5. Render TauPlot.
##
func _ready() -> void:
    var dataset: TauPlot.Dataset = (
        build_wealth_dataset()
    )

    # --------------------------------------------------------------
    # X Axis
    # --------------------------------------------------------------

    var x_axis := TauAxisConfig.new()

    x_axis.title = "Time"
    x_axis.type = (
        TauAxisConfig.Type.CONTINUOUS
    )

    x_axis.format_tick_label = (
        format_time_tick
    )
    x_axis.include_zero_in_domain = true

    # --------------------------------------------------------------
    # Y Axis
    # --------------------------------------------------------------

    var y_axis := TauAxisConfig.new()

    y_axis.title = "Wealth"
    y_axis.include_zero_in_domain = true

    # --------------------------------------------------------------
    # Overlays
    # --------------------------------------------------------------

    var line_cfg := TauLineConfig.new()

    line_cfg.interpolation_modes = [
        TauLineConfig.InterpolationMode.STEP_AFTER
    ]

    var scatter_cfg := TauScatterConfig.new()

    # --------------------------------------------------------------
    # Pane Configuration
    # --------------------------------------------------------------

    var pane := TauPaneConfig.new()

    pane.y_left_axis = y_axis

    pane.overlays = [
        line_cfg,
        scatter_cfg
    ]

    # --------------------------------------------------------------
    # Plot Configuration
    # --------------------------------------------------------------

    var config := TauXYConfig.new()

    config.x_axis = x_axis
    config.panes = [pane]

    # --------------------------------------------------------------
    # Wealth  Line Binding
    # --------------------------------------------------------------

    var wealth_binding := TauXYSeriesBinding.new()

    wealth_binding.series_id = (
        dataset.get_series_id_by_index(0)
    )

    wealth_binding.pane_index = 0

    wealth_binding.overlay_type = (
        TauXYSeriesBinding
        .PaneOverlayType.LINE
    )

    wealth_binding.y_axis_id = (
        TauPlot.AxisId.LEFT
    )

    # --------------------------------------------------------------
    # Manager Scatter Binding
    # --------------------------------------------------------------

    var manager_binding := TauXYSeriesBinding.new()

    manager_binding.series_id = (
        dataset.get_series_id_by_index(1)
    )

    manager_binding.pane_index = 0

    manager_binding.overlay_type = (
        TauXYSeriesBinding
        .PaneOverlayType.SCATTER
    )

    manager_binding.y_axis_id = (
        TauPlot.AxisId.LEFT
    )

    #-----------------------
    # Speed scatter bindinig
    #-----------------------
    var speed_binding := TauXYSeriesBinding.new()

    speed_binding.series_id = dataset.get_series_id_by_index(2)

    speed_binding.pane_index = 0

    speed_binding.overlay_type = TauXYSeriesBinding.PaneOverlayType.SCATTER

    speed_binding.y_axis_id = TauPlot.AxisId.LEFT

    #-----------------------
    # payout scatter bindinig
    #-----------------------
    var payout_binding := TauXYSeriesBinding.new()

    payout_binding.series_id = dataset.get_series_id_by_index(3)

    payout_binding.pane_index = 0

    payout_binding.overlay_type = TauXYSeriesBinding.PaneOverlayType.SCATTER

    payout_binding.y_axis_id = TauPlot.AxisId.LEFT


    # --------------------------------------------------------------
    # Bindings
    # --------------------------------------------------------------

    var bindings: Array[TauXYSeriesBinding] = [
        wealth_binding,
        manager_binding,
        speed_binding,
        payout_binding,
    ]

    # --------------------------------------------------------------
    # Render Plot
    # --------------------------------------------------------------

    tau_plot.title = (
        "Wealth vs Time"
    )

    tau_plot.plot_xy(
        dataset,
        config,
        bindings
    )

# ------------------------------------------------------------------
# UI EVENTS
# ------------------------------------------------------------------

##
# Returns to the previous screen.
#
# Typical navigation:
#
# LIVE
#   Statistics -> Game Over
#
# HISTORICAL
#   Statistics -> Leaderboard
##
func _on_back_button_pressed() -> void:
    back_requested.emit()


##
# Requests application shutdown.
##
func _on_exit_button_pressed() -> void:
    exit_requested.emit()
