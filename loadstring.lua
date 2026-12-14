
local url = "https://raw.githubusercontent.com/bununxd/Pizzasploit/main/Pizzasploit.lua"

local success, source = pcall(function()
    return game:HttpGet(url)
end)

if not success then
    error("Pizzasploit download failed: " .. tostring(source))
end

local script, compileError = loadstring(source)

if not script then
    error("Pizzasploit compile error: " .. tostring(compileError))
end

script()
