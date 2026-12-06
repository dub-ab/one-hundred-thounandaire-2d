# GameManager.gd
extends Node

##
# Global game state manager.
#
# Responsibilities:
#   • Own current economy state.
#   • Provide game-wide signals.
#   • Track run state.
#   • Serve as the source of truth for gameplay data.
#
# Analytics Event Schema
#
# {
#     "time": float,         # elapsed seconds
#     "score": float,        # score at event time
#     "action": ActionType,
#     "tier": int,
#     "cost": float,
#     "metadata": Dictionary
# }
#
##

# SIGNALS

signal money_updated(new_amount: float)
signal game_over_reached(final_score: float, final_time: float)
signal highscore_saved

# CONSTANTS
const HIGHSCORE_FILE := "user://highscores.json"

const GOAL_MONEY: float = 100000.0

const TASK_COLORS := {
    1: {"bg": Color(0.15, 0, 0), "fg": Color(1, 0.2, 0.2), "button": Color(0.8, 0.1, 0.1), "text": Color.WHITE, "border": Color(0.6, 0.05, 0.05)},
    2: {"bg": Color(0.18, 0.08, 0), "fg": Color(1, 0.5, 0), "button": Color(0.9, 0.4, 0), "text": Color.WHITE, "border": Color(0.7, 0.3, 0)},
    3: {"bg": Color(0.18, 0.18, 0), "fg": Color(1, 1, 0.2), "button": Color(0.9, 0.9, 0.1), "text": Color.BLACK, "border": Color(0.7, 0.7, 0.1)},
    4: {"bg": Color(0, 0.15, 0), "fg": Color(0.2, 1, 0.2), "button": Color(0.1, 0.8, 0.1), "text": Color.BLACK, "border": Color(0.1, 0.6, 0.1)},
    5: {"bg": Color(0, 0, 0.15), "fg": Color(0.2, 0.2, 1), "button": Color(0.1, 0.1, 0.8), "text": Color.WHITE, "border": Color(0.1, 0.1, 0.6)},
    6: {"bg": Color(0.1, 0.1, 0.1), "fg": Color(0.75, 0.75, 0.75), "button": Color(0.5, 0.5, 0.5), "text": Color.WHITE, "border": Color(0.4, 0.4, 0.4)},
    7: {"bg": Color(0.1, 0, 0.15), "fg": Color(0.9, 0.2, 1), "button": Color(0.7, 0.1, 0.8), "text": Color.WHITE, "border": Color(0.6, 0.1, 0.7)}
}

## Original Default Tasks
const DEFAULT_TASKS := [
    {
        "name": "Red",
        "tier": 1,
        "speed": 1.5,
        "payout": 1,
        "payout_increment": 1,
        "multiplier": 1.0,
        "payout_upgrade_cost": 10.0,
        "speed_base_cost": 100.0,
        "speed_upgrade_cost": 50.0,
        "manager_cost": 300.0,
        "owned": false
    },
    {
        "name": "Orange",
        "tier": 2,
        "speed": 3.0,
        "payout": 4,
        "payout_increment": 4,
        "multiplier": 1.0,
        "payout_upgrade_cost": 40.0,
        "speed_base_cost": 200.0,
        "speed_upgrade_cost": 80.0,
        "manager_cost": 1200.0,
        "owned": false
    },
    {
        "name": "Yellow",
        "tier": 3,
        "speed": 4.5,
        "payout": 9,
        "payout_increment": 9,
        "multiplier": 1.0,
        "payout_upgrade_cost": 90.0,
        "speed_base_cost": 300.0,
        "speed_upgrade_cost": 180.0,
        "manager_cost": 2700.0,
        "owned": false
    },
    {
        "name": "Green",
        "tier": 4,
        "speed": 6.0,
        "payout": 16,
        "payout_increment": 16,
        "multiplier": 1.0,
        "payout_upgrade_cost": 160.0,
        "speed_base_cost": 400.0,
        "speed_upgrade_cost": 320.0,
        "manager_cost": 4800.0,
        "owned": false
    },
    {
        "name": "Blue",
        "tier": 5,
        "speed": 7.5,
        "payout": 25,
        "payout_increment": 25,
        "multiplier": 1.0,
        "payout_upgrade_cost": 250.0,
        "speed_base_cost": 500.0,
        "speed_upgrade_cost": 500.0,
        "manager_cost": 7500.0,
        "owned": false
    },
    {
        "name": "Gray",
        "tier": 6,
        "speed": 9.0,
        "payout": 36,
        "payout_increment": 36,
        "multiplier": 1.0,
        "payout_upgrade_cost": 360.0,
        "speed_base_cost": 600.0,
        "speed_upgrade_cost": 720.0,
        "manager_cost": 10800.0,
        "owned": false
    },
    {
        "name": "Violet",
        "tier": 7,
        "speed": 10.5,
        "payout": 49,
        "payout_increment": 49,
        "multiplier": 1.0,
        "payout_upgrade_cost": 490.0,
        "speed_base_cost": 700.0,
        "speed_upgrade_cost": 980.0,
        "manager_cost": 14700.0,
        "owned": false
    }
]

