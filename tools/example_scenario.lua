local Arena = load(ARENA_SOURCE)()
_G.loadstring = function()
    return function()
        return Arena
    end
end
GAME_HTTP_GET = function()
    return ""
end
local results = {}
local failures = 0
for _, path in ipairs(EXAMPLE_PATHS) do
    local chunk, err = loadfile(path)
    if not chunk then
        failures = failures + 1
        table.insert(results, "FAIL load " .. path .. " :: " .. tostring(err))
    else
        local ok, runtimeError = pcall(chunk)
        if ok then
            table.insert(results, "PASS " .. path)
        else
            failures = failures + 1
            table.insert(results, "FAIL run " .. path .. " :: " .. tostring(runtimeError))
        end
    end
end
table.insert(results, ("%d examples, %d failures"):format(#EXAMPLE_PATHS, failures))
return table.concat(results, "\n")
