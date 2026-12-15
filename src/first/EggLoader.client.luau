-- EggLoader v1.1 (Mecha Dino Arena) — the loading screen: a blocky egg in a mecha incubator that keeps cracking while
-- the game loads, then a baby T-Rex hatches and, 2 s later, the screen fades into the main menu (LocalScript in
-- ReplicatedFirst, all devices). MDA-93, plan docs/plans/EGG_LOADER_v1.0.md Task 1, mockup docs/mockups/egg_loading_options.html
-- option C "Mecha incubator" (Kepu 2026-10-29: "a load screen in between with a Dino egg hatching and a baby Dino sitting
-- inside looking all cute. The egg should keep cracking until the Dino baby comes out then 2 seconds after that the game
-- should be fully loaded in the background"; "I like the incubator"; answers: join + every place hop, cracks until loaded,
-- always a baby T-Rex, at least 3 seconds, hatch anyway after 45 s, check the trip live).
-- Drawn only from Frames / TextLabels (no images), so it shows on the first frame of a join; Roblox's default loading
--   screen is removed (ReplicatedFirst:RemoveDefaultLoadingScreen).
-- Layout (ScreenGui "EggLoader", DisplayOrder 100, IgnoreGuiInset, ResetOnSpawn false; ch = height / 100, cw = width / 100):
--   backdrop rgb(16, 20, 29) -> rgb(26, 33, 48) -> rgb(14, 18, 25) (top to bottom) with a faint volt grid every 6ch;
--   left (x 6cw, centred, max 30cw): "MECHA DINO" (yellow, 0.42 x title) over "ARENA" (FredokaOne 6ch), caption (volt,
--     GothamBlack max(2.2ch, 11 px)), tip (grey-blue, max(2ch, 11 px));
--   centre pod 46ch x 70ch (top max(13ch, top bar + 8ch)): lid (x 2ch .. 44ch, 7ch tall, rgb(58, 67, 80), two orange
--     2ch lights), glass (x 6ch .. 40ch, y 7ch .. 60ch, 0.6ch frame, volt glow), base (bottom 3ch, 8ch tall); the egg box
--     26ch x 34ch, 11ch above the pod bottom;
--   right gauge (x 7cw from the right, centred): tube 4ch x 44ch with a volt fill, the % under it (FredokaOne).
-- Egg (the mockup's 18 x 24 grid of 8-unit cells, canvas -40 .. 184 x -60 .. 202 units, scaled to the box): shaded
--   cream cells with spots; the top cells above a zigzag split line form two halves (TopL / TopR); the inside of the shell
--   (3 dark rows under the split) is hidden until the hatch; the baby T-Rex (big head, big blinking eyes, blush, tiny
--   arms) sits 60 units down behind the lower shell; 5 crack lines (dark, 3 units thick).
-- Sequence:
--   * loading: progress p (0..1) every frame, never going down: before Loaded p = min(0.95, max(timeCurve, assetPart)),
--     timeCurve = 0.95 (1 - e^(-t / 6)), assetPart = 0.95 (1 - ContentProvider.RequestQueueSize / largest queue seen)
--     (0 while no queue was seen). Cracks appear at p >= 0.12 / 0.3 / 0.5 / 0.7 / 0.9; the egg rocks on its bottom
--     (level 1 above 0.1: +-2 degrees every 1.6 s, level 2 above 0.45: every 0.9 s, level 3 above 0.8: +-5 every 0.7 s).
--   * Loaded = game:IsLoaded(), LocalPlayer.Character exists, and (when ModeServer is on: the player attribute InMenu is
--     set within 10 s) MainMenuOpen == true. Or 45 s (TIMEOUT) after the screen appeared: EggLoaderLoadReason "timeout".
--   * once Loaded and at least MIN_CRACK (3) s after the screen appeared: p rises to 1 over 0.4 s, then the hatch: the
--     cracks go, the lid lifts 10ch (0.9 s, bounce), the two top halves fly off and fade (0.9 s), the inside shows, the
--     baby rises to sit in the shell (0.7 s, bounce) and starts bobbing / blinking; caption "HATCHED!" (join) or
--     "WELCOME TO THE ARENA!" / "WELCOME TO THE SANDBOX!" (after a trip); 2 s (HOLD); then a dark cover fades in (0.3 s),
--     the screen is removed and the cover fades out (0.3 s) onto the menu.
-- Trips (MainMenu 1.1): BindableFunction ReplicatedFirst.EggLoader.Show(target) ("Arena" / "Sandbox") puts up a fresh
--   egg with the caption "TRAVELING TO ARENA" / "TRAVELING TO SANDBOX" that keeps cracking (time curve only, no hatch)
--   and returns the ScreenGui for TeleportService:SetTeleportGui (its attribute EggLoaderTarget = target);
--   Hide() takes it down (teleport failed). On arrival TeleportService:GetArrivingTeleportGui() (if any) gives the target:
--   the caption reads "TRAVELING TO ..." while loading and "WELCOME TO THE ..." when it hatches; the arriving gui is
--   destroyed. Replay() runs the join sequence again (test).
-- Switch: script attribute EggLoaderEnabled (default true), read at start; false -> Roblox's default loading screen.
-- Diagnostics (LocalPlayer attributes, this client): EggLoaderVersion, EggLoaderState ("loading" / "hatching" /
--   "hatched" / "fading" / "done" / "travel" / "off"), EggLoaderProgress (0.01), EggLoaderCracks (0..5),
--   EggLoaderLoadReason ("loaded" / "timeout"), EggLoaderShownFor (s, at the hatch), EggLoaderTrip ("" / "Arena" /
--   "Sandbox").
-- v1.1 (Kepu 2026-10-29: "when I load up the game it should go to the main menu ... when I click on arena or bots it should
--   show the loading screen to allow the island to load"; answers: join = a plain menu-coloured screen, the Arena trip
--   goes straight into play). Four modes:
--   * "splash" (join without a trip): the same backdrop and grid, "MECHA DINO" / "ARENA" centred (title 9ch), under it
--     "LOADING" (volt, max(2.4ch, 12)) with 0..3 dots cycling every 0.4 s and a 24ch x 0.8ch track with a 6ch volt bar
--     sweeping across it (1.2 s); no pod, gauge or tip. It ends with the fade (0.3 + 0.3 s) once the join rule holds
--     (below) and at least SPLASH_MIN (0.6) s have passed, or at TIMEOUT. Switch: script attribute EggLoaderSplashEnabled
--     (default true, read at start; false = the 1.0 egg on join).
--   * "play" (BindableFunction Play(target), MainMenu 1.3 SANDBOX / ARENA for this server's mode): the egg, caption
--     "LOADING SANDBOX" / "LOADING ARENA", hatches ("WELCOME TO THE ...!") once the island rule holds: InMenu == false,
--     ModeParkSlot == 0, the character's HumanoidRootPart exists and a ray 80 studs down from it (character excluded)
--     hits something; MIN_CRACK and TIMEOUT as before. Hide() also takes a "play" egg down.
--   * "arrive" (join after a trip, from the arriving teleport gui): the egg, caption "TRAVELING TO ...", hatches when
--     InMenu == false and the island rule holds (ModeServer 1.1 skips the menu for a trip), or, when InMenu == true,
--     MainMenuOpen == true (as 1.0); InMenu not set -> MENU_WAIT as before.
--   * "join" (splash switch off) and "travel": as 1.0.
--   Diagnostics: EggLoaderState adds "splash"; EggLoaderMode ("splash" / "join" / "play" / "arrive" / "travel").
-- v1.2 (Kepu 2026-11-12 16:20 "when I load onto a game mode sometimes the loading screen refreshes after being close to
--   complete"). Found: the trip shows two loaders. The "travel" egg on the server you leave cracks on the time curve (about
--   80 – 90% after 10 – 15 s) and Roblox keeps a still copy of it up during the teleport; on arrival this script builds a new
--   "arrive" egg that starts again at 0% with no cracks, so the bar jumps back. Now the bar carries over the trip: the
--   travel egg writes its progress on its ScreenGui (attribute EggLoaderCarry, every 0.01) so the teleport copy holds it, and
--   the arrive egg starts at that progress (cracks shown at once), or at ARRIVE_FLOOR (0.5) when the copy has none; from
--   there it only goes up, as before. Switch: script attribute EggLoaderCarryEnabled (default true, read at start; false =
--   1.1). Diagnostic: player EggLoaderArriveFrom (the progress the arrive egg started at).
-- v1.3 (Mode Loading, MDA-478, plan docs/plans/MODE_LOADING_v1.0.md T1; Kepu 2026-11-12 16:20 "we need separate loading
--   screens for the game modes", 16:28 pick "B" · Mode briefing, mockup docs/mockups/mode_loading_v0.1.html): the "travel",
--   "arrive" and "play" screens for the targets "Arena", "Bots" (also "Sandbox") and "Island" show a briefing over the pod:
--   * title (mode colour: Arena rgb(255,155,46), Bots rgb(255,214,64), Island rgb(95,224,200)) and a sub line top-left, a
--     "where" line top-right (grey);
--   * left: a map (sea, island, summit rock, the 5 points of HardpointRules.LAYOUT_B (copied here as POINTS; spec
--     tools/tests/EggLoaderMap.spec.luau checks the copy), SUMMIT label, blue / red spawn sides; Island: points dim and the
--     PORTALS spot);
--   * right: "HOW TO WIN" (3 lines per mode) and "YOUR SQUAD" / "BLUE TEAM" (the squad names carried over the trip, else
--     "YOU");
--   * bottom: "TIP: ..." (per mode, every 4 s), the % on the right with a small egg rocking left of it, a full-width bar in the
--     mode colour (fills with the same progress as 1.2; carried over the trip).
--   * Narrow screens (width < 700 px or width / height < 1.5): no map, the two cards side by side across the width.
--   * End: bar to 100%, the title line reads "READY", 0.6 s, then the same fade (no egg hatch).
--   The travel screen writes EggLoaderSquad ("NAME · DINO|..." of the players in your squad on this server, you first) on its
--   gui; the arrive screen reads it. Show(target) / Play(target) / arrival accept the new targets; anything else -> "Arena".
--   Font: Silkscreen (rbxassetid://12187371840, the FontSwap face). Switch: script attribute EggLoaderBriefingEnabled (default
--   true, read at start; false = 1.2's pod for every target). Diagnostic: player EggLoaderBrief ("arena" / "bots" /
--   "island" / "").
-- v1.4 (Kepu 2026-11-12 17:01 "all the loading screens show the hardpoint explanation but I didn't want it to be that way
--   just when you actually load into a match"): the map and HOW TO WIN only show on the match screens (ARENA, HARDPOINT VS
--   BOTS). The ISLAND screen keeps the title, sub line, YOUR SQUAD (where the map was), the tips and the bar. And a "Sandbox"
--   target on a hub server (ReplicatedStorage ServerKind "hub") in the "play" mode (the menu's PLAY onto the island) shows the
--   ISLAND screen, not VS BOTS (1.3 showed the bots briefing when you pressed PLAY on the island; a portal trip to the bots
--   still passes "Sandbox" in the "travel" mode and keeps VS BOTS). Switch: script attribute
--   EggLoaderMatchOnlyEnabled (default true, read at start; false = 1.3).
-- v1.5 (Kepu 2026-11-12 17:07 "The regular load should be the Dino egg, I never told you to remove it"): every load that is
--   not a match (the ISLAND target: back to island, the automatic trip home, and PLAY on a hub server) shows the egg pod again
--   (the 1.2 look: "TRAVELING TO ISLAND" / "LOADING SANDBOX", the hatch). The briefing stays only on ARENA and HARDPOINT VS
--   BOTS. Switch: script attribute EggLoaderIslandEggEnabled (default true, read at start; false = 1.4's slim island screen).
-- v1.6 (Kepu 2026-11-12 17:54 "the loading screen for hard point doesn't even explain how to win the game ... Look at how other
--   games do their game mode explanations ... Just explain how to win like other games"; CoD's own Hardpoint text: capture and
--   hold the position to earn points, it rotates, first to the score limit): the ARENA and HARDPOINT VS BOTS screens say only
--   how to win: sub line "CAPTURE AND HOLD THE HARDPOINT", HOW TO WIN "HOLD THE HARDPOINT TO SCORE" / "IT MOVES EVERY 60
--   SECONDS" / "FIRST TEAM TO 250 WINS", tips about scoring only; no top-right line. Switch: script attribute
--   EggLoaderWinTextEnabled (default true, read at start; false = the 1.3 text).
-- v1.7 (first-time flow, MDA-563, plan docs/plans/FIRST_TIME_FLOW_v1.0.md Task 5, ADR-013; found in the Studio check 2026-11-22:
--   a new player's menu stays closed for the tutorial, so the join egg waited for MainMenuOpen until the 45 s timeout): while
--   InMenu == true, the join also counts as loaded once the player attribute TutStep > 0 (TutorialServer 1.0 started the flow;
--   the Tutorial screens take over from the egg). Switch: script attribute EggLoaderTutorialEnabled (default true, read per
--   check; false = 1.6).
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")

local VERSION = "1.1"
VERSION = "1.2" -- v1.2 the bar carries over a trip
if script:GetAttribute("EggLoaderTutorialEnabled") == nil then script:SetAttribute("EggLoaderTutorialEnabled", true) end -- v1.7
VERSION = "1.3" -- v1.3 mode briefing screens
VERSION = "1.4" -- v1.4 match briefing only on match screens
VERSION = "1.5" -- v1.5 the egg on every non-match load
VERSION = "1.6" -- v1.6 how to win only
VERSION = "1.7" -- v1.7 the tutorial takes over from the join egg
VERSION = "1.8" -- v1.8 the baby has one mouth
VERSION = "1.9" -- v1.9 look A, one screen per trip, status words
VERSION = "1.10" -- v1.10 the Arena briefing names its three modes
VERSION = "1.11" -- v1.11 Biome Wheel map on the briefing
-- v1.11 (Island 4.0 Biome Wheel, MDA-676, plan docs/plans/ISLAND_V4_BIOME_WHEEL_v1.0.md Task 4): when ReplicatedStorage
--   attribute IslandMapVersion (set by tools/island_v4_install.luau) has a major number of 4 or more when a briefing is built,
--   and script attribute EggLoaderWheelMapEnabled ~= false (read per briefing), the briefing map draws the Biome Wheel: the
--   island, five biome blobs (Frost, Redwood, Mesa, Jungle, Swamp), Titan Peak in the middle labelled "TITAN PEAK", and the
--   points from HardpointRules 1.4 LAYOUT_C (POINTS_C); the ISLAND briefing's third tip reads "WADE THROUGH THE CREEKS: NO
--   SWIMMING NEEDED." (1.10: "SWIM ACROSS THE LAKES"). Attribute missing or under 4 -> the 1.10 map exactly.
-- v1.10 (Arena mode text, Kepu 2026-12-08 20:08 "Next" -> "Arena still says Hardpoint"; 21:19 "A" on mockup
--   docs/mockups/arena_mode_text_v0.1 "A · Three modes, no points"): Arena matches vote Hardpoint / Team Deathmatch / Free for
--   All (PracticeServer 1.17 / 1.18), so while script attribute EggLoaderArenaModesEnabled ~= false (read at start) the ARENA
--   briefing (BRIEF.arena) reads: sub "4V4 · YOU VOTE THE MODE WHEN YOU LAND"; the rules card is headed "THE MODES" (d.rulesHead)
--   with three rich-text lines, the mode name in its colour: HARDPOINT (yellow) · HOLD THE POINT, FIRST TO 250; TEAM DEATHMATCH
--   (blue) · FIRST TEAM TO 30 KILLS; FREE FOR ALL (red) · FIRST TO 20 KILLS, TOP 3 WIN (fixed numbers: HardpointRules LIMIT,
--   HardpointServer HpTdmLimit / HpFfaLimit / HpFfaTopWin defaults; this screen shows before the match server exists); the map
--   has no numbered points (d.noPoints: island, summit + SUMMIT label, lake, the blue / red sides); tips "THE VOTE TAKES 15
--   SECONDS · MOST VOTES WINS." / "BOTS FILL ANY EMPTY SEAT." / "YOUR SQUAD ALWAYS ENDS UP ON THE SAME TEAM.". The join tip
--   TIPS[2] ("in the Arena there are no bots") becomes "the Arena votes its mode: Hardpoint, Team Deathmatch or Free for All".
--   The card fit counts a rich label's ContentText (the text without tags). HARDPOINT VS BOTS (BRIEF.bots) is unchanged.
-- v1.9 (Load Screen v1.0, plan docs/plans/LOAD_SCREEN_v1.0.md, mockup docs/mockups/load_screen_v0.1.html; Kepu 2026-11-26 03:15 "nail
--   down the double loading screen problem that we keep having", 03:27 "make that load screen more professional", 03:37 "just do A.
--   i dont want the hatch to be for the arena loading screen we already have that"; red-team: "Allow the word", "Yes, build it"):
--   * Look A (script attribute EggLoaderLookAEnabled, default true, read per build) on the egg screens only (not the splash, not
--     the Arena / Bots briefing): no grid, pod glass / lid / base or side gauge; "MECHA DINO" over "ARENA" centred at the top, the
--     egg centred on a soft light (its bottom at 66% of the height), a slim bar (56% of the width, at least 260 px, 13 ch from the
--     bottom) with the status word on its left and the % on its right just above it, the tip centred under it. Cracks, rocking,
--     hatch and baby as before; the hatch line (HATCHED! / WELCOME TO THE ...!) shows in the status spot.
--   * One screen per trip (EggLoaderSeamlessEnabled, default true, read at start): on arrival the trip's teleport gui
--     (TeleportService:GetArrivingTeleportGui) is put on screen (PlayerGui, DisplayOrder 101) BEFORE
--     ReplicatedFirst:RemoveDefaultLoadingScreen, so there is no gap; the new screen builds under it with the same % (1.2), the
--     same tip (EggLoaderTipIdx on the travel gui) and a bar that moves on from that % (the time curve starts at it); once its
--     labels' fonts are loaded (ContentProvider:PreloadAsync, at most EggLoaderSwapWait (2) s) the copy is removed in one frame.
--     Diagnostic: player EggLoaderArriveCopy ("kept" / "timeout").
--   * Status words (EggLoaderStatusEnabled, default true, read per frame): the bar follows steps and stops at each step's cap
--     until the step is done: travel SAVING (0.2) -> TRAVELING (0.45); then LOADING (0.6, until game:IsLoaded) -> SPAWNING (0.75,
--     until the character has a root) -> LINEUP STARTING (pre-game lineup / intro) or ALMOST READY (0.95) -> READY (1). Egg
--     screens show the word in the status spot; the Arena / Bots briefing puts it in front of its tip ("JOINING  ·  TIP: ...").
--     Diagnostic: player EggLoaderWaitingFor = the first part of the load rule still failing ("game" / "character" / "inMenu" /
--     "parked" / "noGround" / "menu" / "menuWait", nil once loaded), for live hangs (MDA-598).
--   * Studio check fixes (same version): the bar rises at most EggLoaderBarRate (0.6) a second while the status words are on (the
--     asset part of the progress could jump it 54% -> 95% in one frame); the word reads LOADING (not READY) until the hatch starts;
--     the glow sits behind the egg (ZIndex 1) and is softer.
-- v1.8 (Kepu 2026-11-26 03:27 "the loading screen baby Dino has two mouths one on the front and teeth on the side"): the baby's face
--   looks forward (two eyes, two blush spots, the smile in the middle), but the 1.0 drawing also kept a side snout from the
--   mockup's profile (unit rects 100,40 28x28 snout, 104,60 24x8 jaw, 112,64 and 120,64 4x4 teeth). Those 4 are no longer drawn.
--   Switch: script attribute EggLoaderBabyFrontEnabled (default true, read per build; false = 1.7).
local ARRIVE_FLOOR = 0.5 -- v1.2
local MIN_CRACK = 3
local TIMEOUT = 45
local HOLD = 2
local MENU_WAIT = 10
local SPLASH_MIN = 0.6 -- v1.1
local GROUND_RAY = 80 -- v1.1
local CRACK_AT = {0.12, 0.3, 0.5, 0.7, 0.9}
local VOLT = Color3.fromRGB(127, 233, 255)
local YELLOW = Color3.fromRGB(255, 200, 50)
local ORANGE = Color3.fromRGB(255, 155, 46)
local METAL = Color3.fromRGB(58, 67, 80)
local TIP_GREY = Color3.fromRGB(143, 153, 170)
local TIPS = {
	'Tip: tap your dino in the menu to see its <font color="#ffc832">mech parts</font>.',
	'Tip: in the Arena there are <font color="#ffc832">no bots</font>. Watch for other dinos.',
	'Tip: <font color="#ffc832">Energy Shield</font> blocks a Shock Mine if it was up first.',
}

if script:GetAttribute("EggLoaderEnabled") == nil then script:SetAttribute("EggLoaderEnabled", true) end
if script:GetAttribute("EggLoaderSplashEnabled") == nil then script:SetAttribute("EggLoaderSplashEnabled", true) end -- v1.1
local splashOn = script:GetAttribute("EggLoaderSplashEnabled") ~= false -- v1.1
if script:GetAttribute("EggLoaderCarryEnabled") == nil then script:SetAttribute("EggLoaderCarryEnabled", true) end -- v1.2
local carryOn = script:GetAttribute("EggLoaderCarryEnabled") ~= false -- v1.2
if script:GetAttribute("EggLoaderBriefingEnabled") == nil then script:SetAttribute("EggLoaderBriefingEnabled", true) end -- v1.3
local briefOn = script:GetAttribute("EggLoaderBriefingEnabled") ~= false -- v1.3
if script:GetAttribute("EggLoaderMatchOnlyEnabled") == nil then script:SetAttribute("EggLoaderMatchOnlyEnabled", true) end -- v1.4
local matchOnly = script:GetAttribute("EggLoaderMatchOnlyEnabled") ~= false -- v1.4
if script:GetAttribute("EggLoaderIslandEggEnabled") == nil then script:SetAttribute("EggLoaderIslandEggEnabled", true) end -- v1.5
local islandEgg = script:GetAttribute("EggLoaderIslandEggEnabled") ~= false -- v1.5
for k, v in pairs({EggLoaderLookAEnabled = true, EggLoaderSeamlessEnabled = true, EggLoaderStatusEnabled = true, EggLoaderSwapWait = 2,
	EggLoaderBarRate = 0.6}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end -- v1.9
end
local player = Players.LocalPlayer
player:SetAttribute("EggLoaderVersion", VERSION)
if script:GetAttribute("EggLoaderEnabled") == false then
	player:SetAttribute("EggLoaderState", "off")
	return
end
local earlyCopy = nil -- v1.9: the trip's screen, on screen before the default loading screen goes (no gap)
if script:GetAttribute("EggLoaderSeamlessEnabled") ~= false then
	pcall(function() earlyCopy = TeleportService:GetArrivingTeleportGui() end)
	if earlyCopy then
		pcall(function()
			earlyCopy.DisplayOrder = 101
			earlyCopy.Parent = player:WaitForChild("PlayerGui")
		end)
	end
end
ReplicatedFirst:RemoveDefaultLoadingScreen()
local pg = player:WaitForChild("PlayerGui")

-- ---------- egg data (same numbers as the mockup) ----------
local COLS, ROWS, CELL = 18, 24, 8
local CX0, CY0, CW, CH = -40, -60, 224, 262 -- canvas in egg units
local function splitAt(c)
	local m = c % 4
	local v = 10
	if m >= 2 then v += 1 end
	if m == 1 then v -= 1 end
	return v
end
local SPOTS = {["5,6"] = true, ["6,6"] = true, ["11,8"] = true, ["12,8"] = true, ["12,9"] = true, ["4,14"] = true,
	["13,15"] = true, ["14,15"] = true, ["8,18"] = true, ["9,18"] = true, ["6,11"] = true, ["10,4"] = true}
local function eggCells()
	local cells = {}
	local cx, cy, b = COLS / 2, ROWS * 0.56, ROWS * 0.5
	for r = 0, ROWS - 1 do
		local dy = (r + 0.5 - cy) / b
		if math.abs(dy) < 1 then
			local half = (COLS / 2) * math.sqrt(1 - dy * dy)
			if r + 0.5 < cy then half *= 1 - 0.18 * ((cy - r - 0.5) / b) end
			for c = 0, COLS - 1 do
				local dx = c + 0.5 - cx
				if math.abs(dx) <= half then table.insert(cells, {c, r, dx / half, dy}) end
			end
		end
	end
	return cells
end
local function shade(c, r, nx, ny)
	if SPOTS[c .. "," .. r] then return Color3.fromRGB(215, 185, 138) end
	local light = -nx * 0.6 - ny * 0.4
	if light > 0.45 then
		return Color3.fromRGB(255, 250, 240)
	elseif light > 0.05 then
		return Color3.fromRGB(246, 236, 216)
	elseif light > -0.4 then
		return Color3.fromRGB(234, 220, 191)
	else
		return Color3.fromRGB(217, 199, 164)
	end
end
local CRACKS = {
	{{64, 40}, {72, 56}, {64, 64}, {76, 80}},
	{{104, 96}, {96, 108}, {108, 116}, {100, 132}},
	{{40, 120}, {52, 128}, {44, 140}},
	{{116, 60}, {106, 72}, {118, 84}},
}
do -- the main crack along the split line (the one that opens)
	local main = {{8, 84}}
	for c = 0, COLS do table.insert(main, {c * CELL, splitAt(math.min(c, COLS - 1)) * CELL}) end
	table.insert(CRACKS, main)
end

-- ---------- building ----------
local function frame(parent, name, color, z)
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	if color then
		f.BackgroundColor3 = color
	else
		f.BackgroundTransparency = 1
	end
	f.ZIndex = z or 1
	f.Parent = parent
	return f
end
local function label(parent, name, font, color)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextColor3 = color
	l.Text = ""
	l.Parent = parent
	return l
end
-- a rect in egg units inside a full-canvas group
local function unitRect(parent, x, y, w, h, color, name)
	local f = frame(parent, name or "B", color)
	f.Position = UDim2.fromScale((x - CX0) / CW, (y - CY0) / CH)
	f.Size = UDim2.fromScale((w + 0.4) / CW, (h + 0.4) / CH)
	return f
end
local function group(parent, name, z)
	local g = frame(parent, name, nil, z)
	g.Size = UDim2.fromScale(1, 1)
	return g
end

-- ---------- v1.3: mode briefing (see the header) ----------
local SILK = Font.new("rbxassetid://12187371840", Enum.FontWeight.Bold)
local SILK_R = Font.new("rbxassetid://12187371840", Enum.FontWeight.Regular)
local POINTS = {{-100, -40}, {450, 150}, {285, -240}, {-280, -270}, {-450, 270}} -- HardpointRules.LAYOUT_B (x, z)
local briefSquad = nil -- the squad names read from the arriving teleport gui
local BRIEF_KEY = {Arena = "arena", Bots = "bots", Sandbox = "bots", Island = "island"}
local BRIEF = {
	arena = {col = Color3.fromRGB(255, 155, 46), title = "ARENA", sub = "HARDPOINT · PLAYERS VS PLAYERS", where = "ARENA SERVER",
		rules = {"STAND ON THE POINT: 1 A SECOND FOR EACH TEAMMATE ON IT", "THE POINT MOVES EVERY 60 S · 5 POINTS, ONE ON THE SUMMIT",
			"FIRST TO 250 WINS, OR THE LEADER WHEN THE CLOCK RUNS OUT"}, team = "YOUR SQUAD",
		tips = {"THE SUMMIT IS FAR: HEAD UP THE TRAIL BEFORE IT OPENS.", "YOUR SQUAD ALWAYS ENDS UP ON THE SAME TEAM.",
			"MVP GOES TO THE MOST KILLS AND TIME ON THE POINT."}},
	bots = {col = Color3.fromRGB(255, 214, 64), title = "HARDPOINT VS BOTS", sub = "5V5 · YOUR SQUAD + BOTS", where = "PRIVATE MATCH · MIXED BOTS",
		rules = {"SAME RULES AS THE ARENA, AGAINST BOTS", "EACH TEAM: 1 ELITE · 1 HARD · 2 NORMAL · 1 EASY",
			"ELITE BOTS DASH, PORTAL AND LEAP: WATCH THEM"}, team = "BLUE TEAM",
		tips = {"BOTS CLIMB THE MOUNTAIN TRAIL WHEN THE SUMMIT IS NEXT.", "PRACTICE XP IS 10% OF A REAL MATCH.",
			"PLAY AGAIN KEEPS YOUR SQUAD HERE."}},
	island = {col = Color3.fromRGB(95, 224, 200), title = "BACK TO ISLAND", sub = "THE HUB · NO FIGHTING NEAR THE PORTALS",
		where = "MECHA DINO ARENA · ISLAND",
		rules = {"WALK INTO A PORTAL TO START A MODE", "THE SQUAD LEADER TAKES THE WHOLE SQUAD",
			"FIGHTING IS ON ONCE YOU LEAVE THE SAFE RING"}, team = "YOUR SQUAD",
		tips = {"YOU LAND ON THE PORTAL ISLET, FACING THE PORTALS.", "OPEN THE LAB FROM THE MENU TO BUY PARTS.",
			"SWIM ACROSS THE LAKES: EVERY DINO CAN."}},
}
-- v1.6: how to win, nothing else (see the header)
if script:GetAttribute("EggLoaderWinTextEnabled") == nil then script:SetAttribute("EggLoaderWinTextEnabled", true) end
if script:GetAttribute("EggLoaderWinTextEnabled") ~= false then
	for _, k in ipairs({"arena", "bots"}) do
		local d = BRIEF[k]
		d.sub = "CAPTURE AND HOLD THE HARDPOINT"
		d.where = ""
		d.rules = {"HOLD THE HARDPOINT TO SCORE", "IT MOVES EVERY 60 SECONDS", "FIRST TEAM TO 250 WINS"}
		d.tips = {"EVERY TEAMMATE ON THE POINT ADDS A POINT A SECOND.", "AN ENEMY ON THE POINT STOPS ALL SCORING.",
			"GET TO THE NEXT POINT BEFORE IT OPENS."}
	end
end
-- v1.10: the Arena names its three modes (see the header)
if script:GetAttribute("EggLoaderArenaModesEnabled") == nil then script:SetAttribute("EggLoaderArenaModesEnabled", true) end
if script:GetAttribute("EggLoaderArenaModesEnabled") ~= false then
	local d = BRIEF.arena
	d.sub = "4V4 \u{00B7} YOU VOTE THE MODE WHEN YOU LAND"
	d.rulesHead = "THE MODES"
	d.rich = true
	d.noPoints = true
	d.rules = {'<font color="#ffc832">HARDPOINT</font> \u{00B7} HOLD THE POINT, FIRST TO 250',
		'<font color="#5aa0ff">TEAM DEATHMATCH</font> \u{00B7} FIRST TEAM TO 30 KILLS',
		'<font color="#ff4d5e">FREE FOR ALL</font> \u{00B7} FIRST TO 20 KILLS, TOP 3 WIN'}
	d.tips = {"THE VOTE TAKES 15 SECONDS \u{00B7} MOST VOTES WINS.", "BOTS FILL ANY EMPTY SEAT.",
		"YOUR SQUAD ALWAYS ENDS UP ON THE SAME TEAM."}
	TIPS[2] = 'Tip: the Arena votes its mode: <font color="#ffc832">Hardpoint</font>, <font color="#ffc832">Team Deathmatch</font> or <font color="#ffc832">Free for All</font>.'
end
-- v1.11: Biome Wheel map (see the header)
if script:GetAttribute("EggLoaderWheelMapEnabled") == nil then script:SetAttribute("EggLoaderWheelMapEnabled", true) end
local POINTS_C = {{0, -380}, {330, -210}, {240, 320}, {-250, 300}, {-360, -120}} -- HardpointRules.LAYOUT_C (x, z)
local WHEEL_TIPS = {island = {"YOU LAND ON THE PORTAL ISLET, FACING THE PORTALS.", "OPEN THE LAB FROM THE MENU TO BUY PARTS.",
	"WADE THROUGH THE CREEKS: NO SWIMMING NEEDED."}}
local function wheelMap()
	if script:GetAttribute("EggLoaderWheelMapEnabled") == false then return false end
	local ok, v = pcall(function() return game:GetService("ReplicatedStorage"):GetAttribute("IslandMapVersion") end)
	local major = ok and tonumber(string.match(tostring(v or ""), "^(%d+)"))
	return major ~= nil and major >= 4
end
local function silk(parent, name, color, bold)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.FontFace = bold and SILK or SILK_R
	l.TextColor3 = color
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.TextWrapped = true
	l.Text = ""
	l.ZIndex = 32
	l.Parent = parent
	return l
end
local function round(f, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r or UDim.new(1, 0)
	c.Parent = f
	return c
end
local function squadNames() -- "NAME · DINO" of the players in your squad on this server, you first
	local mine = player:GetAttribute("SquadId")
	local out = {}
	local function one(p)
		local c = p.Character
		local sp = (c and c:GetAttribute("Species")) or p:GetAttribute("Species") or p:GetAttribute("DinoSpecies")
		local n = string.upper(p.DisplayName ~= "" and p.DisplayName or p.Name)
		return (p == player and "★ " or "") .. n .. (sp and (" · " .. string.upper(tostring(sp))) or "")
	end
	table.insert(out, one(player))
	if type(mine) == "string" and mine ~= "" then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p:GetAttribute("SquadId") == mine then table.insert(out, one(p)) end
		end
	end
	return table.concat(out, "|")
end

local function buildBriefing(s, key)
	local d = BRIEF[key]
	local wheel = wheelMap() -- v1.11
	if wheel and WHEEL_TIPS[key] then
		d = table.clone(d)
		d.tips = WHEEL_TIPS[key]
	end
	local b = {key = key, d = d}
	s.brief = b
	local f = frame(s.root, "Briefing", Color3.fromRGB(16, 20, 29), 30)
	f.Size = UDim2.fromScale(1, 1)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(29, 38, 56)), ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 20, 29))})
	g.Parent = f
	b.frame = f
	b.title = silk(f, "Title", d.col, true)
	b.title.Text = d.title
	b.sub = silk(f, "Sub", Color3.new(1, 1, 1))
	b.sub.Text = d.sub
	b.where = silk(f, "Where", Color3.fromRGB(147, 162, 182))
	b.where.Text = d.where
	b.where.TextXAlignment = Enum.TextXAlignment.Right
	-- map
	local map = frame(f, "Map", Color3.fromRGB(12, 34, 50), 31)
	map.ClipsDescendants = true
	round(map, UDim.new(0, 10))
	local ms = Instance.new("UIStroke") ms.Color = Color3.fromRGB(38, 50, 67) ms.Thickness = 2 ms.Parent = map
	local function blob(name, cx, cy, w, h, color, z)
		local e = frame(map, name, color, z or 32)
		e.AnchorPoint = Vector2.new(0.5, 0.5)
		e.Position, e.Size = UDim2.fromScale(cx, cy), UDim2.fromScale(w, h)
		round(e)
		return e
	end
	blob("Island", 0.5, 0.5, 0.86, 0.85, Color3.fromRGB(47, 93, 58))
	local mp, sx, sz
	local pts, peakName = POINTS, "SUMMIT"
	if wheel then -- v1.11: the Biome Wheel
		mp = function(x, z) return 0.5 + x * 0.43 / 930, 0.5 + z * 0.425 / 930 end
		for _, w in ipairs({{"Frost", 0, -560, 236, 243, 247}, {"Redwood", 532, -173, 52, 108, 62}, {"Mesa", 329, 453, 200, 121, 74},
			{"Jungle", -329, 453, 88, 160, 62}, {"Swamp", -532, -173, 94, 80, 52}}) do
			local wx, wz = mp(w[2], w[3])
			blob(w[1], wx, wz, 0.36, 0.36, Color3.fromRGB(w[4], w[5], w[6]))
		end
		sx, sz = mp(0, 0)
		blob("Rock", sx, sz, 0.12, 0.12, Color3.fromRGB(108, 114, 128))
		pts, peakName = POINTS_C, "TITAN PEAK"
	else
		blob("Meadow", 0.52, 0.48, 0.68, 0.65, Color3.fromRGB(60, 110, 71))
		mp = function(x, z) return 0.5 + x * 0.55 / 880, 0.5 + z * 0.55 / 520 end
		sx, sz = mp(285, -240)
		blob("Rock", sx, sz, 0.16, 0.18, Color3.fromRGB(108, 114, 128))
		local lx, lz = mp(-8, 520)
		blob("Lake", lx, math.min(lz, 0.93), 0.05, 0.2, Color3.fromRGB(79, 156, 204))
	end
	for i, pt in ipairs(d.noPoints and {} or pts) do -- v1.10: + no points on the Arena
		local px, pz = mp(pt[1], pt[2])
		local c = blob("P" .. i, px, pz, 0.055, 0.093, Color3.fromRGB(12, 34, 50), 33)
		c.BackgroundTransparency = 0.4
		local st = Instance.new("UIStroke") st.Color = d.col st.Thickness = 2 st.Transparency = key == "island" and 0.6 or 0 st.Parent = c
		local n = silk(c, "N", key == "island" and Color3.fromRGB(150, 160, 170) or d.col, true)
		n.Size = UDim2.fromScale(1, 1)
		n.TextXAlignment = Enum.TextXAlignment.Center
		n.TextScaled = true
		n.ZIndex = 34
		n.Text = tostring(i)
		if i == 3 and not wheel then
			local lab = silk(map, "SummitLabel", Color3.new(1, 1, 1))
			lab.AnchorPoint = Vector2.new(0.5, 1)
			lab.Position, lab.Size = UDim2.fromScale(px, pz - 0.06), UDim2.fromScale(0.2, 0.08)
			lab.TextXAlignment = Enum.TextXAlignment.Center
			lab.TextScaled = true
			lab.Text = "SUMMIT"
			lab.ZIndex = 34
		end
	end
	if d.noPoints or wheel then -- v1.10: the SUMMIT label alone; v1.11: TITAN PEAK on the wheel
		local lab = silk(map, "SummitLabel", Color3.new(1, 1, 1))
		lab.AnchorPoint = Vector2.new(0.5, 1)
		lab.Position, lab.Size = UDim2.fromScale(sx, sz - (wheel and 0.065 or 0.1)), UDim2.fromScale(0.2, 0.08)
		lab.TextXAlignment = Enum.TextXAlignment.Center
		lab.TextScaled = true
		lab.Text = peakName
		lab.ZIndex = 34
	end
	if key == "island" then
		local pc = blob("Portals", 0.93, 0.88, 0.035, 0.06, d.col, 34)
		local lab = silk(map, "PortalsLabel", Color3.new(1, 1, 1))
		lab.AnchorPoint = Vector2.new(1, 0.5)
		lab.Position, lab.Size = UDim2.fromScale(0.9, 0.88), UDim2.fromScale(0.2, 0.07)
		lab.TextXAlignment = Enum.TextXAlignment.Right
		lab.TextScaled = true
		lab.Text = "PORTALS"
		lab.ZIndex = 34
		pc.Name = "Portals"
	else
		local bl = frame(map, "Blue", Color3.fromRGB(90, 160, 255), 34)
		bl.Position, bl.Size = UDim2.fromScale(0.03, 0.4), UDim2.fromScale(0.018, 0.2)
		local rd = frame(map, "Red", Color3.fromRGB(224, 40, 74), 34)
		rd.Position, rd.Size = UDim2.fromScale(0.952, 0.4), UDim2.fromScale(0.018, 0.2)
	end
	b.map = map
	-- cards
	local function card(name, head)
		local c = frame(f, name, Color3.fromRGB(255, 255, 255), 31)
		c.BackgroundTransparency = 0.96
		round(c, UDim.new(0, 10))
		local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(38, 50, 67) st.Thickness = 2 st.Parent = c
		local h = silk(c, "Head", Color3.fromRGB(147, 162, 182))
		h.Text = head
		local list = frame(c, "List", nil, 32)
		local ul = Instance.new("UIListLayout") ul.Padding = UDim.new(0, 4) ul.SortOrder = Enum.SortOrder.LayoutOrder ul.Parent = list
		return c, h, list
	end
	b.rules, b.rulesHead, b.rulesList = card("Rules", "HOW TO WIN")
	if d.rulesHead then b.rulesHead.Text = d.rulesHead end -- v1.10
	b.team, b.teamHead, b.teamList = card("Team", d.team)
	b.ruleLabels, b.teamLabels = {}, {}
	for i, r in ipairs(d.rules) do
		local l = silk(b.rulesList, "R" .. i, Color3.fromRGB(231, 237, 245))
		l.LayoutOrder = i
		if d.rich then l.RichText = true end -- v1.10
		l.Text = r
		b.ruleLabels[i] = l
	end
	local names = {}
	for n in string.gmatch(s.squad or "", "[^|]+") do table.insert(names, n) end
	if #names == 0 then names = {"★ YOU"} end
	if key == "bots" then table.insert(names, "+ BOTS FILL THE REST") end
	for i, n in ipairs(names) do
		if i > 5 then break end
		local l = silk(b.teamList, "T" .. i, i == 1 and d.col or Color3.fromRGB(231, 237, 245))
		l.LayoutOrder = i
		l.Text = n
		b.teamLabels[i] = l
	end
	-- bottom
	b.tip = silk(f, "Tip", Color3.fromRGB(169, 182, 200))
	b.tip.Text = "TIP: " .. d.tips[1]
	b.pct = silk(f, "Pct", d.col, true)
	b.pct.TextXAlignment = Enum.TextXAlignment.Right
	b.pct.Text = "0%"
	b.track = frame(f, "Track", Color3.new(1, 1, 1), 31)
	b.track.BackgroundTransparency = 0.92
	round(b.track)
	b.fill = frame(b.track, "Fill", d.col, 32)
	b.fill.Size = UDim2.fromScale(0, 1)
	round(b.fill)
	b.egg = frame(f, "Egg", Color3.fromRGB(239, 228, 200), 33)
	b.egg.AnchorPoint = Vector2.new(0.5, 1)
	round(b.egg, UDim.new(0.5, 0))
	player:SetAttribute("EggLoaderBrief", key)
end

local function layoutBrief(s)
	local b = s.brief
	local W, H = s.root.AbsoluteSize.X, s.root.AbsoluteSize.Y
	if W <= 0 or H <= 0 then return end
	local ok, inset = pcall(function() return GuiService.TopbarInset.Height end)
	if not ok or type(inset) ~= "number" then inset = 58 end
	local narrow = W < 700 or W / H < 1.5
	-- a 16:9 content box fitted in the screen below the top bar (narrow: the whole width, 12 px sides)
	local bw = narrow and (W - 24) or math.min(W - 24, (H - inset) * 16 / 9)
	local bh = narrow and (H - inset - 8) or bw * 9 / 16
	local cw = bw / 100
	local x0 = (W - bw) / 2
	local y0 = narrow and (inset + 4) or math.max(inset + 8, (H - bh) / 2)
	local function chars(t) return utf8.len(t) or #t end
	local tS = math.max(5 * cw, 18)
	tS = math.min(tS, bw * 0.92 / (chars(b.title.Text) * 0.8)) -- the longest title still fits on one line
	local sS = math.max(1.5 * cw, 10)
	local bodyS = math.max(1.3 * cw, 9)
	local subLines = (chars(b.sub.Text) * sS * 0.62 > bw * (narrow and 0.95 or 0.55)) and 2 or 1
	b.title.Position, b.title.Size, b.title.TextSize = UDim2.fromOffset(x0, y0 + 2 * cw), UDim2.fromOffset(bw, tS * 1.1), tS
	if not narrow then b.title.Position = UDim2.fromOffset(x0 + 6 * cw, y0 + 4 * cw) end
	local subY = (narrow and (y0 + 2 * cw) or (y0 + 4 * cw)) + tS * 1.15
	local subX, subW = narrow and x0 or (x0 + 6 * cw), narrow and bw or (55 * cw)
	b.sub.Position, b.sub.Size, b.sub.TextSize = UDim2.fromOffset(subX, subY), UDim2.fromOffset(subW, sS * 1.35 * subLines), sS
	b.where.Position, b.where.Size, b.where.TextSize = UDim2.fromOffset(x0 + 60 * cw, subY), UDim2.fromOffset(34 * cw, sS * 1.4), math.max(1.2 * cw, 9)
	b.where.Visible = not narrow
	local top = subY + sS * 1.35 * subLines + (narrow and 8 or 2 * cw)
	local tipS = math.max(1.35 * cw, 9)
	local pctS = math.max(2 * cw, 12)
	local barH = math.max(1.2 * cw, 6)
	local bottomBar = y0 + bh - (narrow and (barH + 6) or 5 * cw)
	local areaBottom = bottomBar - math.max(pctS * 1.25, tipS * 1.3 * 2) - 4 - (narrow and 8 or 2 * cw)
	local areaH = math.max(areaBottom - top, 60)
	b.map.Visible = not narrow
	local pad = math.max(1.4 * cw, 7)
	local gap = narrow and 8 or 1.2 * cw
	-- fit a card's lines: the text size steps down (to 7) until the wrapped lines fit the height
	local function fit(labels, w, availH, size)
		local function total(sz)
			local t = 0
			for _, l in ipairs(labels) do
				local lines = math.max(1, math.ceil(chars(l.RichText and l.ContentText or l.Text) * sz * 0.62 / math.max(w, 1))) -- v1.10: ContentText
				t += lines * sz * 1.25 + 4
			end
			return t
		end
		local sz = size
		while sz > 7 and total(sz) > availH do sz -= 1 end
		for _, l in ipairs(labels) do
			local lines = math.max(1, math.ceil(chars(l.RichText and l.ContentText or l.Text) * sz * 0.62 / math.max(w, 1))) -- v1.10
			l.TextSize = sz
			l.Size = UDim2.new(1, 0, 0, lines * sz * 1.25)
		end
		return total(sz)
	end
	local function place(c, h, list, x, y, w, hgt, labels)
		c.Position, c.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, hgt)
		h.Position, h.Size, h.TextSize = UDim2.fromOffset(pad, pad * 0.6), UDim2.new(1, -2 * pad, 0, bodyS * 1.4), bodyS
		local listTop = pad * 0.6 + bodyS * 1.7
		list.Position, list.Size = UDim2.fromOffset(pad, listTop), UDim2.new(1, -2 * pad, 1, -(listTop + pad * 0.6))
		fit(labels, w - 2 * pad, hgt - listTop - pad * 0.6, bodyS)
	end
	local islandOnly = matchOnly and b.key == "island" -- v1.4: no map / HOW TO WIN off a match
	b.rules.Visible = not islandOnly
	if islandOnly then
		b.map.Visible = false
		local w = narrow and bw or 44 * cw
		place(b.team, b.teamHead, b.teamList, narrow and x0 or (x0 + 6 * cw), top, w, math.min(areaH, narrow and math.max(70, areaH * 0.45) or 18 * cw), b.teamLabels)
	elseif narrow then
		local h1 = (areaH - gap) * 0.55
		place(b.rules, b.rulesHead, b.rulesList, x0, top, bw, h1, b.ruleLabels)
		place(b.team, b.teamHead, b.teamList, x0, top + h1 + gap, bw, areaH - h1 - gap, b.teamLabels)
	else
		b.map.Position, b.map.Size = UDim2.fromOffset(x0 + 6 * cw, top), UDim2.fromOffset(44 * cw, areaH)
		local cardsX, cardsW = x0 + 53 * cw, 41 * cw
		local h1 = (areaH - gap) * 0.55
		place(b.rules, b.rulesHead, b.rulesList, cardsX, top, cardsW, h1, b.ruleLabels)
		place(b.team, b.teamHead, b.teamList, cardsX, top + h1 + gap, cardsW, areaH - h1 - gap, b.teamLabels)
	end
	local sideX, sideW = narrow and x0 or (x0 + 6 * cw), narrow and bw or (88 * cw)
	local tipLines = 1
	for _, t in ipairs(b.d.tips) do
		if chars((script:GetAttribute("EggLoaderStatusEnabled") ~= false and "LINEUP STARTING  \u{00B7}  " or "") .. "TIP: " .. t) * tipS * 0.62 > sideW * 0.74 then tipLines = 2 end
	end
	local lineY = bottomBar - math.max(pctS * 1.25, tipS * 1.3 * tipLines) - 4
	b.tip.Position, b.tip.Size, b.tip.TextSize = UDim2.fromOffset(sideX, lineY), UDim2.fromOffset(sideW * 0.74, tipS * 1.3 * tipLines), tipS
	b.pct.Position, b.pct.Size, b.pct.TextSize = UDim2.fromOffset(sideX + sideW * 0.8, lineY), UDim2.fromOffset(sideW * 0.2, pctS * 1.3), pctS
	b.track.Position, b.track.Size = UDim2.fromOffset(sideX, bottomBar), UDim2.fromOffset(sideW, barH)
	local eggW, eggH = math.max(2.6 * cw, 12), math.max(3.3 * cw, 16)
	b.egg.Position, b.egg.Size = UDim2.fromOffset(sideX + sideW * 0.8, bottomBar - 3), UDim2.fromOffset(eggW, eggH)
	b.cw = cw
end

local function briefFrame(s, t)
	local b = s.brief
	b.fill.Size = UDim2.fromScale(s.p, 1)
	b.pct.Text = math.floor(s.p * 100) .. "%"
	b.egg.Rotation = 4 * math.sin(t * 2 * math.pi / 0.9)
	local k = (math.floor(t / 4) + (s.tipOff or 0)) % #b.d.tips + 1 -- v1.9: + the trip's tip
	local word = script:GetAttribute("EggLoaderStatusEnabled") ~= false and s.statusWord or nil -- v1.9
	local key = k .. "|" .. tostring(word)
	if b.tipK ~= key then
		b.tipK = key
		b.tip.Text = (word and (word .. "  \u{00B7}  ") or "") .. "TIP: " .. b.d.tips[k]
		if s.mode == "travel" then s.gui:SetAttribute("EggLoaderTipIdx", k) end -- v1.9
	end
end

local arriveTip = nil -- v1.9: the tip index read from the arriving teleport gui
local current -- the screen on show: {gui, root, parts..., mode = "join" / "travel", target}

local function build(mode, target)
	local s = {mode = mode, target = target, t0 = os.clock(), p = 0, cracks = 0, maxQueue = 0, level = 0}
	local gui = Instance.new("ScreenGui")
	gui.Name = "EggLoader"
	gui.DisplayOrder = 100
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	if target then gui:SetAttribute("EggLoaderTarget", target) end
	s.gui = gui

	local root = Instance.new("TextButton") -- takes every touch / click while the screen is up
	root.Name = "Root"
	root.AutoButtonColor = false
	root.Text = ""
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Color3.new(1, 1, 1)
	root.BorderSizePixel = 0
	root.Parent = gui
	local bg = Instance.new("UIGradient")
	bg.Rotation = 90
	bg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 20, 29)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(26, 33, 48)), ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 18, 25))})
	bg.Parent = root
	s.root = root
	s.grid = frame(root, "Grid", nil, 1)
	s.grid.Size = UDim2.fromScale(1, 1)

	-- left text
	s.titleSmall = label(root, "TitleSmall", Enum.Font.FredokaOne, YELLOW)
	s.titleSmall.Text = "MECHA DINO"
	s.titleSmall.TextXAlignment = Enum.TextXAlignment.Left
	s.title = label(root, "Title", Enum.Font.FredokaOne, Color3.new(1, 1, 1))
	s.title.Text = "ARENA"
	s.title.TextXAlignment = Enum.TextXAlignment.Left
	s.titleShadow = label(root, "TitleShadow", Enum.Font.FredokaOne, Color3.new(0, 0, 0))
	s.titleShadow.Text = "ARENA"
	s.titleShadow.TextTransparency = 0.55
	s.titleShadow.TextXAlignment = Enum.TextXAlignment.Left
	s.titleShadow.ZIndex = 0
	s.caption = label(root, "Caption", Enum.Font.GothamBlack, VOLT)
	s.caption.TextXAlignment = Enum.TextXAlignment.Left
	s.tip = label(root, "Tip", Enum.Font.GothamBold, TIP_GREY)
	s.tip.RichText = true
	s.tip.TextWrapped = true
	s.tip.TextXAlignment = Enum.TextXAlignment.Left
	s.tip.TextYAlignment = Enum.TextYAlignment.Top
	s.tipIdx = (mode == "arrive" and tonumber(arriveTip) and TIPS[tonumber(arriveTip)]) and tonumber(arriveTip) or math.random(1, #TIPS) -- v1.9
	s.tip.Text = TIPS[s.tipIdx]
	gui:SetAttribute("EggLoaderTipIdx", s.tipIdx) -- v1.9: the arrive screen keeps it
	if mode == "play" then -- v1.1
		s.caption.Text = "LOADING " .. string.upper(target or "SANDBOX")
	elseif mode == "splash" then -- v1.1
		s.caption.Text = "LOADING"
	elseif mode == "travel" or target then
		s.caption.Text = "TRAVELING TO " .. string.upper(target or "ARENA")
	else
		s.caption.Text = "LOADING THE ISLAND"
	end

	-- pod
	local pod = frame(root, "Pod", nil, 2)
	s.pod = pod
	s.glass = frame(pod, "Glass", VOLT, 2)
	s.glass.BackgroundTransparency = 0.82
	local gg = Instance.new("UIGradient")
	gg.Rotation = 90
	gg.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.7, 0.35),
		NumberSequenceKeypoint.new(1, 0.5)})
	gg.Parent = s.glass
	s.glassStroke = Instance.new("UIStroke")
	s.glassStroke.Color = METAL
	s.glassStroke.Parent = s.glass
	s.base = frame(pod, "Base", METAL, 6)
	s.baseShade = frame(s.base, "Shade", Color3.new(0, 0, 0), 6)
	s.baseShade.BackgroundTransparency = 0.7
	s.baseShade.AnchorPoint = Vector2.new(0, 1)
	s.baseShade.Position = UDim2.fromScale(0, 1)
	s.lid = frame(pod, "Lid", METAL, 6)
	s.lidShade = frame(s.lid, "Shade", Color3.new(0, 0, 0), 6)
	s.lidShade.BackgroundTransparency = 0.7
	s.lidShade.AnchorPoint = Vector2.new(0, 1)
	s.lidShade.Position = UDim2.fromScale(0, 1)
	s.lightL = frame(s.lid, "LightL", ORANGE, 7)
	s.lightR = frame(s.lid, "LightR", ORANGE, 7)

	-- egg: wobble container (centre = the egg's bottom), canvas inside at its top
	s.wob = frame(pod, "EggWob", nil, 3)
	s.wob.AnchorPoint = Vector2.new(0.5, 0.5)
	local canvas = frame(s.wob, "Egg", nil, 3)
	canvas.Size = UDim2.fromScale(1, CH / (2 * 237))
	s.canvas = canvas
	s.inner = group(canvas, "Inner", 1)
	s.baby = group(canvas, "Baby", 2)
	s.bot = group(canvas, "Bottom", 3)
	s.topL = group(canvas, "TopL", 4)
	s.topR = group(canvas, "TopR", 4)
	s.crackG = group(canvas, "Cracks", 5)
	s.topCells = {}
	for _, cell in ipairs(eggCells()) do
		local c, r, nx, ny = cell[1], cell[2], cell[3], cell[4]
		local x, y = c * CELL, r * CELL
		if r < splitAt(c) then
			local g = x < (COLS * CELL) / 2 and s.topL or s.topR
			table.insert(s.topCells, unitRect(g, x, y, CELL, CELL, shade(c, r, nx, ny)))
		else
			unitRect(s.bot, x, y, CELL, CELL, shade(c, r, nx, ny))
			if r < splitAt(c) + 3 and c > 1 and c < COLS - 2 then
				unitRect(s.inner, x, y, CELL, CELL, Color3.fromRGB(107, 90, 62))
			end
		end
	end
	s.inner.Visible = false
	-- baby T-Rex (unit coords of the mockup)
	local G, D, L, B = Color3.fromRGB(124, 192, 74), Color3.fromRGB(91, 154, 51), Color3.fromRGB(168, 221, 114), Color3.fromRGB(244, 227, 176)
	local K, Wt, P = Color3.fromRGB(26, 26, 26), Color3.new(1, 1, 1), Color3.fromRGB(255, 157, 176)
	local bb = s.baby
	for _, t in ipairs({
		{40, 64, 64, 40, G}, {48, 72, 48, 24, B}, {28, 12, 88, 60, G}, {36, 4, 64, 12, G}, {36, 16, 72, 8, L},
		{100, 40, 28, 28, G}, {104, 60, 24, 8, D}, {112, 64, 4, 4, Wt}, {120, 64, 4, 4, Wt},
		{40, 54, 10, 6, P}, {98, 54, 10, 6, P}, {64, 58, 4, 4, K}, {68, 62, 12, 4, K}, {80, 58, 4, 4, K},
		{26, 70, 16, 8, G}, {102, 70, 16, 8, G}, {22, 74, 8, 6, D}, {114, 74, 8, 6, D},
	}) do
		if not (script:GetAttribute("EggLoaderBabyFrontEnabled") ~= false and ({["100,40"] = true, ["104,60"] = true, ["112,64"] = true,
			["120,64"] = true})[t[1] .. "," .. t[2]]) then -- v1.8: no side snout / jaw / teeth
			unitRect(bb, t[1], t[2], t[3], t[4], t[5])
		end
	end
	s.eyes = {}
	for _, ex in ipairs({48, 84}) do
		local eye = unitRect(bb, ex, 28, 20, 24, K, "Eye")
		eye.AnchorPoint = Vector2.new(0, 0.5)
		eye.Position = UDim2.fromScale((ex - CX0) / CW, (28 + 12 - CY0) / CH)
		local shine = frame(eye, "Shine", Wt, 1)
		shine.Position = UDim2.fromScale(4 / 20, 2 / 24)
		shine.Size = UDim2.fromScale(8 / 20, 8 / 24)
		table.insert(s.eyes, eye)
	end
	s.baby.Position = UDim2.fromScale(0, 60 / CH)
	-- cracks: one thin frame per segment, hidden until that crack appears
	s.crackSegs = {}
	for i, pts in ipairs(CRACKS) do
		local segs = {}
		for k = 1, #pts - 1 do
			local a, b2 = pts[k], pts[k + 1]
			local mx, my = (a[1] + b2[1]) / 2, (a[2] + b2[2]) / 2
			local len = math.sqrt((b2[1] - a[1]) ^ 2 + (b2[2] - a[2]) ^ 2) + 3
			local f = frame(s.crackG, ("Crack%d_%d"):format(i, k), Color3.fromRGB(59, 43, 26))
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale((mx - CX0) / CW, (my - CY0) / CH)
			f.Size = UDim2.fromScale(len / CW, 3.2 / CH)
			f.Rotation = math.deg(math.atan2(b2[2] - a[2], b2[1] - a[1]))
			f.Visible = false
			table.insert(segs, f)
		end
		s.crackSegs[i] = segs
	end

	-- gauge
	s.tube = frame(root, "Tube", Color3.new(0, 0, 0), 2)
	s.tube.BackgroundTransparency = 0.65
	s.tubeStroke = Instance.new("UIStroke")
	s.tubeStroke.Color = METAL
	s.tubeStroke.Parent = s.tube
	s.fill = frame(s.tube, "Fill", Color3.new(1, 1, 1), 2)
	s.fill.AnchorPoint = Vector2.new(0, 1)
	s.fill.Position = UDim2.fromScale(0, 1)
	s.fill.Size = UDim2.fromScale(1, 0)
	local fg = Instance.new("UIGradient")
	fg.Rotation = 90
	fg.Color = ColorSequence.new(VOLT, Color3.fromRGB(43, 181, 216))
	fg.Parent = s.fill
	s.pct = label(root, "Percent", Enum.Font.FredokaOne, VOLT)
	s.pct.Text = "0%"

	if mode == "splash" then -- v1.1: no pod, gauge or tip; a sweeping bar under the caption
		s.pod.Visible, s.tube.Visible, s.pct.Visible, s.tip.Visible = false, false, false, false
		s.track = frame(root, "Track", Color3.new(1, 1, 1), 3)
		s.track.BackgroundTransparency = 0.88
		s.track.ClipsDescendants = true
		local tc = Instance.new("UICorner")
		tc.CornerRadius = UDim.new(1, 0)
		tc.Parent = s.track
		s.sweep = frame(s.track, "Sweep", VOLT, 3)
		local sc = Instance.new("UICorner")
		sc.CornerRadius = UDim.new(1, 0)
		sc.Parent = s.sweep
	end
	s.cover = frame(gui, "Cover", Color3.fromRGB(10, 12, 18), 40) -- v1.3: over the briefing (1.2: ZIndex 20)
	s.cover.Size = UDim2.fromScale(1, 1)
	s.cover.BackgroundTransparency = 1
	-- v1.3: the mode briefing over the pod
	local bk = briefOn and target and BRIEF_KEY[target]
	if matchOnly and mode == "play" and bk == "bots" and target == "Sandbox" then -- v1.4: PLAY on the island, not the bots match
		local ok, kind = pcall(function() return game:GetService("ReplicatedStorage"):GetAttribute("ServerKind") end)
		if ok and kind == "hub" then bk = "island" end
	end
	if islandEgg and bk == "island" then bk = nil end -- v1.5: not a match -> the egg pod
	if bk and (mode == "travel" or mode == "arrive" or mode == "play") then
		if mode == "travel" then
			s.squad = squadNames()
			gui:SetAttribute("EggLoaderSquad", s.squad)
		else
			s.squad = briefSquad
		end
		buildBriefing(s, bk)
	else
		player:SetAttribute("EggLoaderBrief", "")
	end
	if mode == "arrive" and s.brief and tonumber(arriveTip) then s.tipOff = tonumber(arriveTip) - 1 end -- v1.9: same tip
	if not s.brief and mode ~= "splash" and script:GetAttribute("EggLoaderLookAEnabled") ~= false then -- v1.9: look A
		s.lookA = true
		s.glowA = frame(root, "GlowA", VOLT, 1)
		s.glowA.BackgroundTransparency = 0.7
		round(s.glowA, UDim.new(0.5, 0))
		local glg = Instance.new("UIGradient")
		glg.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1)})
		glg.Parent = s.glowA
		s.barA = frame(root, "BarA", Color3.new(1, 1, 1), 3)
		s.barA.BackgroundTransparency = 0.9
		round(s.barA, UDim.new(1, 0))
		s.barAFill = frame(s.barA, "Fill", VOLT, 3)
		s.barAFill.Size = UDim2.fromScale(0, 1)
		round(s.barAFill, UDim.new(1, 0))
		s.statusA = silk(root, "StatusA", VOLT, true)
		s.statusA.ZIndex = 3
		s.statusA.TextWrapped = false
		s.statusA.Text = s.caption.Text
		s.pctA = silk(root, "PctA", Color3.new(1, 1, 1), true)
		s.pctA.ZIndex = 3
		s.pctA.TextWrapped = false
		s.pctA.TextXAlignment = Enum.TextXAlignment.Right
		s.pctA.Text = "0%"
		s.grid.Visible, s.tube.Visible, s.pct.Visible, s.caption.Visible = false, false, false, false
		s.glass.Visible, s.lid.Visible, s.base.Visible = false, false, false
		s.tip.TextXAlignment = Enum.TextXAlignment.Center
	end
	gui.Parent = pg
	return s