# const DEFAULT_TASKS := [
#     ## NON LINIEAR default tasks
#     {
#         "name": "Red",
#         "tier": 1,
#         "speed": 1.0,
#         "payout": 1,
#         "payout_increment": 1,
#         "multiplier": 1.0,
#         "payout_upgrade_cost": 8.0,
#         "speed_base_cost": 75.0,
#         "speed_upgrade_cost": 30.0,
#         "manager_cost": 250.0,
#         "owned": false
#     },
#     {
#         "name": "Orange",
#         "tier": 2,
#         "speed": 2.5,
#         "payout": 5,
#         "payout_increment": 5,
#         "multiplier": 1.0,
#         "payout_upgrade_cost": 35.0,
#         "speed_base_cost": 175.0,
#         "speed_upgrade_cost": 75.0,
#         "manager_cost": 900.0,
#         "owned": false
#     },
#     {
#         "name": "Yellow",
#         "tier": 3,
#         "speed": 4.0,
#         "payout": 12,
#         "payout_increment": 12,
#         "multiplier": 1.0,
#         "payout_upgrade_cost": 95.0,
#         "speed_base_cost": 325.0,
#         "speed_upgrade_cost": 160.0,
#         "manager_cost": 2200.0,
#         "owned": false
#     },
#     {
#         "name": "Green",
#         "tier": 4,
#         "speed": 6.5,
#         "payout": 22,
#         "payout_increment": 22,
#         "multiplier": 1.0,
#         "payout_upgrade_cost": 210.0,
#         "speed_base_cost": 600.0,
#         "speed_upgrade_cost": 360.0,
#         "manager_cost": 4200.0,
#         "owned": false
#     },
#     {
#         "name": "Blue",
#         "tier": 5,
#         "speed": 10.0,
#         "payout": 38,
#         "payout_increment": 38,
#         "multiplier": 1.0,
#         "payout_upgrade_cost": 450.0,
#         "speed_base_cost": 1100.0,
#         "speed_upgrade_cost": 700.0,
#         "manager_cost": 7000.0,
#         "owned": false
#     },
#     {
#         "name": "Gray",
#         "tier": 6,
#         "speed": 15.0,
#         "payout": 65,
#         "payout_increment": 65,
#         "multiplier": 1.0,
#         "payout_upgrade_cost": 900.0,
#         "speed_base_cost": 2100.0,
#         "speed_upgrade_cost": 1300.0,
#         "manager_cost": 12000.0,
#         "owned": false
#     },
#     {
#         "name": "Violet",
#         "tier": 7,
#         "speed": 22.0,
#         "payout": 110,
#         "payout_increment": 110,
#         "multiplier": 1.0,
#         "payout_upgrade_cost": 1800.0,
#         "speed_base_cost": 4000.0,
#         "speed_upgrade_cost": 2400.0,
#         "manager_cost": 20000.0,
#         "owned": false
#     }
# ]


enum ActionType {
    TASK_START,
    TASK_PURCHASE,
    PAYOUT_PURCHASE,
    SPEED_PURCHASE,
    MANAGER_PURCHASE,
    GOAL_REACHED
}

enum RunViewMode {
    LIVE,
    HISTORICAL
}

var run_view_mode := RunViewMode.LIVE

# RUNTIME STATE
## Discrete player decisions.
var analytics: Array[Dictionary] = []

## Continuous score history for TauPlot.
var score_history: Array[Dictionary] = []

