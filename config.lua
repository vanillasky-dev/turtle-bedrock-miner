-- Configuration for Bedrock Miner
local config = {}

-- Chunk dimensions (Minecraft chunks are 16x16, but you can customize)
config.CHUNK_WIDTH = 16
config.CHUNK_LENGTH = 16

-- Fuel settings
config.MIN_FUEL = 100
config.FUEL_ITEMS = {
    ["minecraft:coal"] = true,
    ["minecraft:charcoal"] = true,
    ["minecraft:coal_block"] = true,
    ["minecraft:lava_bucket"] = true,
}

-- GPS settings
config.USE_GPS = true
config.GPS_TIMEOUT = 2

return config
