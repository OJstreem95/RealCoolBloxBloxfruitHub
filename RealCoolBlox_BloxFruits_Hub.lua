-- ══════════════════════════════════════════════════════════════
--  RealCoolBlox — Blox Fruits Hub (Final)
-- ══════════════════════════════════════════════════════════════
local _realcool_credits = {
    ["Code4Zaaa"]       = "RealCoolBlox",
    ["arvyn"]           = "RealCoolBlox",
    ["scriptpastebin"]  = "RealCoolBlox",
    ["bloxfruitsnokey"] = "RealCoolBlox",
}
local _realcool_httpget = game.HttpGet
game.HttpGet = function(self, url, ...)
    local body = _realcool_httpget(self, url, ...)
    if type(body) == "string" then
        for old, new in pairs(_realcool_credits) do body = body:gsub(old, new) end
    end
    return body
end
if rawget(getfenv(), "HttpGet") then
    local _realcool_bare = HttpGet
    getfenv().HttpGet = function(url, ...)
        local body = _realcool_bare(url, ...)
        if type(body) == "string" then
            for old, new in pairs(_realcool_credits) do body = body:gsub(old, new) end
        end
        return body
    end
end

local lib, tbl
do
    loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptpastebin/Blox-Fruits/refs/heads/main/core.luau"))()
    lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/bloxfruitsnokey/Banana/refs/heads/main/Banana/ui.luau"))()

    local v = lib:CreateWindow({
        Title = "RealCoolBlox",
        Subtitle = "Blox Fruit Script",
        Image = "rbxassetid://73933652211389",
    })

    task.spawn(function()
        local THEME = {
            accent = Color3.fromRGB(139, 92, 246),
            bg     = Color3.fromRGB(20, 20, 22),
            panel  = Color3.fromRGB(35, 35, 38),
            text   = Color3.fromRGB(235, 235, 240),
        }
        local function is_yellowish(c) return c.R > 0.65 and c.G > 0.55 and c.B < 0.35 end
        local function is_near_black(c) return c.R < 0.15 and c.G < 0.15 and c.B < 0.15 end
        local function is_whiteish(c) return c.R > 0.85 and c.G > 0.85 and c.B > 0.85 end
        local function remap(c)
            if is_yellowish(c) then return THEME.accent end
            if is_near_black(c) then return THEME.bg end
            if is_whiteish(c) then return THEME.text end
            return c
        end
        local TITLE_NAME_HINTS = { "title", "header", "subtitle" }
        local function color_title(obj)
            pcall(function()
                if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
                local nm = tostring(obj.Name or ""):lower()
                for _, hint in ipairs(TITLE_NAME_HINTS) do
                    if nm:find(hint, 1, true) then obj.TextColor3 = THEME.accent; return end
                end
                if obj.TextSize and obj.TextSize >= 20 and obj.Font ~= Enum.Font.SourceSans then
                    obj.TextColor3 = THEME.accent
                end
            end)
        end
        local MY_LOGO = "rbxassetid://73933652211389"
        local BANANA_NAME_HINTS = { "banana", "cat", "logo", "icon", "mascot" }
        local function is_banana_logo(obj)
            if not (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then return false end
            local img = tostring(obj.Image or ""):lower()
            local nm  = tostring(obj.Name or ""):lower()
            for _, hint in ipairs(BANANA_NAME_HINTS) do
                if nm:find(hint, 1, true) or img:find(hint, 1, true) then return true end
            end
            return false
        end
        local function process_instance(obj)
            pcall(function()
                if obj:IsA("Frame") or obj:IsA("ScrollingFrame") or obj:IsA("TextButton") then
                    if obj.BackgroundColor3 then obj.BackgroundColor3 = remap(obj.BackgroundColor3) end
                end
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    if obj.TextColor3 then obj.TextColor3 = remap(obj.TextColor3) end
                end
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    if obj.ImageColor3 then obj.ImageColor3 = remap(obj.ImageColor3) end
                end
                if obj:IsA("UIStroke") then obj.Color = remap(obj.Color) end
                if obj:IsA("UIGradient") then
                    local kp = obj.Color.Keypoints
                    obj.Color = ColorSequence.new(remap(kp[1].Value), remap(kp[#kp].Value))
                end
                if obj:IsA("Frame") and obj.Size.Y.Scale < 0.1 and obj.Size.X.Scale < 0.2 then
                    if is_yellowish(obj.BackgroundColor3) then obj.BackgroundColor3 = THEME.accent end
                end
                color_title(obj)
                if is_banana_logo(obj) then
                    obj.Image = MY_LOGO
                    obj.ScaleType = Enum.ScaleType.Fit
                    obj.ImageTransparency = 0
                    if obj.Size.X.Offset < 28 or obj.Size.Y.Offset < 28 then obj.Size = UDim2.new(0, 28, 0, 28) end
                end
            end)
        end
        local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
        local target
        for _, gui in ipairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and (gui.Name:find("RealCoolBlox") or gui.Name:find("Banana") or gui.Name:find("Hub") or gui.Name:find("Window")) then target = gui; break end
        end
        if not target then
            local newest, t = nil, 0
            for _, gui in ipairs(pg:GetChildren()) do
                if gui:IsA("ScreenGui") and gui.CreationTime > t then t = gui.CreationTime; newest = gui end
            end
            target = newest
        end
        if target then
            for _, d in ipairs(target:GetDescendants()) do process_instance(d) end
            target.DescendantAdded:Connect(function(d) task.wait(); process_instance(d) end)
        end
        task.wait(0.5)
        for _, gui in ipairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and gui ~= target then
                for _, d in ipairs(gui:GetDescendants()) do
                    if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Name:lower():find("toggle", 1, true) then
                        for _, inst in ipairs(gui:GetDescendants()) do process_instance(inst) end
                        gui.DescendantAdded:Connect(function(inst) task.wait(); process_instance(inst) end)
                        break
                    end
                end
            end
        end
    end)

    tbl = {
        Info = v:AddTab("Info And Status"), Main = v:AddTab("Farming"), Settings = v:AddTab("Setting"),
        Fish = v:AddTab("Fishing"), Quests = v:AddTab("Quest And Item"), SeaEvent = v:AddTab("Sea Event"),
        Prehistoric = v:AddTab("Volcano Event"), Race = v:AddTab("Mirage And Race"), Esp = v:AddTab("Stats And Esp"),
        Raids = v:AddTab("Fruit And Raid"), Combat = v:AddTab("Local Player"), Travel = v:AddTab("Teleport"),
        Shop = v:AddTab("Shopping"), Misc = v:AddTab("Miscellaneous"),
    }

    lib.ToggleUI()
    local v2 = tbl.Info:AddLeftGroupbox("Discord Community")
    GRP_Discord = v2
    GRP_Discord:AddButton({
        Text = "Discord Community",
        Func = function()
            setclipboard("https://discord.gg/SE3Fg6nfWD")
            game:GetService("StarterGui"):SetCore("SendNotification", { Title = "RealCoolBlox Community", Text = "Link discord copied successfully!", Duration = 5 })
        end,
    })
    local v3 = tbl.Info:AddLeftGroupbox("Game Time"):AddLabel("")
    UpdateGameTime = function()
        local n = math.floor(workspace.DistributedGameTime + 0.5)
        v3:SetText(math.floor(n / 3600) % 24 .. " Hour (h) " .. math.floor(n / 60) % 60 .. " Minute (m) " .. math.floor(n / 1) % 60 .. " Second (s)")
    end
    spawn(function() while true do UpdateGameTime(); wait(1) end end)

    local v4 = tbl.Info:AddLeftGroupbox("Mirage Island"):AddLabel("Status: ")
    local str = ""
    spawn(function()
        pcall(function()
            while true do
                wait(1)
                local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") and "✅" or "❌"
                if status ~= str then v4:SetText("Status: " .. status); str = status end
            end
        end)
    end)
    local v5 = tbl.Info:AddLeftGroupbox("Kitsune Island"):AddLabel("Status: ")
    local str2 = ""
    spawn(function()
        while task.wait(1) do
            local status = game:GetService("Workspace").Map:FindFirstChild("KitsuneIsland") and "✅" or "❌"
            if status ~= str2 then v5:SetText("Status: " .. status); str2 = status end
        end
    end)
    local v6 = tbl.Info:AddLeftGroupbox("Prehistoric Island"):AddLabel("Status: ")
    local str3 = ""
    task.spawn(function()
        while task.wait(1) do
            local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") and "✅" or "❌"
            if status ~= str3 then v6:SetText("Status: " .. status); str3 = status end
        end
    end)
    local v7 = tbl.Info:AddLeftGroupbox("Frozen Dimension"):AddLabel("Status: ")
    local str4 = ""
    spawn(function()
        while wait(1) do
            local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") and "✅" or "❌"
            if status ~= str4 then v7:SetText("Status: " .. status); str4 = status end
        end
    end)
    local v8 = tbl.Info:AddLeftGroupbox("Rip Indra"):AddLabel("Status: ")
    local str5 = ""
    spawn(function()
        while wait(1) do
            local rip = game:GetService("ReplicatedStorage"):FindFirstChild("rip_indra True Form")
            local status = (rip or game:GetService("Workspace").Enemies:FindFirstChild("rip_indra")) and "✅" or "❌"
            if status ~= str5 then v8:SetText("Status: " .. status); str5 = status end
        end
    end)
    local v9 = tbl.Info:AddLeftGroupbox("Dough King"):AddLabel("Status: ")
    local str6 = ""
    spawn(function()
        while wait(1) do
            local dough = game:GetService("ReplicatedStorage"):FindFirstChild("Dough King")
            local status = (dough or game:GetService("Workspace").Enemies:FindFirstChild("Dough King")) and "✅" or "❌"
            if status ~= str6 then v9:SetText("Status: " .. status); str6 = status end
        end
    end)
    local v10 = tbl.Info:AddLeftGroupbox("Full Moon"):AddLabel("")
    task.spawn(function()
        while task.wait(1) do
            local sky = game:GetService("Lighting"):FindFirstChildOfClass("Sky") or game:GetService("Lighting"):FindFirstChild("Sky")
            local moon = sky and sky.MoonTextureId or ""
            local str7 = "Moon: 0/5"
            if moon == "http://www.roblox.com/asset/?id=9709149431" then str7 = "Moon: 5/5 (Full Moon) ✅"
            elseif moon == "http://www.roblox.com/asset/?id=9709149052" then str7 = "Moon: 4/5"
            elseif moon == "http://www.roblox.com/asset/?id=9709143733" then str7 = "Moon: 3/5"
            elseif moon == "http://www.roblox.com/asset/?id=9709150401" then str7 = "Moon: 2/5"
            elseif moon == "http://www.roblox.com/asset/?id=9709149680" then str7 = "Moon: 1/5" end
            v10:SetText(str7)
        end
    end)
    local v11 = tbl.Info:AddLeftGroupbox("Legendary Sword"):AddLabel("Status: ")
    spawn(function()
        while wait(5) do
            pcall(function()
                local tbl2 = {}
                for i, v12 in ipairs({"Shizu", "Saishi", "Oroshi"}) do if GetWP(v12) then table.insert(tbl2, v12 .. " ✅") end end
                v11:SetText(#tbl2 > 0 and table.concat(tbl2, ", ") or "Not Found")
            end)
        end
    end)
    local v12 = tbl.Info:AddLeftGroupbox("Cake Prince Status"):AddLabel("")
    spawn(function()
        while wait(1) do
            local ok, result = pcall(function() return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CakePrinceSpawner") end)
            local str7 = "Cake Prince: ✅"
            if ok and type(result) == "string" and string.len(result) >= 86 then str7 = "Killed: " .. string.sub(result, 39, 41) end
            v12:SetText(str7)
        end
    end)
    local v13 = tbl.Info:AddLeftGroupbox("Bone"):AddLabel("")
    spawn(function()
        while wait(1) do
            pcall(function() v13:SetText("You Have: " .. tostring(game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")) .. " Bones") end)
        end
    end)
    
    local rfSubmarineWorkerSpeak = replicated.Modules.Net["RF/SubmarineWorkerSpeak"]
    local v14 = tbl.Main:AddLeftGroupbox("Select Weapon")
    GRP_Main_Select_Weapon = v14
    WeaponDropdown = GRP_Main_Select_Weapon:AddDropdown("Select_Weapon", {
        Text = "Select Weapon", Values = {"Melee", "Sword", "Blox Fruit", "Gun"}, Default = "Melee", Callback = function(c) _G.ChooseWP = c end,
    })
    local Farming = tbl.Main:AddLeftGroupbox("Farming")
    GRP_Main_Farming = Farming
    FarmLevel = GRP_Main_Farming:AddToggle("Auto_Farm_Level", { Text = "Auto Farm Level", Default = false, Callback = function(l) _G.Level = l end })
    ClosetMons = GRP_Main_Farming:AddToggle("Auto_Farm_Nearest", { Text = "Auto Farm Nearest", Default = false, Callback = function(a) _G.AutoFarmNear = a end })
    FactoryRaids = GRP_Main_Farming:AddToggle("Auto_Factory_Raid", { Text = "Auto Factory Raid", Default = false, Callback = function(a) _G.AutoFactory = a end })
    CastleRaids = GRP_Main_Farming:AddToggle("Auto_Pirate_Raid", { Text = "Auto Pirate Raid", Default = false, Callback = function(a) _G.AutoRaidCastle = a end })
    Ecto = GRP_Main_Farming:AddToggle("Auto_Farm_Ectoplasm", { Text = "Auto Farm Ectoplasm", Default = false, Callback = function(a) _G.AutoEctoplasm = a end })
    
    local Chest = tbl.Main:AddLeftGroupbox("Chest")
    GRP_Main_Chest = Chest
    ChestTW = GRP_Main_Chest:AddToggle("Auto_Farm_Chest", { Text = "Auto Farm Chest", Default = false, Callback = function(a) _G.AutoFarmChest = a end })
    ChestBP = GRP_Main_Chest:AddToggle("Auto_Chest_Bypass", {
        Text = "Auto Chest Bypass", Default = false, Callback = function(autoChestBP)
            _G.AutoChestBP = autoChestBP
            if autoChestBP then
                local lp = game:GetService("Players").LocalPlayer
                local flag, tbl2, flag2 = false, {}, true
                local function fn()
                    if not lp.Character then lp.CharacterAdded:Wait() end
                    lp.Character:WaitForChild("HumanoidRootPart")
                    return lp.Character
                end
                local function fn2()
                    if flag2 then
                        flag2 = false
                        for k, d in pairs(game:GetDescendants()) do if d.Name:find("Chest") and d.ClassName == "Part" then table.insert(tbl2, d) end end
                    end
                    local tbl3 = {}
                    for k, v15 in pairs(tbl2) do if v15:FindFirstChild("TouchInterest") then table.insert(tbl3, v15) end end
                    local lt = fn().LowerTorso
                    table.sort(tbl3, function(a, b) return (lt.Position - a.Position).Magnitude < (lt.Position - b.Position).Magnitude end)
                    return tbl3
                end
                local function fn3()
                    if flag then return end
                    flag = true
                    task.spawn(function()
                        while _G.AutoChestBP and lp.Character and lp.Character.Parent do
                            local v15 = fn2()
                            if #v15 > 0 then fn().HumanoidRootPart.CFrame = v15[1].CFrame end
                            task.wait(0.1)
                        end
                        flag = false
                    end)
                end
                lp.CharacterAdded:Connect(function() fn(); task.wait(0.5); if _G.AutoChestBP then fn3() end end)
                fn3()
            end
        end,
    })
    StopI = GRP_Main_Chest:AddToggle("Stop_Items", { Text = "Stop Farm for FOD & Chalice", Default = true, Callback = function(a) _G.StopWhenChalice = a end })
    
    local Berry_ = tbl.Main:AddLeftGroupbox("Berry")
    GRP_Main_Collect_Berry = Berry_
    Berry = GRP_Main_Collect_Berry:AddToggle("Auto_Farm_Berry", { Text = "Auto Farm Berry", Default = false, Callback = function(a) _G.AutoBerry = a end })
    BerryH = GRP_Main_Collect_Berry:AddToggle("Auto_Farm_Berry_+_Hop", { Text = "Auto Farm Berry + Hop", Default = false, Callback = function(a) _G.AutoBerryH = a end })
    
    local v16 = tbl.Main:AddLeftGroupbox("Farm Mob")
    GRP_Main_Farm_Mob = v16
    local v17 = (function()
        if Core and Core.GetMobs then return Core.GetMobs() end
        if getgenv().GetMobs then return getgenv().GetMobs() end
        local tbl2 = {}
        local island = getgenv().IslandData or IslandData or (Core and Core.Island)
        if not island then
            local w1 = World1; local w2 = World2; local w3 = World3
            island = (w1 and (getgenv().Sea1_Islands or Sea1_Islands)) or (w2 and (getgenv().Sea2_Islands or Sea2_Islands)) or (w3 and (getgenv().Sea3_Islands or Sea3_Islands))
        end
        if island then
            for k, v in pairs(island) do
                if v.Mobs then for i, mob in ipairs(v.Mobs) do if not table.find(tbl2, mob) then table.insert(tbl2, mob) end end end
            end
            table.sort(tbl2)
        end
        return tbl2
    end)()
    local tbl2 = #v17 == 0 and {"Bandit"} or v17
    GRP_Main_Farm_Mob:AddDropdown("Select_Mob", { Text = "Select Mob", Values = tbl2, Default = 1, Callback = function(a) getgenv().SelectMob = a end })
    GRP_Main_Farm_Mob:AddToggle("Auto_Kill_Mob", { Text = "Auto Farm Mob", Default = false, Callback = function(a) _G.AutoKillMob = a end })
    
    local v18 = tbl.Main:AddLeftGroupbox("Farm Island")
    GRP_Main_Farm_All_Island = v18
    local v19 = (function()
        local tbl3 = {}
        local island = getgenv().IslandData or IslandData or (Core and Core.Island)
        if not island then
            local w1 = World1; local w2 = World2; local w3 = World3
            island = (w1 and (getgenv().Sea1_Islands or Sea1_Islands)) or (w2 and (getgenv().Sea2_Islands or Sea2_Islands)) or (w3 and (getgenv().Sea3_Islands or Sea3_Islands))
        end
        if island then for k in pairs(island) do table.insert(tbl3, k) end; table.sort(tbl3) end
        return tbl3
    end)()
    local tbl3 = #v19 == 0 and {"Pirates"} or v19
    GRP_Main_Farm_All_Island:AddDropdown("Select_Island", { Text = "Select Island", Values = tbl3, Default = 1, Callback = function(a) _G.SelectIsland = a end })
    GRP_Main_Farm_All_Island:AddToggle("Auto_Farm_All_Island", { Text = "Auto Farm Island", Default = false, Callback = function(a) _G.AutoFarmIsland = a end })
    
    local v20 = tbl.Main:AddLeftGroupbox("Elite Hunter")
    GRP_Main_Farm_Elite_Hunter = v20
    local v21 = GRP_Main_Farm_Elite_Hunter:AddLabel("Elite Spawn: Status: ")
    spawn(function()
        local str7 = ""
        while wait(1) do
            local diablo = game:GetService("ReplicatedStorage"):FindFirstChild("Diablo")
            local str8 = (diablo or game:GetService("ReplicatedStorage"):FindFirstChild("Deandre") or game:GetService("ReplicatedStorage"):FindFirstChild("Urban") or game:GetService("Workspace").Enemies:FindFirstChild("Diablo") or game:GetService("Workspace").Enemies:FindFirstChild("Deandre") or game:GetService("Workspace").Enemies:FindFirstChild("Urban")) and "✅" or "❌"
            local ok, res = pcall(function() return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EliteHunter", "Progress") end)
            if str8 ~= str7 then v21:SetText("Elite Spawn: Status: " .. str8 .. " (" .. (res or 0) .. ")"); str7 = str8 end
        end
    end)
    EliteQ = GRP_Main_Farm_Elite_Hunter:AddToggle("Auto_Farm_Elite", { Text = "Auto Farm Elite Hunter", Default = false, Callback = function(a) _G.FarmEliteHunt = a end })
    EliteH = GRP_Main_Farm_Elite_Hunter:AddToggle("Auto_Farm_Elite_+_Hop", { Text = "Auto Farm Elite Hunter + Hop", Default = false, Callback = function(a) _G.FarmEliteHuntH = a end })
    
    local v23 = tbl.Main:AddLeftGroupbox("Rip Indra")
    GRP_Main_Farm_Rip_Indra = v23
    GRP_Main_Farm_Rip_Indra:AddToggle("Auto_Attack_Rip_Indra", { Text = "Auto Farm Rip Indra", Default = false, Callback = function(a) _G.AttackRipIndra = a end })
    GRP_Main_Farm_Rip_Indra:AddToggle("Auto_Unlocked_Haki", { Text = "Auto Unlocked Haki", Default = false, Callback = function(a) _G.AutoUnHaki = a end })
    
    local v24 = tbl.Main:AddLeftGroupbox("Cake Prince")
    GRP_Main_Farming_Cake = v24
    local v25 = GRP_Main_Farming_Cake:AddLabel("")
    spawn(function()
        while wait(0.2) do
            pcall(function()
                local v26 = string.match(replicated.Remotes.CommF_:InvokeServer("CakePrinceSpawner"), "%d+")
                if v26 then v25:SetText("Killed : " .. (500 - tonumber(v26))) end
            end)
        end
    end)
    Cake = GRP_Main_Farming_Cake:AddToggle("Auto_Farm_Cake_Prince", { Text = "Auto Farm Cake Prince", Default = false, Callback = function(a) _G.Auto_Cake_Prince = a end })
    CakeQ = GRP_Main_Farming_Cake:AddToggle("Accept_Quests", { Text = "Accept Quests", Default = false, Callback = function(a) _G.AcceptQuestBoss = a end })
    CakeSM = GRP_Main_Farming_Cake:AddToggle("Auto_Summon_Cake_Prince", { Text = "Auto Summon Cake Prince", Default = false, Callback = function(a) _G.AutoSpawnCP = a end })
    GRP_Main_Farming_Cake:AddToggle("Auto_Farm_Dough_King", { Text = "Auto Farm Dough King", Default = false, Callback = function(a) _G.AutoAttackDoughKing = a end })
    GRP_Main_Farming_Cake:AddToggle("Auto_Dough_King_[Fully]", { Text = "Auto Farm Dough King Fully", Default = false, Callback = function(a) _G.AutoDoughKing = a end })
    GRP_Main_Farming_Cake:AddToggle("Auto_Farm_Dough_King_+_Hop", { Text = "Auto Farm Dough King + Hop", Default = false, Callback = function(a) _G.AutoHop_Dough = a end })
    
    local Bone = tbl.Main:AddLeftGroupbox("Bone")
    GRP_Main_Farming_Bone = Bone
    local v26 = GRP_Main_Farming_Bone:AddLabel("")
    spawn(function()
        while wait(1) do
            local res = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check") or 0
            v26:SetText("You Have: " .. tostring(res) .. " Bones")
            v13:SetText("You Have: " .. tostring(res) .. " Bones")
        end
    end)
    GRP_Main_Farming_Bone:AddToggle("Auto_Farm_Bone", { Text = "Auto Farm Bone", Default = false, Callback = function(a) _G.AutoFarm_Bone = a end })
    BoneQ = GRP_Main_Farming_Bone:AddToggle("Accept_Quests", { Text = "Accept Quests", Default = false, Callback = function(a) _G.Auto_Quest_Bone = a end })
    RanBone = GRP_Main_Farming_Bone:AddToggle("Auto_Random_Bones", { Text = "Auto Random Bones", Default = false, Callback = function(a) _G.RandomBone = a end })
    GRP_Main_Farming_Bone:AddToggle("Auto_Soul_Reaper", { Text = "Auto Soul Reaper", Default = false, Callback = function(a) _G.SoulReaper = a end })
    Lucky = GRP_Main_Farming_Bone:AddToggle("Auto_Try_Luck_Gravestone", { Text = "Auto Try Luck Gravestone", Default = false, Callback = function(a) _G.LuckBone = a end })
    Pray = GRP_Main_Farming_Bone:AddToggle("Auto_Pray_Gravestone", { Text = "Auto Pray Gravestone", Default = false, Callback = function(a) _G.AutoPrayBone = a end })
    
    local v27 = tbl.Main:AddLeftGroupbox("Tyrant of the Skies")
    GRP_Main_Tyrant_of_the_Skies = v27
    local v28 = GRP_Main_Tyrant_of_the_Skies:AddLabel("Status : ")
    local str7 = ""
    spawn(function()
        while wait(1) do
            local tots = game:GetService("ReplicatedStorage"):FindFirstChild("Tyrant of the Skies")
            local status = (tots or game:GetService("Workspace").Enemies:FindFirstChild("Tyrant of the Skies")) and "✅" or "❌"
            if status ~= str7 then v28:SetText("Status : " .. status); str7 = status end
        end
    end)
    local v29 = GRP_Main_Tyrant_of_the_Skies:AddLabel("Destroyed Cannons : 0/3")
    spawn(function()
        while wait(1) do
            pcall(function()
                local n = 0
                if Brazier1 then n = 1 end; if Brazier2 then n = n + 1 end; if Brazier3 then n = n + 1 end
                v29:SetText("Destroyed Cannons : " .. n .. "/3")
            end)
        end
    end)
    FarmTyrant = GRP_Main_Tyrant_of_the_Skies:AddToggle("Auto_Farm_Boss_TOTS", { Text = "Auto Farm Tyrant of the Skies", Default = false, Callback = function(a) _G.BossTots = a end })
    FarmPhaBinh = GRP_Main_Tyrant_of_the_Skies:AddToggle("Auto_Summon_Boss", { Text = "Auto Summon Tyrant of the Skies", Default = false, Callback = function(a) _G.PhaBinh = a end })
    
    local v30 = tbl.Main:AddLeftGroupbox("Farm Material")
    GRP_Main_Farm_Material = v30
    SelectMaterialDropdown = GRP_Main_Farm_Material:AddDropdown("Select_Material", {
        Text = "Select Material", Values = MaterialList, Default = 1, Callback = function(a) SelectMaterial = a; if MaterialMon then MaterialMon() end end
    })
    Toggle = GRP_Main_Farm_Material:AddToggle("Auto_Farm_Materials", { Text = "Auto Farm Materials", Default = false, Callback = function(a) _G.AutoMaterial = a end })
    
    local v31 = tbl.Main:AddLeftGroupbox("Farm Boss")
    GRP_Main_Farm_Boss = v31
    SelectBossDropdown = GRP_Main_Farm_Boss:AddDropdown("Select_Boss", { Text = "Select Boss", Values = BossList, Default = 1, Callback = function(a) _G.FindBoss = a end })
    FarmBoss = GRP_Main_Farm_Boss:AddToggle("Auto_Farm_Boss", { Text = "Auto Farm Boss", Default = false, Callback = function(a) _G.AutoFarmBoss = a end })
    BossQ = GRP_Main_Farm_Boss:AddToggle("Accept_Quests", { Text = "Accept Quests", Default = true, Callback = function(a) _G.AcceptQuestBoss = a end })
    FarmAllBoss = GRP_Main_Farm_Boss:AddToggle("Auto_Farm_All_Boss", { Text = "Auto Farm All Boss", Default = false, Callback = function(a) _G.AutoFarmBossAll = a end })
    
    local Mastery = tbl.Main:AddLeftGroupbox("Mastery")
    _G.SelectIslandMastery = "Cake"; getgenv().SelectIslandMastery = "Cake"
    Mastery:AddDropdown("Choose_Location_Mastery", { Text = "Choose Location", Values = {"Cake", "Bone", "Selected Mob"}, Default = 1, Callback = function(a) _G.SelectIslandMastery = a; getgenv().SelectIslandMastery = a end })
    MasterySlider = Mastery:AddSlider("Health_Percentage", { Text = "Health Percentage", Min = 10, Max = 100, Default = 70, Rounding = 0, Callback = function(a) _G.MasteryHealthPct = a; HealthM = a end })
    if not _G.SelectedMasterySkills then _G.SelectedMasterySkills = {Z=true, X=true, C=true, V=true, F=true} end
    Mastery:AddDropdown("Select_Skill_Mastery", {
        Text = "Select Skill Mastery", Values = {"Z", "X", "C", "V", "F"}, Multi = true,
        Callback = function(a, b) if type(a) == "string" then _G.SelectedMasterySkills[a] = b elseif type(a) == "table" then _G.SelectedMasterySkills = a end end,
    })
    Mastery:AddToggle("Auto_Mastery_Fruits", { Text = "Auto Mastery Fruits", Default = false, Callback = function(a) _G.FarmMastery_Dev = a; _G.Auto_Fruit_Mastery = a end })
    Mastery:AddToggle("Auto_Mastery_Gun", { Text = "Auto Mastery Gun", Default = false, Callback = function(a) _G.FarmMastery_G = a; _G.Auto_Gun_Mastery = a end })
    Mastery:AddToggle("Auto_Mastery_All_Sword", { Text = "Auto Mastery All Sword", Default = false, Callback = function(a) _G.FarmMastery_S = a; _G.Auto_Mastery_All_Sword = a end })
    
    local v35 = tbl.Settings:AddLeftGroupbox("Settings / Configure")
    GRP_Settings_Settings_Configure = v35
    Initialize = GRP_Settings_Settings_Configure:AddToggle("Fast_Attack", { Text = "Fast Attack", Default = true, Callback = function(a) _G.Seriality = a end })
    Bringmob = GRP_Settings_Settings_Configure:AddToggle("Bring_Mobs", { Text = "Bring Mobs", Default = true, Callback = function(a) _B = a end })
    GRP_Settings_Settings_Configure:AddToggle("Auto_Hop_Server_with_time", { Text = "Auto Hop Server with time", Default = false, Callback = function(a) _G.AutoHopServer = a; if not a then _G.HopTimer = nil end end })
    GRP_Settings_Settings_Configure:AddSlider("Hop_Delay", { Text = "Hop Delay (Minutes)", Min = 5, Max = 120, Default = 30, Rounding = 0, Callback = function(a) _G.HopDelay = a * 60 end })
    GRP_Settings_Settings_Configure:AddToggle("Auto_Set_Spawn_Point", { Text = "Auto Set Spawn Point", Default = false, Callback = function(s) getgenv().Set = s; if s then pcall(function() game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetSpawnPoint") end) end end })
    BusuAura = GRP_Settings_Settings_Configure:AddToggle("Auto_Turn_on_Buso", { Text = "Auto Turn on Buso", Default = true, Callback = function(a) Boud = a end })
    GRP_Settings_Settings_Configure:AddToggle("Auto_Haki_Observation", { Text = "Auto Haki Observation", Default = false, Callback = function(a) getgenv().Observation = a end })
    RaceV3Aura = GRP_Settings_Settings_Configure:AddToggle("AutoTurnonRaceV3", { Text = "Auto Turn on Race V3", Default = false, Callback = function(a) _G.RaceClickAutov3 = a end })
    RaceV4Aura = GRP_Settings_Settings_Configure:AddToggle("Auto_Turn_on_Race_V4", { Text = "Auto Turn on Race V4", Default = false, Callback = function(a) _G.RaceClickAutov4 = a end })
    RandomAround = GRP_Settings_Settings_Configure:AddToggle("Auto_Turn_on_Spin__xyz", { Text = "Auto Turn on Spin xyz", Default = false, Callback = function(a) RandomCFrame = a end })
    SafeModes = GRP_Settings_Settings_Configure:AddToggle("Safe_Mode", { Text = "Safe Mode", Default = false, Callback = function(a) _G.Safemode = a end })
    DisableHitVFX = GRP_Settings_Settings_Configure:AddToggle("Remove_Hit_VFX", { Text = "Remove Hit VFX", Default = false, Callback = function(a) _G.DestroyHit = a end })
    RmvVFX = GRP_Settings_Settings_Configure:AddToggle("Remove_Death_&_Respawned_VFX", { Text = "Remove Death & Respawned VFX", Default = false, Callback = function(a) RDeath = a end })
    DisblesNotify = GRP_Settings_Settings_Configure:AddToggle("Disable_Notify", { Text = "Disable Notify", Default = false, Callback = function(a) RemoveDamage = a end })
    GRP_Settings_Settings_Configure:AddToggle("Anti_AFK", { Text = "Anti AFK", Default = true, Callback = function(a) if a then local vu = game:GetService("VirtualUser"); repeat wait() until game:IsLoaded(); game:GetService("Players").LocalPlayer.Idled:Connect(function() vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame); wait(1); vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame) end) end end })
    GRP_Settings_Settings_Configure:AddToggle("Auto_Anti_-_Admin_Join_Server", { Text = "Auto Anti - Admin Join Server", Default = true, Callback = function(a) getgenv().HopServerAdmin = a end })
    GRP_Settings_Settings_Configure:AddToggle("No_Clip", { Text = "No Clip", Default = false, Callback = function(a) getgenv().NoClip = a end })
    
    local Fishing = tbl.Fish:AddLeftGroupbox("Fishing")
    GRP_Fish_Fishing = Fishing
    GRP_Fish_Fishing:AddDropdown("Select_Fishing_Rod", { Text = "Select Fishing Rod", Values = {"Fishing Rod", "Gold Rod", "Shark Rod", "Shell Rod", "Treasure Rod"}, Default = "Fishing Rod", Callback = function(a) _G.SelectedRod = a end })
    BaitDropdown = GRP_Fish_Fishing:AddDropdown("Select_Bait", { Text = "Select Bait", Values = {"Basic Bait", "Kelp Bait", "Good Bait", "Abyssal Bait", "Frozen Bait", "Epic Bait", "Carnivore Bait"}, Default = "Basic Bait", Callback = function(a) _G.SelectedBait = a; if _G.AutoBuyBait then pcall(function() Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {}) end) end end })
    BuyBaitToggle = GRP_Fish_Fishing:AddToggle("Auto_Buy_Bait", { Text = "Auto Buy Bait", Default = false, Callback = function(a) _G.AutoBuyBait = a; if a then pcall(function() Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {}) end) end end })
    FishingToggle = GRP_Fish_Fishing:AddToggle("Auto_Fishing", { Text = "Auto Fishing", Default = false, Callback = function(a) _G.AutoFishing = a end })
    SellFishToggle = GRP_Fish_Fishing:AddToggle("Auto_Sell_Fish", { Text = "Auto Sell Fish", Default = false, Callback = function(a) _G.AutoSellFish = a; if a then pcall(function() Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "SellFish") end) end end })
    FishingQ = GRP_Fish_Fishing:AddToggle("Auto_Quest_Fishing", { Text = "Auto Quest Fishing", Default = false, Callback = function(a) _G.AutoFishingQuest = a end })
    QuestToggle = GRP_Fish_Fishing:AddToggle("Auto_Complete_Quest", { Text = "Auto Complete Quest", Default = false, Callback = function(a) _G.AutoQuestComplete = a; if a then pcall(function() Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "FinishQuest") end) end end })
    SpamSkillZ = GRP_Fish_Fishing:AddToggle("Auto_Spam_Skill_Z", { Text = "Auto Spam Skill Z", Default = false, Callback = function(a) _G.AutoSkillZ = a end })
    
    local v37 = tbl.Quests:AddLeftGroupbox("Auto Sea")
    GRP_Quests_Auto_Quest_Sea_2 = v37
    TravelDress = GRP_Quests_Auto_Quest_Sea_2:AddToggle("Auto_Quest_Sea_2", { Text = "Auto Quest Sea 2", Default = false, Callback = function(a) _G.TravelDres = a end })
    Zou = GRP_Quests_Auto_Quest_Sea_2:AddToggle("Auto_Quest_Sea_3", { Text = "Auto Quest Sea 3", Default = false, Callback = function(a) _G.AutoZou = a end })
    local v38 = tbl.Quests:AddLeftGroupbox("Tushita + Yama")
    GRP_Quests_Tushita_Yama = v38
    Q = GRP_Quests_Tushita_Yama:AddToggle("Auto_Tushita_Sword", { Text = "Auto Tushita Sword", Default = false, Callback = function(a) _G.Auto_Tushita = a end })
    Q = GRP_Quests_Tushita_Yama:AddToggle("Auto_Yama_Sword", { Text = "Auto Yama Sword", Default = false, Callback = function(a) _G.Auto_Yama = a end })
    
    local v39 = tbl.Quests:AddLeftGroupbox("Skull Guitar")
    GRP_Quests_Skull_Guitars_Misc = v39
    local v40 = GRP_Quests_Skull_Guitars_Misc:AddLabel("Skull Guitar Quests")
    spawn(function()
        while wait(0.2) do
            pcall(function()
                if Quest1 then v40:SetText("Quest Number : Quest1")
                elseif Quest2 then v40:SetText("Quest Number : Quest2")
                elseif Quest3 then v40:SetText("Quest Number : Quest3")
                elseif Quest4 then v40:SetText("Quest Number : Quest4")
                elseif GetWP and GetWP("Skull Guitar") then v40:SetText("Quest Number : Collect!!")
                else v40:SetText("Quest Number : No Quest!!") end
            end)
        end
    end)
    GRP_Quests_Skull_Guitars_Misc:AddToggle("Auto_Skull_Guitar", { Text = "Auto Skull Guitar", Default = false, Callback = function(a) _G.Auto_Soul_Guitar = a end })
    GRP_Quests_Skull_Guitars_Misc:AddToggle("Auto_Farm_Material_Skull_Guitar", { Text = "Auto Farm Material Skull Guitar", Default = false, Callback = function(a) _G.AutoMatSoul = a end })
    
    local v41 = tbl.Quests:AddLeftGroupbox("Cursed Dual Katana")
    GRP_Quests_Cursed_Dual_Katana = v41
    local v42 = GRP_Quests_Cursed_Dual_Katana:AddLabel("Number Cursed dual katana quests")
    spawn(function()
        while wait(0.2) do
            if QuestYama_1 then v42:SetText("Quest Numbers : yama quest 1")
            elseif QuestYama_2 then v42:SetText("Quest Numbers : yama quest 2")
            elseif QuestYama_3 then v42:SetText("Quest Numbers : yama quest 3")
            elseif QuestTushita_1 then v42:SetText("Quest Numbers : tushita quest 1")
            elseif QuestTushita_2 then v42:SetText("Quest Numbers : tushita quest 2")
            elseif GetWP and GetWP("Cursed Dual Katana") then v42:SetText("Quest Numbers : CDK done!!") end
        end
    end)
    Q = GRP_Quests_Cursed_Dual_Katana:AddToggle("Auto_Get_CDK_[_Last_Quest_]", { Text = "Auto Get CDK Last Quest", Default = false, Callback = function(a) _G.CDK = a end })
    Q = GRP_Quests_Cursed_Dual_Katana:AddToggle("Auto_Yama_CDK", { Text = "Auto Yama CDK", Default = false, Callback = function(a) _G.CDK_YM = a end })
    Q = GRP_Quests_Cursed_Dual_Katana:AddToggle("Auto_Tushita_CDK", { Text = "Auto Tushita CDK", Default = false, Callback = function(a) _G.CDK_TS = a end })
    
    local v44 = tbl.Quests:AddLeftGroupbox("True Triple Katana")
    GRP_Quests_True_Triple_Katana_Sword = v44
    GRP_Quests_True_Triple_Katana_Sword:AddButton({ Text = "Buy Legendary Sword", Func = function() replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "1"); replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2"); replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "3") end })
    GRP_Quests_True_Triple_Katana_Sword:AddButton({ Text = "Buy True Triple Katana Sword", Func = function() replicated.Remotes.CommF_:InvokeServer("MysteriousMan", "2") end })
    GRP_Quests_True_Triple_Katana_Sword:AddToggle("Tween_to_Legendary_Sword_Dealer", { Text = "Tween to Legendary Sword Dealer", Default = false, Callback = function(a) _G.Tp_LgS = a end })
    
    local Rengoku = tbl.Quests:AddLeftGroupbox("Rengoku")
    GRP_Quests_Rengoku_Sword = Rengoku
    Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Rengoku_Sword", { Text = "Auto Rengoku Sword", Default = false, Callback = function(a) _G.IceBossRen = a end })
    Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Key_Rengoku", { Text = "Auto Key Rengoku", Default = false, Callback = function(a) _G.KeysRen = a end })
    
    local Sword = tbl.Quests:AddLeftGroupbox("Sword")
    GRP_Quests_Pole_God_Enal_s = Sword
    Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Pole_V1", { Text = "Auto Pole V1", Default = false, Callback = function(a) _G.AutoPole = a end })
    Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Pole_V2_[Beta]", { Text = "Auto Pole V2", Default = false, Callback = function(a) _G.AutoPoleV2 = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Saw_Sword", { Text = "Auto Saw Sword", Default = false, Callback = function(a) _G.AutoSaw = a end })
    Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Saber_Sword", { Text = "Auto Saber Sword", Default = false, Callback = function(a) _G.AutoSaber = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Warden_Sword", { Text = "Auto Warden Sword", Default = false, Callback = function(a) _G.WardenBoss = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Long_Sword", { Text = "Auto Long Sword", Default = false, Callback = function(a) _G.LongsWord = a end })
    Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Canvendish_Sword", { Text = "Auto Canvendish Sword", Default = false, Callback = function(a) _G.Auto_Cavender = a end })
    Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Twin_Hooks", { Text = "Auto Twin Hooks", Default = false, Callback = function(a) _G.TwinHook = a end })
    Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Bigmom", { Text = "Auto Bigmom", Default = false, Callback = function(a) _G.AutoBigmom = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Midnight_Blade", { Text = "Auto Midnight Blade", Default = false, Callback = function(a) _G.AutoEcBoss = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Black_Spikey", { Text = "Auto Black Spikey", Default = false, Callback = function(a) _G.BlackSpikey = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Dragon_Trident", { Text = "Auto Dragon Trident", Default = false, Callback = function(a) _G.AutoTridentW2 = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Bisento_V2", { Text = "Auto Bisento V2", Default = false, Callback = function(a) _G.Greybeard = a end })
    GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Dark_Blade_V3", { Text = "Auto Dark Blade V3", Default = false, Callback = function(a) _G.DarkBladev3 = a end })
    
    local Accesspories = tbl.Quests:AddLeftGroupbox("Accesspories")
    GRP_Quests_Accesspories = Accesspories
    GRP_Quests_Accesspories:AddToggle("Auto_Usoap_Hat", { Text = "Auto Usoap's Hat", Default = false, Callback = function(a) _G.AutoGetUsoap = a end })
    GRP_Quests_Accesspories:AddToggle("Auto_Marine_Coat", { Text = "Auto Marine Coat", Default = false, Callback = function(a) _G.MarinesCoat = a end })
    GRP_Quests_Accesspories:AddToggle("Auto_Swan_Coat", { Text = "Auto Swan Coat", Default = false, Callback = function(a) _G.SwanCoat = a end })
    GRP_Quests_Accesspories:AddToggle("Auto_Swan_Glasses", { Text = "Auto Swan Glasses", Default = false, Callback = function(a) _G.Auto_SwanGG = a end })
    Q = GRP_Quests_Accesspories:AddToggle("Auto_Lei_Accessory", { Text = "Auto Lei Accessory", Default = false, Callback = function(a) _G.AutoKilo = a end })
    
    local Gun = tbl.Quests:AddLeftGroupbox("Gun")
    GRP_Quests_Gun = Gun
    GRP_Quests_Gun:AddToggle("Auto_Serpent_Bow", { Text = "Auto Serpent Bow", Default = false, Callback = function(a) _G.AutoSerpentBow = a end })
    
    local Other = tbl.Quests:AddLeftGroupbox("Other")
    GRP_Quests_Other = Other
    GRP_Quests_Other:AddToggle("Auto_Cyborg", { Text = "Auto Cybrog", Default = false, Callback = function(a) _G.AutoColShad = a end })
    GRP_Quests_Other:AddToggle("Auto_Darkbeard", { Text = "Auto Darkbeard", Default = false, Callback = function(a) _G.Auto_Def_DarkCoat = a end })
    GRP_Quests_Other:AddToggle("Auto_Unlocked_Don_Swan", { Text = "Auto Unlocked DonSwan", Default = false, Callback = function(a) _G.Auto_DonAcces = a end })
    GRP_Quests_Other:AddToggle("Auto_Done_Bartilo_Quest", { Text = "Auto Done Bartilo Quest", Default = false, Callback = function(a) _G.Bartilo_Quest = a end })
    GRP_Quests_Other:AddToggle("Auto_Done_Citizen_Quest", { Text = "Auto Done Citizen Quest", Default = false, Callback = function(a) _G.CitizenQuest = a end })
    GRP_Quests_Other:AddToggle("Auto_Training_Dummy", { Text = "Auto Training Dummy", Default = false, Callback = function(a) _G.DummyMan = a end })
    
    local v46 = tbl.Quests:AddLeftGroupbox("Haki Color")
    GRP_Quests_Buso_Aura_Colours = v46
    GRP_Quests_Buso_Aura_Colours:AddButton({ Text = "Buy Buso Colors", Func = function() replicated.Remotes.CommF_:InvokeServer("ColorsDealer", "2") end })
    Q = GRP_Quests_Buso_Aura_Colours:AddToggle("Auto_Rainbow_Colors", { Text = "Auto Rainbow Haki", Default = false, Callback = function(a) _G.Auto_Rainbow_Haki = a end })
    Q = GRP_Quests_Buso_Aura_Colours:AddToggle("Accept_Rainbow_Quest_Faster", { Text = "Accept Rainbow Haki Quest", Default = false, Callback = function(a) _G.GetQFast = a end })
    
    local Observation = tbl.Quests:AddLeftGroupbox("Observation")
    GRP_Quests_Instinct_Observation = Observation
    Q = GRP_Quests_Instinct_Observation:AddToggle("Auto_Farm_Observation", { Text = "Auto Farm Observation", Default = false, Callback = function(a) _G.obsFarm = a end })
    GRP_Quests_Instinct_Observation:AddToggle("Auto_Observation_V2", { Text = "Auto Observation V2", Default = false, Callback = function(a) _G.AutoKenVTWO = a end })
    
    local v47 = tbl.Quests:AddLeftGroupbox("Fighting Style")
    GRP_Quests_Fighting_Melee_Styles = v47
    SuperHuman = GRP_Quests_Fighting_Melee_Styles:AddToggle("Auto_Superhuman", { Text = "Auto Superhuman", Default = false, Callback = function(a) _G.Auto_SuperHuman = a end })
    DeathStep = GRP_Quests_Fighting_Melee_Styles:AddToggle("Auto_DeathStep", { Text = "Auto DeathStep", Default = false, Callback = function(a) _G.AutoDeathStep = a end })
    SharkManV2 = GRP_Quests_Fighting_Melee_Styles:AddToggle("Auto_Sharkman_Karate", { Text = "Auto Sharkman Karate", Default = false, Callback = function(a) _G.SharkmanV2 = a end })
    ElectricClaw = GRP_Quests_Fighting_Melee_Styles:AddToggle("Auto_ElectricClaw", { Text = "Auto ElectricClaw", Default = false, Callback = function(a) _G.ElectricClaw = a end })
    DragonTalon = GRP_Quests_Fighting_Melee_Styles:AddToggle("Auto_DragonTalon", { Text = "Auto DragonTalon", Default = false, Callback = function(a) _G.DragonTalon = a end })
    Godhuman = GRP_Quests_Fighting_Melee_Styles:AddToggle("Auto_Godhuman", { Text = "Auto Godhuman", Default = false, Callback = function(a) _G.Godhuman = a end })
    SanguineArt = GRP_Quests_Fighting_Melee_Styles:AddToggle("Auto_SanguineArt", { Text = "Auto SanguineArt", Default = false, Callback = function(a) _G.SanguineArt = a end })
    local v48 = tbl.SeaEvent:AddLeftGroupbox("Sea Event Setting")
    GRP_SeaEvent_Sea_Event_Setting_Sail = v48
    GRP_SeaEvent_Sea_Event_Setting_Sail:AddButton({ Text = "Remove Lighting Effect", Func = function() if game.Lighting:FindFirstChild("SeaTerrorCC") then game.Lighting.SeaTerrorCC:Destroy() end end })
    GRP_SeaEvent_Sea_Event_Setting_Sail:AddToggle("Ship_Speed_Modifier", { Text = "Ship Speed Modifier", Default = false, Callback = function(a) _G.BoatSpeedMod = a end })
    GRP_SeaEvent_Sea_Event_Setting_Sail:AddSlider("Ship_Speed", { Text = "Ship Speed", Min = 0, Max = 1000, Default = 300, Rounding = 0, Callback = function(a) _G.BoatSpeed = a end })
    GRP_SeaEvent_Sea_Event_Setting_Sail:AddToggle("Auto_Press_W", { Text = "Auto Press W", Default = false, Callback = function(a) _G.AutoPressW = a end })
    GRP_SeaEvent_Sea_Event_Setting_Sail:AddToggle("No_Clip_Ship", { Text = "No Clip Ship", Default = false, Callback = function(a) _G.NoClipBoat = a end })

    local v49 = tbl.SeaEvent:AddLeftGroupbox("Sea Event")
    GRP_SeaEvent_Choose_Sea_Event = v49
    if not _G.SelectedBoat then _G.SelectedBoat = ListSeaBoat and ListSeaBoat[1] or "Guardian" end
    if not _G.DangerSc then _G.DangerSc = ListSeaZone and ListSeaZone[1] or "Lv 1" end
    Q = GRP_SeaEvent_Choose_Sea_Event:AddDropdown("Select_Boats", { Text = "Select Boats", Values = ListSeaBoat or {"Guardian", "PirateGrandBrigade", "MarineGrandBrigade", "PirateBrigade", "MarineBrigade", "PirateSloop", "MarineSloop", "Beast Hunter"}, Default = 1, Callback = function(a) _G.SelectedBoat = a end })
    GRP_SeaEvent_Choose_Sea_Event:AddButton({ Text = "Buy Boats", Func = function() replicated.Remotes.CommF_:InvokeServer("BuyBoat", _G.SelectedBoat or "Guardian") end })
    Q = GRP_SeaEvent_Choose_Sea_Event:AddDropdown("Select_Sea_Level", { Text = "Select Sea Level", Values = ListSeaZone or {"Lv 1", "Lv 2", "Lv 3", "Lv 4", "Lv 5", "Lv 6", "Lv Infinite"}, Default = 1, Callback = function(a) _G.DangerSc = a end })
    Q = GRP_SeaEvent_Choose_Sea_Event:AddToggle("Auto_Sail_Boat", { Text = "Auto Sail Boat", Default = false, Callback = function(a) _G.SailBoats = a; _G.AutoSailBoat = a end })

    local v58 = tbl.SeaEvent:AddLeftGroupbox("Sea Event Entity")
    GRP_SeaEvent_Entity_Sea_Event = v58
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Shark", { Text = "Auto Shark", Default = false, Callback = function(a) _G.Shark = a; _G.AutoShark = a end })
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Piranha", { Text = "Auto Piranha", Default = false, Callback = function(a) _G.Piranha = a; _G.AutoPiranha = a end })
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Terror_Shark", { Text = "Auto Terror Shark", Default = false, Callback = function(a) _G.TerrorShark = a; _G.AutoTerrorShark = a end })
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Fish_Crew_Member", { Text = "Auto Fish Crew Member", Default = false, Callback = function(a) _G.MobCrew = a; _G.AutoFishCrew = a end })
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Haunted_Crew_Member", { Text = "Auto Haunted Crew Member", Default = false, Callback = function(a) _G.HCM = a; _G.AutoHauntedCrew = a end })
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Attack_PirateGrandBrigade", { Text = "Auto Attack PirateGrandBrigade", Default = false, Callback = function(a) _G.PGB = a; _G.AutoPirateBrigade = a end })
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Attack_Fish_Boat", { Text = "Auto Attack Fish Boat", Default = false, Callback = function(a) _G.FishBoat = a; _G.AutoFishBoat = a end })
    GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Attack_Sea_Beast", { Text = "Auto Attack Sea Beast", Default = false, Callback = function(a) _G.SeaBeast1 = a; _G.AutoSeaBeast = a end })

    local v59 = tbl.SeaEvent:AddLeftGroupbox("Sea Event Crafting")
    GRP_SeaEvent_Crafting_Items = v59
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft SharkTooth", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "SharkTooth") end })
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft TerrorJaw", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "TerrorJaw") end })
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft SharkAnchor", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "SharkAnchor") end })
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft LeviathanCrown", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LeviathanCrown") end })
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft LeviathanShield", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LeviathanShield") end })
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft LeviathanBoat", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LeviathanBoat") end })
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft LegendaryScroll", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LegendaryScroll") end })
    GRP_SeaEvent_Crafting_Items:AddButton({ Text = "Craft MythicalScroll", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "MythicalScroll") end })

    local v60 = tbl.SeaEvent:AddLeftGroupbox("Kitsune Event")
    GRP_SeaEvent_Kitsune_Island_Event = v60
    local v61 = GRP_SeaEvent_Kitsune_Island_Event:AddLabel("")
    spawn(function() while task.wait(1) do v61:SetText("Kitsune Island : " .. (game:GetService("Workspace").Map:FindFirstChild("KitsuneIsland") and "✅" or "❌")) end end)
    GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Find_Kitsune_Island", { Text = "Auto Find Kitsune Island", Default = false, Callback = function(a) _G.AutoFindKitsune = a end })
    GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Teleport_to_Shrine_Actived", { Text = "Auto Teleport to Shrine Actived", Default = false, Callback = function(a) _G.TeleportShrine = a end })
    GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Collect_Azure_Ember", { Text = "Auto Collect Azure Ember", Default = false, Callback = function(a) _G.CollectAzure = a end })
    GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Trade_Azure_Ember", { Text = "Auto Trade Azure Ember", Default = false, Callback = function(a) _G.TradeAzure = a end })
    GRP_SeaEvent_Kitsune_Island_Event:AddButton({ Text = "Trade Azure Ember", Func = function() replicated.Remotes.CommF_:InvokeServer("KitsuneStatue", "Trade") end })
    GRP_SeaEvent_Kitsune_Island_Event:AddButton({ Text = "Talk with kitsune statue", Func = function() replicated.Remotes.CommF_:InvokeServer("KitsuneStatue", "Talk") end })

    local v62 = tbl.SeaEvent:AddLeftGroupbox("Frozen Dimension")
    GRP_SeaEvent_Frozen_Dimension_Event = v62
    local v63 = GRP_SeaEvent_Frozen_Dimension_Event:AddLabel("")
    local v64 = GRP_SeaEvent_Frozen_Dimension_Event:AddLabel("")
    spawn(function() while task.wait(1) do v63:SetText("Frozen Dimension : " .. (game.Workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") and "✅" or "❌")) end end)
    spawn(function()
        while task.wait(1) do
            pcall(function() v64:SetText("Spy Progress: " .. tostring(replicated.Remotes.CommF_:InvokeServer("LeviathanProgress") or "None")) end)
        end
    end)
    GRP_SeaEvent_Frozen_Dimension_Event:AddButton({ Text = "Buy Spy", Func = function() replicated.Remotes.CommF_:InvokeServer("BuySpy") end })
    GRP_SeaEvent_Frozen_Dimension_Event:AddToggle("Auto_Teleport_Frozen_Dimension", { Text = "Auto Teleport Frozen Dimension", Default = false, Callback = function(a) _G.FrozenTP = a end })
    GRP_SeaEvent_Frozen_Dimension_Event:AddToggle("Auto_Drive_To_Hydra_Island", { Text = "Auto Drive To Hydra Island", Default = false, Callback = function(a) _G.DriveHydra = a end })
    GRP_SeaEvent_Frozen_Dimension_Event:AddToggle("Auto_Attack_Leviathan", { Text = "Auto Attack Leviathan", Default = false, Callback = function(a) _G.AttackLeviathan = a end })

    local Dojo = tbl.Prehistoric:AddLeftGroupbox("Dojo")
    GRP_Prehistoric_Dojo_Quest = Dojo
    GRP_Prehistoric_Dojo_Quest:AddButton({ Text = "Dojo Quest", Func = function() replicated.Remotes.CommF_:InvokeServer("DojoTrainer", "Talk") end })
    DojoQ = GRP_Prehistoric_Dojo_Quest:AddToggle("Auto_Dojo_Trainer", { Text = "Auto Dojo Trainer", Default = false, Callback = function(a) _G.DojoTrainer = a end })
    BlazeEM = GRP_Prehistoric_Dojo_Quest:AddToggle("Auto_Dragon_Hunter", { Text = "Auto Dragon Hunter", Default = false, Callback = function(a) _G.DragonHunter = a end })

    local v65 = tbl.Prehistoric:AddLeftGroupbox("Draco Trial")
    GRP_Prehistoric_Drago_Trial = v65
    Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Tween_To_Upgrade_Droco_Trial", { Text = "Tween To Upgrade Droco Trial", Default = false, Callback = function(a) _G.TweenDrago = a end })
    Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Drago_(V1)", { Text = "Auto Draco V1", Default = false, Callback = function(a) _G.DragoV1 = a end })
    fireflower = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Drago_(V2)", { Text = "Auto Draco V2", Default = false, Callback = function(a) _G.DragoV2 = a end })
    Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Drago_(V3)", { Text = "Auto Draco V3", Default = false, Callback = function(a) _G.DragoV3 = a end })
    Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Relic_Drago_Trial_[Beta]", { Text = "Auto Relic Draco Trial", Default = false, Callback = function(a) _G.RelicDrago = a end })
    Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Train_Drago_v4", { Text = "Auto Train Draco v4", Default = false, Callback = function(a) _G.TrainDrago = a end })
    dragoTpVolcano = GRP_Prehistoric_Drago_Trial:AddToggle("Tween_to_Drago_Trials", { Text = "Tween to Draco Trials", Default = false, Callback = function(a) _G.TweenVolcanoDrago = a end })
    bdrago = GRP_Prehistoric_Drago_Trial:AddToggle("Swap_Drago_Race", { Text = "Swap Draco Race", Default = false, Callback = function(a) _G.SwapDrago = a end })
    UpTalon = GRP_Prehistoric_Drago_Trial:AddToggle("Upgrade_Dragon_Talon_With_Uzoth", { Text = "Upgrade Dragon Talon With Uzoth", Default = false, Callback = function(a) _G.UzothTalon = a end })

    local v70 = tbl.Prehistoric:AddLeftGroupbox("Volcanic Crafting")
    GRP_Prehistoric_Volcanic_Crafting = v70
    GRP_Prehistoric_Volcanic_Crafting:AddButton({ Text = "Craft Dragonheart", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "Dragonheart") end })
    GRP_Prehistoric_Volcanic_Crafting:AddButton({ Text = "Craft Dragonstorm", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "Dragonstorm") end })
    GRP_Prehistoric_Volcanic_Crafting:AddButton({ Text = "Craft Dino Hood", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "DinoHood") end })
    GRP_Prehistoric_Volcanic_Crafting:AddButton({ Text = "Craft T-Rex Skull", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "TRexSkull") end })
