local Packages = ...
local Shared = Packages.Bundles:Import("Games/BloxFruit/_Shared.luau")

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local function formatNum(n)
    n = tonumber(n) or 0
    local s = tostring(math.floor(n))
    local out = ""
    while #s > 3 do
        out = "," .. s:sub(-3) .. out
        s = s:sub(1, -4)
    end
    return "$" .. s .. out
end

local function getStat(name)
    local d = player:FindFirstChild("Data")
    if d then
        local v = d:FindFirstChild(name)
        if v and v:IsA("ValueBase") then return v.Value end
    end
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        local v = ls:FindFirstChild(name)
        if v and v:IsA("ValueBase") then return v.Value end
    end
    return 0
end

local function getAvatar()
    local ok, res = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size150x150)
    end)
    if ok and res then return res end
    return "rbxthumb://type=Avatar&id=" .. tostring(player.UserId) .. "&w=150&h=150"
end

return {
    Name = "Home",
    Icon = "lucide:home",
    Order = 1,
    Build = function(tab, Window, WindUI, Shared)
        local profile = tab:Section({ Title = "Profile" })
        profile:Button({
            Title = player.DisplayName .. " (@" .. player.Name .. ")",
            Desc = "ID: " .. tostring(player.UserId) .. " | Account Age: " .. tostring(player.AccountAge) .. " days",
            Callback = function() end,
        })
        profile:Image({
            Image = getAvatar(),
            Label = player.DisplayName,
            Callback = function() end,
        })

        local stats = tab:Section({ Title = "Stats" })
        local lvLabel = stats:Button({ Title = "Level", Desc = "1", Callback = function() end })
        local beliLabel = stats:Button({ Title = "Beli", Desc = "$0", Callback = function() end })
        local fragLabel = stats:Button({ Title = "Fragments", Desc = "0", Callback = function() end })
        local pointsLabel = stats:Button({ Title = "Stat Points", Desc = "0", Callback = function() end })

        local redeem = tab:Section({ Title = "Redeem Code" })
        local codes = {
            "JULYUPDATE_RESET", "staffbattle", "Sub2CaptainMaui",
            "SUB2GAMERROBOT_RESET1", "KittGaming", "Sub2Fer999",
            "Enyu_is_Pro", "Magicbus", "ENYU_IS_PRO", "FUDD10",
            "BIGNEWS", "THEGREATACE", "SUB2GAMERROBOT_EXP1",
            "STRAWHATMAIME", "SUB2OFFICIALNOOBIE", "SUB2NOOBMASTER123",
            "SUB2DAIGROCK", "AXIORE", "TANTAIGAMIMG", "STRAWHATMAINE",
            "JCWK", "FUDD10_V2", "MAGICBIS", "TY_FOR_WATCHING",
            "STARCODEHEO", "Chandler", "fudd10", "fudd10_V2", "KITT_RESET",
        }
        local statusLabel = redeem:Button({ Title = "Status", Desc = "Ready (" .. tostring(#codes) .. " codes)", Callback = function() end })
        redeem:Button({
            Title = "Redeem All Codes",
            Desc = "Auto invoke Redeem remote for all codes",
            Callback = function()
                local ReplicatedStorage = game:GetService("ReplicatedStorage")
                local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local Redeem = Remotes and Remotes:FindFirstChild("Redeem")
                local CommF = Remotes and Remotes:FindFirstChild("CommF_")
                local done = 0
                for _, code in ipairs(codes) do
                    pcall(function()
                        if Redeem then
                            Redeem:InvokeServer(code)
                        elseif CommF then
                            CommF_:InvokeServer("Redeem", code)
                        end
                    end)
                    done = done + 1
                    statusLabel:SetDesc("Redeeming " .. tostring(done) .. "/" .. tostring(#codes))
                    task.wait(0.15)
                end
                statusLabel:SetDesc("Done (" .. tostring(done) .. " codes)")
                WindUI:Notify({ Title = "ONYX", Content = "Redeemed " .. tostring(done) .. " codes", Duration = 3 })
            end,
        })

        local about = tab:Section({ Title = "About ONYX" })
        about:Paragraph({
            Title = "ONYX Hub for Blox Fruits",
            Desc = "Built on WindUI. Modular tabs auto-loaded from Games/BloxFruit. Features: Auto Farm Level, Auto Boss Quest, Auto Stats, Auto Sea 2/3, Fast Attack, Auto Buso/Ken, Skills Multi-Select, Mastery, Bone, Fragment, Chest, Teleport.",
        })

        task.spawn(function()
            while tab.Container and tab.Container.Parent do
                local lv = getStat("Level")
                if lv == 0 then lv = Shared.getPlayerLevel() end
                lvLabel:SetDesc(tostring(lv))
                beliLabel:SetDesc(formatNum(getStat("Beli")))
                fragLabel:SetDesc(tostring(getStat("Fragments")))
                pointsLabel:SetDesc(tostring(Shared.getPoints()))
                task.wait(2)
            end
        end)
    end,
}