end

-- ---------- layout ----------
local function layout(s)
	local W, H = s.root.AbsoluteSize.X, s.root.AbsoluteSize.Y
	if W <= 0 or H <= 0 then return end
	local ch, cw = H / 100, W / 100
	-- grid
	if s.gridKey ~= W .. "x" .. H then
		s.gridKey = W .. "x" .. H
		s.grid:ClearAllChildren()
		local step = 6 * ch
		local x = step
		while x < W do
			local l = frame(s.grid, "V", VOLT, 1)
			l.BackgroundTransparency = 0.94
			l.Position, l.Size = UDim2.fromOffset(x, 0), UDim2.new(0, 2, 1, 0)
			x += step
		end
		local y = step
		while y < H do
			local l = frame(s.grid, "H", VOLT, 1)
			l.BackgroundTransparency = 0.94
			l.Position, l.Size = UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, 2)
			y += step
		end
	end
	-- pod
	local ok, inset = pcall(function() return GuiService.TopbarInset.Height end)
	if not ok or type(inset) ~= "number" then inset = 58 end
	local podW, podH = 46 * ch, 70 * ch
	local podTop = math.max(13 * ch, inset + 8 * ch)
	if podTop + podH > H - 2 * ch then podTop = math.max(inset + ch, H - 2 * ch - podH) end
	s.pod.Position, s.pod.Size = UDim2.fromOffset((W - podW) / 2, podTop), UDim2.fromOffset(podW, podH)
	s.glass.Position, s.glass.Size = UDim2.fromOffset(6 * ch, 7 * ch), UDim2.fromOffset(podW - 12 * ch, podH - 17 * ch)
	s.glassStroke.Thickness = math.max(0.6 * ch, 2)
	s.lidY = 0
	if not s.lidOpen then s.lid.Position = UDim2.fromOffset(2 * ch, 0) end
	s.lid.Size = UDim2.fromOffset(podW - 4 * ch, 7 * ch)
	s.lidShade.Size = UDim2.new(1, 0, 0, ch)
	s.lightL.Position, s.lightL.Size = UDim2.fromOffset(4 * ch, 2.4 * ch), UDim2.fromOffset(2 * ch, 2 * ch)
	s.lightR.Position, s.lightR.Size = UDim2.fromOffset(podW - 4 * ch - 4 * ch - 2 * ch, 2.4 * ch), UDim2.fromOffset(2 * ch, 2 * ch)
	s.base.Position, s.base.Size = UDim2.fromOffset(2 * ch, podH - 11 * ch), UDim2.fromOffset(podW - 4 * ch, 8 * ch)
	s.baseShade.Size = UDim2.new(1, 0, 0, ch)
	-- egg box 26ch x 34ch, 11ch above the pod bottom; canvas fitted inside (width-limited), centred vertically
	local boxW, boxH = 26 * ch, 34 * ch
	local boxX, boxY = (podW - boxW) / 2, podH - 11 * ch - boxH
	local u = math.min(boxW / CW, boxH / CH)
	local canW, canH = CW * u, CH * u
	local canX, canY = boxX + (boxW - canW) / 2, boxY + (boxH - canH) / 2
	local pivotY = canY + (237 / CH) * canH
	s.wob.Size = UDim2.fromOffset(canW, 2 * (pivotY - canY))
	s.wob.Position = UDim2.fromOffset(canX + canW / 2, pivotY)
	-- left text
	local tBig = 6 * ch
	local tSmall = tBig * 0.42
	local capS = math.max(2.2 * ch, 11)
	local tipS = math.max(2 * ch, 11)
	local lx = 6 * cw
	local lw = math.max(math.min(30 * cw, (W - podW) / 2 - lx - 2 * cw), 80)
	local tipH = tipS * 1.35 * 3
	local total = tSmall + 0.5 * ch + tBig + 1.4 * ch + capS + 1.4 * ch + tipH
	local ty = H / 2 - total / 2
	s.titleSmall.Position, s.titleSmall.Size = UDim2.fromOffset(lx, ty), UDim2.fromOffset(lw, tSmall)
	s.titleSmall.TextSize = tSmall
	ty += tSmall + 0.5 * ch
	s.title.Position, s.title.Size = UDim2.fromOffset(lx, ty), UDim2.fromOffset(lw, tBig)
	s.title.TextSize = tBig
	s.titleShadow.Position, s.titleShadow.Size = UDim2.fromOffset(lx, ty + 0.5 * ch), UDim2.fromOffset(lw, tBig)
	s.titleShadow.TextSize = tBig
	ty += tBig + 1.4 * ch
	s.caption.Position, s.caption.Size = UDim2.fromOffset(lx, ty), UDim2.fromOffset(lw, capS)
	s.caption.TextSize = capS
	s.caption.TextWrapped = true
	ty += capS + 1.4 * ch
	s.tip.Position, s.tip.Size = UDim2.fromOffset(lx, ty), UDim2.fromOffset(lw, tipH)
	s.tip.TextSize = tipS
	-- gauge
	local tubeW, tubeH = 4 * ch, 44 * ch
	local pctS = math.max(2.6 * ch, 13)
	local gx = W - 7 * cw - tubeW
	local gy = H / 2 - (tubeH + 1.2 * ch + pctS) / 2
	s.tube.Position, s.tube.Size = UDim2.fromOffset(gx, gy), UDim2.fromOffset(tubeW, tubeH)
	s.tubeStroke.Thickness = math.max(0.5 * ch, 2)
	s.pct.Position, s.pct.Size = UDim2.fromOffset(gx - 4 * ch, gy + tubeH + 1.2 * ch), UDim2.fromOffset(tubeW + 8 * ch, pctS)
	s.pct.TextSize = pctS
	s.ch = ch
	if s.mode == "splash" then -- v1.1: title + LOADING + sweep, centred
		local big = 9 * ch
		local small = big * 0.42
		local cap = math.max(2.4 * ch, 12)
		local trackW, trackH = 24 * ch, math.max(0.8 * ch, 4)
		local total = small + 0.5 * ch + big + 3 * ch + cap + 2 * ch + trackH
		local y = H / 2 - total / 2
		for _, l in ipairs({s.titleSmall, s.title, s.titleShadow, s.caption}) do
			l.TextXAlignment = Enum.TextXAlignment.Center
		end
		s.titleSmall.Position, s.titleSmall.Size = UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, small)
		s.titleSmall.TextSize = small
		y += small + 0.5 * ch
		s.title.Position, s.title.Size = UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, big)
		s.title.TextSize = big
		s.titleShadow.Position, s.titleShadow.Size = UDim2.fromOffset(0, y + 0.6 * ch), UDim2.new(1, 0, 0, big)
		s.titleShadow.TextSize = big
		y += big + 3 * ch
		s.caption.Position, s.caption.Size = UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, cap)
		s.caption.TextSize = cap
		y += cap + 2 * ch
		s.track.Position, s.track.Size = UDim2.fromOffset((W - trackW) / 2, y), UDim2.fromOffset(trackW, trackH)
		s.sweep.Size = UDim2.fromOffset(6 * ch, trackH)
		s.trackW = trackW
	end
	if s.lookA then -- v1.9: look A (see the header)
		local topY = math.max(inset + 2 * ch, 9 * ch)
		local tSm, tBg = math.max(2.6 * ch, 13), math.max(7 * ch, 36)
		for _, l in ipairs({s.titleSmall, s.title, s.titleShadow}) do l.TextXAlignment = Enum.TextXAlignment.Center end
		s.titleSmall.Position, s.titleSmall.Size, s.titleSmall.TextSize = UDim2.fromOffset(0, topY), UDim2.new(1, 0, 0, tSm), tSm
		s.title.Position, s.title.Size, s.title.TextSize = UDim2.fromOffset(0, topY + tSm + 0.6 * ch), UDim2.new(1, 0, 0, tBg), tBg
		s.titleShadow.Position, s.titleShadow.Size, s.titleShadow.TextSize = UDim2.fromOffset(0, topY + tSm + 1.1 * ch), UDim2.new(1, 0, 0, tBg), tBg
		-- the egg: the pod box moved so the egg's bottom (pivot, 54.3 ch into the pod) sits at 66% of the height
		local pivotIn = s.wob.Position.Y.Offset
		s.pod.Position = UDim2.fromOffset((W - podW) / 2, 66 * ch - pivotIn)
		s.glowA.AnchorPoint = Vector2.new(0.5, 0.5)
		s.glowA.Position, s.glowA.Size = UDim2.fromOffset(W / 2, 66 * ch), UDim2.fromOffset(30 * ch, 2.4 * ch)
		-- bar, status, %, tip
		local barW = math.max(math.min(W * 0.56, W - 32), math.min(260, W - 32))
		local barH = math.max(ch, 6)
		local barX, barY = (W - barW) / 2, H - 13 * ch
		s.barA.Position, s.barA.Size = UDim2.fromOffset(barX, barY), UDim2.fromOffset(barW, barH)
		local stS = math.max(2.4 * ch, 12)
		s.statusA.Position, s.statusA.Size, s.statusA.TextSize = UDim2.fromOffset(barX, barY - 1.2 * ch - stS), UDim2.fromOffset(barW * 0.7, stS), stS
		s.pctA.Position, s.pctA.Size, s.pctA.TextSize = UDim2.fromOffset(barX + barW * 0.7, barY - 1.2 * ch - stS), UDim2.fromOffset(barW * 0.3, stS), stS
		local tS = math.max(2.2 * ch, 12)
		s.tip.Position, s.tip.Size, s.tip.TextSize = UDim2.fromOffset(W * 0.1, barY + barH + 2.2 * ch), UDim2.fromOffset(W * 0.8, tS * 1.35 * 2), tS
	end
	if s.brief then layoutBrief(s) end -- v1.3