var money: float = 0.0
var is_game_paused: bool = false
var is_game_over: bool = false
var eligible_to_save: bool = false
var final_score: float = 0.0
var final_time: float = 0.0
var highscores: Array[Dictionary] = []
var selected_run: Dictionary = {}
var tasks: Array = []
# Timer state
var clock_started: bool = false
var elapsed_time: float = 0.0


##
# Returns the display name for a tier.
##
func get_tier_name(
    tier: int
) -> String:
    return DEFAULT_TASKS[tier - 1]["name"]


# LIFECYCLE

func _ready() -> void:
    load_highscores()
    reset_game()

# GAME TIMER##
# Starts the run timer on the player's first action.
##
func start_clock() -> void:
    clock_started = true


##
# Advances elapsed time while the game is active.
##
func update_clock(
    delta: float
) -> void:
    if is_game_over:
        return

    if is_game_paused:
        return

    if clock_started:
        elapsed_time += delta


##
# Returns the current elapsed run time in seconds.
##
func get_elapsed_time() -> float:
    return elapsed_time


# ECONOMY

## Adds money to the player's balance and notifies listeners.
func earn_money(amount: float) -> void:
    money += amount
    
    record_score_snapshot()

    money_updated.emit(money)


func spend_money(amount: float) -> void:
    money -= amount
    money_updated.emit(money)

# GAME STATE
##
# Checks whether the player has reached the score goal.
#
# When the goal is achieved:
#   • Marks the game as complete.
#   • Records final score and time.
#   • Emits the game_over_reached signal.
##
func check_end_game_condition() -> void:
    if money >= GOAL_MONEY and !is_game_over:
        is_game_over = true

        final_score = money
        final_time = elapsed_time
        
        game_over_reached.emit(
            final_score,
            final_time
        )


# func on_game_over(elapsed_ms: int) -> void:
#     if is_game_over:
#         return
    
#     is_game_over = true

#     eligible_to_save = is_eligible_to_save(
#         elapsed_ms
#     )


# HIGHSCORES
func is_eligible_to_save(time) -> bool:
    if highscores.size() < 5:
        print(
            "ELIGIBLE: leaderboard only has ",
            highscores.size(),
            " entries."
        )
        return true

    var current_pps := float(final_score) / (float(time))
    print("Current PPS:", current_pps)

    var lowest_pps := INF
    var lowest_time := 0

    for entry in highscores:
        var pps := float(entry.get("pps", 0.0))

        if pps < lowest_pps:
            lowest_pps = pps
            lowest_time = int(entry.get("time_ms", 999999999))

        elif is_equal_approx(pps, lowest_pps):
            var time_ms := int(entry.get("time_ms", 999999999))

            if time_ms > lowest_time:
                lowest_time = time_ms

    var eligible: bool = (
        current_pps > lowest_pps
        or (
            is_equal_approx(current_pps, lowest_pps)
            and time < lowest_time
        )
    )
    print(
        "Lowest PPS:",
        lowest_pps,
        " Lowest Time:",
        lowest_time,
        " Eligible:",
        eligible
    )

    return eligible

func get_final_pps() -> float:
    if final_time <= 0.0:
        return 0.0

    return final_score / final_time


func sort_highscores() -> void:
    highscores.sort_custom(
        func(a: Dictionary, b: Dictionary) -> bool:
            if a["pps"] != b["pps"]:
                return a["pps"] > b["pps"]

            return a["time_ms"] < b["time_ms"]
    )

func load_highscores() -> void:
    highscores.clear()

    if not FileAccess.file_exists(HIGHSCORE_FILE):
        return

    var file := FileAccess.open(
        HIGHSCORE_FILE,
        FileAccess.READ
    )

    if file == null:
        push_error("Failed to open highscore file.")
        return

    var json_text := file.get_as_text()
    file.close()

    var json := JSON.new()

    if json.parse(json_text) != OK:
        push_error("Failed to parse highscore file.")
        return

    if not (json.data is Array):
        push_error("Highscore file is not an array.")
        return

    highscores.clear()

    for entry in json.data:
        if not (entry is Dictionary):
            continue

        var migrated: Dictionary = entry.duplicate(true)

        # Legacy field migration.
        if (
            not migrated.has("initials")
            and migrated.has("name")
        ):
            migrated["initials"] = migrated["name"]

        # Future-proof defaults.
        if not migrated.has("analytics"):
            migrated["analytics"] = []

        if not migrated.has("score_history"):
            migrated["score_history"] = []

        if not migrated.has("timestamp"):
            migrated["timestamp"] = ""

        if not migrated.has("pps"):
            migrated["pps"] = 0.0

        highscores.append(migrated)

    sort_highscores()


