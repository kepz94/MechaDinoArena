-- PortalHUD v1.0 (Mecha Dino Arena) — the island hub's screen parts: the safe-area banner, the portal countdown, the travel
-- screen and the portal toasts (LocalScript, StarterPlayerScripts, PC and phone; MDA-459, plan docs/plans/ISLAND_HUB_v1.0.md
-- Task 8, ADR-011, mockup docs/mockups/island_portals_v0.1.html "Try the portal flow"; Kepu 2026-11-11 picks "C · Portal
-- Islet", leader walks in and the whole squad goes, 3 s guard both ways).
-- Reads (HubServer 1.0): ReplicatedStorage HubLive; character HubInZone, HubGuardUntil, HubSafe; player HubTripMode,
--   HubTripEndsAt, HubTripLeader, HubTripMembers, HubTripState, HubLastResult / HubLastAt, HubLastLeader; InMenu.
-- ScreenGui "PortalHUD" (DisplayOrder 20, IgnoreGuiInset, ResetOnSpawn false). Sizes scale with u = clamp(screen height / 720,
--   0.55, 1.3). Fonts: GothamBlack / FredokaOne (FontSwap 1.0 turns the short ones Silkscreen).
--   * Banner (top centre, max(7% of the height, 100 px) down, under the SKILLS / SQUAD pills; only while HubLive and not InMenu):
--       on the islet / bridge -> "SAFE AREA" (cyan rgb(95, 224, 200)) / "NO FIGHTING HERE";
--       guard running -> "FIGHTING ON" (red rgb(255, 106, 128)) / "PROTECTED n" (n = whole seconds left, rounded up);
--       guard just ended -> "FIGHTING ON" / "PLAYERS CAN HIT YOU" for 2 s; then hidden.
--   * Countdown panel (centre, 44% wide, at most 520 px) while HubTripState == "count": the mode name (ARENA orange
--       rgb(255, 155, 46) / HARDPOINT VS BOTS yellow rgb(255, 200, 50)), one line, the seconds left (rounded up), one chip per
--       traveller (HubTripMembers; ★ after the leader HubTripLeader); then "STEP OUT TO CANCEL" for the one who walked in, or
--       "<LEADER> PICKED THIS · YOUR SQUAD GOES TOGETHER" and a red LEAVE SQUAD button (-> DinoSquadRequest "leave") for the
--       others. HubTripState "saving" -> the same panel reads "SAVING YOUR LOADOUT" over "...".
--   * Travel: HubTripState "teleporting" -> ReplicatedFirst.EggLoader.Show(target) ("Arena" / "Sandbox") and
--       TeleportService:SetTeleportGui(its gui), like MainMenu 1.1's trips; no EggLoader -> a full-screen "TRAVELING TO <MODE>".
--       "failed" -> EggLoader.Hide.
--   * Toast (bottom centre, 2.6 s) on HubLastAt: notLeader -> "ONLY <LEADER> ★ CAN START A MODE" (no leader name -> "ONLY THE
--       SQUAD LEADER CAN START A MODE"); failed -> "COULDN'T TRAVEL · TRY AGAIN"; studio -> "TRAVEL WORKS IN THE LIVE GAME";
--       cancelled -> "TRIP CANCELLED".
-- Switch: script attribute PortalHUDEnabled (default true, read per frame; false = nothing shown).
-- Diagnostics: player PortalHUDVersion, PortalHUDBanner ("safe" / "guard" / "fight" / "hidden"), PortalHUDPanel ("count" /
--   "saving" / "hidden"), PortalHUDToast (last toast text), PortalHUDTravel ("egg" / "screen" / "").
-- v1.1 (Kepu 2026-11-11 18:48: a portal "goes straight to the loading", HubServer 1.1 / HubRules 1.1 TRIP_TIME 0): the travel
--   loader (EggLoader, or the full-screen fallback "TRAVELING TO <MODE>") comes up at "saving" as well as "teleporting", so
--   walking into a portal goes straight to the loading screen; the countdown panel only shows while a "count" phase exists.
--   Switch: script attribute PortalHUDLoadOnSaveEnabled (default true, read per change; false = 1.0).
-- v1.2 (Kepu 2026-11-12 17:38 "Remove the safe area message when you load in, it's already obvious. Just have it say safe area
--   for 5 seconds then disappear"): the safe banner reads only "SAFE AREA" (no "NO FIGHTING HERE" line; the banner shrinks
--   to the title) and hides PortalHUDSafeSec (5) s after it appears; it comes back for 5 s each time you enter the safe area
--   again (a new character, or walking back onto the islet / bridge). Kepu 17:38 "And then leaving safe area for 5 seconds you
--   don't need to do that AI crap where you explain something obvious": leaving the safe area shows "LEAVING SAFE AREA" (red,
--   title only) for PortalHUDSafeSec (5) s, in place of the guard / fighting banners ("FIGHTING ON" / "PROTECTED n" /
--   "PLAYERS CAN HIT YOU"); the guard itself (HubServer) is unchanged.
--   Switch: script attribute PortalHUDSafeBriefEnabled (default true, read per frame; false = 1.1). Diagnostic: PortalHUDBanner
--   "safeDone" / "leaving" / "leftDone".
-- v1.3 (Arena queue, MDA-490, plan docs/plans/PREGAME_LINEUP_v1.0.md T6, mockup docs/mockups/arena_queue_v0.1.html pick "A · Top
--   pill"): while player HubQueueState is "queued" (HubServer 1.4) a pill sits at the top centre (QUEUE_TOP (12) px down x u):
--   a turning ring, "FINDING MATCH" (orange), the time since HubQueueSince (m:ss), "<HubQueueCount> / <HubQueueNeed>" and a red
--   LEAVE button (-> ReplicatedStorage.HubQueueRequest "leave"). HubQueueState "found" -> the pill reads "MATCH FOUND" (no
--   timer, count or button). Shown in the menu too (you stay queued there): the pill has its own ScreenGui "ArenaQueue"
--   (DisplayOrder 46, over the menu). Switch: script attribute PortalHUDQueueEnabled
--   (default true, read per frame; false = no pill). Diagnostic: player PortalHUDQueue ("queued" / "found" / "hidden").
-- v1.4 (Arena mode text, Kepu 2026-12-08 21:19 "A" on mockup docs/mockups/arena_mode_text_v0.1): the ARENA panel line (shown
--   while a found Arena match leaves, HubServer HubTripState "count") reads "4v4 · Hardpoint / TDM / FFA" (1.3: "Hardpoint ·
--   players only"; the Arena now votes its mode and bots fill empty seats). Switch: script attribute PortalHUDArenaModesEnabled
--   (default true, read at start; false = 1.3).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local VERSION = "1.1"
VERSION = "1.2" -- v1.2 safe banner: title only, 5 s
VERSION = "1.3" -- v1.3 Arena queue pill
VERSION = "1.4" -- v1.4 Arena panel line names the three modes
local player = Players.LocalPlayer
player:SetAttribute("PortalHUDVersion", VERSION)
if script:GetAttribute("PortalHUDEnabled") == nil then script:SetAttribute("PortalHUDEnabled", true) end
if script:GetAttribute("PortalHUDLoadOnSaveEnabled") == nil then script:SetAttribute("PortalHUDLoadOnSaveEnabled", true) end -- v1.1
if script:GetAttribute("PortalHUDSafeBriefEnabled") == nil then script:SetAttribute("PortalHUDSafeBriefEnabled", true) end -- v1.2
if script:GetAttribute("PortalHUDSafeSec") == nil then script:SetAttribute("PortalHUDSafeSec", 5) end -- v1.2
local function loading(st) -- v1.1
	return st == "teleporting" or (st == "saving" and script:GetAttribute("PortalHUDLoadOnSaveEnabled") ~= false)
end

local PANEL = Color3.fromRGB(20, 20, 26)
local CYAN = Color3.fromRGB(95, 224, 200)
local RED = Color3.fromRGB(255, 106, 128)
local LEAVE_RED = Color3.fromRGB(224, 40, 74)
local WHITE = Color3.new(1, 1, 1)
local MUTED = Color3.fromRGB(170, 180, 196)
local GREEN = Color3.fromRGB(120, 200, 80)
local MODES = {
	arena = {name = "ARENA", sub = "Hardpoint · players only", color = Color3.fromRGB(255, 155, 46), egg = "Arena"},
	bots = {name = "HARDPOINT VS BOTS", sub = "5v5 · your squad vs bots", color = Color3.fromRGB(255, 200, 50), egg = "Sandbox"},
}
if script:GetAttribute("PortalHUDArenaModesEnabled") == nil then script:SetAttribute("PortalHUDArenaModesEnabled", true) end -- v1.4
if script:GetAttribute("PortalHUDArenaModesEnabled") ~= false then MODES.arena.sub = "4v4 · Hardpoint / TDM / FFA" end -- v1.4
local TOASTS = {failed = "COULDN'T TRAVEL · TRY AGAIN", studio = "TRAVEL WORKS IN THE LIVE GAME", cancelled = "TRIP CANCELLED"}

local function now() return workspace:GetServerTimeNow() end
local function corner(p, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r or 8) c.Parent = p return c end
local function stroke(p, col, th) local s = Instance.new("UIStroke") s.Color = col s.Thickness = th or 2 s.Parent = p return s end
local function label(parent, name, font, col)
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Font = font
	t.TextColor3 = col
	t.Text = ""
	t.Parent = parent
	return t
end

local gui = Instance.new("ScreenGui")
gui.Name = "PortalHUD"
gui.DisplayOrder = 20
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- banner
local banner = Instance.new("Frame")
banner.Name = "Banner"
banner.AnchorPoint = Vector2.new(0.5, 0)
banner.BackgroundColor3 = PANEL
banner.BackgroundTransparency = 0.16
banner.Visible = false
banner.Parent = gui
local bannerCorner = corner(banner)
local bannerStroke = stroke(banner, CYAN, 2)
local bTitle = label(banner, "Title", Enum.Font.GothamBlack, CYAN)
local bLine = label(banner, "Line", Enum.Font.GothamBlack, WHITE)

-- countdown panel
local panel = Instance.new("Frame")
panel.Name = "Countdown"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = PANEL
panel.BackgroundTransparency = 0.12
panel.Visible = false
panel.Parent = gui
local panelCorner = corner(panel, 10)
local panelStroke = stroke(panel, WHITE, 2)
local pList = Instance.new("UIListLayout")
pList.HorizontalAlignment = Enum.HorizontalAlignment.Center
pList.SortOrder = Enum.SortOrder.LayoutOrder
pList.Parent = panel
local pPad = Instance.new("UIPadding")
pPad.Parent = panel
local pTitle = label(panel, "Title", Enum.Font.FredokaOne, WHITE) pTitle.LayoutOrder = 1
local pSub = label(panel, "Sub", Enum.Font.GothamBold, MUTED) pSub.LayoutOrder = 2
local pCount = label(panel, "Count", Enum.Font.FredokaOne, WHITE) pCount.LayoutOrder = 3
local chips = Instance.new("Frame")
chips.Name = "Mates"
chips.BackgroundTransparency = 1
chips.LayoutOrder = 4
chips.Parent = panel
local cList = Instance.new("UIListLayout")
cList.FillDirection = Enum.FillDirection.Horizontal
cList.HorizontalAlignment = Enum.HorizontalAlignment.Center
cList.Wraps = true
cList.Parent = chips
local pHint = label(panel, "Hint", Enum.Font.GothamBlack, MUTED) pHint.LayoutOrder = 6
pHint.TextWrapped = true
local leaveB = Instance.new("TextButton")
leaveB.Name = "LeaveSquad"
leaveB.Text = "LEAVE SQUAD"
leaveB.Font = Enum.Font.GothamBlack
leaveB.TextColor3 = WHITE
leaveB.BackgroundColor3 = LEAVE_RED
leaveB.AutoButtonColor = true
leaveB.LayoutOrder = 5
leaveB.Parent = panel
local leaveCorner = corner(leaveB)
leaveB.Activated:Connect(function()
	local r = ReplicatedStorage:FindFirstChild("DinoSquadRequest")
	if r then r:FireServer("leave") end
end)

-- travel screen (no EggLoader)
local travel = Instance.new("Frame")
travel.Name = "Travel"
travel.Size = UDim2.fromScale(1, 1)
travel.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
travel.Visible = false
travel.ZIndex = 10
travel.Parent = gui
local tText = label(travel, "Text", Enum.Font.FredokaOne, WHITE)
tText.Size = UDim2.fromScale(1, 1)
tText.ZIndex = 11

-- toast
local toast = label(gui, "Toast", Enum.Font.GothamBlack, WHITE)
toast.AnchorPoint = Vector2.new(0.5, 1)
toast.BackgroundColor3 = PANEL
toast.BackgroundTransparency = 0.12
toast.AutomaticSize = Enum.AutomaticSize.X
toast.Visible = false
local toastCorner = corner(toast)
stroke(toast, Color3.fromRGB(255, 200, 50), 2)
local toastPad = Instance.new("UIPadding") toastPad.Parent = toast
local toastUntil = 0

local function showToast(text)
	toast.Text = text
	toastUntil = os.clock() + 2.6
	player:SetAttribute("PortalHUDToast", text)
end
player:GetAttributeChangedSignal("HubLastAt"):Connect(function()
	local r = player:GetAttribute("HubLastResult")
	if r == "notLeader" then
		local who = player:GetAttribute("HubLastLeader")
		showToast((type(who) == "string" and who ~= "") and ("ONLY " .. string.upper(who) .. " ★ CAN START A MODE")
			or "ONLY THE SQUAD LEADER CAN START A MODE")
	elseif TOASTS[r] then
		showToast(TOASTS[r])
	end
end)

-- v1.3: the Arena queue pill
if script:GetAttribute("PortalHUDQueueEnabled") == nil then script:SetAttribute("PortalHUDQueueEnabled", true) end
local ARENA_ORANGE = Color3.fromRGB(255, 155, 46)
local QUEUE_TOP = 12
local qPill = Instance.new("Frame")
qPill.Name = "QueuePill"
qPill.AnchorPoint = Vector2.new(0.5, 0)
qPill.BackgroundColor3 = Color3.fromRGB(13, 18, 24)
qPill.BackgroundTransparency = 0.1
qPill.AutomaticSize = Enum.AutomaticSize.X
qPill.Visible = false
local qGui = Instance.new("ScreenGui") -- its own layer, over the menu (40) and the pre-game screen (45)
qGui.Name = "ArenaQueue"
qGui.DisplayOrder = 46
qGui.IgnoreGuiInset = true
qGui.ResetOnSpawn = false
qGui.Parent = gui.Parent
qPill.Parent = qGui
local qCorner = corner(qPill, 20)
stroke(qPill, ARENA_ORANGE, 2)
local qList = Instance.new("UIListLayout")
qList.FillDirection = Enum.FillDirection.Horizontal
qList.VerticalAlignment = Enum.VerticalAlignment.Center
qList.SortOrder = Enum.SortOrder.LayoutOrder
qList.Parent = qPill
local qPad = Instance.new("UIPadding") qPad.Parent = qPill
local qSpin = Instance.new("Frame")
qSpin.Name = "Spin"
qSpin.BackgroundTransparency = 1
qSpin.LayoutOrder = 1
qSpin.Parent = qPill
local qSpinStroke = stroke(qSpin, ARENA_ORANGE, 2)
local qSpinCorner = corner(qSpin, 99)
local qSpinGrad = Instance.new("UIGradient")
qSpinGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(0.75, 1), NumberSequenceKeypoint.new(1, 1)})
qSpinGrad.Parent = qSpinStroke
local qTitle = label(qPill, "Title", Enum.Font.GothamBlack, ARENA_ORANGE) qTitle.LayoutOrder = 2
local qTime = label(qPill, "Time", Enum.Font.GothamBlack, WHITE) qTime.LayoutOrder = 3
local qCount = label(qPill, "Count", Enum.Font.GothamBlack, MUTED) qCount.LayoutOrder = 4
for _, l in ipairs({qTitle, qTime, qCount}) do l.AutomaticSize = Enum.AutomaticSize.X end
local qLeave = Instance.new("TextButton")
qLeave.Name = "Leave"
qLeave.Text = "LEAVE"
qLeave.Font = Enum.Font.GothamBlack
qLeave.TextColor3 = WHITE
qLeave.BackgroundColor3 = LEAVE_RED
qLeave.AutoButtonColor = true
qLeave.LayoutOrder = 5
qLeave.Parent = qPill
local qLeaveCorner = corner(qLeave, 20)
qLeave.Activated:Connect(function()
	local r = ReplicatedStorage:FindFirstChild("HubQueueRequest")
	if r then r:FireServer("leave") end
end)
local qU = -1
local function drawQueue(on, vp, u, t)
	local qs = player:GetAttribute("HubQueueState")
	local mode = (on and script:GetAttribute("PortalHUDQueueEnabled") ~= false and (qs == "queued" or qs == "found")) and qs or "hidden"
	if player:GetAttribute("PortalHUDQueue") ~= mode then player:SetAttribute("PortalHUDQueue", mode) end
	qPill.Visible = mode ~= "hidden"
	if not qPill.Visible then return end
	if u ~= qU then
		qU = u
		local h = math.floor(36 * u)
		qPill.Size = UDim2.fromOffset(0, h)
		qPill.Position = UDim2.new(0.5, 0, 0, math.floor(QUEUE_TOP * u))
		qPad.PaddingLeft, qPad.PaddingRight = UDim.new(0, math.floor(14 * u)), UDim.new(0, math.floor(5 * u))
		qList.Padding = UDim.new(0, math.floor(10 * u))
		local s = math.floor(14 * u)
		qSpin.Size = UDim2.fromOffset(s, s)
		qTitle.TextSize, qTitle.Size = math.floor(15 * u), UDim2.fromOffset(0, h)
		qTime.TextSize, qTime.Size = math.floor(19 * u), UDim2.fromOffset(0, h)
		qCount.TextSize, qCount.Size = math.floor(12 * u), UDim2.fromOffset(0, h)
		qLeave.TextSize = math.floor(12 * u)
		qLeave.Size = UDim2.fromOffset(math.floor(70 * u), math.max(28, h - math.floor(8 * u)))
	end
	qSpin.Rotation = (os.clock() * 360) % 360
	local found = mode == "found"
	qTitle.Text = found and "MATCH FOUND" or "FINDING MATCH"
	qSpin.Visible, qTime.Visible, qCount.Visible, qLeave.Visible = not found, not found, not found, not found
	if not found then
		local s = math.max(0, math.floor(t - (tonumber(player:GetAttribute("HubQueueSince")) or t)))
		qTime.Text = ("%d:%02d"):format(math.floor(s / 60), s % 60)
		qCount.Text = ("%d / %d"):format(tonumber(player:GetAttribute("HubQueueCount")) or 1, tonumber(player:GetAttribute("HubQueueNeed")) or 8)
	end
end

-- travel loader
local eggShown = false
local function travelState(st, mode)
	local loader = game:GetService("ReplicatedFirst"):FindFirstChild("EggLoader")
	if loading(st) and not eggShown then -- v1.1: + saving
		local showFn = loader and loader:FindFirstChild("Show")
		if showFn then
			eggShown = true
			local ok, g = pcall(function() return showFn:Invoke((MODES[mode] or MODES.arena).egg) end)
			if ok and g then pcall(function() game:GetService("TeleportService"):SetTeleportGui(g) end) end
			player:SetAttribute("PortalHUDTravel", "egg")
		else
			player:SetAttribute("PortalHUDTravel", "screen")
		end
	elseif not loading(st) and eggShown then -- v1.1
		eggShown = false
		local hideFn = loader and loader:FindFirstChild("Hide")
		if hideFn then pcall(function() hideFn:Invoke() end) end
		player:SetAttribute("PortalHUDTravel", "")
	end
end
player:GetAttributeChangedSignal("HubTripState"):Connect(function()
	travelState(player:GetAttribute("HubTripState"), player:GetAttribute("HubTripMode"))
end)

-- chips
local chipKey = ""
local function drawChips(u, members, leader)
	local key = members .. "|" .. leader
	if key == chipKey then return end
	chipKey = key
	for _, c in ipairs(chips:GetChildren()) do
		if c:IsA("TextLabel") then c:Destroy() end
	end
	if members == "" or leader == "" then return end
	for name in string.gmatch(members, "[^,]+") do
		local c = label(chips, "Chip", Enum.Font.GothamBlack, WHITE)
		c.Text = (name == player.Name and "YOU" or string.upper(name)) .. (name == leader and " ★" or "")
		c.BackgroundColor3 = Color3.fromRGB(40, 46, 58)
		c.BackgroundTransparency = 0
		c.AutomaticSize = Enum.AutomaticSize.X
		c.TextSize = math.floor(13 * u)
		c.Size = UDim2.fromOffset(0, math.floor(13 * u) + math.floor(10 * u))
		corner(c, 6)
		stroke(c, GREEN, 1.5)
		local p = Instance.new("UIPadding") p.PaddingLeft = UDim.new(0, 8) p.PaddingRight = UDim.new(0, 8) p.Parent = c
	end
end

local lastGuardEnd = 0
local lastU = -1
local safeSince, safeChar, wasSafe, leftAt = 0, nil, false, nil -- v1.2
RunService.RenderStepped:Connect(function()
	local on = script:GetAttribute("PortalHUDEnabled") ~= false
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local u = math.clamp(vp.Y / 720, 0.55, 1.3)
	local t = now()
	local menu = player:GetAttribute("InMenu") == true
	local live = on and ReplicatedStorage:GetAttribute("HubLive") == true and not menu
	local c = player.Character
	-- banner
	local mode = "hidden"
	if live and c then
		local guard = tonumber(c:GetAttribute("HubGuardUntil")) or 0
		if c:GetAttribute("HubInZone") == true then
			mode = "safe"
		elseif guard > t then
			mode = "guard"
			lastGuardEnd = guard
		elseif lastGuardEnd > 0 and t - lastGuardEnd < 2 then
			mode = "fight"
		end
	end
	-- v1.2: the safe banner shows for PortalHUDSafeSec after you enter the safe area, title only
	local brief = script:GetAttribute("PortalHUDSafeBriefEnabled") ~= false
	local briefSec = tonumber(script:GetAttribute("PortalHUDSafeSec")) or 5
	if mode == "safe" then
		if not wasSafe or safeChar ~= c then safeSince, safeChar = os.clock(), c end
		wasSafe, leftAt = true, nil
		if brief and os.clock() - safeSince > briefSec then mode = "safeDone" end
	else
		if wasSafe and live and c and c == safeChar then leftAt = os.clock() end
		wasSafe = false
		if brief and (mode == "guard" or mode == "fight" or leftAt) then
			mode = (leftAt and os.clock() - leftAt <= briefSec and live) and "leaving" or "leftDone"
		end
	end
	banner.Visible = mode ~= "hidden" and mode ~= "safeDone" and mode ~= "leftDone"
	if player:GetAttribute("PortalHUDBanner") ~= mode then player:SetAttribute("PortalHUDBanner", mode) end
	if u ~= lastU then -- sizes only when the screen changes (FontSwap re-fits a TextSize a script sets)
		lastU = u
		chipKey = ""
		local ts, ls = math.floor(22 * u + 0.5), math.floor(13 * u + 0.5)
		banner.Size = UDim2.fromOffset(math.floor(260 * u), ts + ls + math.floor(22 * u))
		banner.Position = UDim2.new(0.5, 0, 0, math.floor(math.max(vp.Y * 0.07, 100))) -- under the SKILLS / SQUAD pills
		bannerCorner.CornerRadius = UDim.new(0, math.floor(8 * u))
		bTitle.TextSize, bLine.TextSize = ts, ls
		bTitle.Size, bTitle.Position = UDim2.new(1, 0, 0, ts), UDim2.fromOffset(0, math.floor(8 * u))
		bLine.Size, bLine.Position = UDim2.new(1, 0, 0, ls), UDim2.fromOffset(0, math.floor(8 * u) + ts + math.floor(4 * u))
		local titleS, subS, countS, chipS, hintS = math.floor(30 * u), math.floor(14 * u), math.floor(72 * u), math.floor(13 * u),
			math.floor(12 * u)
		panel.AutomaticSize = Enum.AutomaticSize.Y
		panel.Position = UDim2.fromScale(0.5, 0.45)
		panelCorner.CornerRadius = UDim.new(0, math.floor(10 * u))
		pPad.PaddingTop, pPad.PaddingBottom = UDim.new(0, math.floor(14 * u)), UDim.new(0, math.floor(14 * u))
		pPad.PaddingLeft, pPad.PaddingRight = UDim.new(0, math.floor(12 * u)), UDim.new(0, math.floor(12 * u))
		pList.Padding = UDim.new(0, math.floor(6 * u))
		pTitle.TextSize, pTitle.Size = titleS, UDim2.new(1, 0, 0, titleS)
		pSub.TextSize, pSub.Size = subS, UDim2.new(1, 0, 0, subS)
		pCount.TextSize, pCount.Size = countS, UDim2.new(1, 0, 0, countS)
		cList.Padding = UDim.new(0, math.floor(6 * u))
		chips.Size = UDim2.new(1, 0, 0, chipS + math.floor(10 * u))
		leaveB.TextSize = math.floor(14 * u)
		leaveB.Size = UDim2.fromOffset(math.floor(150 * u), math.max(36, math.floor(34 * u)))
		leaveCorner.CornerRadius = UDim.new(0, math.floor(8 * u))
		pHint.TextSize, pHint.Size = hintS, UDim2.new(1, 0, 0, hintS * 2 + 4)
		tText.TextSize = math.floor(34 * u)
		local s2 = math.floor(15 * u)
		toast.TextSize = s2
		toast.Size = UDim2.fromOffset(0, s2 + math.floor(16 * u))
		toast.Position = UDim2.new(0.5, 0, 0.78, 0)
		toastCorner.CornerRadius = UDim.new(0, math.floor(8 * u))
		toastPad.PaddingLeft, toastPad.PaddingRight = UDim.new(0, math.floor(14 * u)), UDim.new(0, math.floor(14 * u))
	end
	if banner.Visible then
		local col = mode == "safe" and CYAN or RED
		bTitle.TextColor3, bannerStroke.Color = col, col
		local short = brief and (mode == "safe" or mode == "leaving") -- v1.2: title only
		bLine.Visible = not short
		local ts, ls = bTitle.TextSize, bLine.TextSize
		local h = short and (ts + math.floor(16 * u)) or (ts + ls + math.floor(22 * u))
		local bw = math.floor((mode == "leaving" and 340 or 260) * u) -- the longer title gets a wider banner
		if banner.Size.Y.Offset ~= h or banner.Size.X.Offset ~= bw then banner.Size = UDim2.fromOffset(bw, h) end
		if mode == "leaving" then -- v1.2
			bTitle.Text, bLine.Text = "LEAVING SAFE AREA", ""
		elseif mode == "safe" then
			bTitle.Text, bLine.Text = "SAFE AREA", short and "" or "NO FIGHTING HERE"
		elseif mode == "guard" then
			bTitle.Text, bLine.Text = "FIGHTING ON", "PROTECTED " .. math.max(1, math.ceil(lastGuardEnd - t))
		else
			bTitle.Text, bLine.Text = "FIGHTING ON", "PLAYERS CAN HIT YOU"
		end
	end
	-- countdown / saving
	local st = player:GetAttribute("HubTripState")
	local md = MODES[player:GetAttribute("HubTripMode")]
	local pmode = (on and md and (st == "count" or (st == "saving" and not loading(st)))) and st or "hidden" -- v1.1
	panel.Visible = pmode ~= "hidden"
	if player:GetAttribute("PortalHUDPanel") ~= pmode then player:SetAttribute("PortalHUDPanel", pmode) end
	if panel.Visible then
		local w = math.min(vp.X * 0.44, 520 * u)
		w = math.max(w, math.min(vp.X - 32, 300))
		local leader = player:GetAttribute("HubTripLeader") or ""
		local members = player:GetAttribute("HubTripMembers") or ""
		local mine = leader == "" or leader == player.Name
		if panel.Size.X.Offset ~= math.floor(w) then panel.Size = UDim2.fromOffset(math.floor(w), 0) end
		panelStroke.Color = md.color
		pTitle.Text, pTitle.TextColor3 = md.name, md.color
		pSub.Text = st == "saving" and "SAVING YOUR LOADOUT" or md.sub
		if st == "saving" then
			pCount.Text = "..."
		else
			local left = math.max(0, math.ceil((tonumber(player:GetAttribute("HubTripEndsAt")) or t) - t))
			pCount.Text = tostring(left)
		end
		drawChips(u, members, leader)
		chips.Visible = leader ~= ""
		leaveB.Visible = not mine and st == "count"
		pHint.Text = mine and "STEP OUT TO CANCEL" or (string.upper(leader) .. " PICKED THIS · YOUR SQUAD GOES TOGETHER")
		pHint.Visible = st == "count"
	end
	-- travel screen (no EggLoader)
	travel.Visible = on and loading(st) and player:GetAttribute("PortalHUDTravel") == "screen" and md ~= nil -- v1.1
	if travel.Visible then
		tText.Text = "TRAVELING TO\n" .. md.name
	end
	-- toast
	toast.Visible = on and os.clock() < toastUntil
	drawQueue(on, vp, u, t) -- v1.3
end)