end

-- ---------- running ----------
local function setState(v) player:SetAttribute("EggLoaderState", v) end

local function showCracks(s, n)
	for i = s.cracks + 1, n do
		for k, seg in ipairs(s.crackSegs[i]) do
			task.delay((k - 1) * 0.08, function() if seg.Parent then seg.Visible = true end end)
		end
	end
	s.cracks = n
	player:SetAttribute("EggLoaderCracks", n)
end

local function rockLevel(p)
	if p > 0.8 then return 3 elseif p > 0.45 then return 2 elseif p > 0.1 then return 1 else return 0 end
end

local function onIsland() -- v1.1: out of the menu, not parked, ground under the dino
	local c = player.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	if player:GetAttribute("InMenu") ~= false then return false end
	if (tonumber(player:GetAttribute("ModeParkSlot")) or 0) ~= 0 then return false end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {c}
	return workspace:Raycast(hrp.Position, Vector3.new(0, -GROUND_RAY, 0), params) ~= nil
end

local function isLoaded(s)
	if not game:IsLoaded() or not player.Character then return false end
	local inMenu = player:GetAttribute("InMenu")
	if s.mode == "play" then -- v1.1
		return onIsland()
	elseif s.mode == "arrive" and inMenu == false then -- v1.1
		return onIsland()
	end
	if inMenu == nil then
		return os.clock() - s.t0 >= MENU_WAIT -- ModeServer off: nothing more to wait for
	elseif inMenu == true then
		return player:GetAttribute("MainMenuOpen") == true
			or (script:GetAttribute("EggLoaderTutorialEnabled") ~= false and (tonumber(player:GetAttribute("TutStep")) or 0) > 0) -- v1.7
	else
		return true
	end
