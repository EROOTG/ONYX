local BASE = "https://raw.githubusercontent.com/EROOTG/ONYX/main/"

local Core = {}
local cache = {}

local Packages = {
    Bundles = {
        Import = function(_, path)
            return Core.Import(path)
        end
    }
}

function Core.Import(path)
    if cache[path] then return cache[path] end
    local url = BASE .. path .. "?t=" .. tostring(os.time()) .. math.random(1000, 9999)
    local ok, src = pcall(function() return game:HttpGet(url) end)
    if not ok or type(src) ~= "string" or src == "" then
        error("[ONYX] fetch failed: " .. path)
    end
    local wrapped = "return function(...)\n" .. src .. "\nend"
    local chunk, err = loadstring(wrapped, path)
    if not chunk then
        error("[ONYX] compile fail " .. path .. ": " .. tostring(err))
    end
    local factory = chunk()
    local res = factory(Packages)
    cache[path] = res
    return res
end

Core.Packages = Packages
return Core
