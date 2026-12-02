# 100_000aire

*A Godot 4 Idle Progression Game*

Race against the clock to see how quickly you can earn **$100,000**.

100_000aire is a Godot recreation and evolution of the original Python-based *One Hundred Thousandaire* simulation. Balance upgrades, automation, and purchasing decisions to build wealth as efficiently as possible and secure a spot on the leaderboard.

---

## Objective

Reach **$100,000** as quickly as possible.

Your performance is measured not only by completion time, but also by your overall efficiency. Every run can be saved, analyzed, and compared against previous attempts.

---

## Gameplay

There are **7 unique tasks**, each with:

- A completion speed
- A payout value
- Independent upgrades
- Automation options

Tasks are started by clicking their corresponding task button.

Each running task displays its progress visually, and completed tasks award money that can be reinvested into further upgrades.

### Beginner Tip

**Keep as many tasks running as possible.**

Idle tasks earn nothing.

---

## Task Upgrades

Each task has three upgrade paths.

### 💰 Payout Upgrades

Increase the amount of money earned whenever the task completes.

Example:

```
Red Payout Upgrade
Cost: 281
42 → 46 (+4)
```

### ⚡ Speed Upgrades

Reduce task completion time.

Each purchase increases task speed by **10%**, allowing tasks to finish faster and generate income more frequently.

Example:

```
Red Speed Upgrade
Cost: 512
1.45s → 1.30s
```

### 🤖 Automation Managers

Managers automatically restart completed tasks.

Once purchased, a manager removes the need to manually activate that task, allowing you to focus on strategy and optimization.

---

## Controls

### Mouse

- Left Click → Start tasks
- Left Click → Purchase upgrades
- Mouse Wheel → Quickly scroll through larger purchase quantities

### Helpful Tip

Using the mouse wheel can dramatically speed up high-level purchasing and is often required for the fastest runs.

---

## Leaderboards

Complete runs can earn a permanent place on the leaderboard.

Each leaderboard entry stores:

- Player initials
- Final score
- Completion time
- Points Per Second (PPS)
- Timestamp

Only the strongest performances survive.

---

## Run Analysis

Every run records gameplay analytics, including:

- Task activations
- Payout purchases
- Speed purchases
- Manager purchases
- Score progression

After completing a run, players can review a graphical breakdown of their actions and decision-making throughout the game.

This makes it possible to:

- Compare strategies
- Study high-scoring runs
- Identify inefficient purchases
- Optimize future attempts

---

## Features

- 7 distinct progression tasks
- Payout upgrades
- Speed upgrades
- Automation managers
- Persistent local save system
- Historical run tracking
- Leaderboards
- Gameplay analytics
- Run analysis graphs
- Dynamic tooltips
- Godot 4 implementation

---

## Strategy Tips

- Keep all tasks active whenever possible.
- Managers are often worth the investment.
- Faster tasks are not always the best investment.
- Balance payout and speed upgrades.
- Watch your PPS (Points Per Second).
- Analyze completed runs to improve your strategy.

---

## Built With

- Godot 4
- GDScript
- JSON persistence

---

## Inspiration

100_000aire began as a Python simulation project and has been rebuilt in Godot 4 with a strong focus on replayability, analytics, optimization, and leaderboard competition.

The goal remains simple:

**How fast can you make your first $100,000?**