end

-- v1.9: status words (see the header)
local function waitWhy(s) -- the first part of the load rule still failing, nil once loaded
	if isLoaded(s) then return nil end
	if not game:IsLoaded() then return "game" end
	local c = player.Character
	if not c then return "character" end
	local inMenu = player:GetAttribute("InMenu")
	if s.mode == "play" or (s.mode == "arrive" and inMenu == false) then
		if not c:FindFirstChild("HumanoidRootPart") then return "character" end
		if inMenu ~= false then return "inMenu" end
		if (tonumber(player:GetAttribute("ModeParkSlot")) or 0) ~= 0 then return "parked" end
		return "noGround"
	end
	if inMenu == nil then return "menuWait" end
	return "menu"
end
local function stepNow(s) -- -> word, cap, why
	if s.mode == "travel" then
		if player:GetAttribute("HubTripState") == "saving" or player:GetAttribute("ModeLastResult") == "saving" then return "SAVING", 0.2, "travel" end
		return "TRAVELING", 0.45, "travel"
	end
	local why = waitWhy(s)
	if why == nil then return "READY", 1, nil end
	if why == "game" then return "LOADING", 0.6, why end
	local c = player.Character
	if why == "character" or not (c and c:FindFirstChild("HumanoidRootPart")) then return "SPAWNING", 0.75, why end
	local pr = game:GetService("ReplicatedStorage"):FindFirstChild("Practice")
	local pgPhase = pr and pr:GetAttribute("PgPhase")
	if pgPhase == "lineup" or pgPhase == "intro" then return "LINEUP STARTING", 0.95, why end
	return "ALMOST READY", 0.95, why
