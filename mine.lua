-- Bedrock Miner v1.0
-- Mines chunks down to bedrock using GPS positioning
-- Usage: mine.lua [width] [length]

local config = require("config")

local state = {
    x = 0, y = 0, z = 0,
    facing = 0,
    startX = nil, startY = nil, startZ = nil,
    blocksMined = 0,
    hasGPS = false
}

local function log(msg)
    print("[Miner] " .. msg)
end

local function saveState()
    local f = fs.open("miner_state.txt", "w")
    f.write(textutils.serialize(state))
    f.close()
end

local function loadState()
    if fs.exists("miner_state.txt") then
        local f = fs.open("miner_state.txt", "r")
        state = textutils.unserialize(f.readAll())
        f.close()
        return true
    end
    return false
end

local function updateGPS()
    local x, y, z = gps.locate(config.GPS_TIMEOUT)
    if x then
        state.x, state.y, state.z = x, y, z
        state.hasGPS = true
        return true
    end
    state.hasGPS = false
    return false
end

local function initGPS()
    log("Checking GPS...")
    if updateGPS() then
        log("GPS: " .. state.x .. "," .. state.y .. "," .. state.z)
        state.startX, state.startY, state.startZ = state.x, state.y, state.z
        
        turtle.forward()
        local x2 = gps.locate(config.GPS_TIMEOUT)
        turtle.back()
        
        if x2 then
            if x2 > state.x then state.facing = 1
            elseif x2 < state.x then state.facing = 3
            else
                local _, _, z2 = gps.locate(config.GPS_TIMEOUT)
                if z2 > state.z then state.facing = 2
                else state.facing = 0 end
            end
        end
        return true
    else
        log("No GPS signal")
        return false
    end
end

local function updatePos(dir)
    if state.hasGPS and config.USE_GPS then
        updateGPS()
    else
        if dir == "forward" then
            if state.facing == 0 then state.z = state.z - 1
            elseif state.facing == 1 then state.x = state.x + 1
            elseif state.facing == 2 then state.z = state.z + 1
            else state.x = state.x - 1 end
        elseif dir == "up" then state.y = state.y + 1
        elseif dir == "down" then state.y = state.y - 1
        end
    end
end

local function refuel()
    for slot = 1, 16 do
        if turtle.getItemCount(slot) > 0 then
            turtle.select(slot)
            if turtle.refuel(1) then
                return true
            end
        end
    end
    return false
end

local function forward()
    if turtle.getFuelLevel() < config.MIN_FUEL then
        if not refuel() then error("Out of fuel!") end
    end
    
    while not turtle.forward() do
        if turtle.detect() then
            turtle.dig()
            state.blocksMined = state.blocksMined + 1
        elseif turtle.attack() then
            sleep(0.5)
        else
            sleep(0.5)
        end
    end
    updatePos("forward")
    saveState()
end

local function up()
    if turtle.getFuelLevel() < config.MIN_FUEL then
        if not refuel() then error("Out of fuel!") end
    end
    
    while not turtle.up() do
        if turtle.detectUp() then
            turtle.digUp()
            state.blocksMined = state.blocksMined + 1
        elseif turtle.attackUp() then
            sleep(0.5)
        else
            sleep(0.5)
        end
    end
    updatePos("up")
    saveState()
end

local function down()
    if turtle.getFuelLevel() < config.MIN_FUEL then
        if not refuel() then error("Out of fuel!") end
    end
    
    while not turtle.down() do
        if turtle.detectDown() then
            local ok, data = turtle.inspectDown()
            if ok and data.name == "minecraft:bedrock" then
                log("Bedrock at Y=" .. state.y)
                return false
            end
            turtle.digDown()
            state.blocksMined = state.blocksMined + 1
        elseif turtle.attackDown() then
            sleep(0.5)
        else
            sleep(0.5)
        end
    end
    updatePos("down")
    saveState()
    return true
end

local function turnRight()
    turtle.turnRight()
    state.facing = (state.facing + 1) % 4
end

local function turnLeft()
    turtle.turnLeft()
    state.facing = (state.facing - 1) % 4
end

local function turnAround()
    turnRight()
    turnRight()
end

local function inventoryFull()
    for slot = 1, 16 do
        if turtle.getItemCount(slot) == 0 then
            return false
        end
    end
    return true
end

local function dropItems()
    for slot = 1, 16 do
        if turtle.getItemCount(slot) > 0 then
            turtle.select(slot)
            local item = turtle.getItemDetail()
            if item and not config.FUEL_ITEMS[item.name] then
                turtle.dropDown()
            end
        end
    end
    turtle.select(1)
end

local function mineLayer(w, l)
    for x = 1, w do
        for z = 1, l - 1 do
            forward()
            if inventoryFull() then dropItems() end
        end
        
        if x < w then
            if x % 2 == 1 then
                turnRight()
                forward()
                turnRight()
            else
                turnLeft()
                forward()
                turnLeft()
            end
        end
    end
end

local function returnToStart(w, l)
    if w % 2 == 0 then
        turnAround()
        for i = 1, l - 1 do forward() end
    end
    
    turnRight()
    for i = 1, w - 1 do forward() end
    turnRight()
end

local function mineChunk(w, l)
    log("Mining " .. w .. "x" .. l .. " to bedrock")
    
    local layers = 0
    local cont = true
    
    while cont do
        log("Layer " .. layers + 1 .. " @ Y=" .. state.y)
        
        mineLayer(w, l)
        returnToStart(w, l)
        
        cont = down()
        layers = layers + 1
        
        if layers % 10 == 0 then
            log(layers .. " layers, " .. state.blocksMined .. " blocks")
        end
    end
    
    log("Done! " .. layers .. " layers, " .. state.blocksMined .. " blocks")
end

local function main()
    local args = {...}
    local width = tonumber(args[1]) or config.CHUNK_WIDTH
    local length = tonumber(args[2]) or config.CHUNK_LENGTH
    
    log("=== Bedrock Miner ===")
    
    if loadState() then
        log("Resuming @ Y=" .. state.y)
    else
        initGPS()
    end
    
    log("Fuel: " .. turtle.getFuelLevel())
    
    if turtle.getFuelLevel() < config.MIN_FUEL then
        if not refuel() then
            log("Need fuel!")
            return
        end
    end
    
    mineChunk(width, length)
    
    if fs.exists("miner_state.txt") then
        fs.delete("miner_state.txt")
    end
end

local ok, err = pcall(main)
if not ok then
    log("ERROR: " .. tostring(err))
    log("Restart to resume")
end
