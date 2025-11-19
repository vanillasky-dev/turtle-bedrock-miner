-- Startup script for Bedrock Miner
-- This runs automatically when the turtle boots with the disk inserted

print("Bedrock Miner - Startup")
print("======================")
print("")
print("GPS Network Check...")

local x, y, z = gps.locate(2)
if x then
    print("GPS: OK (" .. x .. "," .. y .. "," .. z .. ")")
else
    print("GPS: NO SIGNAL")
    print("Make sure 4+ GPS hosts are running!")
end

print("")
print("Fuel: " .. turtle.getFuelLevel())
print("")
print("Commands:")
print("  mine.lua       - Start mining 16x16")
print("  mine.lua 8 8   - Mine custom size")
print("")
print("Ready to mine!")