end

local function finish(s)
	setState("fading")
	local tin = TweenService:Create(s.cover, TweenInfo.new(0.3), {BackgroundTransparency = 0})
	tin:Play()
	tin.Completed:Wait()
	s.root:Destroy()
	local tout = TweenService:Create(s.cover, TweenInfo.new(0.3), {BackgroundTransparency = 1})
	tout:Play()
	tout.Completed:Wait()
	s.gui:Destroy()
	if current == s then current = nil end
	setState("done")
end

-- v1.3: the briefing's end (see the header)
local function briefDone(s)
	s.hatching = true
	setState("hatching")
	player:SetAttribute("EggLoaderShownFor", math.floor((os.clock() - s.t0) * 10 + 0.5) / 10)
	local b = s.brief
	b.fill.Size = UDim2.fromScale(1, 1)
	b.pct.Text = "100%"
	b.sub.Text = "READY"
	b.sub.TextColor3 = b.d.col
	task.wait(0.6)
	setState("hatched")
	finish(s)
end

local function hatch(s)
	s.hatching = true
	setState("hatching")
	player:SetAttribute("EggLoaderShownFor", math.floor((os.clock() - s.t0) * 10 + 0.5) / 10)
	s.wob.Rotation = 0
	s.crackG.Visible = false
	s.inner.Visible = true
	s.lidOpen = true
	TweenService:Create(s.lid, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{Position = UDim2.fromOffset(2 * s.ch, -10 * s.ch)}):Play()
	local fly = TweenInfo.new(0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	TweenService:Create(s.topL, fly, {Position = UDim2.fromScale(-70 / CW, -90 / CH), Rotation = -38}):Play()
	TweenService:Create(s.topR, fly, {Position = UDim2.fromScale(70 / CW, -80 / CH), Rotation = 34}):Play()
	for _, cell in ipairs(s.topCells) do
		TweenService:Create(cell, fly, {BackgroundTransparency = 1}):Play()
	end
	task.wait(0.25)
	TweenService:Create(s.baby, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{Position = UDim2.fromScale(0, -4 / CH)}):Play()
	if s.target then
		s.caption.Text = "WELCOME TO THE " .. string.upper(s.target) .. "!"
	else
		s.caption.Text = "HATCHED!"
	end
	if s.lookA then s.statusA.Text = s.caption.Text end -- v1.9
	task.wait(0.7)
	setState("hatched")
	s.hatched = true -- bob + blink run in the frame loop
	task.wait(HOLD)
	finish(s)
end

local function start(s)
	layout(s)
	s.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() layout(s) end)
	setState(s.mode == "travel" and "travel" or (s.mode == "splash" and "splash" or "loading"))
	player:SetAttribute("EggLoaderMode", s.mode) -- v1.1
	player:SetAttribute("EggLoaderTrip", s.target or "")
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not s.gui.Parent then conn:Disconnect() return end
		local t = os.clock() - s.t0
		if s.hatched then
			s.baby.Position = UDim2.fromScale(0, (-4 - 3 * math.abs(math.sin(t * 2.2))) / CH)
			local blink = (t % 3.2) > 3.05
			for _, e in ipairs(s.eyes) do e.Size = UDim2.fromScale(20.4 / CW, (blink and 3 or 24.4) / CH) end
			return
		end
		if s.hatching then return end
		if s.mode == "splash" then -- v1.1: dots + sweep; fade out once the menu is up
			s.caption.Text = "LOADING" .. string.rep(".", math.floor(t / 0.4) % 4)
			if s.trackW then
				local k = (t % 1.2) / 1.2
				s.sweep.Position = UDim2.fromOffset(-6 * s.ch + k * (s.trackW + 6 * s.ch), 0)
			end
			if t >= SPLASH_MIN and (isLoaded(s) or t >= TIMEOUT) then
				s.hatching = true
				player:SetAttribute("EggLoaderLoadReason", t >= TIMEOUT and not isLoaded(s) and "timeout" or "loaded")
				player:SetAttribute("EggLoaderShownFor", math.floor(t * 10 + 0.5) / 10)
				task.spawn(finish, s)
			end
			return
		end
		-- progress
		local q = ContentProvider.RequestQueueSize
		if q > s.maxQueue then s.maxQueue = q end
		local timeCurve = 0.95 * (1 - math.exp(-t / 6))
		local stOn = script:GetAttribute("EggLoaderStatusEnabled") ~= false -- v1.9
		if stOn and s.p0 then timeCurve = s.p0 + (0.95 - s.p0) * (1 - math.exp(-t / 6)) end -- v1.9: moves on from the carried %
		local assetPart = 0
		if s.mode ~= "travel" and s.maxQueue > 0 then assetPart = 0.95 * (1 - q / s.maxQueue) end
		local target = math.min(0.95, math.max(timeCurve, assetPart))
		if stOn then -- v1.9: steps
			local word, cap, why = stepNow(s)
			target = math.min(target, cap)
			if word == "READY" and t < MIN_CRACK then word = "LOADING" end
			s.statusWord = word
			if s.lookA then s.statusA.Text = word end
			if player:GetAttribute("EggLoaderWaitingFor") ~= why then player:SetAttribute("EggLoaderWaitingFor", why) end
		end
		local ready = false
		if s.mode ~= "travel" and t >= MIN_CRACK then
			if isLoaded(s) then
				ready = true
				player:SetAttribute("EggLoaderLoadReason", "loaded")
			elseif t >= TIMEOUT then
				ready = true
				player:SetAttribute("EggLoaderLoadReason", "timeout")
			end
		end
		if ready then
			s.readyAt = s.readyAt or os.clock()
			local k = math.min(1, (os.clock() - s.readyAt) / 0.4)
			target = s.pFromReady and (s.pFromReady + (1 - s.pFromReady) * k) or s.p
			s.pFromReady = s.pFromReady or s.p
		end
		if stOn and not ready then -- v1.9: no jumps
			local now2 = os.clock()
			local dt = math.clamp(now2 - (s.lastStep or now2), 0, 0.1)
			s.lastStep = now2
			target = math.min(target, s.p + dt * (tonumber(script:GetAttribute("EggLoaderBarRate")) or 0.6))
		end
		s.p = math.max(s.p, target)
		s.fill.Size = UDim2.fromScale(1, s.p)
		s.pct.Text = math.floor(s.p * 100) .. "%"
		if s.lookA then s.barAFill.Size = UDim2.fromScale(s.p, 1) s.pctA.Text = s.pct.Text end -- v1.9
		if s.brief then briefFrame(s, t) end -- v1.3
		player:SetAttribute("EggLoaderProgress", math.floor(s.p * 100) / 100)
		if carryOn and s.mode == "travel" and s.gui:GetAttribute("EggLoaderCarry") ~= math.floor(s.p * 100) / 100 then -- v1.2
			s.gui:SetAttribute("EggLoaderCarry", math.floor(s.p * 100) / 100)
		end
		local n = 0
		for i, at in ipairs(CRACK_AT) do if s.p >= at then n = i end end
		if n > s.cracks then showCracks(s, n) end
		-- rocking on its bottom
		local lv = rockLevel(s.p)
		if lv == 1 then
			s.wob.Rotation = 2 * math.sin(t * 2 * math.pi / 1.6)
		elseif lv == 2 then
			s.wob.Rotation = 2 * math.sin(t * 2 * math.pi / 0.9)
		elseif lv == 3 then
			s.wob.Rotation = 5 * math.sin(t * 2 * math.pi / 0.7)
		else
			s.wob.Rotation = 0
		end
		if ready and s.p >= 1 then
			s.hatching = true
			task.spawn(s.brief and briefDone or hatch, s) -- v1.3: the briefing ends with READY
		end
	end)
