local BASE = "https://raw.githubusercontent.com/USER/REPO/main/"

local Core = {}
local cache = {}

local Packages
Packages = {
    Bundles = {
        Import = function(self, path)
            return Core.Import(path)
        end
    }
}

function Core.Import(path)
    if cache[path] then return cache[path] end
    local url = BASE .. path
    local ok, src = pcall(function() return game:HttpGet(url) end)
    if not ok or type(src) ~= "string" or src == "" then
        error("[ONYX] fetch failed: " .. path)
    end
    local fn, err = loadstring(src, path)
    if not fn then
        error("[ONYX] compile fail " .. path .. ": " .. tostring(err))
    end
    local res = fn(Packages)
    cache[path] = res
    return res
end

Core.Packages = Packages
return Core