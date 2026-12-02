extends Control

##
# GoalProgress
#
# Visualizes player progress toward $100,000.
#
# Progress Range:
#   0.0 = Empty
#   1.0 = Full Circle
#
# Usage:
#
# goal_progress.set_progress(
#     GameManager.money /
#     GameManager.GOAL_MONEY
# )
##
class_name GoalProgress


# ============================================================================
# CONFIGURATION
# ============================================================================

## Current completion percentage.
var progress: float = 0.0

## Color of completed progress.
@export var fill_color: Color = Color(0.2, 0.8, 0.2)

## Color of remaining area.
@export var background_color: Color = Color(0.15, 0.15, 0.15)

## Border color.
@export var border_color: Color = Color.WHITE

## Border thickness.
@export var border_width: float = 2.0

## Number of segments used to approximate the arc.
@export var resolution: int = 64


# ============================================================================
# PUBLIC API
# ============================================================================

##
# Updates the displayed progress.
#
# Parameters:
#   value:
#       Percentage from 0.0 to 1.0.
##
func set_progress(
    value: float
) -> void:
    progress = clamp(
        value,
        0.0,
        1.0
    )
    print("progress:", progress)
    queue_redraw()


# ============================================================================
# DRAWING
# ============================================================================

##
# Renders the circular progress graphic.
#
# Draw Order:
#   1. Background circle
#   2. Filled progress wedge
#   3. Border ring
##
func _draw() -> void:
    var center := size * 0.5

    var radius: float = min(
        size.x,
        size.y
    ) * 0.5 - border_width

    # -----------------------------------------------------------------
    # Background Circle
    # -----------------------------------------------------------------

    draw_circle(
        center,
        radius,
        background_color
    )

    # -----------------------------------------------------------------
    # Filled Pie Slice
    # -----------------------------------------------------------------

    if progress > 0.0:
        var points := PackedVector2Array()

        points.append(center)

        var start_angle := -PI / 2.0

        var end_angle := (
            start_angle
            + TAU * progress
        )

        for i in range(resolution + 1):
            var t := float(i) / resolution

            var angle: float = lerp(start_angle, end_angle, t)

            points.append(
                center +
                Vector2(
                    cos(angle),
                    sin(angle)
                ) * radius
            )

        draw_colored_polygon(
            points,
            fill_color
        )

    # -----------------------------------------------------------------
    # Border
    # -----------------------------------------------------------------

    draw_arc(
        center,
        radius,
        0.0,
        TAU,
        resolution,
        border_color,
        border_width
    )