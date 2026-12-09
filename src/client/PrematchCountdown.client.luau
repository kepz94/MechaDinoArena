-- PrematchCountdown v1.1 (Mecha Dino Arena) — the 10 s pre-match countdown after the pre-game intro, PC and phone (LocalScript,
-- StarterPlayerScripts). MDA-501, plan docs/plans/PREMATCH_AND_SAVED_LOADOUT_v1.0.md A3, mockup
-- docs/mockups/prematch_countdown_v0.1.html "A · Centre countdown"; Kepu 2026-11-13 "have a 10 second count down with the
-- objective of the game showing on the screen and where the first point is. Look at how cod does this", picks "A · Centre
-- countdown", "Held in place".
-- Shown while ReplicatedStorage.Practice PrPrematch == true and ReplicatedStorage.Hardpoint HpPhase == "warmup" (PracticeServer
--   1.11 starts the match with a lead; HardpointServer 1.8 then runs a 10 s warm-up) and you are out of the menu (InMenu ~= true);
--   then "GO" for GO_TIME (1) s once HpPhase turns "live". Seconds left = HpPointEndsAt - server time (rounded up).
-- Look (ScreenGui "PrematchCountdown", IgnoreGuiInset, DisplayOrder 7, over the HUD's 6), on a 1000 x 562 canvas scaled to the
--   screen (UIScale = min(width / 1000, height / 562)); phone (width / height >= 1.9) text x 1.3:
--   * a dim over the screen (black, 0.62 transparent);
--   * centred at 30% height: HARDPOINT (yellow, 14), CAPTURE AND HOLD THE HARDPOINT (white, 26), +1 PER SECOND PER DINO ON
--     THE POINT · FIRST TO <HardpointRules.LIMIT> (light, 12), MATCH BEGINS IN (light, 12), the number (white, 90; yellow at
--     3, 2, 1), a pill FIRST POINT · P1 <NAME> (dark, yellow outline, yellow diamond; name from HpPoints[1]);
--   * bottom centre: HELD UNTIL GO · LOOK AROUND (muted, 10, dark chip).
--   All text in Silkscreen Bold set here (attribute FontSwap "keep", so FontSwap 1.0 leaves the sizes alone).
--   The P1 marker in the world is HardpointHUD's (marker v3, P1 during the warm-up).
-- Switch: script attribute PrematchCountdownEnabled (default true, read per frame; false = nothing shown).
-- Diagnostics: PrematchCountdownVersion, PrematchCountdownState ("off" / "count <n>" / "go").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 chip follows the camera fly-over
VERSION = "1.2" -- v1.2 Team Deathmatch texts
VERSION = "1.3" -- v1.3 Free for All texts
VERSION = "1.4" -- v1.4 TDM / FFA banner, team lists, big 3-2-1, name plate
-- v1.3 (Free for All, Kepu 2026-11-26 "Let's do 1. 2 3 like you suggested" (3 = Free for All); 19:21 "Build" on mockup docs/mockups/arena_modes_v0.3.html (FFA: 8 dinos, first to 20 kills or most at 10:00, tie = fewer deaths, top 3 count as a win, bots hunt anyone); 19:59 lineup pick "B" (docs/mockups/ffa_lineup_v0.1/B_two_rows.jpg)): while HpMode == "ffa" and script attribute PrematchFfaEnabled ~= false (per frame):
--   FREE FOR ALL / EVERY DINO FOR ITSELF / FIRST TO <HpFfaLimit> KILLS · <HpClock / 60> MIN; no FIRST POINT pill.
-- v1.2 (Team Deathmatch, Kepu 2026-11-26 "How about other game modes like team death match for arena like how apex does it or free for all" -> "Let's do 1. 2 3 like you suggested"; 17:00 "Vote mode should be a quick screen before we even go into the Dino lineups like this. Like 15 seconds max to vote"; 19:21 "Build" on mockup docs/mockups/arena_modes_v0.3.html; numbers: the recommended ones): while ReplicatedStorage.Hardpoint HpMode == "tdm" and script attribute
--   PrematchTdmEnabled ~= false (read per frame): TEAM DEATHMATCH / TAKE DOWN THE OTHER TEAM / FIRST TEAM TO <HpTdmLimit> KILLS ·
--   <HpClock / 60> MIN; the FIRST POINT pill is hidden. Hardpoint: the 1.1 texts.
-- v1.1 (camera fly-over, MDA-531, plan docs/plans/PREMATCH_LOCK_PAN_v1.0.md rule 6, mockup docs/mockups/prematch_pan_lock_v0.1.html;
--   Kepu 2026-11-13 18:23 "the camera should pan to the point then pan back to the dinos", pick "A · Fly over"): while the
--   character attribute PrematchPanning is true (PrematchCam 1.0 has the camera) the bottom chip reads "HELD UNTIL GO";
--   otherwise "HELD UNTIL GO · LOOK AROUND" as 1.0. Switch: script attribute PrematchChipPanEnabled (default true, read per frame).
-- v1.4 (TDM / FFA match start, Kepu 2026-12-08 19:23 "the countdown part ... Think of ways to make it better. Look at what
--   call of duty does"; 19:38 "Let's go with A" on mockup docs/mockups/prematch_tdm_ffa_v0.1 "A · Hero intro"): while
--   HpMode is "tdm" or "ffa" and script attribute PrematchBannerEnabled ~= false (read per frame) the count screen is:
--   * no dim (Dim fully clear); the 1.3 centre texts, number and FIRST POINT pill hidden.
--   * top centre (canvas y 14): a banner 490 wide (dark, yellow edge): the mode (TEAM DEATHMATCH / FREE FOR ALL, yellow 13),
--     the goal (TAKE DOWN THE OTHER TEAM / EVERY DINO FOR ITSELF, white 24), the rules (FIRST TEAM TO <HpTdmLimit> KILLS ·
--     <HpClock / 60> MIN / FIRST TO <HpFfaLimit> KILLS · TOP <PrematchFfaTopWin (3)> COUNT AS A WIN, light 10) and MATCH
--     BEGINS IN <n> (muted 10, number white 24) while more than 3 s are left.
--   * under it while more than 3 s are left: TDM = YOUR SQUAD (blue edge, your side PrSide of Practice PrRoster, you first in
--     yellow) VS ENEMY (red edge, the other side); FFA = every dino in a 2-wide grid as wide as the banner (clear of the HUD card),
--     YOU first in yellow, the rest light red.
--     Names upper case, at most 6 per side / 8 in the grid.
--   * the last 3 s: the number big in the middle (yellow, TextSize 100 with a UIScale of 1.6, x 1.3 on a phone, since text
--     stops at 100); then GO big (white) for GO_TIME; everything else hidden at GO.
--   * your name plate (bottom left): DisplayName (white 18) and <DINO> · <SKIN> SKIN (muted 10; character Species, skin =
--     character SkinApplied in ReplicatedStorage.SkinShared UniversalSkins / SkinCatalog, else CLASSIC) while the character
--     attribute PrematchHero is true (PrematchCam 1.1 hero push / wide).
--   The bottom chip is 1.1's. Hardpoint (or the switch off) = exactly 1.3. All new text is Silkscreen with FontSwap "keep".
--   Diagnostic: PrematchBannerState ("off" / "tdm" / "ffa").
local CANVAS_W, CANVAS_H = 1000, 562
local GO_TIME = 1
local PHONE_ASPECT, PHONE_TF = 1.9, 1.3
local YELLOW = Color3.fromRGB(255, 200, 50)
local LIGHT = Color3.fromRGB(213, 221, 232)
local MUTED = Color3.fromRGB(147, 162, 182)
local DARK = Color3.fromRGB(13, 18, 24)
local SILK = Font.new("rbxassetid://12187371840", Enum.FontWeight.Bold)

script:SetAttribute("PrematchCountdownVersion", VERSION)
if script:GetAttribute("PrematchCountdownEnabled") == nil then script:SetAttribute("PrematchCountdownEnabled", true) end

local player = Players.LocalPlayer
local hp = ReplicatedStorage:WaitForChild("Hardpoint", 60)
if not hp then return end
local shared = ReplicatedStorage:FindFirstChild("HardpointShared")
local okH, H = pcall(function() return shared and require(shared:WaitForChild("HardpointRules", 10)) end)
local LIMIT = (okH and H and H.LIMIT) or 250

local gui = Instance.new("ScreenGui")
gui.Name = "PrematchCountdown"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 7
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local dim = Instance.new("Frame")
dim.Name = "Dim"
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.new(0, 0, 0)
dim.BackgroundTransparency = 0.62
dim.BorderSizePixel = 0
dim.Parent = gui

local canvas = Instance.new("Frame")
canvas.Name = "Canvas"
canvas.AnchorPoint = Vector2.new(0.5, 0.5)
canvas.Position = UDim2.fromScale(0.5, 0.5)
canvas.Size = UDim2.fromOffset(CANVAS_W, CANVAS_H)
canvas.BackgroundTransparency = 1
canvas.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = canvas

local labels = {} -- {label, base size}
local function label(name, size, color, y, h)
	local l = Instance.new("TextLabel")
	l.Name = name
	l:SetAttribute("FontSwap", "keep")
	l.BackgroundTransparency = 1
	l.FontFace = SILK
	l.TextColor3 = color
	l.TextStrokeTransparency = 0.55
	l.TextStrokeColor3 = Color3.new(0, 0, 0)
	l.TextSize = size
	l.Size = UDim2.new(1, 0, 0, h or size + 8)
	l.Position = UDim2.fromOffset(0, y)
	l.Parent = canvas
	table.insert(labels, {l = l, size = size})
	return l
end
local mode = label("Mode", 14, YELLOW, 168)
mode.Text = "HARDPOINT"
local obj = label("Objective", 26, Color3.new(1, 1, 1), 190)
obj.Text = "CAPTURE AND HOLD THE HARDPOINT"
local how = label("Score", 12, LIGHT, 226)
how.Text = ("+1 PER SECOND PER DINO ON THE POINT · FIRST TO %d"):format(LIMIT)
local begins = label("Begins", 12, LIGHT, 262)
begins.Text = "MATCH BEGINS IN"
local num = label("Number", 90, Color3.new(1, 1, 1), 280, 100)
num.TextStrokeTransparency = 0.4

local pill = Instance.new("Frame")
pill.Name = "FirstPoint"
pill.AnchorPoint = Vector2.new(0.5, 0)
pill.Position = UDim2.fromOffset(CANVAS_W / 2, 392)
pill.AutomaticSize = Enum.AutomaticSize.X
pill.Size = UDim2.fromOffset(0, 30)
pill.BackgroundColor3 = DARK
pill.BackgroundTransparency = 0.18
pill.Parent = canvas
local pc = Instance.new("UICorner")
pc.CornerRadius = UDim.new(1, 0)
pc.Parent = pill
local ps = Instance.new("UIStroke")
ps.Color = YELLOW
ps.Thickness = 1.5
ps.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ps.Parent = pill
local pp = Instance.new("UIPadding")
pp.PaddingLeft, pp.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
pp.Parent = pill
local pl = Instance.new("UIListLayout")
pl.FillDirection = Enum.FillDirection.Horizontal
pl.VerticalAlignment = Enum.VerticalAlignment.Center
pl.Padding = UDim.new(0, 8)
pl.SortOrder = Enum.SortOrder.LayoutOrder
pl.Parent = pill
local diamond = Instance.new("Frame")
diamond.Name = "Diamond"
diamond.LayoutOrder = 1
diamond.Size = UDim2.fromOffset(11, 11)
diamond.Rotation = 45
diamond.BackgroundColor3 = YELLOW
diamond.BorderSizePixel = 0
diamond.Parent = pill
local pillText = Instance.new("TextLabel")
pillText.Name = "Text"
pillText:SetAttribute("FontSwap", "keep")
pillText.LayoutOrder = 2
pillText.BackgroundTransparency = 1
pillText.FontFace = SILK
pillText.TextColor3 = Color3.new(1, 1, 1)
pillText.TextSize = 12
pillText.AutomaticSize = Enum.AutomaticSize.X
pillText.Size = UDim2.fromOffset(0, 30)
pillText.Parent = pill
table.insert(labels, {l = pillText, size = 12})

local held = Instance.new("TextLabel")
held.Name = "Held"
held:SetAttribute("FontSwap", "keep")
held.AnchorPoint = Vector2.new(0.5, 1)
held.Position = UDim2.new(0.5, 0, 1, -24)
held.AutomaticSize = Enum.AutomaticSize.X
held.Size = UDim2.fromOffset(0, 22)
held.BackgroundColor3 = DARK
held.BackgroundTransparency = 0.25
held.FontFace = SILK
held.TextColor3 = MUTED
held.TextSize = 10
held.Text = "HELD UNTIL GO · LOOK AROUND"
held.Parent = canvas
local hc = Instance.new("UICorner")
hc.CornerRadius = UDim.new(0, 5)
hc.Parent = held
local hpad = Instance.new("UIPadding")
hpad.PaddingLeft, hpad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
hpad.Parent = held
table.insert(labels, {l = held, size = 10})

-- ---------- v1.4: TDM / FFA banner ----------
local B14 = {}
do
	if script:GetAttribute("PrematchBannerEnabled") == nil then script:SetAttribute("PrematchBannerEnabled", true) end
	if script:GetAttribute("PrematchFfaTopWin") == nil then script:SetAttribute("PrematchFfaTopWin", 3) end
	local BLUE = Color3.fromRGB(90, 160, 255)
	local RED = Color3.fromRGB(255, 77, 94)
	local PINK = Color3.fromRGB(255, 179, 186)
	local function corner(p, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = p end
	local function pad(p, t, b, l, r)
		local u = Instance.new("UIPadding")
		u.PaddingTop, u.PaddingBottom, u.PaddingLeft, u.PaddingRight = UDim.new(0, t), UDim.new(0, b), UDim.new(0, l), UDim.new(0, r)
		u.Parent = p
	end
	local function list(p, dir, gap, align)
		local l = Instance.new("UIListLayout")
		l.FillDirection = dir
		l.Padding = UDim.new(0, gap)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.HorizontalAlignment = align or Enum.HorizontalAlignment.Center
		l.VerticalAlignment = Enum.VerticalAlignment.Center
		l.Parent = p
		return l
	end
	local function box(name, parent, order)
		local f = Instance.new("Frame")
		f.Name = name
		f.LayoutOrder = order or 0
		f.BackgroundColor3 = DARK
		f.BorderSizePixel = 0
		f.Parent = parent
		return f
	end
	local function text(name, parent, size, color, order, xAlign)
		local l = Instance.new("TextLabel")
		l.Name = name
		l:SetAttribute("FontSwap", "keep")
		l.LayoutOrder = order or 0
		l.BackgroundTransparency = 1
		l.FontFace = SILK
		l.TextColor3 = color
		l.TextSize = size
		l.TextStrokeTransparency = 0.7
		l.TextXAlignment = xAlign or Enum.TextXAlignment.Center
		l.AutomaticSize = Enum.AutomaticSize.XY
		l.Size = UDim2.fromOffset(0, 0)
		l.Parent = parent
		table.insert(labels, {l = l, size = size})
		return l
	end
	-- top stack
	local top = Instance.new("Frame")
	top.Name = "Top14"
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.fromOffset(CANVAS_W / 2, 14)
	top.AutomaticSize = Enum.AutomaticSize.XY
	top.Size = UDim2.fromOffset(0, 0)
	top.BackgroundTransparency = 1
	top.Visible = false
	top.Parent = canvas
	list(top, Enum.FillDirection.Vertical, 7)
	B14.top = top
	local banner = box("Banner", top, 1)
	banner.BackgroundTransparency = 0.16
	banner.Size = UDim2.fromOffset(490, 0)
	banner.AutomaticSize = Enum.AutomaticSize.Y
	corner(banner, 12)
	local st = Instance.new("UIStroke")
	st.Color = YELLOW
	st.Transparency = 0.45
	st.Thickness = 1.5
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = banner
	pad(banner, 9, 10, 14, 14)
	list(banner, Enum.FillDirection.Vertical, 3)
	B14.mode = text("Mode", banner, 13, YELLOW, 1)
	B14.goal = text("Goal", banner, 24, Color3.new(1, 1, 1), 2)
	B14.rules = text("Rules", banner, 10, LIGHT, 3)
	local row = Instance.new("Frame")
	row.Name = "Count"
	row.LayoutOrder = 4
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Size = UDim2.fromOffset(0, 0)
	row.Parent = banner
	list(row, Enum.FillDirection.Horizontal, 10)
	B14.count = row
	local cl = text("Label", row, 10, MUTED, 1)
	cl.Text = "MATCH BEGINS IN"
	B14.n = text("N", row, 24, Color3.new(1, 1, 1), 2)
	-- TDM sides
	local vs = Instance.new("Frame")
	vs.Name = "Teams"
	vs.LayoutOrder = 2
	vs.BackgroundTransparency = 1
	vs.AutomaticSize = Enum.AutomaticSize.XY
	vs.Size = UDim2.fromOffset(0, 0)
	vs.Parent = top
	list(vs, Enum.FillDirection.Horizontal, 12)
	B14.vs = vs
	B14.sides = {}
	for i, def in ipairs({{"Squad", "YOUR SQUAD", BLUE, Enum.TextXAlignment.Left}, {"Enemy", "ENEMY", RED, Enum.TextXAlignment.Right}}) do
		local p = box(def[1], vs, i == 1 and 1 or 3)
		p.BackgroundTransparency = 0.22
		p.Size = UDim2.fromOffset(190, 0)
		p.AutomaticSize = Enum.AutomaticSize.Y
		corner(p, 9)
		local bar = Instance.new("Frame")
		bar.Name = "Edge"
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = def[3]
		bar.Size = UDim2.new(0, 4, 1, 0)
		bar.Position = i == 1 and UDim2.fromScale(0, 0) or UDim2.new(1, -4, 0, 0)
		bar.Parent = p
		local inner = Instance.new("Frame")
		inner.Name = "List"
		inner.BackgroundTransparency = 1
		inner.Size = UDim2.new(1, 0, 0, 0)
		inner.AutomaticSize = Enum.AutomaticSize.Y
		inner.Parent = p
		pad(inner, 6, 7, 13, 13)
		list(inner, Enum.FillDirection.Vertical, 2, i == 1 and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right)
		local h = text("Head", inner, 9, def[3], 0, def[4])
		h.Text = def[2]
		local names = {}
		for n = 1, 6 do names[n] = text("Name" .. n, inner, 9, LIGHT, n, def[4]) names[n].Visible = false end
		B14.sides[i] = names
	end
	local vsx = text("VS", vs, 16, Color3.new(1, 1, 1), 2)
	vsx.Text = "VS"
	-- FFA grid
	local grid = box("Field", top, 3)
	grid.BackgroundTransparency = 0.22
	grid.Size = UDim2.fromOffset(2 * 225 + 12 + 28, 0)
	grid.AutomaticSize = Enum.AutomaticSize.Y
	corner(grid, 9)
	pad(grid, 7, 7, 14, 14)
	local gl = Instance.new("UIGridLayout")
	gl.CellSize = UDim2.fromOffset(225, 16)
	gl.CellPadding = UDim2.fromOffset(12, 3)
	gl.FillDirectionMaxCells = 2
	gl.SortOrder = Enum.SortOrder.LayoutOrder
	gl.Parent = grid
	B14.grid = grid
	B14.cells = {}
	for n = 1, 8 do
		local c = text("Dino" .. n, grid, 9, PINK, n, Enum.TextXAlignment.Left)
		c.AutomaticSize = Enum.AutomaticSize.None
		c.TextTruncate = Enum.TextTruncate.AtEnd
		B14.cells[n] = c
	end
	-- big number / GO
	local big = text("Big", canvas, 110, YELLOW, 0)
	big.AutomaticSize = Enum.AutomaticSize.None
	table.remove(labels, #labels) -- sized by its own UIScale (text stops at 100)
	big.TextSize = 100
	big.AnchorPoint = Vector2.new(0.5, 0.5)
	big.Position = UDim2.fromOffset(CANVAS_W / 2, CANVAS_H / 2)
	big.Size = UDim2.fromOffset(400, 120)
	B14.bigScale = Instance.new("UIScale")
	B14.bigScale.Parent = big
	big.TextStrokeTransparency = 0.45
	big.Visible = false
	B14.big = big
	-- name plate
	local plate = box("Plate", canvas, 0)
	plate.AnchorPoint = Vector2.new(0, 1)
	plate.Position = UDim2.new(0, 48, 1, -150)
	plate.BackgroundTransparency = 0.18
	plate.AutomaticSize = Enum.AutomaticSize.XY
	plate.Size = UDim2.fromOffset(0, 0)
	plate.Visible = false
	corner(plate, 7)
	pad(plate, 7, 8, 16, 14)
	local pbar = Instance.new("Frame")
	pbar.Name = "Edge"
	pbar.BorderSizePixel = 0
	pbar.BackgroundColor3 = YELLOW
	pbar.Size = UDim2.new(0, 4, 1, 0)
	pbar.Parent = plate
	local pin = Instance.new("Frame")
	pin.Name = "Text"
	pin.BackgroundTransparency = 1
	pin.AutomaticSize = Enum.AutomaticSize.XY
	pin.Size = UDim2.fromOffset(0, 0)
	pin.Parent = plate
	list(pin, Enum.FillDirection.Vertical, 2, Enum.HorizontalAlignment.Left)
	B14.pname = text("Name", pin, 18, Color3.new(1, 1, 1), 1, Enum.TextXAlignment.Left)
	B14.psub = text("Sub", pin, 10, MUTED, 2, Enum.TextXAlignment.Left)
	B14.plate = plate
end

local rosterRaw, roster = nil, nil
local function rosterNow()
	local pr = ReplicatedStorage:FindFirstChild("Practice")
	local raw = pr and pr:GetAttribute("PrRoster")
	if raw ~= rosterRaw then
		rosterRaw = raw
		local ok, r = pcall(function() return HttpService:JSONDecode(raw or "") end)
		roster = (ok and type(r) == "table") and r or nil
	end
	return roster
end
local function isMe(e) return type(e) == "table" and e.kind == "human" and tonumber(e.userId) == player.UserId end
local function upName(e) return string.upper(tostring(type(e) == "table" and e.name or "")) end

local skinMods = nil
local function skinLine(char)
	local sp = char and char:GetAttribute("Species") or player:GetAttribute("DinoSpecies")
	local id = char and char:GetAttribute("SkinApplied")
	if not skinMods then
		skinMods = {}
		local f = ReplicatedStorage:FindFirstChild("SkinShared")
		for _, n in ipairs({"UniversalSkins", "SkinCatalog"}) do
			local m = f and f:FindFirstChild(n)
			if m then
				local ok, r = pcall(require, m)
				if ok and type(r) == "table" then skinMods[n] = r end
			end
		end
	end
	local US, SC = skinMods.UniversalSkins, skinMods.SkinCatalog
	local dino = (US and US.DINO_NAMES and US.DINO_NAMES[sp]) or string.upper(tostring(sp or "DINO"))
	local sk = nil
	if type(id) == "string" then
		local ok, s = pcall(function() return (US and US.get and US.get(id)) or (SC and SC.get and SC.get(sp, id)) end)
		sk = ok and s or nil
	end
	local skin = (type(sk) == "table" and sk.name) and string.upper(sk.name) or "CLASSIC"
	return dino .. " · " .. skin .. " SKIN"
end

local function banner14(showCount, showGo, left) -- v1.4, called at the end of every shown frame
	local m = hp:GetAttribute("HpMode")
	local on = (m == "tdm" or m == "ffa") and script:GetAttribute("PrematchBannerEnabled") ~= false
	B14.top.Visible = on and not showGo
	B14.big.Visible = on and (showGo or (showCount and left <= 3))
	if not on then
		B14.plate.Visible = false
		num.Visible = true
		if script:GetAttribute("PrematchBannerState") ~= "off" then script:SetAttribute("PrematchBannerState", "off") end
		return
	end
	if script:GetAttribute("PrematchBannerState") ~= m then script:SetAttribute("PrematchBannerState", m) end
	dim.BackgroundTransparency = 1
	for _, l in ipairs({mode, obj, how, begins, num, pill}) do l.Visible = false end
	local tdm = m == "tdm"
	local clockMin = math.floor((tonumber(hp:GetAttribute("HpClock")) or 600) / 60 + 0.5)
	local mt = tdm and "TEAM DEATHMATCH" or "FREE FOR ALL"
	if B14.mode.Text ~= mt then
		B14.mode.Text = mt
		B14.goal.Text = tdm and "TAKE DOWN THE OTHER TEAM" or "EVERY DINO FOR ITSELF"
	end
	local rules = tdm and ("FIRST TEAM TO %d KILLS · %d MIN"):format(tonumber(hp:GetAttribute("HpTdmLimit")) or 30, clockMin)
		or ("FIRST TO %d KILLS · TOP %d COUNT AS A WIN"):format(tonumber(hp:GetAttribute("HpFfaLimit")) or 20,
			tonumber(script:GetAttribute("PrematchFfaTopWin")) or 3)
	if B14.rules.Text ~= rules then B14.rules.Text = rules end
	local early = showCount and left > 3
	B14.count.Visible = early
	local ns = tostring(math.max(left, 1))
	if B14.n.Text ~= ns then B14.n.Text = ns end
	local bt = showGo and "GO" or ns
	if B14.big.Text ~= bt then B14.big.Text = bt end
	B14.big.TextColor3 = showGo and Color3.new(1, 1, 1) or YELLOW
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(CANVAS_W, CANVAS_H)
	B14.bigScale.Scale = 1.6 * ((vp.X / math.max(vp.Y, 1) >= PHONE_ASPECT) and PHONE_TF or 1)
	-- lists
	B14.vs.Visible = early and tdm
	B14.grid.Visible = early and not tdm
	if early then
		local r = rosterNow() or {}
		local A, Bs = type(r.A) == "table" and r.A or {}, type(r.B) == "table" and r.B or {}
		if tdm then
			local mine, theirs = A, Bs
			if player:GetAttribute("PrSide") == "B" then mine, theirs = Bs, A end
			for si, src in ipairs({mine, theirs}) do
				local order = {}
				for _, e in ipairs(src) do if isMe(e) then table.insert(order, 1, e) else table.insert(order, e) end end
				for n, lab in ipairs(B14.sides[si]) do
					local e = order[n]
					lab.Visible = e ~= nil
					if e then
						local t = upName(e)
						if lab.Text ~= t then lab.Text = t end
						lab.TextColor3 = isMe(e) and YELLOW or LIGHT
					end
				end
			end
		else
			local order = {}
			for _, src in ipairs({A, Bs}) do
				for _, e in ipairs(src) do if isMe(e) then table.insert(order, 1, e) else table.insert(order, e) end end
			end
			for n, lab in ipairs(B14.cells) do
				local e = order[n]
				lab.Visible = e ~= nil
				if e then
					local t = isMe(e) and "YOU" or upName(e)
					if lab.Text ~= t then lab.Text = t end
					lab.TextColor3 = isMe(e) and YELLOW or Color3.fromRGB(255, 179, 186)
				end
			end
		end
	end
	-- name plate
	local char = player.Character
	local hero = not showGo and char ~= nil and char:GetAttribute("PrematchHero") == true
	B14.plate.Visible = hero
	if hero then
		local nm = string.upper(player.DisplayName)
		if B14.pname.Text ~= nm then B14.pname.Text = nm end
		local sub = skinLine(char)
		if B14.psub.Text ~= sub then B14.psub.Text = sub end
	end
end

local function firstPointName()
	local ok, list = pcall(function() return HttpService:JSONDecode(hp:GetAttribute("HpPoints") or "[]") end)
	local p = ok and type(list) == "table" and list[1]
	return p and string.upper(tostring(p.name)) or ""
end

local goUntil = 0
local lastTf = nil
local wasWarm = false
local function setState(s) if script:GetAttribute("PrematchCountdownState") ~= s then script:SetAttribute("PrematchCountdownState", s) end end

RunService.RenderStepped:Connect(function()
	local pr = ReplicatedStorage:FindFirstChild("Practice")
	local on = script:GetAttribute("PrematchCountdownEnabled") ~= false and pr ~= nil and pr:GetAttribute("PrPrematch") == true
		and player:GetAttribute("InMenu") ~= true
	local phase = hp:GetAttribute("HpPhase")
	local t = workspace:GetServerTimeNow()
	if on and wasWarm and phase == "live" and goUntil == 0 then goUntil = t + GO_TIME end
	wasWarm = on and phase == "warmup"
	if phase ~= "live" then goUntil = 0 end
	local showCount = on and phase == "warmup"
	local showGo = on and goUntil > 0 and t < goUntil
	gui.Enabled = showCount or showGo
	if not gui.Enabled then setState("off") return end
	-- scale (phone text x 1.3)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(CANVAS_W, CANVAS_H)
	scale.Scale = math.min(vp.X / CANVAS_W, vp.Y / CANVAS_H)
	local tf = (vp.X / math.max(vp.Y, 1) >= PHONE_ASPECT) and PHONE_TF or 1
	if tf ~= lastTf then
		lastTf = tf
		for _, e in ipairs(labels) do e.l.TextSize = math.floor(e.size * tf + 0.5) end
	end
	local left = math.max(0, math.ceil((hp:GetAttribute("HpPointEndsAt") or t) - t))
	local text = showGo and "GO" or tostring(math.max(left, 1))
	if num.Text ~= text then num.Text = text end
	num.TextColor3 = (showGo or left <= 3) and YELLOW or Color3.new(1, 1, 1)
	for _, l in ipairs({mode, obj, how, begins, pill, held}) do l.Visible = not showGo end
	local tdm = hp:GetAttribute("HpMode") == "tdm" and script:GetAttribute("PrematchTdmEnabled") ~= false -- v1.2
	local mt = tdm and "TEAM DEATHMATCH" or "HARDPOINT"
	if mode.Text ~= mt then
		mode.Text = mt
		obj.Text = tdm and "TAKE DOWN THE OTHER TEAM" or "CAPTURE AND HOLD THE HARDPOINT"
		how.Text = tdm and ("FIRST TEAM TO %d KILLS · %d MIN"):format(tonumber(hp:GetAttribute("HpTdmLimit")) or 30,
			math.floor((tonumber(hp:GetAttribute("HpClock")) or 600) / 60 + 0.5))
			or ("+1 PER SECOND PER DINO ON THE POINT · FIRST TO %d"):format(LIMIT)
	end
	if tdm then pill.Visible = false end
	if hp:GetAttribute("HpMode") == "ffa" and script:GetAttribute("PrematchFfaEnabled") ~= false then -- v1.3
		mode.Text = "FREE FOR ALL"
		obj.Text = "EVERY DINO FOR ITSELF"
		how.Text = ("FIRST TO %d KILLS · %d MIN"):format(tonumber(hp:GetAttribute("HpFfaLimit")) or 20,
			math.floor((tonumber(hp:GetAttribute("HpClock")) or 600) / 60 + 0.5))
		pill.Visible = false
	end
	dim.BackgroundTransparency = showGo and 0.85 or 0.62
	local pt = "FIRST POINT · P1 " .. firstPointName()
	if pillText.Text ~= pt then pillText.Text = pt end
	banner14(showCount, showGo, left) -- v1.4
	setState(showGo and "go" or ("count " .. text))
end)
RunService.RenderStepped:Connect(function() -- v1.1: the chip while the camera flies
	local c = player.Character
	local panning = script:GetAttribute("PrematchChipPanEnabled") ~= false and c ~= nil and c:GetAttribute("PrematchPanning") == true
	local t = panning and "HELD UNTIL GO" or "HELD UNTIL GO · LOOK AROUND"
	if held.Text ~= t then held.Text = t end
end)
