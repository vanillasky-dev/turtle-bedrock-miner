# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

This is a **ComputerCraft/CC:Tweaked** Lua-based system for autonomous mining turtles in Minecraft. The turtle uses GPS for positioning and mines chunks down to bedrock layer-by-layer with automatic state persistence and recovery.

**Key Constraint**: This code runs inside Minecraft on ComputerCraft turtles, NOT on your local machine. You cannot directly test or execute this code. Changes must be deployed to the game environment.

## Architecture

### Core Components

- **mine.lua**: Main mining controller with state machine and movement logic
- **config.lua**: Centralized configuration (chunk size, fuel thresholds, GPS settings)
- **startup.lua**: Boot diagnostic script for turtles with floppy disk

### State Management System

The program maintains persistent state in `miner_state.txt` (auto-saved after each movement):
- Position tracking (x, y, z coordinates)
- Turtle facing direction (0=North, 1=East, 2=South, 3=West)
- Start position for return navigation
- Block count and GPS availability status

State is serialized with `textutils.serialize()` and deserialized on resume. This enables crash recovery - if the turtle stops unexpectedly, restarting `mine.lua` resumes from the last saved position.

### Movement and Position Tracking

Two positioning modes:
1. **GPS Mode** (default): Queries GPS network after each movement for absolute positioning
2. **Dead Reckoning**: Tracks position manually by updating coordinates based on facing direction

Movement functions (`forward()`, `up()`, `down()`) handle:
- Auto-refueling when fuel drops below `MIN_FUEL` threshold
- Obstacle clearing (digging blocks, attacking mobs)
- Position updates and state persistence
- Bedrock detection (stops mining when bedrock found below)

### Mining Pattern

Serpentine layer-by-layer approach:
1. Mine horizontal layer in back-and-forth pattern (minimizes turns)
2. Return to start corner using `returnToStart()` logic
3. Descend one block with `down()`
4. Repeat until bedrock detected

The pattern handles both even and odd width dimensions to ensure proper return navigation.

### Inventory Management

When inventory fills, `dropItems()` drops all non-fuel items downward. Fuel items (coal, charcoal, lava buckets) defined in `config.FUEL_ITEMS` are preserved for auto-refueling.

## ComputerCraft-Specific Context

### Lua Environment
- Uses CC:Tweaked Lua 5.2 environment
- Limited standard library (no `io`, restricted `os`)
- Special globals: `turtle`, `gps`, `fs`, `textutils`, `peripheral`

### Turtle API
Movement: `turtle.forward()`, `turtle.back()`, `turtle.up()`, `turtle.down()`, `turtle.turnLeft()`, `turtle.turnRight()`

Mining: `turtle.dig()`, `turtle.digUp()`, `turtle.digDown()`

Detection: `turtle.detect()`, `turtle.detectUp()`, `turtle.detectDown()`, `turtle.inspect()`, `turtle.inspectDown()`

Inventory: `turtle.select(slot)`, `turtle.getItemCount(slot)`, `turtle.getItemDetail()`, `turtle.dropDown()`

Fuel: `turtle.getFuelLevel()`, `turtle.refuel(count)`

### GPS System
`gps.locate(timeout)` returns x, y, z coordinates or nil if signal lost. Requires 4+ GPS host computers running `gps host x y z` at different locations in the Minecraft world.

## Development Workflow

### Editing Code
Edit the `.lua` files in this repository. Use proper Lua syntax:
- 1-indexed arrays
- `~=` for not-equals
- `and`, `or`, `not` logical operators
- `..` for string concatenation
- No `continue` statement (use inverse conditions or flags)

### Testing Strategy
**You cannot run automated tests for this project.** Testing requires:
1. Copying modified files to floppy disk in-game
2. Inserting disk into turtle
3. Running `disk/mine.lua` in ComputerCraft
4. Observing turtle behavior in Minecraft

For validation:
- Check syntax with standard Lua linter if available (but verify against Lua 5.2)
- Trace through logic manually for edge cases
- Verify GPS calculations and facing direction math
- Ensure state serialization includes all necessary fields

### Common Modifications

**Changing mining pattern**: Modify `mineLayer()` function. Current pattern is serpentine (alternating forward/backward rows).

**Adding new fuel types**: Update `config.FUEL_ITEMS` table with Minecraft item IDs.

**Adjusting default chunk size**: Change `config.CHUNK_WIDTH` and `config.CHUNK_LENGTH`.

**Modifying auto-refuel threshold**: Adjust `config.MIN_FUEL` (higher = more frequent refueling).

**Changing GPS behavior**: Toggle `config.USE_GPS` or adjust `config.GPS_TIMEOUT`.

**Adding return-to-surface**: After bedrock detection in `mineChunk()`, add ascent logic using `up()` in a loop until `state.y` matches `state.startY`.

## Debugging in ComputerCraft

When turtle encounters errors, it logs via `log()` function (prefixes with "[Miner]"). The `pcall` wrapper in `main()` catches errors and prints them.

Common issues:
- **GPS signal loss**: Falls back to dead reckoning, but position may drift. Verify 4+ GPS hosts running.
- **Out of fuel**: Ensure fuel items in inventory. Turtle checks before each movement.
- **State corruption**: Delete `miner_state.txt` on turtle to force fresh start.
- **Stuck on obstacle**: Movement functions have infinite retry loops with `sleep(0.5)` delays.

## File Deployment

Players deploy this code by:
1. Method 1: Manually copying files to floppy disk in-game
2. Method 2: Using `wget` command on turtles with HTTP API enabled

The README contains incomplete GitHub URLs (has `YOUR_USERNAME` placeholder) - update these if setting up remote deployment.

## Key Algorithms

### Facing Detection (initGPS)
Determines initial facing direction by:
1. Recording current GPS position
2. Moving forward one block
3. Recording new GPS position
4. Comparing coordinates to determine which direction changed
5. Moving back to restore original position

### Serpentine Return Logic (returnToStart)
After mining a layer:
- If width is even, turtle ends on opposite side - turn around and traverse back
- Always turn right and traverse width-1 steps to return to start corner
- Face original direction with final right turn

### Bedrock Detection (down)
Uses `turtle.inspectDown()` to check block identity before digging. If block name is `"minecraft:bedrock"`, mining stops and function returns `false` to signal completion.