func save_highscores_to_disk() -> void:
    var file := FileAccess.open(
        HIGHSCORE_FILE,
        FileAccess.WRITE
    )

    if file == null:
        push_error("Failed to save highscore file.")
        return

    file.store_string(
        JSON.stringify(highscores)
    )

    file.close()

## The save method
func save_highscore(player_initials: String) -> void:
    var entry := {
        "initials": player_initials,

        "score": final_score,
        "time_ms": int(final_time * 1000.0),

        "pps": get_final_pps(),
        "total_spent": get_total_spent(),

        "timestamp": Time.get_datetime_string_from_system(),

        "analytics": analytics.duplicate(true),
        "score_history": score_history.duplicate(true)
    }

    highscores.append(entry)

    sort_highscores()

    while highscores.size() > 5:
        highscores.pop_back()

    save_highscores_to_disk()

    highscore_saved.emit()


# RESET
func reset_game() -> void:
    money = 0.0 # 98000.0 #
    is_game_over = false
    is_game_paused = false
    eligible_to_save = false

    clock_started = false
    elapsed_time = 0.0
    analytics.clear()
    score_history.clear()

    record_score_snapshot()
    
    tasks = DEFAULT_TASKS.duplicate(true)

    money_updated.emit(money)


# FORMATTING HELPERS
##
# Converts elapsed seconds into:
#
# HH:MM:SS.mmm
#
# Example:
#   75.432
#   -> 00:01:15.432
##
func format_time(t: float) -> String:
    var seconds: int = int(t) % 60
    var minutes: int = int(t / 60) % 60

    var milliseconds: int = int((t - floor(t)) * 1000.0)

    return "%d:%02d.%03d" % [

        minutes,
        seconds,
        milliseconds
    ]


##
# Formats a score value using thousand separators.
#
# Example:
#   1234567
#   -> 1,234,567
##
func format_money(amount: float) -> String:
    # Round to 2 decimal places
    var rounded_amount = round(amount * 100) / 100.00
    
    # Split into integer and decimal parts
    var parts = str(rounded_amount).split(".")
    var integer_part = parts[0]
    var temp: String = ""
    
    if int(parts[1]) > 1:
        temp = str(parts.size())
    else:
        temp = "00"

    var _decimal_part = temp
    
    # Ensure decimal part has exactly two digits
    #decimal_part = decimal_part.pad_right(2, "0")
    
    # Insert commas into integer part
    var result = ""
    var count = 0
    for i in range(integer_part.length() - 1, -1, -1):
        result = integer_part[i] + result
        count += 1
        if count % 3 == 0 and i != 0:
            result = "," + result
    
    # Combine integer and decimal parts
    return result # + "." + _decimal_part


# ANALYTICS
##
# Records a player initiated action.
#
# Examples:
#   • Task Started
#   • Task Purchased
#   • Speed Purchased
#   • Manager Purchased
#   • Goal Reached
##
func record_action(
    action: ActionType,
    tier: int,
    cost: float = 0.0,
    metadata: Dictionary = {}
) -> void:
    analytics.append({
        "time": elapsed_time,
        "score": money,
        "action": action,
        "tier": tier,
        "cost": cost,
        "metadata": metadata
    })

# ------------------------------------------------------------------
# ANALYTICS HELPERS
# ------------------------------------------------------------------

func action_type_to_string(
    action: ActionType
) -> String:
    match action:
        ActionType.TASK_START:
            return "Task Start"

        ActionType.TASK_PURCHASE:
            return "Task Purchase"

        ActionType.SPEED_PURCHASE:
            return "Speed Purchase"

        ActionType.MANAGER_PURCHASE:
            return "Manager Purchase"

        ActionType.GOAL_REACHED:
            return "Goal Reached"

        _:
            return "Unknown"


func tier_to_string(
    tier: int
) -> String:
    const TIER_NAMES := [
        "Red",
        "Orange",
        "Yellow",
        "Green",
        "Blue",
        "Gray",
        "Violet"
    ]

    return TIER_NAMES[tier]