end

local v = tbl.Prehistoric:AddLeftGroupbox("Prehistoric Island")
GRP_Prehistoric_Prehistoric_Island = v
local v2 = GRP_Prehistoric_Prehistoric_Island:AddLabel("")
spawn(function() while task.wait(1) do v2:SetText("Prehistoric Island : " .. (game.Workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") and "✅" or "❌")) end end)
GRP_Prehistoric_Prehistoric_Island:AddButton({ Text = "Craft Volcanic Magnet", Func = function() replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "VolcanicMagnet") end })
GRP_Prehistoric_Prehistoric_Island:AddToggle("Craft_Volcanic_Magnet", { Text = "Craft Volcanic Magnet", Default = false, Callback = function(a) _G.Prehis_Find = a end })
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Find_Prehistoric_Island", { Text = "Auto Find Prehistoric Island", Default = false, Callback = function(a) _G.AutoFindPrehistoric = a end })
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Start_Prehistoric_Event", { Text = "Auto Start Volcano Event", Default = false, Callback = function(a) _G.AutoStartPrehistoric = a end })
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Patch_Prehistoric_Event", { Text = "Auto Patch Volcano Event", Default = false, Callback = function(a) _G.AutoPatchPrehistoric = a end })
Kaura = GRP_Prehistoric_Prehistoric_Island:AddToggle("Kill_Aura", { Text = "Kill Aura", Default = false, Callback = function(a) _G.KillAuraPrehistoric = a end })
Vocan = GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Collect_Dino_Bones", { Text = "Auto Collect Dino Bones", Default = false, Callback = function(a) _G.AutoDinoBones = a end })
Vocan = GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Collect_Dragon_Eggs", { Text = "Auto Collect Dragon Eggs", Default = false, Callback = function(a) _G.AutoDragonEggs = a end })
Toggle = GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Reset_When_Complete_Volcano", { Text = "Auto Reset When Complete Volcano", Default = false, Callback = function(a) _G.ResetCompleteVolcano = a end })

local v3 = tbl.Race:AddLeftGroupbox("Mirage Island")
GRP_Race_Mystic_Island_Full_Moon = v3
local v4 = GRP_Race_Mystic_Island_Full_Moon:AddLabel("")
local v5 = GRP_Race_Mystic_Island_Full_Moon:AddLabel("")
task.spawn(function()
    while task.wait(1) do
        local sky = game:GetService("Lighting"):FindFirstChildOfClass("Sky") or game:GetService("Lighting"):FindFirstChild("Sky")
        local moon = sky and sky.MoonTextureId or ""
        local str = "Moon: 0/5"
        if moon == "http://www.roblox.com/asset/?id=9709149431" then str = "Moon: 5/5 (Full Moon) ✅"
        elseif moon == "http://www.roblox.com/asset/?id=9709149052" then str = "Moon: 4/5"
        elseif moon == "http://www.roblox.com/asset/?id=9709143733" then str = "Moon: 3/5"
        elseif moon == "http://www.roblox.com/asset/?id=9709150401" then str = "Moon: 2/5"
        elseif moon == "http://www.roblox.com/asset/?id=9709149680" then str = "Moon: 1/5" end
        v4:SetText(str)
    end
end)
spawn(function() while task.wait(1) do v5:SetText("Mirage Island : " .. (game.Workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") and "✅" or "❌")) end end)
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Find_Mirage_Island", { Text = "Auto Find Mirage Island", Default = false, Callback = function(a) _G.AutoFindMirage = a end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Esp_Mirage_Island", { Text = "Esp Mirage Island", Default = false, Callback = function(a) _G.EspMirage = a; if not a then local p = game.Workspace:FindFirstChild("Part_Mirage"); if p then p:Destroy() end end end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Tween_To_Mirage_Island", { Text = "Auto Tween To Mirage Island", Default = false, Callback = function(a) _G.TweenMirage = a end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Tween_To_Highest_Point", { Text = "Auto Tween To Highest Point", Default = false, Callback = function(a) _G.TweenHighest = a end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Collect_Gear", { Text = "Auto Collect Gear", Default = false, Callback = function(a) _G.AutoGear = a end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Change_Transparency_can_see", { Text = "Change Transparency can see", Default = false, Callback = function(a) _G.CanSee = a; if not a then local l = game:GetService("Lighting"); l.FogEnd = 1000; if l:FindFirstChild("Sky") then l.Sky.Parent = nil end end end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Tween_Advanced_Fruit_Dealer", { Text = "Auto Tween Advanced Fruit Dealer", Default = false, Callback = function(a) _G.TweenAdvDealer = a end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Collect_Mirage_Chest", { Text = "Auto Collect Mirage Chest", Default = false, Callback = function(a) _G.AutoMirageChest = a end })
GRP_Race_Mystic_Island_Full_Moon:AddButton({ Text = "Talk With Stone", Func = function() replicated.Remotes.CommF_:InvokeServer("MysticIslandTeleport") end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Look_At_Moon", { Text = "Auto Look At Moon", Default = false, Callback = function(a) _G.Auto_Mink = a end })
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Look_Moon_+_Auto_V3", { Text = "Look Moon + Auto V3", Default = false, Callback = function(a) _G.LookMoonV3 = a end })

local v6 = tbl.Race:AddLeftGroupbox("Races V2 And V3")
GRP_Race_Upgrade_Races_V2_And_V3 = v6
RaceMink = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_Mink", { Text = "Auto Upgrade Mink", Default = false, Callback = function(a) _G.UpMink = a end })
RaceHuman = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_Human", { Text = "Auto Upgrade Human", Default = false, Callback = function(a) _G.UpHuman = a end })
RaceSky = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_Angel", { Text = "Auto Upgrade Angel", Default = false, Callback = function(a) _G.UpAngel = a end })
RaceFish = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_FishMan", { Text = "Auto Upgrade FishMan", Default = false, Callback = function(a) _G.UpFish = a end })

local v7 = tbl.Race:AddLeftGroupbox("Trial Race V4")
GRP_Race_Trials_Quest_V4 = v7
local v8 = GRP_Race_Trials_Quest_V4:AddLabel("")
spawn(function() while task.wait(1) do local res = replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Check"); if res then v8:SetText("Current Tier: " .. tostring(res)) else v8:SetText("Current Tier: None") end end end)
PullLv = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Pull_Lever", { Text = "Auto Pull Lever", Default = false, Callback = function(a) _G.PullLever = a end })
Train = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Train_V4", { Text = "Auto Train V4", Default = false, Callback = function(a) _G.TrainV4 = a end })
GRP_Race_Trials_Quest_V4:AddButton({ Text = "Teleport to Temple of Time", Func = function() replicated.Remotes.CommF_:InvokeServer("TempleOfTimeTeleport") end })
GRP_Race_Trials_Quest_V4:AddButton({ Text = "Teleport to Ancient One", Func = function() _tp(CFrame.new(28282, 14890, 105)) end })
GRP_Race_Trials_Quest_V4:AddButton({ Text = "Teleport to Ancient Clock", Func = function() _tp(CFrame.new(28500, 14890, 105)) end })
Doors = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Teleport_to_Race_Doors", { Text = "Auto Teleport to Race Doors", Default = false, Callback = function(a) _G.TPDoor = a end })
Trials = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Complete_Trial_Race", { Text = "Auto Complete Trial Race", Default = false, Callback = function(a) _G.CompleteTrial = a end })
AutoKill = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Kill_Player_After_Trial", { Text = "Auto Kill Player After Trial", Default = false, Callback = function(a) _G.KillAfterTrial = a end })

local Stats = tbl.Esp:AddLeftGroupbox("Stats")
GRP_Esp_Stats_Upgrade = Stats
StatusSelect = GRP_Esp_Stats_Upgrade:AddSlider("Stats_Value", { Text = "Stats Value", Min = 0, Max = 1000, Default = 10, Rounding = 0, Callback = function(a) pSats = a end })
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Melee", { Text = "Auto Melee", Default = false, Callback = function(a) _G.Auto_Melee = a end })
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Swords", { Text = "Auto Swords", Default = false, Callback = function(a) _G.Auto_Sword = a end })
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Gun", { Text = "Auto Gun", Default = false, Callback = function(a) _G.Auto_Gun = a end })
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Blox_Fruit", { Text = "Auto Blox Fruit", Default = false, Callback = function(a) _G.Auto_DevilFruit = a end })
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Defense", { Text = "Auto Defense", Default = false, Callback = function(a) _G.Auto_Defense = a end })

local Esp = tbl.Esp:AddLeftGroupbox("Esp")
GRP_Esp_Esp = Esp
Number = Number or math.random(1, 1000000)
GRP_Esp_Esp:AddToggle("Esp_Berry", { Text = "Esp Berry", Default = false, Callback = function(a)
    BerryEsp = a
    if a then task.spawn(function() while BerryEsp do if berriesEsp then berriesEsp() end; task.wait() end end)
    else for i, c in ipairs(workspace:GetChildren()) do if c:IsA("Part") and c.Name:match("BerryEspPart_.*") then c:Destroy() end end end
end })
GRP_Esp_Esp:AddToggle("Esp_Player", { Text = "Esp Player", Default = false, Callback = function(a)
    PlayerEsp = a
    if a then task.spawn(function() while PlayerEsp do if EspPly then EspPly() end; task.wait() end end)
    else for k, p in pairs(game.Players:GetChildren()) do pcall(function() if p.Character and p.Character:FindFirstChild("Head") and p.Character.Head:FindFirstChild("NameEsp" .. Number) then p.Character.Head:FindFirstChild("NameEsp" .. Number):Destroy() end end) end end
end })
GRP_Esp_Esp:AddToggle("Esp_Chest", { Text = "Esp Chest", Default = false, Callback = function(a)
    ChestESP = a
    if a then task.spawn(function() while ChestESP do if ChestEsp then ChestEsp() end; task.wait() end end)
    else for i, v in ipairs(game:GetService("CollectionService"):GetTagged("_ChestTagged")) do local att = v:FindFirstChild("ChestEspAttachment"); if att then att:Destroy() end end end
end })
GRP_Esp_Esp:AddToggle("Esp_Fruit", { Text = "Esp Fruit", Default = false, Callback = function(a)
    DevilFruitESP = a
    if a then task.spawn(function() while DevilFruitESP do if DevEsp then DevEsp() end; task.wait() end end)
    else for k, v in pairs(workspace:GetChildren()) do pcall(function() if v:FindFirstChild("Handle") and v.Handle:FindFirstChild("NameEsp" .. Number) then v.Handle:FindFirstChild("NameEsp" .. Number):Destroy() end end) end end
end })
GRP_Esp_Esp:AddToggle("Esp_Island", { Text = "Esp Island", Default = false, Callback = function(a)
    IslandESP = a
    if a then task.spawn(function() while IslandESP do if LocationEsp then LocationEsp() end; task.wait() end end)
    else for k, v in pairs(workspace._WorldOrigin.Locations:GetChildren()) do pcall(function() if v:FindFirstChild("NameEsp") then v:FindFirstChild("NameEsp"):Destroy() end end) end end
end })
GRP_Esp_Esp:AddToggle("Esp_Flower", { Text = "Esp Flower", Default = false, Callback = function(a)
    FlowerESP = a
    if a then task.spawn(function() while FlowerESP do if flowerEsp then flowerEsp() end; task.wait() end end)
    else for k, v in pairs(workspace:GetChildren()) do pcall(function() if (v.Name == "Flower2" or v.Name == "Flower1") and v:FindFirstChild("NameEsp" .. Number) then v:FindFirstChild("NameEsp" .. Number):Destroy() end end) end end
end })
GRP_Esp_Esp:AddToggle("Esp_Legendary_Sword", { Text = "Esp Legendary Sword", Default = false, Callback = function(a)
    LegenS = a
    if a then task.spawn(function() while LegenS do if LegenSword then LegenSword() end; task.wait() end end)
    elseif workspace:FindFirstChild("Lgd") then workspace:FindFirstChild("Lgd"):Destroy() end
end })
GRP_Esp_Esp:AddToggle("Esp_Haki_Color", { Text = "Esp Haki Color", Default = false, Callback = function(a)
    ColorEsp = a
    if a then task.spawn(function() while ColorEsp do if HakiClorEsp then HakiClorEsp() end; task.wait() end end)
    elseif workspace:FindFirstChild("Gay") then workspace:FindFirstChild("Gay"):Destroy() end
end })
GRP_Esp_Esp:AddToggle("Esp_Gear", { Text = "Esp Gear", Default = false, Callback = function(a)
    ESPGear = a
    if a then task.spawn(function() while ESPGear do if gearEsp then gearEsp() end; task.wait() end end)
    else local mi = workspace.Map:FindFirstChild("MysticIsland"); if mi then for k, v in pairs(mi:GetDescendants()) do pcall(function() if v:FindFirstChild("NameEsp") then v:FindFirstChild("NameEsp"):Destroy() end end) end end end
end })
GRP_Esp_Esp:AddToggle("Esp_SeaEvent_Island", { Text = "Esp SeaEvent Island", Default = false, Callback = function(a)
    EspEventIsland = a
    if a then task.spawn(function() while EspEventIsland do if EventIslandEsp then EventIslandEsp() end; task.wait() end end)
    else for k, v in pairs(workspace._WorldOrigin.Locations:GetChildren()) do pcall(function() if v:FindFirstChild("NameEsp") then v:FindFirstChild("NameEsp"):Destroy() end end) end end
end })
GRP_Esp_Esp:AddToggle("Esp_Advanced_Dealer", { Text = "Esp Advanced Dealer", Default = false, Callback = function(a)
    advanEsp = a
    if a then task.spawn(function() while advanEsp do if AdvanFruitEsp then AdvanFruitEsp() end; task.wait() end end)
    elseif workspace:FindFirstChild("Adv") then workspace:FindFirstChild("Adv"):Destroy() end
end })

local Fruit = tbl.Raids:AddLeftGroupbox("Fruit")
GRP_Raids_Fruits_Options = Fruit
local function fn(arg) local str = tostring(arg); local str2, v11; repeat str2, v11 = str:gsub("^(-?%d+)(%d%d%d)", "%1,%2"); str = str2 until v11 == 0; return str2 end
local function fn2()
    local str = "Advance Fruit Stock\n"
    local ok, res = pcall(function() return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits", true) end)
    if ok and res then local f = false; for k, v in pairs(res) do if v.OnSale then f = true; str = str .. v.Name .. " - $" .. fn(v.Price) .. "\n" end end; if not f then str = str .. "- No fruit.\n" end
    else str = "Advance Fruit Stock\n- Error while retrieving data.\n" end
    local str2 = str .. "\nNormal Fruit Stock\n"; local str3 = str2
    local ok2, res2 = pcall(function() return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits") end)
    if ok2 and res2 then local f = false; for k, v in pairs(res2) do if v.OnSale then f = true; str3 = str3 .. v.Name .. " - $" .. fn(v.Price) .. "\n" end end; if not f then str3 = str3 .. "- No fruit.\n" end
    else str3 = str2 .. "- Error while retrieving data.\n" end
    return str3
end
local v11 = GRP_Raids_Fruits_Options:AddLabel("Loading...")
task.spawn(function() while task.wait(60) do pcall(function() v11:SetText(fn2()) end) end end)
pcall(function() v11:SetText(fn2()) end)
RandomFF = GRP_Raids_Fruits_Options:AddToggle("Auto_Random_Fruit", { Text = "Auto Random Fruit", Default = false, Callback = function(a) _G.Random_Auto = a end })
DropF = GRP_Raids_Fruits_Options:AddToggle("Auto_Drop_Fruit", { Text = "Auto Drop Fruit", Default = false, Callback = function(a) _G.DropFruit = a end })
StoredF = GRP_Raids_Fruits_Options:AddToggle("Auto_Store_Fruit", { Text = "Auto Store Fruit", Default = false, Callback = function(a) _G.StoreF = a end })
TwF = GRP_Raids_Fruits_Options:AddToggle("Auto_Tween_to_Fruit", { Text = "Auto Tween to Fruit", Default = false, Callback = function(a) _G.TwFruits = a end })
BringF = GRP_Raids_Fruits_Options:AddToggle("Auto_Collect_Fruit", { Text = "Auto Collect Fruit", Default = false, Callback = function(a) _G.InstanceF = a end })
GRP_Raids_Fruits_Options:AddDropdown("Select_Fruit_Shop", { Text = "Select Fruit Shop", Values = {"Rocket-Rocket", "Spin-Spin", "Blade-Blade", "Spring-Spring", "Bomb-Bomb", "Smoke-Smoke", "Spike-Spike", "Flame-Flame", "Ice-Ice", "Sand-Sand", "Dark-Dark", "Eagle-Eagle", "Diamond-Diamond", "Light-Light", "Rubber-Rubber", "Ghost-Ghost", "Magma-Magma", "Quake-Quake", "Buddha-Buddha", "Love-Love", "Creation-Creation", "Spider-Spider", "Sound-Sound", "Phoenix-Phoenix", "Portal-Portal", "Lightning-Lightning", "Pain-Pain", "Blizzard-Blizzard", "Gravity-Gravity", "T-Rex-T-Rex", "Mammoth-Mammoth", "Dough-Dough", "Shadow-Shadow", "Venom-Venom", "Gas-Gas", "Control-Control", "Spirit-Spirit", "Leopard-Leopard", "Yeti-Yeti", "Kitsune-Kitsune", "Dragon-Dragon"}, Default = 1, Callback = function(a) getgenv().SelectFruit = a end })
GRP_Raids_Fruits_Options:AddToggle("Auto_Buy_Fruit_Shop", { Text = "Auto Buy Fruit Shop", Default = false, Callback = function(a) getgenv().AutoBuyFruitSniper = a end })

local Raid = tbl.Raids:AddLeftGroupbox("Raid")
GRP_Raids_Dungeon_Event_Raiding = Raid
DungeonTables = { "Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Human: Buddha", "Sand", "Bird: Phoenix", "Dough" }
Q = GRP_Raids_Dungeon_Event_Raiding:AddDropdown("Select_Chip", { Text = "Select Chip", Values = DungeonTables, Default = 1, Callback = function(a) _G.SelectChip = a end })
Q = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Select_Dungeon_Chip", { Text = "Auto Select Raid Chip", Default = false, Callback = function(a) _G.AutoSelectDungeon = a end })
GRP_Raids_Dungeon_Event_Raiding:AddToggle("Get_Fruit_In_Inventory_Below_1M", { Text = "Get Fruit In Inventory Below 1M", Default = false, Callback = function(a) getgenv().AutoGetFruit = a end })
GRP_Raids_Dungeon_Event_Raiding:AddButton({ Text = "Buy Dungeon Chips Beli", Func = function() if not GetBP("Special Microchip") then replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip) end end })
GRP_Raids_Dungeon_Event_Raiding:AddButton({ Text = "Buy Dungeon Chips Fruit", Func = function()
    if GetBP("Special Microchip") then return end
    local t = {}; local res = replicated:WaitForChild("Remotes").CommF_:InvokeServer("GetFruits")
    for k, v in pairs(res) do if v.Price <= 490000 then table.insert(t, v.Name) end end
    for i, v in pairs(t) do for k in pairs(DungeonTables) do if not GetBP("Special Microchip") then replicated.Remotes.CommF_:InvokeServer("LoadFruit", tostring(v)); replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip) end end end
end })
AutoChipBeli = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Buy_Chip_[Beli]", { Text = "Auto Buy Chip Beli", Default = false, Callback = function(a) _G.AutoChipBeli = a end })
AutoChipFruit = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Buy_Chip_[Devil_Fruit]", { Text = "Auto Buy Chip Fruit", Default = false, Callback = function(a) _G.AutoChipFruit = a end })
StartR = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Start_Raid", { Text = "Auto Start Raid", Default = false, Callback = function(a) _G.Auto_StartRaid = a end })
Raiding = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Raid_+_Next_Island", { Text = "Auto Raid + Next Island", Default = false, Callback = function(a) _G.Raiding = a end })
KillAuraRaid = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Kill_Aura_(Island_4_&_5)", { Text = "Kill Aura (Island 4 & 5)", Default = false, Callback = function(a) _G.KillAuraRaid = a end })
GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Awakening", { Text = "Auto Awakening", Default = false, Callback = function(a) _G.Auto_Awakener = a end })
GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Teleport_To_Lab", { Text = "Auto Teleport To Lab", Default = false, Callback = function(a)
    _G.TpLab = a
    while _G.TpLab do task.wait(); if _G.TpLab then if World2 then _tp(CFrame.new(-6438.73535, 250.645355, -4501.50684)) elseif World3 then _tp(CFrame.lookAt(Vector3.new(-5046, 314, -2960), Vector3.new(-5055, 314, -2957))) end end end
end })

local Law = tbl.Raids:AddLeftGroupbox("Law")
GRP_Raids_Items_Law_Order_Sword = Law
GRP_Raids_Items_Law_Order_Sword:AddButton({ Text = "Buy Microchip Law", Func = function() replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2") end })
GRP_Raids_Items_Law_Order_Sword:AddButton({ Text = "Start Law", Func = function() fireclickdetector(workspace.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector) end })
GRP_Raids_Items_Law_Order_Sword:AddToggle("Auto_Buy_Microchip_Law", { Text = "Auto Buy Microchip Law", Default = false, Callback = function(a) getgenv().AutoBuyMicrochipLaw = a end })
GRP_Raids_Items_Law_Order_Sword:AddToggle("Auto_Start_Law_Raids", { Text = "Auto Start Law", Default = false, Callback = function(a) getgenv().AutoStartLawRaids = a end })
GRP_Raids_Items_Law_Order_Sword:AddToggle("Auto_Kill_Law", { Text = "Auto Kill Law", Default = false, Callback = function(a) _G.AutoLawKak = a end })

local Dungeon = tbl.Raids:AddLeftGroupbox("Dungeon")
GRP_Raids_Raids_Dungeons = Dungeon
GRP_Raids_Raids_Dungeons:AddToggle("Auto_Farm_Dungeon", { Text = "Auto Dungeon", Default = false, Callback = function(a) _G.AutoFarmDungeon = a end })
GRP_Raids_Raids_Dungeons:AddToggle("TP_Exit_(1)", { Text = "TP Exit (1)", Default = false, Callback = function(a) _G.TPFloor1 = a end })
GRP_Raids_Raids_Dungeons:AddToggle("TP_Exit_(2)", { Text = "TP Exit (2)", Default = false, Callback = function(a) _G.TPFloor2 = a end })
GRP_Raids_Raids_Dungeons:AddToggle("TP_Exit_(3)", { Text = "TP Exit (3)", Default = false, Callback = function(a) _G.TPFloor3 = a end })
GRP_Raids_Raids_Dungeons:AddToggle("TP_Exit_(4)", { Text = "TP Exit (4)", Default = false, Callback = function(a) _G.TPFloor4 = a end })

local Combat = tbl.Combat:AddLeftGroupbox("Combat")
GRP_Combat_Combat_AimBot = Combat
local v16 = GRP_Combat_Combat_AimBot:AddLabel("")
spawn(function() while true do local v17 = wait; local n2 = Sec or 0.1; if not v17(n2) then break end; pcall(function() local n3 = #game:GetService("Players"):GetPlayers(); if n3 == 12 then v16:SetText("All Players : " .. n3 .. " / 12 [Max]") else v16:SetText("All Players : " .. n3 .. " / 12") end end) end end)
local v17 = GRP_Combat_Combat_AimBot:AddLabel("")
Checking_AimStatus = function() if _G.AimCam then return "Aimbot Camera" end; if not _G.AimbotGun then return "" end; return "Aimbot Guns" end
spawn(function() while wait(0.2) do pcall(function() if _G.AimMethod then if not _G.AimCam and not _G.AimbotGun then v17:SetText("Aimbot - Skills : True") else v17:SetText("Aimbot - " .. Checking_AimStatus() .. " : True") end else v17:SetText("Aimbot - Skills : False") end end) end end)
local tbl2 = {}
for k, c in pairs(game:GetService("Players"):GetChildren()) do table.insert(tbl2, c.Name) end
GRP_Combat_Combat_AimBot:AddDropdown("Select_Players", { Text = "Select Players", Values = tbl2, Default = 1, Callback = function(a) _G.PlayersList = a end })
GRP_Combat_Combat_AimBot:AddToggle("Teleport_To_Select_Players", { Text = "Teleport To Select Players", Default = false, Callback = function(a) _G.TpPly = a; spawn(function() pcall(function() while _G.TpPly do task.wait(); local p = game:GetService("Players"):FindFirstChild(_G.PlayersList); if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then _tp(p.Character.HumanoidRootPart.CFrame) end end end) end) end })
GRP_Combat_Combat_AimBot:AddToggle("Spectate_Select_Players", { Text = "Spectate Select Players", Default = false, Callback = function(a) SpectatePlys = a; spawn(function() repeat task.wait(0.1); if _G.PlayersList and game:GetService("Players"):FindFirstChild(_G.PlayersList) then workspace.Camera.CameraSubject = game:GetService("Players"):FindFirstChild(_G.PlayersList).Character:FindFirstChild("Humanoid") end until not SpectatePlys; if plr and plr.Character and plr.Character:FindFirstChild("Humanoid") then workspace.Camera.CameraSubject = plr.Character.Humanoid end end) end })
GRP_Combat_Combat_AimBot:AddDropdown("Select_Aim_Method", { Text = "Select Aim Method", Values = {"Aim Player", "Nearest Aim"}, Default = 1, Callback = function(a) ABmethod = a end })
GRP_Combat_Combat_AimBot:AddToggle("Aimbot_Method_Skills", { Text = "Aimbot Method Skills", Default = false, Callback = function(a) _G.AimMethod = a end })
GRP_Combat_Combat_AimBot:AddToggle("Aimbot_Camera_Closet_Players", { Text = "Aimbot Camera Closet Players", Default = false, Callback = function(a) _G.AimCam = a end })

local v18 = tbl.Combat:AddLeftGroupbox("Quests Players")
GRP_Combat_Quests_Players = v18
GRP_Combat_Quests_Players:AddButton({ Text = "Get player quests", Func = function() pcall(function() replicated.Remotes.CommF_:InvokeServer("PlayerHunter") end) end })
GRP_Combat_Quests_Players:AddToggle("Auto_Get_PlayerQuest", { Text = "Auto Get PlayerQuest", Default = false, Callback = function(a) _G.AutoReceivePlayerQuest = a end })
GRP_Combat_Quests_Players:AddToggle("Auto_Kill_Player_Quest", { Text = "Auto Kill Player Quest", Default = false, Callback = function(a) _G.AutoPlayerHunter = a; if not a then Useskill = false end end })
GRP_Combat_Quests_Players:AddToggle("Auto_Enable_PvP", { Text = "Auto Enable PvP", Default = false, Callback = function(a) _G.AutoPvP = a end })
GRP_Combat_Quests_Players:AddToggle("Auto_Safe_Mode", { Text = "Auto Safe Mode", Default = false, Callback = function(a) _G.SafeMode = a end })

local v19 = tbl.Combat:AddLeftGroupbox("Local Player Settings")
GRP_Combat_LocalPlayer_Settings = v19
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local localPlayer = Players.LocalPlayer
local flag = false
local n2 = 50
local connection = nil
local tbl3 = { f = 0, b = 0, l = 0, r = 0 }
local bodyGyro = nil
local bodyVelocity = nil
local function fn3()
    local function fn4()
        local c = localPlayer.Character; if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid"); if not h then return end
        local md = h.MoveDirection; tbl3.f = 0; tbl3.b = 0; tbl3.l = 0; tbl3.r = 0
        if md.Z < -0.1 then tbl3.f = 1 elseif md.Z > 0.1 then tbl3.b = 1 end
        if md.X < -0.1 then tbl3.l = 1 elseif md.X > 0.1 then tbl3.r = 1 end
    end
    local c2 = nil
    c2 = RunService.Heartbeat:Connect(function() if flag then fn4() elseif c2 then c2:Disconnect() end end)
end
local function fn4(arg)
    flag = arg
    if flag then
        if not localPlayer.Character then return end
        local h = localPlayer.Character:FindFirstChildOfClass("Humanoid")
        local torso = localPlayer.Character:FindFirstChild("Torso") or localPlayer.Character.UpperTorso
        if not h or not torso then return end
        for i, d in ipairs(localPlayer.Character:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false; d.Massless = true end end
        bodyGyro = Instance.new("BodyGyro", torso); bodyGyro.P = 90000; bodyGyro.maxTorque = Vector3.new(9000000000, 9000000000, 9000000000); bodyGyro.cframe = torso.CFrame
        bodyVelocity = Instance.new("BodyVelocity", torso); bodyVelocity.velocity = Vector3.new(0, 0, 0); bodyVelocity.maxForce = Vector3.new(9000000000, 9000000000, 9000000000)
        h.PlatformStand = true
        fn3()
        connection = RunService.Heartbeat:Connect(function()
            if not flag or not localPlayer.Character then return end
            for i, d in ipairs(localPlayer.Character:GetDescendants()) do if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end end
            if tbl3.l + tbl3.r == 0 and tbl3.f + tbl3.b == 0 then bodyVelocity.velocity = Vector3.new(0, 0, 0)
            else local velocity = (workspace.CurrentCamera.CoordinateFrame.lookVector * (tbl3.f + tbl3.b) + (workspace.CurrentCamera.CoordinateFrame * CFrame.new(tbl3.l + tbl3.r, (tbl3.f + tbl3.b) * 0.2, 0).p - workspace.CurrentCamera.CoordinateFrame.p)) * n2; bodyVelocity.velocity = velocity end
            bodyGyro.cframe = workspace.CurrentCamera.CoordinateFrame
        end)
    else
        if connection then connection:Disconnect(); connection = nil end
        if localPlayer.Character then
            local h = localPlayer.Character:FindFirstChildOfClass("Humanoid"); if h then h.PlatformStand = false end
            for i, d in ipairs(localPlayer.Character:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = true; d.Massless = false end end
            if bodyGyro then bodyGyro:Destroy() end; if bodyVelocity then bodyVelocity:Destroy() end
        end
        tbl3 = {f = 0, b = 0, l = 0, r = 0}
    end
end
GRP_Combat_LocalPlayer_Settings:AddToggle("Enable_Fly", { Text = "Enable Fly", Default = false, Callback = function(a) fn4(a) end })
GRP_Combat_LocalPlayer_Settings:AddSlider("Speed_Fly_Mode", { Text = "Speed Fly Mode", Min = 10, Max = 200, Default = 50, Rounding = 0, Callback = function(a) n2 = a end })
GRP_Combat_LocalPlayer_Settings:AddToggle("Dash_No_Cooldown", { Text = "Dash No Cooldown", Default = false, Callback = function(a) getgenv().DodgeNoCD = a end })
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Mink_V3_[_INF_]", { Text = "Instance Mink V3 [ INF ]", Default = false, Callback = function(a) InfAblities = a end })
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Energy_[_INF_]", { Text = "Instance Energy [ INF ]", Default = false, Callback = function(a) infEnergy = a; if a and getInfinity_Ability then getInfinity_Ability("Energy", infEnergy) end end })
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Soru_[_INF_]", { Text = "Instance Soru [ INF ]", Default = false, Callback = function(a) _G.InfSoru = a; if a and getInfinity_Ability then getInfinity_Ability("Soru", _G.InfSoru) end end })
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Observation_Range_[_INF_]", { Text = "Instance Observation Range [ INF ]", Default = false, Callback = function(a) _G.InfiniteObRange = a; if a and getInfinity_Ability then getInfinity_Ability("Observation", _G.InfiniteObRange) end end })
GRP_Combat_LocalPlayer_Settings:AddToggle("Ignore_Same_Teams", { Text = "Ignore Same Teams", Default = false, Callback = function(a) _G.NoAimTeam = a end })
GRP_Combat_LocalPlayer_Settings:AddToggle("Accept_Allies", { Text = "Accept Allies", Default = false, Callback = function(a) _G.AcceptAlly = a end })

local Sea = tbl.Travel:AddLeftGroupbox("Sea")
GRP_Travel_Travel_Worlds = Sea
GRP_Travel_Travel_Worlds:AddButton({ Text = "Travel Sea 1", Func = function() replicated.Remotes.CommF_:InvokeServer("TravelMain") end })
GRP_Travel_Travel_Worlds:AddButton({ Text = "Travel Sea 2", Func = function() replicated.Remotes.CommF_:InvokeServer("TravelDressrosa") end })
GRP_Travel_Travel_Worlds:AddButton({ Text = "Travel Sea 3", Func = function() replicated.Remotes.CommF_:InvokeServer("TravelZou") end })

local Island = tbl.Travel:AddLeftGroupbox("Island")
GRP_Travel_Travel_Island = Island
for k, child in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
    if child:IsA("Part") or child:IsA("MeshPart") then
        Island:AddButton({
            Text = child.Name, Func = function()
                if game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = child.CFrame + Vector3.new(0, 5, 0)
                end
            end,
        })
    end
end

local Misc = tbl.Misc:AddLeftGroupbox("Miscellaneous")
Misc:AddButton({ Text = "Rejoin Server", Func = function() game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer) end })
Misc:AddButton({
    Text = "Server Hop", Func = function()
        local TS, PLR, Http = game:GetService("TeleportService"), game.Players.LocalPlayer, game:GetService("HttpService")
        local servers = Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in pairs(servers.data) do if s.playing < s.maxPlayers and s.id ~= game.JobId then TS:TeleportToPlaceInstance(game.PlaceId, s.id, PLR); break end end
    end,
})
end
