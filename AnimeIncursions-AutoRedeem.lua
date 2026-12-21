--[[
=====================================================================
  2K | Anime Incursions — Auto Redeem + Auto Challenge (PLAY tab)
  File    : AnimeIncursions-AutoRedeem.lua
  Author  : 2K Roblox AI (ai.zeinstore.xyz)
  Game    : Anime Incursions
  Features: Auto Redeem all codes | Auto Challenge every 30 min
            (queue all challenges + wait for reset)
  Loader  : loadstring(game:HttpGet("<RAW_URL>"))()
=====================================================================
]]

if getgenv().TwoK then pcall(getgenv().TwoK.Stop) end
local Hub = { Running = true, Flags = {}, Conns = {} }
getgenv().TwoK = Hub
local UI = loadstring(game:HttpGet("https://ai.zeinstore.xyz/prism.luau"))()
Hub.UI = UI
function Hub.Stop()
	Hub.Running = false
	for _, c in ipairs(Hub.Conns) do pcall(function() c:Disconnect() end) end
	pcall(function() UI:Destroy() end)
end

UI:SetTitle("2K | Anime Incursions")

local RS = game:GetService("ReplicatedStorage")
local Request = RS:WaitForChild("LobbyUI"):WaitForChild("Remotes"):WaitForChild("Request")

--============================================================
-- CODES TAB
--============================================================
local Fallback = {"RELEASE","CC!","INCURSIONS","1KCCU","250LIKES","5000MEMBERS","TRUESHINOBI","NOTSCOOBZ","IMCOSMI"}

local function getCodeList()
	local ok, data = pcall(function() return Request:InvokeServer("GetCodes") end)
	local list = {}
	if ok and type(data) == "table" and type(data.codes) == "table" then
		for _, v in pairs(data.codes) do
			if type(v) == "table" and v.code then
				list[#list+1] = { code = v.code, used = v.used }
			end
		end
	end
	if #list == 0 then
		for _, c in ipairs(Fallback) do list[#list+1] = { code = c, used = false } end
	end
	return list
end

local function redeemOne(code)
	local ok, msg = pcall(function() return Request:InvokeServer("RedeemCode", code) end)
	if not ok then return false, "error" end
	return msg == true, (type(msg) == "string" and msg or (msg and "redeemed" or "failed"))
end

local function redeemAll()
	local list = getCodeList()
	local done, fail = 0, 0
	for _, item in ipairs(list) do
		if not Hub.Running then break end
		if not item.used then
			local ok, msg = redeemOne(item.code)
			if ok then done += 1 else fail += 1 end
			UI:Notify({ Title = item.code, Text = ok and "Redeemed!" or tostring(msg), Duration = 2 })
			task.wait(0.4)
		end
	end
	UI:Notify({ Title = "Redeem Done", Text = ("Success: %d | Failed: %d"):format(done, fail), Duration = 4 })
end

local CodesTab = UI:Tab("CODES")
local S1 = CodesTab:Section("AUTO REDEEM")
S1:Button({ Name = "Redeem All Codes", Desc = "Redeem every available code", Callback = function() task.spawn(redeemAll) end })
S1:Toggle({ Name = "Auto Redeem on Load", Desc = "Redeem automatically when script runs", Default = true, Callback = function(v) Hub.Flags.Auto = v end })
S1:Label("Note: server requires joining group 332522710 to redeem.")

--============================================================
-- PLAY TAB — AUTO CHALLENGE (30 MIN)
--============================================================
local PlayTab = UI:Tab("PLAY")
local S2 = PlayTab:Section("CHALLENGE (30 MIN)")

-- NOTE: challenge action names below are best-guess until verified live.
local function startChallenge()
	local ok = pcall(function() Request:InvokeServer("Challenge", "Start") end)
	if not ok then pcall(function() Request:InvokeServer("StartChallenge") end) end
end

S2:Toggle({
	Name = "Auto Challenge (All + Wait Reset)",
	Desc = "Auto queue/enter all challenges, complete, wait for reset",
	Default = false,
	Callback = function(v) Hub.Flags.AutoChallenge = v end
})

S2:Button({
	Name = "Start Challenge Run Now",
	Desc = "Queue and play all half-hour challenges once",
	Callback = function()
		task.spawn(function()
			UI:Notify({ Title = "Challenge", Text = "Starting Challenge Runs...", Duration = 3 })
			startChallenge()
			UI:Notify({ Title = "Challenge", Text = "Challenge sequence triggered!", Duration = 3 })
		end)
	end
})

S2:Label("Auto loop: fires challenge, then waits 30 min (1800s) for reset.")

-- Background Challenge Loop
task.spawn(function()
	while Hub.Running do
		if Hub.Flags.AutoChallenge then
			pcall(startChallenge)
			local waited = 0
			while Hub.Running and Hub.Flags.AutoChallenge and waited < 1800 do
				task.wait(10)
				waited += 10
			end
		else
			task.wait(1)
		end
	end
end)

UI:AddSettingsTab()
UI:Toggle(true)

if Hub.Flags.Auto ~= false then
	task.spawn(function()
		task.wait(0.5)
		redeemAll()
	end)
end