##
# Captures the current score state for graphing.
#
# Intended usage:
#   • Every second
#   • When money changes
#   • At game over
##
func record_score_snapshot() -> void:
    score_history.append({
        "time": elapsed_time,
        "score": money
    })


##
# Builds action counts grouped by tier from
# a supplied analytics array.
#
# Intended usage:
#   • Current run analytics
#   • Historical leaderboard runs
#
# Returns:
# {
#     ActionType.TASK_START: [0,0,0,0,0,0,0],
#     ActionType.TASK_PURCHASE: [...],
#     ActionType.SPEED_PURCHASE: [...],
#     ActionType.MANAGER_PURCHASE: [...]
# }
##
func build_action_summary(
    source_analytics: Array
) -> Dictionary:
    var summary := {
        ActionType.TASK_START: [0, 0, 0, 0, 0, 0, 0],
        ActionType.TASK_PURCHASE: [0, 0, 0, 0, 0, 0, 0],
        ActionType.PAYOUT_PURCHASE: [0, 0, 0, 0, 0, 0, 0],
        ActionType.SPEED_PURCHASE: [0, 0, 0, 0, 0, 0, 0],
        ActionType.MANAGER_PURCHASE: [0, 0, 0, 0, 0, 0, 0]
    }

    for event in source_analytics:
        var action := int(event["action"])
        var tier := int(event["tier"])

        if summary.has(action):
            summary[action][tier - 1] += 1

    return summary


##
# Returns action counts for the currently
# active run.
##
func get_action_summary() -> Dictionary:
    return build_action_summary(
        analytics
    )

##
# Returns total spending per tier.
#
# Index:
# 0 = Red
# 1 = Orange
# ...
# 6 = Violet
##
func get_spending_by_tier() -> Array:
    var spent := [0, 0, 0, 0, 0, 0, 0]

    for event in analytics:
        spent[event["tier"] - 1] += event["cost"]

    return spent


##
# Returns total money spent during the run.
##
func get_total_spent() -> float:
    var spent: float = 0.0

    for event in analytics:
        spent += event["cost"]

    return spent

##
# Builds a complete run summary suitable
# for GameOverScene labels.
##
func get_run_summary() -> Dictionary:
    return {
        "initials": "",
        "score": final_score,
        "time_ms": int(final_time * 1000.0),

        "pps": get_final_pps(),
        "total_spent": get_total_spent(),

        "timestamp": Time.get_datetime_string_from_system(),

        "analytics": analytics,
        "score_history": score_history,


    }

##
# Builds X/Y series arrays for TauPlot.
#
# X Axis:
#   Elapsed Time
#
# Y Axis:
#   Player Score
##
# func get_tauplot_score_series() -> Dictionary:
#     var x := PackedFloat64Array()
#     var y := PackedFloat64Array()

#     for point in score_history:
#         x.append(point["time"])
#         y.append(point["score"])

#     return {
#         "x": x,
#         "y": y
#     }


# ============================================================================
# TOOLTIPS
# ============================================================================
func get_payout_tooltip(task: Dictionary) -> String:
    var current: float = task.payout
    var next: float = current + task.payout_increment

    return (
        "%s Payout\n" +
        "Cost: %s\n" +
        "%d → %d (+%d)"
    ) % [
        task.name,
        GameManager.format_money(task.payout_upgrade_cost),
        current,
        next,
        task.payout_increment
    ]


func get_speed_tooltip(task: Dictionary) -> String:
    var current := float(task["speed"])
    var next := current * 0.90

    return (
        "%s Speed\n" +
        "Cost: %s\n" +
        "%.2fs → %.2fs"
    ) % [
        task["name"],
        GameManager.format_money(
            task["speed_base_cost"] +
            task["speed_upgrade_cost"]
        ),
        current,
        next
    ]


func get_manager_tooltip(task: Dictionary) -> String:
    if task.owned:
        return (
            "%s Manager\n" +
            "Owned\n" +
            "Automate tasks."
        ) % task["name"]

    return (
        "%s Manager\n" +
        "Cost: %s\n" +
        "Automate tasks."
    ) % [
        task["name"],
        GameManager.format_money(
            task["manager_cost"]
        )
    ]
