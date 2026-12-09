-- PrematchCam v1.0 (Mecha Dino Arena) — the camera fly-over during the 10 s pre-match countdown (LocalScript, StarterPlayerScripts).
-- MDA-531, plan docs/plans/PREMATCH_LOCK_PAN_v1.0.md rule 5, mockup docs/mockups/prematch_pan_lock_v0.1.html "A · Fly over"; Kepu
-- 2026-11-13 18:23 "during the countdown for game start the camera should pan to the point then pan back to the dinos".
-- Runs while ReplicatedStorage.Practice PrPrematch == true, ReplicatedStorage.Hardpoint HpPhase == "warmup", you are out of the menu
--   (InMenu ~= true) and your dino is alive. L = HpPointEndsAt - server time (seconds left in the countdown):
--   * L > PanStart (9): the normal camera.
--   * take (once per warm-up, only while PanOrbitAt < L <= PanStart, and never while another script has ShoulderCamExternal):
--     the current camera CFrame / type / FOV are saved, character ShoulderCamExternal = true (ShoulderCam 1.10 stands aside, as
--     for the Dilo scope / Cruise Missile), CameraType Scriptable, character PrematchPanning = true.
--   * out (take -> PanOrbitAt (7)): glides along a curve from the saved view up over a high midpoint (PanHighUp (80) studs above
--     the middle of the way) to the orbit start, looking from the saved look point over to the point; FOV -> PanFov (60).
--   * orbit (PanOrbitAt -> PanBackAt (5)): circles the point (HpPoints[HpIndex], else the first) at PanOrbitRadius (60) studs out
--     and PanOrbitHeight (70) studs up, PanOrbitSpeed (0.35) rad/s, looking at the point; it starts on the side facing your dino.
--   * back (PanBackAt -> PanEndAt (3)): glides from where the orbit is over a high midpoint back to the saved view; FOV back.
--   * L <= PanEndAt, leaving the warm-up, the menu, death or the character going away: the camera is handed back at once (saved
--     type / CFrame / FOV, ShoulderCamExternal false, PrematchPanning false). The last 3 s are free to look around.
--   Late join (L <= PanOrbitAt when it would start): no pan this warm-up.
-- Render step "DinoPrematchCam" at Camera + 8 (after ShoulderCam at Camera and the Cruise cam at Camera + 6).
-- Switch: script attribute PrematchCamEnabled (default true, read per frame; false = no pan, and a running pan hands back).
-- Every number above is a script attribute of the same name. Diagnostics: PrematchCamVersion, PrematchCamState ("off" / "out" /
--   "orbit" / "back" / "done"), PrematchCamPans (pans started).
-- v1.1 (hero intro for Team Deathmatch / Free for All; Kepu 2026-12-08 19:23 "For team deathmatch and free for all, the
--   countdown part when you load in still functions like Hardpoint where the camera pans to the first point before starting";
--   19:38 "Let's go with A" on mockup docs/mockups/prematch_tdm_ffa_v0.1 "A · Hero intro"). Root cause: 1.0 never read
--   ReplicatedStorage.Hardpoint HpMode, and HardpointServer 1.12 / 1.13 keep publishing the hidden points (they drive spawns).
--   While HpMode is "tdm" or "ffa" and script attribute PrematchCamHeroEnabled ~= false (read per take), the warm-up camera is
--   the hero intro instead of the point fly-over (every other rule of 1.0 holds: same on-conditions, ShoulderCamExternal /
--   PrematchPanning, once per warm-up, hand-back on leaving the warm-up / menu / death / character change):
--   * take: HeroLateAt (6) < L <= HeroStart (10). Later = no intro this warm-up. Frame = your HumanoidRootPart at the take
--     (F = its flat look, R = right, U = up). Size k = clamp(character height (extents Y) / HeroSizeRef (11), 0.7, 2.5).
--     Spot at angle a, distance d, height h: root + (F cos a + R sin a) d k + U h k.
--   * push (take -> HeroWideAt (7)): a 28 -> 22 deg, d 21 -> 15, h 3.5 -> 3, looking at root + U 2.5k, FOV -> HeroFov (52).
--   * wide (HeroWideAt -> HeroBackAt (4)): a 22 -> -24 deg, d 15 -> 22, h 3 -> 5, looking at root + U 3k.
--   * back (HeroBackAt -> HeroEndAt (3)): glides over a lifted midpoint (U 4k) to the saved view, look and FOV back to the saved ones.
--   * L <= HeroEndAt: handed back as 1.0 (the last 3 s are free to look around).
--   * walls: a ray from the look point to the spot (characters and DinoIsland.Bots left out, CanCollide ignored) pulls the
--     camera in to 1 stud before a hit, never nearer than HeroMinDist (6) x k; the pulled distance eases (in fast, out slow).
--   * character attribute PrematchHero = true during push and wide (PrematchCountdown 1.4 shows your name plate then), false
--     otherwise. States "hero push" / "hero wide" / "hero back". Hardpoint (HpMode "hardpoint" / missing) = exactly 1.0.
--   Diagnostics: PrematchCamHeroes (hero intros started), PrematchCamLast ("hero" / "point").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local VERSION = "1.0"
script:SetAttribute("PrematchCamVersion", VERSION)
for k, v in pairs({PrematchCamEnabled = true, PanStart = 9, PanOrbitAt = 7, PanBackAt = 5, PanEndAt = 3, PanOrbitRadius = 60,
	PanOrbitHeight = 70, PanOrbitSpeed = 0.35, PanHighUp = 80, PanFov = 60, PrematchCamPans = 0}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
VERSION = "1.1" -- v1.1 hero intro in TDM / FFA
script:SetAttribute("PrematchCamVersion", VERSION)
for k, v in pairs({PrematchCamHeroEnabled = true, HeroStart = 10, HeroLateAt = 6, HeroWideAt = 7, HeroBackAt = 4, HeroEndAt = 3,
	HeroFov = 52, HeroSizeRef = 11, HeroMinDist = 6, PrematchCamHeroes = 0}) do -- v1.1
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
-- v1.2 (Kepu 2026-12-09 16:04 "on team deathmatch it was zooming in on the spawn plate not my Dino, my Dino was at a totally separate
--   area so when it started it jumped to my Dino's cam which was somewhere else"; Studio 2026-12-09 TDM: the hero take ran at L = 10, the
--   same frame the menu closed, with the body still where the menu left it (88, 7, 904); 0.2 s later PracticeServer placeHuman put it on
--   its spawn spot (-450, 19, 566) and stamped the player's PrPlacedAt, but 1.1 had fixed the frame at the take, so the intro showed the
--   old spot and the hand-back jumped 600 studs):
--   * settle: the hero take waits until the menu has been closed HeroSettle (0.6) s AND the player's PrPlacedAt has changed since then
--     (or HeroSettleMax (1.5) s have passed without it). Still no take later than HeroLateAt. Switch: script attribute
--     PrematchCamSettleEnabled (default true, read per frame; false = 1.1 take at once).
--   * follow: during push and wide, if the HumanoidRootPart is more than HeroReanchor (12) x k studs from the framed spot (any
--     teleport), the frame moves to it (spot, facing, the saved view and look shifted by the same move, wall pull-in reset). Switch:
--     script attribute PrematchCamFollowEnabled (default true, read per frame; false = 1.1 fixed frame). Diagnostic:
--     PrematchCamReanchors (count).
VERSION = "1.2" -- v1.2 hero take waits for the spawn placement; frame follows a moved body
script:SetAttribute("PrematchCamVersion", VERSION)
for k, v in pairs({PrematchCamSettleEnabled = true, HeroSettle = 0.6, HeroSettleMax = 1.5, PrematchCamFollowEnabled = true,
	HeroReanchor = 12, PrematchCamReanchors = 0}) do -- v1.2
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
local function cfg(k) return tonumber(script:GetAttribute(k)) or 0 end
local function setState(s) if script:GetAttribute("PrematchCamState") ~= s then script:SetAttribute("PrematchCamState", s) end end
setState("off")

local player = Players.LocalPlayer
local hp = ReplicatedStorage:WaitForChild("Hardpoint", 60)
if not hp then return end

local function smooth(t) t = math.clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function bezier(a, b, c, t) local u = 1 - t return a * (u * u) + b * (2 * u * t) + c * (t * t) end
local function pointPos()
	local ok, list = pcall(function() return HttpService:JSONDecode(hp:GetAttribute("HpPoints") or "[]") end)
	if not ok or type(list) ~= "table" then return nil end
	local i = tonumber(hp:GetAttribute("HpIndex"))
	local p = (i and list[i]) or list[1]
	if type(p) ~= "table" or not tonumber(p.x) then return nil end
	return Vector3.new(tonumber(p.x), tonumber(p.y) or 0, tonumber(p.z) or 0)
end

local pan = nil -- {saved = {cf, type, fov}, char, p1, a0, takeL, savedLook, ownsExternal}
local menuOffAt, placedSinceMenu = os.clock(), false -- v1.2
player:GetAttributeChangedSignal("InMenu"):Connect(function()
	if player:GetAttribute("InMenu") ~= true then menuOffAt, placedSinceMenu = os.clock(), false end
end)
player:GetAttributeChangedSignal("PrPlacedAt"):Connect(function() placedSinceMenu = true end)
local function heroSettled() -- v1.2
	if script:GetAttribute("PrematchCamSettleEnabled") == false then return true end
	local since = os.clock() - menuOffAt
	return since >= cfg("HeroSettle") and (placedSinceMenu or since >= cfg("HeroSettleMax"))
end
local doneFor = nil -- the HpPointEndsAt a pan already ran (or was skipped) for

local function release(state)
	if not pan then return end
	local cam = workspace.CurrentCamera
	if cam then
		cam.CameraType = pan.saved.type
		cam.CFrame = pan.saved.cf
		cam.FieldOfView = pan.saved.fov
	end
	if pan.char and pan.char.Parent then
		if pan.ownsExternal then pan.char:SetAttribute("ShoulderCamExternal", false) end
		pan.char:SetAttribute("PrematchPanning", false)
		if pan.hero then pan.char:SetAttribute("PrematchHero", false) end -- v1.1
	end
	pan = nil
	setState(state or "done")
end

local function orbitPos(p1, ang)
	return p1 + Vector3.new(math.cos(ang) * cfg("PanOrbitRadius"), cfg("PanOrbitHeight"), math.sin(ang) * cfg("PanOrbitRadius"))
end

local BIND = "DinoPrematchCam"
pcall(function() RunService:UnbindFromRenderStep(BIND) end)
RunService:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 8, function()
	local pr = ReplicatedStorage:FindFirstChild("Practice")
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local ends = tonumber(hp:GetAttribute("HpPointEndsAt")) or 0
	local L = ends - workspace:GetServerTimeNow()
	local on = script:GetAttribute("PrematchCamEnabled") ~= false and pr ~= nil and pr:GetAttribute("PrPrematch") == true
		and hp:GetAttribute("HpPhase") == "warmup" and player:GetAttribute("InMenu") ~= true
		and hum ~= nil and hum.Health > 0 and hrp ~= nil
	if pan then
		if not on or char ~= pan.char or L <= cfg(pan.hero and "HeroEndAt" or "PanEndAt") then release() return end -- v1.1: hero end
	else
		if not on then setState("off") return end
		local mode = hp:GetAttribute("HpMode") -- v1.1: hero intro in TDM / FFA
		if (mode == "tdm" or mode == "ffa") and script:GetAttribute("PrematchCamHeroEnabled") ~= false then
			if doneFor == ends or L > cfg("HeroStart") then return end
			if L > cfg("HeroLateAt") and not heroSettled() then return end -- v1.2: wait for the spawn placement
			doneFor = ends
			if L <= cfg("HeroLateAt") or char:GetAttribute("ShoulderCamExternal") == true then setState("off") return end -- late / busy
			local cam = workspace.CurrentCamera
			if not cam then return end
			local look = hrp.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
			local okE, ext = pcall(function() return char:GetExtentsSize() end)
			local size = okE and ext.Y or cfg("HeroSizeRef")
			pan = {saved = {cf = cam.CFrame, type = cam.CameraType, fov = cam.FieldOfView}, char = char, hero = true,
				o = hrp.Position, F = flat, R = flat:Cross(Vector3.yAxis), takeL = L, ownsExternal = true,
				k = math.clamp(size / math.max(cfg("HeroSizeRef"), 0.1), 0.7, 2.5), dist = nil}
			pan.savedLook = cam.CFrame.Position + cam.CFrame.LookVector * 20
			char:SetAttribute("ShoulderCamExternal", true)
			char:SetAttribute("PrematchPanning", true)
			char:SetAttribute("PrematchHero", true)
			cam.CameraType = Enum.CameraType.Scriptable
			script:SetAttribute("PrematchCamPans", cfg("PrematchCamPans") + 1)
			script:SetAttribute("PrematchCamHeroes", cfg("PrematchCamHeroes") + 1)
			script:SetAttribute("PrematchCamLast", "hero")
		end
	end
	if pan and pan.hero then -- v1.1: the hero path
		local cam = workspace.CurrentCamera
		if not cam then return end
		if cam.CameraType ~= Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Scriptable end
		if script:GetAttribute("PrematchCamFollowEnabled") ~= false and L > cfg("HeroBackAt") then -- v1.2: follow a moved body
			local moved = hrp.Position - pan.o
			if moved.Magnitude > cfg("HeroReanchor") * pan.k then
				local lv = hrp.CFrame.LookVector
				local fl = Vector3.new(lv.X, 0, lv.Z)
				fl = fl.Magnitude > 0.01 and fl.Unit or pan.F
				pan.o, pan.F, pan.R = hrp.Position, fl, fl:Cross(Vector3.yAxis)
				pan.saved.cf = pan.saved.cf + moved
				pan.savedLook = pan.savedLook + moved
				pan.dist = nil
				script:SetAttribute("PrematchCamReanchors", cfg("PrematchCamReanchors") + 1)
			end
		end
		local k, o, F, R = pan.k, pan.o, pan.F, pan.R
		local wideAt, backAt, endAt = cfg("HeroWideAt"), cfg("HeroBackAt"), cfg("HeroEndAt")
		local function lerp(a, b, t) return a + (b - a) * t end
		local function spot(aDeg, d, h)
			local a = math.rad(aDeg)
			return o + (F * math.cos(a) + R * math.sin(a)) * (d * k) + Vector3.yAxis * (h * k)
		end
		local function clear(target, want) -- pull in before walls, eased
			local dir = want - target
			local full = dir.Magnitude
			if full < 0.01 then return want end
			local allow = full
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local skip = {}
			for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(skip, p.Character) end end
			local isl = workspace:FindFirstChild("DinoIsland")
			local bots = isl and isl:FindFirstChild("Bots")
			if bots then table.insert(skip, bots) end
			params.FilterDescendantsInstances = skip
			params.RespectCanCollide = false
			local hit = workspace:Raycast(target, dir, params)
			if hit then allow = math.max((hit.Position - target).Magnitude - 1, cfg("HeroMinDist") * k) end
			allow = math.min(allow, full)
			pan.dist = pan.dist or allow
			pan.dist = pan.dist + (allow - pan.dist) * ((allow < pan.dist) and 0.5 or 0.08)
			return target + dir.Unit * math.min(pan.dist, full)
		end
		local pos, look, fov
		if L > wideAt then -- push
			local t = smooth((pan.takeL - L) / math.max(0.05, pan.takeL - wideAt))
			look = o + Vector3.yAxis * (2.5 * k)
			pos = clear(look, spot(lerp(28, 22, t), lerp(21, 15, t), lerp(3.5, 3, t)))
			fov = lerp(pan.saved.fov, cfg("HeroFov"), smooth((pan.takeL - L) / 0.6))
			setState("hero push")
		elseif L > backAt then -- wide
			local t = smooth((wideAt - L) / math.max(0.05, wideAt - backAt))
			look = o + Vector3.yAxis * (lerp(2.5, 3, t) * k)
			pos = clear(look, spot(lerp(22, -24, t), lerp(15, 22, t), lerp(3, 5, t)))
			fov = cfg("HeroFov")
			setState("hero wide")
		else -- back
			if pan.char:GetAttribute("PrematchHero") == true then pan.char:SetAttribute("PrematchHero", false) end
			local t = smooth((backAt - L) / math.max(0.05, backAt - endAt))
			pan.backFrom = pan.backFrom or cam.CFrame.Position
			local from = pan.backFrom
			local savedPos = pan.saved.cf.Position
			local high = (from + savedPos) / 2 + Vector3.yAxis * (4 * k)
			pos = bezier(from, high, savedPos, t)
			look = (o + Vector3.yAxis * (3 * k)):Lerp(pan.savedLook, t)
			fov = cfg("HeroFov") + (pan.saved.fov - cfg("HeroFov")) * t
			setState("hero back")
		end
		if (look - pos).Magnitude > 0.1 then cam.CFrame = CFrame.lookAt(pos, look) end
		cam.FieldOfView = fov
		return
	end
	if not pan then
		if doneFor == ends or L > cfg("PanStart") then return end
		doneFor = ends
		if L <= cfg("PanOrbitAt") or char:GetAttribute("ShoulderCamExternal") == true then setState("off") return end -- late / busy
		local p1 = pointPos()
		local cam = workspace.CurrentCamera
		if not (p1 and cam) then return end
		local d = hrp.Position - p1
		pan = {saved = {cf = cam.CFrame, type = cam.CameraType, fov = cam.FieldOfView}, char = char, p1 = p1,
			a0 = math.atan2(d.Z, d.X), takeL = L, ownsExternal = true}
		pan.savedLook = cam.CFrame.Position + cam.CFrame.LookVector * 20
		char:SetAttribute("ShoulderCamExternal", true)
		char:SetAttribute("PrematchPanning", true)
		cam.CameraType = Enum.CameraType.Scriptable
		script:SetAttribute("PrematchCamPans", cfg("PrematchCamPans") + 1)
		script:SetAttribute("PrematchCamLast", "point") -- v1.1
	end
	local cam = workspace.CurrentCamera
	if not cam then return end
	if cam.CameraType ~= Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Scriptable end
	local orbitAt, backAt, endAt = cfg("PanOrbitAt"), cfg("PanBackAt"), cfg("PanEndAt")
	local p1, savedPos = pan.p1, pan.saved.cf.Position
	local speed = cfg("PanOrbitSpeed")
	local pos, look, fov
	if L > orbitAt then -- out
		local t = smooth((pan.takeL - L) / math.max(0.05, pan.takeL - orbitAt))
		local o = orbitPos(p1, pan.a0)
		local high = (savedPos + o) / 2 + Vector3.new(0, cfg("PanHighUp"), 0)
		pos = bezier(savedPos, high, o, t)
		look = pan.savedLook:Lerp(p1, t)
		fov = pan.saved.fov + (cfg("PanFov") - pan.saved.fov) * t
		setState("out")
	elseif L > backAt then -- orbit
		pos = orbitPos(p1, pan.a0 + speed * (orbitAt - L))
		look, fov = p1, cfg("PanFov")
		setState("orbit")
	else -- back
		local t = smooth((backAt - L) / math.max(0.05, backAt - endAt))
		local o = orbitPos(p1, pan.a0 + speed * (orbitAt - backAt))
		local high = (savedPos + o) / 2 + Vector3.new(0, cfg("PanHighUp"), 0)
		pos = bezier(o, high, savedPos, t)
		look = p1:Lerp(pan.savedLook, t)
		fov = cfg("PanFov") + (pan.saved.fov - cfg("PanFov")) * t
		setState("back")
	end
	if (look - pos).Magnitude > 0.1 then cam.CFrame = CFrame.lookAt(pos, look) end
	cam.FieldOfView = fov
end)

player.CharacterRemoving:Connect(function() release("off") end)