end

local function show(mode, target)
	if current and current.gui.Parent then current.gui:Destroy() end
	local s = build(mode, target)
	current = s
	start(s)
	return s
end

-- trips (MainMenu 1.1) and the test replay
local api = script:FindFirstChild("Show") or Instance.new("BindableFunction")
api.Name = "Show"
api.Parent = script
api.OnInvoke = function(target)
	local t = (target == "Sandbox") and "Sandbox" or "Arena"
	if briefOn and BRIEF_KEY[target] then t = target end -- v1.3: + Bots / Island
	return show("travel", t).gui
end
local hideApi = script:FindFirstChild("Hide") or Instance.new("BindableFunction")
hideApi.Name = "Hide"
hideApi.Parent = script
hideApi.OnInvoke = function()
	if current and (current.mode == "travel" or current.mode == "play") and current.gui.Parent then -- v1.1: + play
		current.gui:Destroy()
		current = nil
		setState("done")
	end
	return true
end
local playApi = script:FindFirstChild("Play") or Instance.new("BindableFunction") -- v1.1
playApi.Name = "Play"
playApi.Parent = script
playApi.OnInvoke = function(target)
	local t = (target == "Arena") and "Arena" or "Sandbox"
	if briefOn and BRIEF_KEY[target] then t = target end -- v1.3
	show("play", t)
	return true
