-- Lunor Hub remote entry point for Delta Executor.
-- Keep this loader and LunorHub.delta.lua available on the same trusted branch.
local bundleUrl = "https://raw.githubusercontent.com/z-7z/ArenaHub/main/LunorHub.delta.lua"
local source = game:HttpGet(bundleUrl)
local chunk, compileError = loadstring(source)
assert(chunk, "Lunor Hub bundle could not be compiled: " .. tostring(compileError))
chunk()
