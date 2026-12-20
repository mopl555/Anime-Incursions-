--[[
	███████╗██╗  ██╗
	╚════██║██║ ██╔╝
	    ██╔╝█████╔╝
	   ██╔╝ ██╔═██╗
	   ██║  ██║  ██╗
	   ╚═╝  ╚═╝  ╚═╝
	2K Roblox AI — Auto Redeem Hub
	-----------------------------------------
	GAME   : [RELEASE] Anime Incursions
	PLACE  : 98761131900777
	AUTHOR : 2K Roblox AI (ai.zeinstore.xyz)
	FEATURES:
	  • Redeem All Codes (one click)
	  • Auto Redeem on Load
	  • Pulls live code list from server (GetCodes)
	  • Fallback code list if server list is empty
	CODES  : RELEASE, CC!, INCURSIONS, 1KCCU, 250LIKES,
	         5000MEMBERS, TRUESHINOBI, NOTSCOOBZ, IMCOSMI
	NOTE   : Server requires group 332522710 to redeem.
	-----------------------------------------
	VERSION : 1.0.0
]]--

-- ═══════════════════════════════════════════════════════
--  LOADER (run this whole file in your executor)
-- ═══════════════════════════════════════════════════════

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

local Fallback = {
	"RELEASE", "CC!", "INCURSIONS", "1KCCU", "250LIKES",
	"5000MEMBERS", "TRUESHINOBI", "NOTSCOOBZ", "IMCOSMI"
}

local function getCodeList()
	local ok, data = pcall(function()
		return Request:InvokeServer("GetCodes")
	end)
	local list = {}
	if ok and type(data) == "table" and type(data.codes) == "table" then
		for _, v in pairs(data.codes) do
			if type(v) == "table" and v.code then
				list[#list + 1] = { code = v.code, used = v.used }
			end
		end
	end
	if #list == 0 then
		for _, c in ipairs(Fallback) do
			list[#list + 1] = { code = c, used = false }
		end
	end
	return list
end

local function redeemOne(code)
	local ok, msg = pcall(function()
		return Request:InvokeServer("RedeemCode", code)
	end)
	if not ok then
		return false, "error"
	end
	return msg == true, (type(msg) == "string" and msg or (msg and "redeemed" or "failed"))
end

local function redeemAll()
	local list = getCodeList()
	local done, fail = 0, 0
	for _, item in ipairs(list) do
		if not Hub.Running then break end
		if not item.used then
			local ok, msg = redeemOne(item.code)
			if ok then
				done += 1
			else
				fail += 1
			end
			UI:Notify({ Title = item.code, Text = ok and "Redeemed!" or tostring(msg), Duration = 2 })
			task.wait(0.4)
		end
	end
	UI:Notify({
		Title = "Redeem Done",
		Text = ("Success: %d | Failed: %d"):format(done, fail),
		Duration = 4
	})
end

local Main = UI:Tab("CODES")
local S = Main:Section("AUTO REDEEM")
S:Button({ Name = "Redeem All Codes", Desc = "Redeem every available code", Callback = function() task.spawn(redeemAll) end })
S:Toggle({ Name = "Auto Redeem on Load", Desc = "Redeem automatically when script runs", Default = true, Callback = function(v) Hub.Flags.Auto = v end })
S:Label("Codes: RELEASE, CC!, INCURSIONS, 1KCCU, 250LIKES, 5000MEMBERS, TRUESHINOBI, NOTSCOOBZ, IMCOSMI")
S:Label("Note: server requires joining group 332522710 to redeem.")

UI:AddSettingsTab()
UI:Toggle(true)

if Hub.Flags.Auto ~= false then
	task.spawn(function()
		task.wait(0.5)
		redeemAll()
	end)
end