end
local replayApi = script:FindFirstChild("Replay") or Instance.new("BindableFunction")
replayApi.Name = "Replay"
replayApi.Parent = script
replayApi.OnInvoke = function()
	show("join", nil)
	return true
end

-- join (or arrival after a trip)
local arriving = earlyCopy -- v1.9: already on screen
if not arriving then pcall(function() arriving = TeleportService:GetArrivingTeleportGui() end) end
local arrivedFrom = arriving and arriving:GetAttribute("EggLoaderTarget")
local carried = arriving and tonumber(arriving:GetAttribute("EggLoaderCarry")) -- v1.2
briefSquad = arriving and arriving:GetAttribute("EggLoaderSquad") -- v1.3
arriveTip = arriving and arriving:GetAttribute("EggLoaderTipIdx") -- v1.9
local keepCopy = earlyCopy ~= nil and arriving == earlyCopy and (arrivedFrom == "Arena" or arrivedFrom == "Sandbox" or arrivedFrom == "Bots"
	or arrivedFrom == "Island") -- v1.9
if arriving and not keepCopy then arriving:Destroy() end
if arrivedFrom == "Arena" or arrivedFrom == "Sandbox" or arrivedFrom == "Bots" or arrivedFrom == "Island" then -- v1.1 / v1.3: after a trip -> "arrive"; else the splash
	local s = show("arrive", arrivedFrom)
	if carryOn and s then -- v1.2: start where the trip's egg was
		s.p = math.clamp(carried or ARRIVE_FLOOR, 0, 0.95)
		player:SetAttribute("EggLoaderArriveFrom", s.p)
	end
	if s then s.p0 = s.p end -- v1.9: the bar moves on from here
	if keepCopy and s then -- v1.9: swap the trip's screen for this one in one frame, once this one is drawn
		local copy = arriving
		task.spawn(function()
			local labels = {}
			for _, d in ipairs(s.gui:GetDescendants()) do if d:IsA("TextLabel") then table.insert(labels, d) end end
			local done = false
			task.spawn(function() pcall(function() ContentProvider:PreloadAsync(labels) end) done = true end)
			local t0 = os.clock()
			local maxWait = tonumber(script:GetAttribute("EggLoaderSwapWait")) or 2
			while not done and os.clock() - t0 < maxWait do task.wait() end
			RunService.RenderStepped:Wait()
			if copy.Parent then copy:Destroy() end
			player:SetAttribute("EggLoaderArriveCopy", done and "kept" or "timeout")
		end)
	end
elseif splashOn then
	show("splash", nil)
else
	show("join", nil)
end
