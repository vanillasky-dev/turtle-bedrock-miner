# Turtle Bedrock Miner

A ComputerCraft/CC:Tweaked program that mines chunks down to bedrock using GPS-enabled turtles and floppy disks.

## Features

- **GPS Integration**: Uses your GPS network for accurate position tracking
- **Chunk Mining**: Mines configurable areas (default 16x16) down to bedrock
- **Auto-refuel**: Automatically uses fuel from inventory
- **State Saving**: Resumes from crashes or interruptions
- **Smart Inventory**: Drops non-fuel items when full

## Requirements

- **ComputerCraft: Tweaked** (or CC: Tweaked)
- **Peripheral Mod** (Advanced Peripherals or Plethora)
- **GPS Network**: 4+ computers running `gps host x y z`
- **Advanced Mining Turtle**
- **Floppy Disk**

## GPS Setup

You need 4 computers to act as GPS hosts. Place them in different locations (ideally at different heights):

```lua
-- On each GPS host computer:
gps host <x> <y> <z>
```

Example positions (spread them out):
- Computer 1: `gps host 100 100 100`
- Computer 2: `gps host 200 100 100`
- Computer 3: `gps host 100 100 200`
- Computer 4: `gps host 100 150 100`

**Tip**: You mentioned using a repeater computer. Make sure all 4 GPS hosts are running!

## Installation

### Method 1: Direct Copy
1. Copy `mine.lua` and `config.lua` to a floppy disk
2. Insert the disk into your turtle
3. Run: `disk/mine.lua`

### Method 2: From This Repo
```lua
-- On turtle with internet access:
wget https://raw.githubusercontent.com/YOUR_USERNAME/turtle-bedrock-miner/main/mine.lua disk/mine.lua
wget https://raw.githubusercontent.com/YOUR_USERNAME/turtle-bedrock-miner/main/config.lua disk/config.lua
```

## Usage

### Basic Usage
```lua
-- Insert floppy disk into turtle
disk/mine.lua
```

This will mine a 16x16 area down to bedrock.

### Custom Size
```lua
-- Mine 8x8 area:
disk/mine.lua 8 8

-- Mine 32x16 area:
disk/mine.lua 32 16
```

### Configuration
Edit `disk/config.lua` on the floppy to change defaults:

```lua
config.CHUNK_WIDTH = 16      -- Default width
config.CHUNK_LENGTH = 16     -- Default length
config.MIN_FUEL = 500        -- Minimum fuel before refueling
config.USE_GPS = true        -- Enable/disable GPS tracking
config.GPS_TIMEOUT = 2       -- GPS timeout in seconds
```

## How It Works

1. **Initialization**: Turtle checks GPS and determines its position/facing
2. **Layer-by-Layer**: Mines in a serpentine pattern across each layer
3. **Descending**: After each layer, moves down one block
4. **Bedrock Detection**: Stops when bedrock is detected below
5. **Item Management**: Drops non-fuel items when inventory is full

## Troubleshooting

### "No GPS signal"
- Verify GPS hosts are running: On turtle, run `gps locate`
- Ensure at least 4 GPS hosts are active
- Check GPS hosts are spread out (not all in one location)

### "Out of fuel!"
- Add coal, charcoal, lava buckets, or other fuel to turtle inventory
- The turtle will auto-refuel but needs fuel items available

### Turtle gets stuck
- The program saves state regularly
- Simply restart with `disk/mine.lua` to resume

### Turtle can't mine certain blocks
- Make sure you're using a **Mining Turtle**, not a regular turtle
- Craft: Turtle + Diamond Pickaxe

## Tips

- Place a chest below the turtle's starting position to collect dropped items
- Start with a smaller area (8x8) to test your setup
- The turtle needs a lot of fuel! A 16x16 mine to Y=5 needs ~20,000 fuel
- You can watch progress with the GPS hosts or monitors

## Technical Details

- **Facing**: 0=North, 1=East, 2=South, 3=West
- **State file**: `miner_state.txt` (auto-deleted on completion)
- **GPS Refresh**: Updates position every movement when GPS is available
- **Mining Pattern**: Serpentine (back-and-forth) to minimize turning

## License

MIT License - Feel free to modify and share!

## Credits

Inspired by the Mastermine project architecture.
