# TestGame

`TestGame` is a tiny Godot 4 demo built to prove the project can be inspected, edited, and run through Codex plus the Godot MCP server. It is intentionally small: move the blue player square around the playfield, collect the yellow coins, and reset after winning.

![Collect Coins demo screenshot](screenshot.png)

## How to Play

- Move with the arrow keys or `WASD`.
- Collect all five yellow coins.
- The HUD shows `Score: n / 5`.
- After all coins are collected, the HUD changes to `You win - press R to restart`.
- Press `R` after winning to reset the player, coins, and score.

## How to Run

From the Godot editor:

1. Open this folder as a Godot project.
2. Press the Run button.
3. Godot launches `res://scenes/Main.tscn`, which is configured as the main scene in `project.godot`.

From the command line:

```bash
godot --path .
```

The project window is configured to 800 x 600 pixels.

## How It Works

The game is split into one scene and two small scripts.

### `scenes/Main.tscn`

This scene defines the game objects:

- `Main`: the root `Node2D`.
- `Playfield`: a simple border panel showing the 800 x 600 play area.
- `Player`: a `CharacterBody2D` with a blue square visual and collision shape.
- `Coins`: a container with five `Area2D` coin pickups.
- `HUD/ScoreLabel`: the score and win message label.

The scene uses Godot-native panels, style boxes, and collision shapes. There are no custom art assets needed for the game objects.

### `scripts/player.gd`

`player.gd` owns player movement only.

Each physics frame it:

1. Checks raw keyboard input with `Input.is_key_pressed(...)`.
2. Builds a direction vector from arrow keys and `WASD`.
3. Sets `CharacterBody2D.velocity`.
4. Calls `move_and_slide()`.
5. Clamps the player position so the whole 32 x 32 square stays inside the 800 x 600 playfield.

It also exposes `reset_to_start()`, which puts the player back at `(400, 300)` and clears velocity.

### `scripts/main.gd`

`main.gd` owns game state.

On startup it:

1. Finds `$Player`, `$Coins`, and `$HUD/ScoreLabel`.
2. Connects each coin's `body_entered` signal.
3. Initializes the HUD text.

When the player touches a coin:

1. Non-player bodies are ignored.
2. Already collected coins are ignored.
3. The coin is marked with `collected = true`.
4. The coin is hidden.
5. Monitoring is disabled with `set_deferred("monitoring", false)` so the physics callback does not mutate monitoring state immediately.
6. The score increments.
7. The HUD updates.

When the score reaches five, `won` becomes `true` and the HUD shows the win message. `R` only resets the game after this win state, so pressing it early does nothing.

## Test

There is a headless smoke test at `tests/gameplay_smoke_test.gd`. It loads the main scene and checks the core game behavior without opening a normal game window:

- The scene loads.
- The player, coins, and HUD exist.
- There are five coins.
- Collecting a coin increments score.
- The same coin cannot score twice.
- Collecting all coins shows the win message.
- Reset restores score, coin state, and player position.

Run it with:

```bash
godot --headless --path . --script res://tests/gameplay_smoke_test.gd
```

Expected output includes:

```text
gameplay_smoke_test: PASS
```

## Project Files

- `project.godot`: project settings, including the main scene and 800 x 600 viewport.
- `scenes/Main.tscn`: the playable scene.
- `scripts/player.gd`: player movement and bounds clamping.
- `scripts/main.gd`: score, coin collection, win state, and reset behavior.
- `tests/gameplay_smoke_test.gd`: headless behavior check.
- `screenshot.png`: screenshot used by this README.
