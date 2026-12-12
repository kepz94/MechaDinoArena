-- TenoMovesFX v1.7 (Mecha Dino Arena) — the client effects of the teno's mecha moves, build 1 (LocalScript in
-- StarterPlayerScripts; every client draws every teno). Plan docs/plans/TENO_ABILITIES_v1.0.md Task 7 (MDA-179), mockup
-- docs/mockups/teno_abilities_options.html v0.3 (rings, dust, heat glow, the catapult boulder leaving the bucket).
-- Reads TenoMovesServer 1.0's character stamps (the server also draws the boulders and rubble patches itself):
--   * Tail Grab: TenoGrabStartedAt + 0.3 s -> a white flash at the tail tip (Tail5_main * (-1.6 x scale, 0, 0));
--     TenoGrabLandAt -> a ring at TenoGrabLand, radius TenoGrabCrashRadius (6 when 0), plus dust.
--   * Boulder Mortar: TenoMortarFiredAt -> the TPart_tmortar "rock" piece hides (Transparency 1) and comes back after
--     ROCK_RELOAD (2.4) s; TenoMortarLandedAt -> a ring at TenoMortarLand, radius TenoMortarSplash, plus dust.
--   * Stomp Shockwave: TenoStompStartedAt -> the TPart_tstomp "heat" plates glow in over 0.5 s and fade out over 0.6 s
--     after the hit; TenoStompAt -> a ring at TenoStompCenter, radius TenoStompRange, plus dust.
--   * Hydraulic Leap: TenoLeapLandedAt -> a ring under the root, radius TenoLeapRadius, plus dust.
--   Ring: a flat Neon cylinder in Workspace.DinoFX_Local.TenoMovesFX growing from 2 studs to 2 x radius over RING_TIME
--   (0.5) s while fading out; dust: 10 grey puffs thrown out flat and fading over 0.8 s. Nothing collides or is queried.
-- Switch: script attribute TenoMovesFXEnabled (default true, read at each event; false = none of the above).
-- Diagnostics (LocalPlayer): TenoMovesFXVersion, TenoMovesFXEvents (count), TenoMovesFXLast (event name).
-- v1.1 (build 2, TenoMovesServer 1.3; mockup v0.3: green bellow rings, the Target Painter's red beams + reticles, the mud
--   coat; Kepu 2026-11-02 "Next"):
--   * Herd Bellow: TenoBellowAt -> a green ring (radius TenoBellowRange) at the teno and a green flash on each name in
--     TenoBellowTargets; each of them gets a green disc "TenoBellowAura" under it until its TenoBellowedUntil passes.
--   * Challenge Call: TenoChallengeAt -> one thin red beam "TenoPaintBeam" from the TPart_tchallenge "lens" (else
--     Torso_chest) to each name in TenoChallengeTargets (k-th one 0.15 x k s later, 0.9 s each) and a red disc
--     "TenoMarkReticle" under each until its TenoWeakUntil passes.
--   * Mud Armor: TenoMudStartedAt -> brown puffs around the teno for the 1.2 s wallow; TenoMudCoatAt -> "TenoMudCoat"
--     plates (3 on each of 13 body parts, two mud browns) that follow the body until TenoMudEndedAt or TenoMudUntil;
--     TenoMudBlockAt -> a brown flash at the root; TenoMudSplashAt -> a brown ring (radius TenoMudSplash) and puffs.
--   Followers (auras, reticles, plates) are anchored local parts moved every RenderStepped (nothing welded to a body).
--   Names resolve to player characters, then Workspace.DinoIsland.Bots children. Switch: script attribute
--   TenoMovesFXSupportEnabled (default true, read at each event; false = 1.0).
-- v1.2 (Kepu 2026-11-02 visual check, "fix all the failed ones"):
--   * Stomp: a shockwave ring you can see. TenoStompAt -> "TenoWave": 28 Neon blocks in a circle that grow from 2 studs to
--     TenoStompRange over 0.7 s and fade (heat orange), a second cream one 0.1 s later over 0.5 s, and 16 dust puffs
--     thrown out to 0.6 x range (1.0's flat disc ring and 10 puffs stay).
--   * Herd Bellow: TenoBellowAt -> three green waves (radius TenoBellowRange, 1.0 s each, 0.3 s apart) and, on each buffed
--     dino, a second larger aura disc "TenoBellowAura2" (11 studs, Transparency 0.4) until its TenoBellowedUntil.
--   * Mud Armor: the coat now shows. TenoMudCoatAt -> every visible body part of the teno (not mecha parts, not hitboxes)
--     is tinted locally 50% toward mud brown, and "TenoMudCoat2" plates (3 per coat part, 0.3 x scale thick) sit on the
--     face of each part that points up in the world. Both end at TenoMudEndedAt or TenoMudUntil; the tint puts the exact
--     colours back. (1.1's plates used the part's own Y face, which is a side or inside face on these parts.)
--   Switch: script attribute TenoMovesFXV12Enabled (default true, read at each event; false = 1.1).
-- v1.3 (Kepu 2026-11-02 16:43: "Change the mud armor to be a purple shield armor because the mud armor isn't doing enough
--   visuals" -> "Look only", look "B Energy Armor"): with the switch on, none of the mud visuals play (1.1 puffs, coat,
--   block flash, splash; 1.2 tint and plates). Instead:
--   * TenoMudStartedAt: a purple flash at the root and a 0.5 s purple wave to 8 studs.
--   * TenoMudCoatAt: "TenoShieldPlate" Neon purple shells (every visible body part over 2 cubic studs - not mecha parts,
--     hitboxes or the root - at its size x 1.12 + 0.25, Transparency 0.62) follow the body until TenoMudEndedAt or
--     TenoMudUntil. Each blocked hit (TenoMudBlockAt) flashes them to 0.2 for
--     0.25 s; their resting transparency rises 0.06 per blocked hit (fewer hits left = fainter).
--   * TenoMudEndedAt: a 0.4 s purple wave to 6 studs. TenoMudSplashAt (star): a 0.7 s purple wave to TenoMudSplash.
--   Switch: script attribute TenoMovesFXShieldEnabled (default true, read at each event; false = 1.2 mud look).
-- v1.4 (Kepu 2026-11-02 17:29: the mortar "needs to be beefed up" -> "Big wind-up + whip ... with launch dust and a flash
--   at the bucket"): on TenoMortarFiredAt, a white-hot flash (8 studs) at the catapult bucket's rock, dust around the teno's
--   root (spread 10) and a 0.4 s cream wave to 10 studs on the ground. Switch: script attribute TenoMovesFXMortarBigEnabled
--   (default true, read at each shot; false = 1.3).
-- v1.5 (MDA-217, plan docs/plans/TENO_TAIL_GRAB_v1.0.md; TenoMovesServer 1.7 Over-the-Top grab): the Tail Grab's white flash
--   at the tail tip comes at the catch, TenoGrabCatchAt (when it is newer than TenoGrabStartedAt), instead of 0.3 s after the
--   press. Switch: script attribute TenoMovesFXGrabCatchEnabled (default true, read at each grab; false = 1.4).
-- v1.6 (MDA-276, plan docs/plans/TENO_PARTS_LOOKS_v2.0.md Task 4; TenoMovesServer 1.9): the mortar launch flash (1.4) sits at the
--   TPart_tmortar "muzzle" piece (the Back Cannon's barrel tip, TenoPartsServer 1.3) when there is one, else at the rock as
--   1.5. Switch: script attribute TenoMovesFXMuzzleEnabled (default true, read at each shot; false = 1.5).
-- v1.7 (MDA-286, plan docs/plans/TENO_MOVES_ANIM_v1.0.md Task 5, mockup docs/mockups/teno_moves_anim.html v0.2; Kepu
--   2026-11-05 18:47 picks): the new effects of the animation pass, each with its own switch (script attribute, default true,
--   read at each event). Every piece is Neon / SmoothPlastic, anchored, no collide / query / touch, destroyed after.
--   * Mortar (TenoMovesFXMortarSmokeEnabled), TenoMortarFiredAt: 6 grey smoke puffs out of the TPart_tmortar "muzzle" along
--     its barrel (UpVector) over 0.9 s; a brass casing thrown out of the cannon toward the root's +X side on a 0.7 s arc;
--     dust under Tail4_main (the anchored tail).
--   * Stomp (TenoMovesFXStompCracksEnabled), TenoStompAt: 10 blue crack strips fanning 40 degrees ahead of the root from the
--     ground between the hands, growing to TenoStompRange over 0.45 s, fading out over 0.6 s.
--   * Challenge (TenoMovesFXChallengeScanEnabled), TenoChallengeStartedAt: a blue scan fan (7 rays, 70 degrees, length
--     TenoChallengeRange) from the head, its centre turning from TenoChallengeAimYaw to -TenoChallengeAimYaw degrees with
--     the head (+ = toward the root's +X) between start + 0.2 and start + 0.65; TenoChallengeAt: a yellow "!" above each
--     TenoChallengeTargets model for 0.8 s and a 0.7 s blue wave to TenoChallengeRange.
--   * Leap (TenoMovesFXLeapSteamEnabled), on a teno with TenoLeapOnJump: JumpStartedAt + JumpWindup (0.12) and
--     TenoLeapLandedAt: 4 white steam puffs rising from each FootL_meta / FootR_meta.
--   * Shield (TenoMovesFXShieldPulseEnabled), TenoMudCoatAt: a lilac disc from the TPart_tmud "disc" (its size and facing)
--     growing to 10 x scale studs across over 0.75 s while fading (look only).
-- v1.8 (filler bots, plan docs/plans/FILLER_BOTS_v1.0.md T3, MDA-576): bot models in Workspace.DinoIsland.Bots (practice and
--   filler bots) get the same effects as players through the client module BotChars 1.0 (a stand-in "player" per bot).
--   Switch: script attribute BotFXEnabled (default true; false = 1.7).
local Players = game:GetService("Players")
local BC = (function() -- v1.8 filler bots
	if script:GetAttribute("BotFXEnabled") == nil then script:SetAttribute("BotFXEnabled", true) end
	local ok, m = pcall(function() return require(Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("BotChars", 5)) end)
	return ok and m or nil
end)()
local TweenService = game:GetService("TweenService")

local VERSION = "1.2"
VERSION = "1.3" -- v1.3 purple shield look
VERSION = "1.4" -- v1.4 mortar launch FX
VERSION = "1.5" -- v1.5 grab flash at the catch
VERSION = "1.6" -- v1.6 launch flash at the cannon muzzle
VERSION = "1.7" -- v1.7 animation pass effects
VERSION = "1.8" -- v1.8 filler bots: bots drawn too (BotChars)
if script:GetAttribute("TenoMovesFXMuzzleEnabled") == nil then script:SetAttribute("TenoMovesFXMuzzleEnabled", true) end -- v1.6
if script:GetAttribute("TenoMovesFXGrabCatchEnabled") == nil then script:SetAttribute("TenoMovesFXGrabCatchEnabled", true) end -- v1.5
local RING_TIME, ROCK_RELOAD = 0.5, 2.4
local player = Players.LocalPlayer
player:SetAttribute("TenoMovesFXVersion", VERSION)
if script:GetAttribute("TenoMovesFXEnabled") == nil then script:SetAttribute("TenoMovesFXEnabled", true) end
local function on() return script:GetAttribute("TenoMovesFXEnabled") ~= false end
if script:GetAttribute("TenoMovesFXShieldEnabled") == nil then script:SetAttribute("TenoMovesFXShieldEnabled", true) end -- v1.3
local function shieldLook() return script:GetAttribute("TenoMovesFXShieldEnabled") ~= false end

local folder
local function fx()
	if folder and folder.Parent then return folder end
	local root = workspace:FindFirstChild("DinoFX_Local")
	if not root then
		root = Instance.new("Folder")
		root.Name = "DinoFX_Local"
		root.Parent = workspace
	end
	folder = root:FindFirstChild("TenoMovesFX") or Instance.new("Folder")
	folder.Name = "TenoMovesFX"
	folder.Parent = root
	return folder
end
local function part(name, shape, size, cf, color, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Transparency = transparency or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = fx()
	return p
end
local function count(name)
	player:SetAttribute("TenoMovesFXEvents", (player:GetAttribute("TenoMovesFXEvents") or 0) + 1)
	player:SetAttribute("TenoMovesFXLast", name)
end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function ground(pos)
	local ex = {fx()}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	rayParams.FilterDescendantsInstances = ex
	local g = workspace:Raycast(pos + Vector3.new(0, 20, 0), Vector3.new(0, -80, 0), rayParams)
	return g and g.Position or pos
end
local function ring(pos, radius, color)
	local at = ground(pos) + Vector3.new(0, 0.2, 0)
	local r = part("TenoRing", Enum.PartType.Cylinder, Vector3.new(0.3, 2, 2), CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90)), color, 0.15)
	local d = math.max(2, radius * 2)
	TweenService:Create(r, TweenInfo.new(RING_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{Size = Vector3.new(0.3, d, d), Transparency = 1}):Play()
	task.delay(RING_TIME + 0.1, function() r:Destroy() end)
end
local function dust(pos, spread)
	local at = ground(pos)
	for i = 1, 10 do
		local a = i * 0.628 + math.random() * 0.4
		local s = 1.5 + math.random() * 1.5
		local p = part("TenoDust", Enum.PartType.Ball, Vector3.one * s, CFrame.new(at + Vector3.new(0, s / 2, 0)),
			Color3.fromRGB(205, 196, 176), 0.35)
		p.Material = Enum.Material.SmoothPlastic
		local to = at + Vector3.new(math.cos(a) * spread, s * 0.8, math.sin(a) * spread)
		TweenService:Create(p, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{CFrame = CFrame.new(to), Size = Vector3.one * s * 1.8, Transparency = 1}):Play()
		task.delay(0.9, function() p:Destroy() end)
	end
end
local function flash(pos, size)
	local p = part("TenoFlash", Enum.PartType.Ball, Vector3.one * size * 0.4, CFrame.new(pos), Color3.new(1, 1, 1), 0.15)
	TweenService:Create(p, TweenInfo.new(0.3), {Size = Vector3.one * size * 1.4, Transparency = 1}):Play()
	task.delay(0.35, function() p:Destroy() end)
end
local function roles(char, id, role)
	local out = {}
	local m = char:FindFirstChild("TPart_" .. id)
	if m then
		for _, d in ipairs(m:GetChildren()) do
			if d:IsA("BasePart") and d:GetAttribute("TPartRole") == role then table.insert(out, d) end
		end
	end
	return out
end
local function num(char, k, d) return tonumber(char:GetAttribute(k)) or d end
local function fresh(char, k) -- a stamp younger than 2 s
	local at = char:GetAttribute(k)
	return typeof(at) == "number" and math.abs(workspace:GetServerTimeNow() - at) < 2
end

-- v1.5: the grab flash waits for the catch (see the header)
local function grabFlashDelay(char)
	local st, ca = tonumber(char:GetAttribute("TenoGrabStartedAt")), tonumber(char:GetAttribute("TenoGrabCatchAt"))
	if script:GetAttribute("TenoMovesFXGrabCatchEnabled") == false or not st or not ca or ca <= st then return 0.3 end
	return math.clamp(ca - workspace:GetServerTimeNow(), 0, 2)
end
local function watch(char)
	char:GetAttributeChangedSignal("TenoGrabStartedAt"):Connect(function()
		if not on() or not fresh(char, "TenoGrabStartedAt") then return end
		task.delay(grabFlashDelay(char), function()
			local tip = char:FindFirstChild("Tail5_main", true)
			if tip and tip:IsA("BasePart") then
				flash((tip.CFrame * CFrame.new(-1.6 * char:GetScale(), 0, 0)).Position, 4)
				count("grab")
			end
		end)
	end)
	char:GetAttributeChangedSignal("TenoGrabLandAt"):Connect(function()
		local land = char:GetAttribute("TenoGrabLand")
		if not on() or not fresh(char, "TenoGrabLandAt") or typeof(land) ~= "Vector3" then return end
		local r = num(char, "TenoGrabCrashRadius", 0)
		ring(land, r > 0 and r or 6, Color3.fromRGB(255, 226, 160))
		dust(land, 8)
		count("grabLand")
	end)
	char:GetAttributeChangedSignal("TenoMortarFiredAt"):Connect(function()
		if not on() or not fresh(char, "TenoMortarFiredAt") then return end
		for _, rock in ipairs(roles(char, "tmortar", "rock")) do
			rock.Transparency = 1
			task.delay(ROCK_RELOAD, function() if rock.Parent then rock.Transparency = 0 end end)
		end
		count("mortarFire")
	end)
	char:GetAttributeChangedSignal("TenoMortarLandedAt"):Connect(function()
		local land = char:GetAttribute("TenoMortarLand")
		if not on() or not fresh(char, "TenoMortarLandedAt") or typeof(land) ~= "Vector3" then return end
		ring(land, num(char, "TenoMortarSplash", 10), Color3.fromRGB(255, 226, 160))
		dust(land, 10)
		count("mortarLand")
	end)
	char:GetAttributeChangedSignal("TenoStompStartedAt"):Connect(function()
		if not on() or not fresh(char, "TenoStompStartedAt") then return end
		for _, h in ipairs(roles(char, "tstomp", "heat")) do
			h.Transparency = 1
			local up = TweenService:Create(h, TweenInfo.new(0.5), {Transparency = 0})
			up.Completed:Connect(function()
				if h.Parent then TweenService:Create(h, TweenInfo.new(0.6), {Transparency = 1}):Play() end
			end)
			up:Play()
		end
		count("stompRear")
	end)
	char:GetAttributeChangedSignal("TenoStompAt"):Connect(function()
		local c = char:GetAttribute("TenoStompCenter")
		if not on() or not fresh(char, "TenoStompAt") or typeof(c) ~= "Vector3" then return end
		ring(c, num(char, "TenoStompRange", 14), Color3.fromRGB(255, 241, 200))
		dust(c, 12)
		count("stomp")
	end)
	char:GetAttributeChangedSignal("TenoLeapLandedAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on() or not fresh(char, "TenoLeapLandedAt") or not root then return end
		ring(root.Position, num(char, "TenoLeapRadius", 12), Color3.fromRGB(255, 211, 77))
		dust(root.Position, 10)
		count("leapLand")
	end)
end
local function onPlayer(p)
	p.CharacterAdded:Connect(watch)
	if p.Character then watch(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
if BC then BC.watch(script, onPlayer) end -- v1.8 filler bots

-- v1.1: build-2 effects ---------------------------------------------------------------------------------------------------
local RunService = game:GetService("RunService")
if script:GetAttribute("TenoMovesFXSupportEnabled") == nil then script:SetAttribute("TenoMovesFXSupportEnabled", true) end
local function on2() return on() and script:GetAttribute("TenoMovesFXSupportEnabled") ~= false end
local GREEN, RED, MUD, MUD2 = Color3.fromRGB(95, 209, 106), Color3.fromRGB(255, 42, 42), Color3.fromRGB(91, 61, 34), Color3.fromRGB(122, 85, 48)
local function serverNow() return workspace:GetServerTimeNow() end
local function modelNamed(name)
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl.Character and pl.Character.Name == name then return pl.Character end
	end
	local isl = workspace:FindFirstChild("DinoIsland")
	local bots = isl and isl:FindFirstChild("Bots")
	return bots and bots:FindFirstChild(name) or nil
end
local function namesOf(char, k)
	local out = {}
	local v = char:GetAttribute(k)
	if typeof(v) ~= "string" then return out end
	for n in string.gmatch(v, "[^|]+") do
		local m = modelNamed(n)
		if m then table.insert(out, m) end
	end
	return out
end
local followers = {} -- {part, step(part) -> keep}
RunService.RenderStepped:Connect(function()
	for i = #followers, 1, -1 do
		local f = followers[i]
		local okF, keep = pcall(f.step, f.part)
		if not okF or not keep or not f.part.Parent then
			f.part:Destroy()
			table.remove(followers, i)
		end
	end
end)
local function follow(part, step) table.insert(followers, {part = part, step = step}) end
local discRay = RaycastParams.new()
discRay.FilterType = Enum.RaycastFilterType.Exclude
local function groundUnder(m, pos) -- like ground(), but also skips the model itself (a bot is not a player character)
	local ex = {fx(), m}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	discRay.FilterDescendantsInstances = ex
	local g = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -60, 0), discRay)
	return g and g.Position or pos
end
local function disc(m, name, color, untilKey, size)
	local d = part(name, Enum.PartType.Cylinder, Vector3.new(0.2, size, size), CFrame.new(0, -1000, 0), color, 0.55)
	follow(d, function(p)
		local r = m.Parent and m:FindFirstChild("HumanoidRootPart")
		local u = m:GetAttribute(untilKey)
		if not r or typeof(u) ~= "number" or serverNow() >= u then return false end
		local g = groundUnder(m, r.Position)
		p.CFrame = CFrame.new(g + Vector3.new(0, 0.25, 0)) * CFrame.Angles(0, os.clock() * 2, 0) * CFrame.Angles(0, 0, math.rad(90))
		return true
	end)
end
local function puff(pos, spread, color)
	local at = ground(pos)
	for i = 1, 6 do
		local a = i * 1.047 + math.random() * 0.5
		local sz = 1.2 + math.random()
		local p = part("TenoMudPuff", Enum.PartType.Ball, Vector3.one * sz, CFrame.new(at + Vector3.new(0, sz / 2, 0)), color, 0.3)
		p.Material = Enum.Material.SmoothPlastic
		TweenService:Create(p, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{CFrame = CFrame.new(at + Vector3.new(math.cos(a) * spread, sz, math.sin(a) * spread)), Size = Vector3.one * sz * 1.6, Transparency = 1}):Play()
		task.delay(0.8, function() p:Destroy() end)
	end
end
local COAT_PARTS = {"Torso_hips", "Torso_barrel", "Torso_chest", "Neck_base", "Neck_upper", "Tail1_main", "Tail2_main", "Tail3_main",
	"LegL_thigh", "LegR_thigh", "ArmL_upper", "ArmR_upper", "Head_cranium"}
local function watch2(char)
	char:GetAttributeChangedSignal("TenoBellowAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on2() or not fresh(char, "TenoBellowAt") or not root then return end
		ring(root.Position, num(char, "TenoBellowRange", 25), GREEN)
		for _, m in ipairs(namesOf(char, "TenoBellowTargets")) do
			local r = m:FindFirstChild("HumanoidRootPart")
			if r then
				flash(r.Position, 5)
				disc(m, "TenoBellowAura", GREEN, "TenoBellowedUntil", 7)
			end
		end
		count("bellow")
	end)
	char:GetAttributeChangedSignal("TenoChallengeAt"):Connect(function()
		if not on2() or not fresh(char, "TenoChallengeAt") then return end
		local lens = roles(char, "tchallenge", "lens")[1] or char:FindFirstChild("Torso_chest", true)
		for k, m in ipairs(namesOf(char, "TenoChallengeTargets")) do
			disc(m, "TenoMarkReticle", RED, "TenoWeakUntil", 7)
			task.delay(0.15 * (k - 1), function()
				local b = part("TenoPaintBeam", Enum.PartType.Block, Vector3.new(0.25, 0.25, 1), CFrame.new(0, -1000, 0), RED, 0.1)
				local t0 = os.clock()
				follow(b, function(p)
					local r = m.Parent and m:FindFirstChild("HumanoidRootPart")
					if not r or not lens or not lens.Parent or os.clock() - t0 > 0.9 then return false end
					local a, z = lens.Position, r.Position + Vector3.new(0, 2, 0)
					local len = (z - a).Magnitude
					p.Size = Vector3.new(0.25, 0.25, math.max(0.1, len))
					p.CFrame = CFrame.lookAt((a + z) / 2, z)
					return true
				end)
			end)
		end
		count("challenge")
	end)
	char:GetAttributeChangedSignal("TenoMudStartedAt"):Connect(function()
		if shieldLook() or not on2() or not fresh(char, "TenoMudStartedAt") then return end
		task.spawn(function()
			for _ = 1, 6 do
				local root = char:FindFirstChild("HumanoidRootPart")
				if not root then break end
				puff(root.Position + Vector3.new((math.random() - 0.5) * 8, 0, (math.random() - 0.5) * 10), 4, MUD2)
				task.wait(0.2)
			end
		end)
		count("mudWallow")
	end)
	char:GetAttributeChangedSignal("TenoMudCoatAt"):Connect(function()
		if shieldLook() or not on2() or not fresh(char, "TenoMudCoatAt") then return end
		local coatAt = char:GetAttribute("TenoMudCoatAt")
		for _, n in ipairs(COAT_PARTS) do
			local bp = char:FindFirstChild(n, true)
			if bp and bp:IsA("BasePart") then
				for i = 1, 3 do
					local sz = Vector3.new(bp.Size.X * (0.3 + math.random() * 0.3), 0.12, bp.Size.Z * (0.4 + math.random() * 0.3))
					local off = CFrame.new((math.random() - 0.5) * bp.Size.X * 0.6, bp.Size.Y / 2 + 0.03, (math.random() - 0.5) * bp.Size.Z * 0.4)
					local c = part("TenoMudCoat", Enum.PartType.Block, sz, bp.CFrame * off, i % 2 == 1 and MUD or MUD2, 0)
					c.Material = Enum.Material.Slate
					follow(c, function(p)
						if not bp.Parent or not char.Parent then return false end
						local ended = char:GetAttribute("TenoMudEndedAt")
						local u = char:GetAttribute("TenoMudUntil")
						if typeof(ended) == "number" and ended >= coatAt then return false end
						if typeof(u) == "number" and serverNow() >= u then return false end
						p.CFrame = bp.CFrame * off
						return true
					end)
				end
			end
		end
		count("mudCoat")
	end)
	char:GetAttributeChangedSignal("TenoMudBlockAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if shieldLook() or not on2() or not fresh(char, "TenoMudBlockAt") or not root then return end
		flash(root.Position + Vector3.new(0, 2, 0), 6)
		puff(root.Position, 5, MUD2)
		count("mudBlock")
	end)
	char:GetAttributeChangedSignal("TenoMudSplashAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if shieldLook() or not on2() or not fresh(char, "TenoMudSplashAt") or not root then return end
		ring(root.Position, num(char, "TenoMudSplash", 12), MUD2)
		puff(root.Position, 12, MUD2)
		count("mudSplash")
	end)
end
local function onPlayer2(p)
	p.CharacterAdded:Connect(watch2)
	if p.Character then watch2(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer2)
for _, p in ipairs(Players:GetPlayers()) do onPlayer2(p) end
if BC then BC.watch(script, onPlayer2) end -- v1.8 filler bots

-- v1.2: stomp shockwave, bellow waves, visible mud coat ------------------------------------------------------------------
if script:GetAttribute("TenoMovesFXV12Enabled") == nil then script:SetAttribute("TenoMovesFXV12Enabled", true) end
local function on3() return on() and script:GetAttribute("TenoMovesFXV12Enabled") ~= false end
local HEAT, CREAM = Color3.fromRGB(255, 120, 30), Color3.fromRGB(255, 241, 200)
local function wave(pos, radius, color, time, segs)
	local at = ground(pos) + Vector3.new(0, 0.6, 0)
	local t0 = os.clock()
	for i = 1, segs do
		local a = (i / segs) * math.pi * 2
		local seg = part("TenoWave", Enum.PartType.Block, Vector3.new(1.2, 1, 0.5), CFrame.new(at), color, 0.1)
		follow(seg, function(p)
			local u = (os.clock() - t0) / time
			if u >= 1 then return false end
			local e = 1 - (1 - u) ^ 2
			local r = 2 + (math.max(2, radius) - 2) * e
			local w = math.max(1.2, 2 * math.pi * r / segs * 0.8)
			p.Size = Vector3.new(w, 1.2 * (1 - u) + 0.3, 0.6)
			p.CFrame = CFrame.new(at + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, -a + math.pi / 2, 0)
			p.Transparency = 0.1 + 0.9 * u
			return true
		end)
	end
end
local tinted = {} -- [char] = {coatAt, colors = {[part] = Color3}}
local function untint(char)
	local tn = tinted[char]
	if not tn then return end
	for bp, col in pairs(tn.colors) do if bp.Parent then bp.Color = col end end
	tinted[char] = nil
end
RunService.Heartbeat:Connect(function()
	for char, tn in pairs(tinted) do
		local ended = char:GetAttribute("TenoMudEndedAt")
		local u = char:GetAttribute("TenoMudUntil")
		if not char.Parent or (typeof(ended) == "number" and ended >= tn.coatAt) or (typeof(u) == "number" and serverNow() >= u) then untint(char) end
	end
end)
local function upFace(bp)
	local best, axis, half = -2, Vector3.yAxis, bp.Size.Y / 2
	for _, d in ipairs({{bp.CFrame.UpVector, Vector3.yAxis, bp.Size.Y}, {-bp.CFrame.UpVector, -Vector3.yAxis, bp.Size.Y},
		{bp.CFrame.RightVector, Vector3.xAxis, bp.Size.X}, {-bp.CFrame.RightVector, -Vector3.xAxis, bp.Size.X},
		{-bp.CFrame.LookVector, Vector3.zAxis, bp.Size.Z}, {bp.CFrame.LookVector, -Vector3.zAxis, bp.Size.Z}}) do
		local dot = d[1]:Dot(Vector3.yAxis)
		if dot > best then best, axis, half = dot, d[2], d[3] / 2 end
	end
	return axis, half
end
local function watch3(char)
	char:GetAttributeChangedSignal("TenoStompAt"):Connect(function()
		local c = char:GetAttribute("TenoStompCenter")
		if not on3() or not fresh(char, "TenoStompAt") or typeof(c) ~= "Vector3" then return end
		local r = num(char, "TenoStompRange", 14)
		wave(c, r, HEAT, 0.7, 28)
		task.delay(0.1, function() wave(c, r * 0.85, CREAM, 0.5, 22) end)
		for _ = 1, 2 do puff(c + Vector3.new((math.random() - 0.5) * 4, 0, (math.random() - 0.5) * 4), r * 0.6, Color3.fromRGB(205, 196, 176)) end
		puff(c, r * 0.35, Color3.fromRGB(205, 196, 176))
		count("stompWave")
	end)
	char:GetAttributeChangedSignal("TenoBellowAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on3() or not fresh(char, "TenoBellowAt") or not root then return end
		local r = num(char, "TenoBellowRange", 25)
		for k = 0, 2 do
			task.delay(k * 0.3, function()
				local rr = char:FindFirstChild("HumanoidRootPart")
				if rr then wave(rr.Position, r, GREEN, 1.0, 32) end
			end)
		end
		for _, m in ipairs(namesOf(char, "TenoBellowTargets")) do disc(m, "TenoBellowAura2", GREEN, "TenoBellowedUntil", 11) end
		count("bellowWave")
	end)
	char:GetAttributeChangedSignal("TenoMudCoatAt"):Connect(function()
		if shieldLook() or not on3() or not fresh(char, "TenoMudCoatAt") then return end
		local coatAt = char:GetAttribute("TenoMudCoatAt")
		untint(char)
		local tn = {coatAt = coatAt, colors = {}}
		for _, bp in ipairs(char:GetDescendants()) do
			if bp:IsA("BasePart") and bp.Name ~= "HumanoidRootPart" and bp.Transparency < 1 and not bp:FindFirstAncestor("Hitboxes")
				and not (bp.Parent and bp.Parent.Name:find("^TPart_")) then
				tn.colors[bp] = bp.Color
				bp.Color = bp.Color:Lerp(MUD, 0.5)
			end
		end
		tinted[char] = tn
		local sc = char:GetScale()
		for _, n in ipairs(COAT_PARTS) do
			local bp = char:FindFirstChild(n, true)
			if bp and bp:IsA("BasePart") then
				local axis, half = upFace(bp)
				for i = 1, 3 do
					local th = 0.3 * sc
					local a1 = (axis.X ~= 0) and Vector3.yAxis or Vector3.xAxis
					local a2 = axis:Cross(a1)
					local span1 = math.abs(a1.X) * bp.Size.X + math.abs(a1.Y) * bp.Size.Y + math.abs(a1.Z) * bp.Size.Z
					local span2 = math.abs(a2.X) * bp.Size.X + math.abs(a2.Y) * bp.Size.Y + math.abs(a2.Z) * bp.Size.Z
					local w1, w2 = span1 * (0.35 + math.random() * 0.3), span2 * (0.45 + math.random() * 0.3)
					local o1, o2 = (math.random() - 0.5) * (span1 - w1), (math.random() - 0.5) * (span2 - w2)
					local off = CFrame.fromMatrix(axis * (half + th / 2 - 0.02 * sc) + a1 * o1 + a2 * o2, a1, axis)
					local c = part("TenoMudCoat2", Enum.PartType.Block, Vector3.new(w1, th, w2), bp.CFrame * off, i % 2 == 1 and MUD or MUD2, 0)
					c.Material = Enum.Material.Slate
					follow(c, function(p)
						if not bp.Parent or not char.Parent then return false end
						local ended = char:GetAttribute("TenoMudEndedAt")
						local u = char:GetAttribute("TenoMudUntil")
						if typeof(ended) == "number" and ended >= coatAt then return false end
						if typeof(u) == "number" and serverNow() >= u then return false end
						p.CFrame = bp.CFrame * off
						return true
					end)
				end
			end
		end
		count("mudCoat2")
	end)
end
local function onPlayer3(p)
	p.CharacterAdded:Connect(watch3)
	if p.Character then watch3(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer3)
for _, p in ipairs(Players:GetPlayers()) do onPlayer3(p) end
if BC then BC.watch(script, onPlayer3) end -- v1.8 filler bots

-- v1.3: the purple Shield Armor look (see the header) ------------------------------------------------------------------------
local PURPLE, LILAC = Color3.fromRGB(150, 70, 255), Color3.fromRGB(205, 160, 255)
local function on4() return on() and shieldLook() end
local shells = {} -- [char] = {coatAt, plates = {parts}, flashUntil}
local function shellAlpha(char, sh)
	if os.clock() < (sh.flashUntil or 0) then return 0.2 end
	local used = math.max(0, num(char, "TenoMudHits", 0) - num(char, "TenoMudHitsLeft", 0))
	return math.min(0.9, 0.62 + 0.06 * used)
end
local function watch4(char)
	char:GetAttributeChangedSignal("TenoMudStartedAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on4() or not fresh(char, "TenoMudStartedAt") or not root then return end
		local f = part("TenoShieldFlash", Enum.PartType.Ball, Vector3.one * 3, CFrame.new(root.Position), LILAC, 0.2)
		TweenService:Create(f, TweenInfo.new(0.4), {Size = Vector3.one * 12, Transparency = 1}):Play()
		task.delay(0.45, function() f:Destroy() end)
		wave(root.Position, 8, PURPLE, 0.5, 20)
		count("shieldStart")
	end)
	char:GetAttributeChangedSignal("TenoMudCoatAt"):Connect(function()
		if not on4() or not fresh(char, "TenoMudCoatAt") then return end
		local coatAt = char:GetAttribute("TenoMudCoatAt")
		local sh = {coatAt = coatAt, plates = {}}
		shells[char] = sh
		for _, bp in ipairs(char:GetDescendants()) do
			if bp:IsA("BasePart") and bp.Name ~= "HumanoidRootPart" and bp.Transparency < 1 and not bp:FindFirstAncestor("Hitboxes")
				and not (bp.Parent and bp.Parent.Name:find("^TPart_")) and bp.Size.X * bp.Size.Y * bp.Size.Z > 2 then
				local c = part("TenoShieldPlate", Enum.PartType.Block, bp.Size * 1.12 + Vector3.new(0.25, 0.25, 0.25), bp.CFrame, PURPLE, 0.62)
				table.insert(sh.plates, c)
				follow(c, function(p)
					if not bp.Parent or not char.Parent or shells[char] ~= sh then return false end
					local ended = char:GetAttribute("TenoMudEndedAt")
					local u = char:GetAttribute("TenoMudUntil")
					if typeof(ended) == "number" and ended >= coatAt then return false end
					if typeof(u) == "number" and serverNow() >= u then return false end
					p.CFrame = bp.CFrame
					p.Transparency = (char:GetAttribute("TenoDrillUnder") == true and script:GetAttribute("TenoMovesFXShieldUnderHideEnabled") ~= false)
						and 1 or shellAlpha(char, sh) -- v1.13: hidden while burrowed
					return true
				end)
			end
		end
		count("shieldCoat")
	end)
	char:GetAttributeChangedSignal("TenoMudBlockAt"):Connect(function()
		if not on4() or not fresh(char, "TenoMudBlockAt") then return end
		local sh = shells[char]
		if sh then sh.flashUntil = os.clock() + 0.25 end
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then flash(root.Position, 6) end
		count("shieldBlock")
	end)
	char:GetAttributeChangedSignal("TenoMudEndedAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on4() or not fresh(char, "TenoMudEndedAt") or not root then return end
		wave(root.Position, 6, PURPLE, 0.4, 18)
		count("shieldEnd")
	end)
	char:GetAttributeChangedSignal("TenoMudSplashAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on4() or not fresh(char, "TenoMudSplashAt") or not root then return end
		wave(root.Position, num(char, "TenoMudSplash", 12), PURPLE, 0.7, 28)
		count("shieldBurst")
	end)
end
local function onPlayer4(p)
	p.CharacterAdded:Connect(watch4)
	if p.Character then watch4(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer4)
for _, p in ipairs(Players:GetPlayers()) do onPlayer4(p) end
if BC then BC.watch(script, onPlayer4) end -- v1.8 filler bots

-- v1.4: mortar launch FX (see the header) ------------------------------------------------------------------------------------
if script:GetAttribute("TenoMovesFXMortarBigEnabled") == nil then script:SetAttribute("TenoMovesFXMortarBigEnabled", true) end
local function watch5(char)
	char:GetAttributeChangedSignal("TenoMortarFiredAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on() or script:GetAttribute("TenoMovesFXMortarBigEnabled") == false or not fresh(char, "TenoMortarFiredAt") or not root then return end
		local rock = roles(char, "tmortar", "rock")[1]
		local at = rock and rock.Position or (root.Position + Vector3.new(0, 6, 0))
		local muzzle = script:GetAttribute("TenoMovesFXMuzzleEnabled") ~= false and roles(char, "tmortar", "muzzle")[1] -- v1.6
		if muzzle then at = muzzle.Position end
		local f = part("TenoMortarFlash", Enum.PartType.Ball, Vector3.one * 2, CFrame.new(at), Color3.fromRGB(255, 244, 214), 0.05)
		TweenService:Create(f, TweenInfo.new(0.3), {Size = Vector3.one * 8, Transparency = 1}):Play()
		task.delay(0.35, function() f:Destroy() end)
		dust(root.Position, 10)
		wave(root.Position, 10, CREAM, 0.4, 20)
		count("mortarLaunch")
	end)
end
local function onPlayer5(p)
	p.CharacterAdded:Connect(watch5)
	if p.Character then watch5(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer5)
for _, p in ipairs(Players:GetPlayers()) do onPlayer5(p) end
if BC then BC.watch(script, onPlayer5) end -- v1.8 filler bots


-- v1.7: the animation pass effects (see the header) ---------------------------------------------------------------------------
for _, k in ipairs({"TenoMovesFXMortarSmokeEnabled", "TenoMovesFXStompCracksEnabled", "TenoMovesFXChallengeScanEnabled",
	"TenoMovesFXLeapSteamEnabled", "TenoMovesFXShieldPulseEnabled"}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, true) end
end
local function on7(k) return on() and script:GetAttribute(k) ~= false end
local SMOKE, STEAM, BRASS, SCAN, MARK = Color3.fromRGB(185, 189, 196), Color3.fromRGB(242, 244, 248), Color3.fromRGB(201, 162, 74),
	Color3.fromRGB(61, 155, 255), Color3.fromRGB(255, 211, 77)
local function softBall(name, pos, size, color, alpha)
	local p = part(name, Enum.PartType.Ball, Vector3.one * size, CFrame.new(pos), color, alpha)
	p.Material = Enum.Material.SmoothPlastic
	return p
end
local function drift(p, to, grow, time)
	TweenService:Create(p, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{CFrame = CFrame.new(to), Size = p.Size * grow, Transparency = 1}):Play()
	task.delay(time + 0.05, function() p:Destroy() end)
end
local function steam(pos, sc)
	for i = 1, 4 do
		local p = softBall("TenoSteam", pos + Vector3.new((math.random() - 0.5) * sc, 0, (math.random() - 0.5) * sc), 0.8 * sc, STEAM, 0.35)
		drift(p, p.Position + Vector3.new((math.random() - 0.5) * sc, (2 + i * 0.6) * sc, (math.random() - 0.5) * sc), 2.4, 0.6 + i * 0.08)
	end
end
local function partOf(char, n) local p = char:FindFirstChild(n, true) return p and p:IsA("BasePart") and p or nil end
local function watch7(char)
	-- mortar smoke + casing + anchored tail dust
	char:GetAttributeChangedSignal("TenoMortarFiredAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on7("TenoMovesFXMortarSmokeEnabled") or not fresh(char, "TenoMortarFiredAt") or not root then return end
		local sc = char:GetScale()
		local muzzle = roles(char, "tmortar", "muzzle")[1]
		if muzzle then
			local dir = muzzle.CFrame.UpVector
			for i = 1, 6 do
				local p = softBall("TenoMortarSmoke", muzzle.Position + dir * sc, (1 + i * 0.25) * sc, SMOKE, 0.3)
				drift(p, muzzle.Position + dir * (2 + i * 1.1) * sc + Vector3.new((math.random() - 0.5) * 2 * sc, i * 0.4 * sc, (math.random() - 0.5) * 2 * sc), 2.2, 0.9)
			end
			local c = part("TenoMortarCasing", Enum.PartType.Cylinder, Vector3.new(0.9, 0.6, 0.6) * sc, CFrame.new(muzzle.Position), BRASS, 0)
			c.Material = Enum.Material.Metal
			local from, side, t0 = muzzle.Position - dir * 1.5 * sc, root.CFrame.RightVector, os.clock()
			follow(c, function(q)
				local u = os.clock() - t0
				if u > 0.7 then return false end
				q.CFrame = CFrame.new(from + side * u * 9 * sc + Vector3.new(0, (5 * u - 12 * u * u) * sc, 0)) * CFrame.Angles(u * 14, 0, u * 9)
				q.Transparency = math.max(0, (u - 0.5) / 0.2)
				return true
			end)
		end
		local t4 = partOf(char, "Tail4_main")
		if t4 then dust(t4.Position, 4 * sc) end
		count("mortarSmoke")
	end)
	-- stomp cracks
	char:GetAttributeChangedSignal("TenoStompAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on7("TenoMovesFXStompCracksEnabled") or not fresh(char, "TenoStompAt") or not root then return end
		local hl, hr = partOf(char, "ArmL_hand"), partOf(char, "ArmR_hand")
		local c = ground((hl and hr) and (hl.Position + hr.Position) / 2 or root.Position) + Vector3.new(0, 0.15, 0)
		local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
		local range, t0 = num(char, "TenoStompRange", 14), os.clock()
		for i = 0, 9 do
			local a = math.rad(-20 + 40 * i / 9)
			local d = (CFrame.Angles(0, a, 0) * CFrame.new(Vector3.zero, fwd)).LookVector
			local len = range * (0.6 + 0.4 * ((i * 7) % 5) / 4)
			local k = part("TenoStompCrack", Enum.PartType.Block, Vector3.new(0.5, 0.15, 0.1), CFrame.new(c), SCAN, 0)
			follow(k, function(q)
				local u = os.clock() - t0
				if u > 1.05 then return false end
				local L = len * math.min(1, u / 0.45)
				q.Size = Vector3.new(0.5, 0.15, math.max(0.1, L))
				q.CFrame = CFrame.lookAt(c + d * L / 2, c + d * L)
				q.Transparency = u < 0.45 and 0 or (u - 0.45) / 0.6
				return true
			end)
		end
		count("stompCracks")
	end)
	-- challenge scan fan, marks, wave
	char:GetAttributeChangedSignal("TenoChallengeStartedAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on7("TenoMovesFXChallengeScanEnabled") or not fresh(char, "TenoChallengeStartedAt") or not root then return end
		local st, Y, range = char:GetAttribute("TenoChallengeStartedAt"), num(char, "TenoChallengeAimYaw", 0), num(char, "TenoChallengeRange", 30)
		for i = 0, 6 do
			local off = -35 + 70 * i / 6
			local ray = part("TenoScanRay", Enum.PartType.Block, Vector3.new(0.3, 0.15, 1), CFrame.new(0, -1000, 0), SCAN, 1)
			follow(ray, function(q)
				local e = serverNow() - st
				if e > 0.8 then return false end
				local head = partOf(char, "Head_cranium")
				if not (head and root.Parent) then return false end
				local u = math.clamp((e - 0.2) / 0.45, 0, 1)
				local centre = Y * (1 - 2 * (u * u * (3 - 2 * u))) -- follows the head (TenoPose 1.12: Y -> -Y)
				local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
				local d = (CFrame.Angles(0, -math.rad(centre + off), 0) * CFrame.new(Vector3.zero, look)).LookVector
				local from = ground(head.Position) + Vector3.new(0, 0.3, 0)
				q.Size = Vector3.new(0.3, 0.15, range)
				q.CFrame = CFrame.lookAt(from + d * range / 2, from + d * range)
				q.Transparency = (e < 0.2 or e > 0.7) and 1 or 0.35
				return true
			end)
		end
		count("challengeScan")
	end)
	char:GetAttributeChangedSignal("TenoChallengeAt"):Connect(function()
		local root = char:FindFirstChild("HumanoidRootPart")
		if not on7("TenoMovesFXChallengeScanEnabled") or not fresh(char, "TenoChallengeAt") or not root then return end
		wave(root.Position, num(char, "TenoChallengeRange", 30), SCAN, 0.7, 28)
		for _, m in ipairs(namesOf(char, "TenoChallengeTargets")) do
			local r = m:FindFirstChild("HumanoidRootPart")
			if r then
				local bb = Instance.new("BillboardGui")
				bb.Name = "TenoChallengeMark" bb.Size = UDim2.fromOffset(60, 60) bb.StudsOffsetWorldSpace = Vector3.new(0, 9, 0)
				bb.AlwaysOnTop = true bb.Adornee = r
				local l = Instance.new("TextLabel")
				l.Size = UDim2.fromScale(1, 1) l.BackgroundTransparency = 1 l.Text = "!" l.TextScaled = true l.Font = Enum.Font.FredokaOne
				l.TextColor3 = MARK l.TextStrokeTransparency = 0.2 l.Parent = bb
				bb.Parent = fx()
				task.delay(0.8, function() bb:Destroy() end)
			end
		end
		count("challengeMarks")
	end)
	-- leap steam at the take-off and the landing
	local function legSteam()
		local sc = char:GetScale()
		for _, n in ipairs({"FootL_meta", "FootR_meta"}) do local f = partOf(char, n) if f then steam(f.Position, sc) end end
	end
	char:GetAttributeChangedSignal("JumpStartedAt"):Connect(function()
		if not on7("TenoMovesFXLeapSteamEnabled") or char:GetAttribute("TenoLeapOnJump") ~= true or not fresh(char, "JumpStartedAt") then return end
		task.delay(num(char, "JumpWindup", 0.12), legSteam)
		count("leapSteam")
	end)
	char:GetAttributeChangedSignal("TenoLeapLandedAt"):Connect(function()
		if not on7("TenoMovesFXLeapSteamEnabled") or char:GetAttribute("TenoLeapOnJump") ~= true or not fresh(char, "TenoLeapLandedAt") then return end
		legSteam()
	end)
	-- shield pulse
	char:GetAttributeChangedSignal("TenoMudCoatAt"):Connect(function()
		if not on7("TenoMovesFXShieldPulseEnabled") or not fresh(char, "TenoMudCoatAt") then return end
		local d = roles(char, "tmud", "disc")[1]
		if not d then return end
		local sz, cf, sc = d.Size, d.CFrame, char:GetScale()
		local thin = (sz.X <= sz.Y and sz.X <= sz.Z) and "X" or (sz.Y <= sz.Z and "Y" or "Z")
		local p = part("TenoShieldPulse", d:IsA("Part") and d.Shape or Enum.PartType.Block, sz, cf, Color3.fromRGB(205, 160, 255), 0.2)
		local target = 10 * sc
		local goal = Vector3.new(thin == "X" and sz.X or target, thin == "Y" and sz.Y or target, thin == "Z" and sz.Z or target)
		TweenService:Create(p, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = goal, Transparency = 1}):Play()
		task.delay(0.8, function() p:Destroy() end)
		count("shieldPulse")
	end)
end
local function onPlayer7(p)
	p.CharacterAdded:Connect(watch7)
	if p.Character then watch7(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer7)
for _, p in ipairs(Players:GetPlayers()) do onPlayer7(p) end
if BC then BC.watch(script, onPlayer7) end -- v1.8 filler bots

-- v1.9 Teno Parts v2.0 build 1: Fault Line + Saw Claw effects (MDA-636, plan docs/plans/TENO_PARTS_v2.0.md Task 7, ADR-018; mockup
--   docs/mockups/teno_parts_anim_v0.6.html, Kepu 2026-12-10 12:57 "beef up all the VFX"). Reads TenoMovesServer 1.24's stamps; all
--   parts are local, anchored, Neon unless named (Slate rock, Metal saw), in Workspace.DinoFX_Local.TenoMovesFX:
--   * Fault Line: TenoFaultStartedAt -> the TPart_tfault "heat" strips glow in over 0.4 s (fade out 0.6 s after TenoFaultAt).
--     TenoFaultAt (From S, Dir D, Reach R, Speed) -> the stamp: a 12-stud flash, rings 8 (gold) and 16 (white), dust, 10 rock
--     chunks, 14 embers; then N = round(R / 2.9) slabs along the line, slab k at S + D x (k + 0.5) x R / N when the front reaches
--     it (front speed TenoFaultSpeed, minus the stamp's lag): on each side an inner slab (1.7 off the line, 4.4 tall, 2.2 wide,
--     leaning out 0.25 rad) and an outer slab (5.2 off, 5.2 tall, 2.6 wide, leaning 0.45 rad) burst up in 0.12 s (Back), hold,
--     sink 0.45 s from 0.65 s; under it a molten seam (orange 1.6 wide + gold core 0.6) fading over 0.9 s, a 3.5 ring, 2 chunks,
--     3 embers and a dust puff; a gold glow ball races the front from S to the reach; a walled wave ends with a chunk burst.
--     TenoFaultHitAt -> a hit burst at TenoFaultHitPos (flash 7, vertical + ground ring, 6 chunks, 8 embers).
--   * Saw Claw: TenoSawStartedAt -> a hot glow grows on the forearm saw until the release, with sparks.
--     TenoSawReleasedAt -> the TPart_tsaw "saw" / "hot" pieces are hidden locally (LocalTransparencyModifier 1) and a flying
--     saw (Metal disc 4.2 across, orange rim, 8 teeth, a 5.5 glow ball) runs the server's path each frame: out P0 -> TenoSawFar
--     (easeOut, side curve 3, lift 0.6) over 0.5 s, the hang at TenoSawTurn until TenoSawTurnAt (else P(1) for 0.2 s), back to the
--     Teno's ArmR_hand (k^2, the other side's curve) over 0.5 s; spinning 40 rad/s, tilted 0.35 rad; a hot trail (orange 1.2 +
--     white core 0.4, 0.25 s) and, near the ground, sparks + a scorch strip every 0.05 s. A throw flash + ring at the release; at
--     TenoSawCaughtAt (or 0.6 s after the back pass) a catch burst at the hand and the pieces come back.
--     TenoSawHitAt -> at TenoSawHitPos a spark fountain (16 embers), a flash 7, a vertical ring and 3 white slash marks.
--   Switch: script attribute TenoMovesFXV2Enabled (default true, read at each event; false = 1.8). Bots through BotChars.
-- v1.10 (Kepu 2026-12-10 17:01 "Yes run the pass over them"; TenoKitV2Server 1.1 / TenoKitLooksV2 1.1 dress the parts): the kit
--   looks get the same treatment: Fault Line heats the KitV2 "TF_Vent*" pieces (Color 0x7a2a08 -> 0xff6212 over 0.4 s from the
--   press, back over 0.6 s from 0.6 s after TenoFaultAt); the Saw Claw wind-up spins the KitV2 saw (KitJoint_TW_Spin C0 = its
--   KitRestC0 x a turn about X at 40 rad/s, back to rest at the release) and the KitV2 "TW_Saw*" pieces are hidden locally while
--   the saw is thrown (with the old "saw" / "hot" role pieces).
player:SetAttribute("TenoMovesFXVersion", "1.10")
if script:GetAttribute("TenoMovesFXV2Enabled") == nil then script:SetAttribute("TenoMovesFXV2Enabled", true) end
do
	local function on9() return on() and script:GetAttribute("TenoMovesFXV2Enabled") ~= false end
	local UP = Vector3.yAxis
	local ORANGE, HOT, CORE, WHITE = Color3.fromRGB(255, 106, 26), Color3.fromRGB(255, 138, 43), Color3.fromRGB(255, 208, 138), Color3.new(1, 1, 1)
	local ROCK, STEEL, DARK = Color3.fromRGB(122, 116, 106), Color3.fromRGB(176, 184, 194), Color3.fromRGB(43, 47, 53)
	local QUAD, OUT, IN = Enum.EasingStyle.Quad, Enum.EasingDirection.Out, Enum.EasingDirection.In
	local ray9 = RaycastParams.new()
	ray9.FilterType = Enum.RaycastFilterType.Exclude
	local function ground9(pos)
		local ex = {fx()}
		for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
		local isl = workspace:FindFirstChild("DinoIsland")
		for _, n in ipairs({"Bots", "TallGrass"}) do local f = isl and isl:FindFirstChild(n) if f then table.insert(ex, f) end end
		local d = workspace:FindFirstChild("DinoFX")
		if d then table.insert(ex, d) end
		ray9.FilterDescendantsInstances = ex
		local g = workspace:Raycast(pos + Vector3.new(0, 20, 0), Vector3.new(0, -80, 0), ray9)
		return g and g.Position or pos
	end
	local function tw(p, t, goal, style, dir) TweenService:Create(p, TweenInfo.new(t, style or QUAD, dir or OUT), goal):Play() end
	local function kill(p, t) task.delay(t, function() p:Destroy() end) end
	local function chunks9(pos, n, speed, size)
		for i = 1, n do
			local a = i * 2.4 + math.random() * 0.8
			local sp = speed * (0.6 + math.random() * 0.6)
			local s = size * (0.6 + math.random() * 0.8)
			local p = part("TenoChunk", Enum.PartType.Block, Vector3.one * s, CFrame.new(pos) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), ROCK, 0)
			p.Material = Enum.Material.Slate
			local out = Vector3.new(math.cos(a), 0, math.sin(a)) * sp
			local top = pos + out * 0.5 + UP * sp * 0.6
			local land = ground9(pos + out)
			tw(p, 0.25, {CFrame = CFrame.new(top) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)})
			task.delay(0.25, function() if p.Parent then tw(p, 0.35, {CFrame = CFrame.new(land + UP * s / 2) * CFrame.Angles(math.random() * 6, 0, 0)}, QUAD, IN) end end)
			task.delay(0.6, function() if p.Parent then tw(p, 0.5, {Transparency = 1, Size = Vector3.one * s * 0.3}) end end)
			kill(p, 1.15)
		end
	end
	local function embers9(pos, n, speed, color)
		for i = 1, n do
			local a = i * 2.399 + math.random()
			local sp = speed * (0.5 + math.random() * 0.8)
			local p = part("TenoEmber", Enum.PartType.Block, Vector3.one * 0.4, CFrame.new(pos), color or ORANGE, 0)
			local to = pos + Vector3.new(math.cos(a) * sp * 0.6, 2 + math.random() * 4, math.sin(a) * sp * 0.6)
			tw(p, 0.55, {CFrame = CFrame.new(to) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), Size = Vector3.one * 0.12, Transparency = 1})
			kill(p, 0.6)
		end
	end
	local function vring(pos, normal, radius, color)
		local n = normal.Magnitude > 1e-3 and normal.Unit or UP
		local cf = CFrame.lookAt(pos, pos + n) * CFrame.Angles(0, math.rad(90), 0)
		local r = part("TenoVRing", Enum.PartType.Cylinder, Vector3.new(0.3, 2, 2), cf, color, 0.1)
		tw(r, 0.45, {Size = Vector3.new(0.3, radius * 2, radius * 2), Transparency = 1})
		kill(r, 0.5)
	end
	local function hitBurst(pos, normal)
		flash(pos, 7)
		vring(pos, normal, 5, CORE)
		ring(pos, 6, CORE)
		chunks9(pos, 6, 10, 0.9)
		embers9(pos, 8, 9)
	end
	local function seg(a, b, w, color, life, transp)
		local d = (b - a).Magnitude
		if d < 0.05 then return end
		local p = part("TenoTrail", Enum.PartType.Block, Vector3.new(w, w, d), CFrame.lookAt((a + b) / 2, b), color, transp or 0.1)
		tw(p, life, {Transparency = 1, Size = Vector3.new(w * 0.3, w * 0.3, d)})
		kill(p, life + 0.05)
	end
	local function localHide(char, id, roleSet, hide)
		local m = char:FindFirstChild("TPart_" .. id)
		if not m then return end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and (roleSet[d:GetAttribute("TPartRole")] or d.Name:sub(1, 6) == "TW_Saw") and d:GetAttribute("KitV2Hidden") ~= true then
				d.LocalTransparencyModifier = hide and 1 or 0
			end
		end
	end
	local VENT_DIM, VENT_HOT = Color3.fromRGB(122, 42, 8), Color3.fromRGB(255, 98, 18)
	local function vents(char, hot, t)
		local m = char:FindFirstChild("TPart_tfault")
		if not m then return end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d.Name:sub(1, 7) == "TF_Vent" then tw(d, t, {Color = hot and VENT_HOT or VENT_DIM}) end
		end
	end
	local function spinJoint(char)
		local m = char:FindFirstChild("TPart_tsaw")
		local w = m and m:FindFirstChild("KitJoint_TW_Spin", true)
		if w and w:IsA("Weld") and typeof(w:GetAttribute("KitRestC0")) == "CFrame" then return w, w:GetAttribute("KitRestC0") end
		return nil
	end

	-- Fault Line ------------------------------------------------------------------------------------------------------------
	local function slab(S, D, k, len, side)
		local g = ground9(S)
		for _, sd in ipairs({1, -1}) do
			for row, r in ipairs({{1.7, 4.4, 2.2, 0.25}, {5.2, 5.2, 2.6, 0.45}}) do
				local off, h, w, lean = r[1] + ((k * 7 + row) % 4) * 0.12, r[2] * (1 - 0.15 * (k % 3) / 2), r[3], r[4]
				local base = ground9(g + side * sd * off)
				local cf = CFrame.lookAt(base, base + D) * CFrame.Angles(0, 0, -sd * lean)
				local p = part("TenoSlab", Enum.PartType.Block, Vector3.new(w, h, 1.8), cf * CFrame.new(0, -h / 2, 0), ROCK, 0)
				p.Material = Enum.Material.Slate
				tw(p, 0.12, {CFrame = cf * CFrame.new(0, h / 2 - 0.4, 0)}, Enum.EasingStyle.Back, OUT)
				task.delay(0.65, function() if p.Parent then tw(p, 0.45, {CFrame = cf * CFrame.new(0, -h / 2, 0), Transparency = 0.4}, QUAD, IN) end end)
				kill(p, 1.15)
			end
		end
		local cf = CFrame.lookAt(g, g + D) + UP * 0.08
		local seam = part("TenoSeam", Enum.PartType.Block, Vector3.new(1.6, 0.12, len + 0.4), cf, ORANGE, 0)
		local core = part("TenoSeamCore", Enum.PartType.Block, Vector3.new(0.6, 0.16, len + 0.4), cf + UP * 0.02, CORE, 0)
		tw(seam, 0.9, {Transparency = 1})
		tw(core, 0.5, {Transparency = 1})
		kill(seam, 0.95)
		kill(core, 0.55)
		ring(g, 3.5, CORE)
		chunks9(g + UP * 0.5, 2, 8, 0.8)
		embers9(g + UP * 0.5, 3, 6)
		puff(g, 3, Color3.fromRGB(205, 196, 176))
	end
	local function onFault(char)
		if not on9() or not fresh(char, "TenoFaultAt") then return end
		local S, D, R = char:GetAttribute("TenoFaultFrom"), char:GetAttribute("TenoFaultDir"), num(char, "TenoFaultReach", 0)
		if typeof(S) ~= "Vector3" or typeof(D) ~= "Vector3" or D.Magnitude < 0.5 then return end
		D = Vector3.new(D.X, 0, D.Z).Unit
		local speed = math.max(1, num(char, "TenoFaultSpeed", 100))
		local lag = math.max(0, serverNow() - num(char, "TenoFaultAt", serverNow()))
		local side = D:Cross(UP).Unit
		count("faultLine")
		flash(S + UP * 2, 12)
		ring(S, 8, CORE)
		task.delay(0.05, function() ring(S, 16, WHITE) end)
		dust(S, 10)
		chunks9(S + UP, 10, 16, 1.2)
		embers9(S + UP, 14, 12)
		if R > 0.5 then
			local N = math.max(1, math.floor(R / 2.9 + 0.5))
			for k = 0, N - 1 do
				local dz = (k + 0.5) * R / N
				task.delay(math.max(0, dz / speed - lag), function() slab(S + D * dz, D, k, R / N, side) end)
			end
			local front = part("TenoFaultFront", Enum.PartType.Ball, Vector3.one * 3.2, CFrame.new(S + UP), CORE, 0.1)
			local tf = math.max(0.05, R / speed - lag)
			tw(front, tf, {CFrame = CFrame.new(S + D * R + UP)}, Enum.EasingStyle.Linear)
			task.delay(tf, function()
				if front.Parent then tw(front, 0.25, {Size = Vector3.one * 6, Transparency = 1}) end
				if char:GetAttribute("TenoFaultWalled") == true then chunks9(S + D * R + UP, 10, 12, 1.1) dust(S + D * R, 6) end
			end)
			kill(front, tf + 0.3)
		end
		task.delay(0.6, function()
			vents(char, false, 0.6)
			local m = char:FindFirstChild("TPart_tfault")
			if not m then return end
			for _, h in ipairs(m:GetDescendants()) do
				if h:IsA("BasePart") and h:GetAttribute("TPartRole") == "heat" then tw(h, 0.6, {Transparency = 1}) end
			end
		end)
	end
	local function onFaultStart(char)
		if not on9() or not fresh(char, "TenoFaultStartedAt") then return end
		vents(char, true, 0.4)
		local m = char:FindFirstChild("TPart_tfault")
		if not m then return end
		for _, h in ipairs(m:GetDescendants()) do
			if h:IsA("BasePart") and h:GetAttribute("TPartRole") == "heat" then tw(h, 0.4, {Transparency = 0}) end
		end
	end

	-- Saw Claw --------------------------------------------------------------------------------------------------------------
	local SAW_OUT, SAW_HANG, SAW_BACK, SAW_CURVE = 0.5, 0.2, 0.5, 3
	local SAW_ROLES = {saw = true, hot = true}
	local function handOf(char)
		local h = char:FindFirstChild("ArmR_hand", true)
		if h and h:IsA("BasePart") then return h.Position end
		local r = char:FindFirstChild("HumanoidRootPart")
		return r and r.Position + UP * 3 or nil
	end
	local function sawPos(char, P0, P1, side, tr, t)
		local caught = char:GetAttribute("TenoSawCaughtAt")
		if typeof(caught) == "number" and caught >= tr and t >= caught then return nil, true end
		local turnAt = char:GetAttribute("TenoSawTurnAt")
		if not (typeof(turnAt) == "number" and turnAt >= tr) then turnAt = nil end
		local k = (t - tr) / SAW_OUT
		if not turnAt and k < 1 then
			local u = 1 - (1 - math.max(0, k)) ^ 2
			return P0:Lerp(P1, u) + side * SAW_CURVE * math.sin(math.pi * u) + UP * 0.6 * math.sin(math.pi * u), false
		end
		local turn = turnAt and char:GetAttribute("TenoSawTurn")
		if typeof(turn) ~= "Vector3" then turn = P1 end
		local hangEnd = turnAt or (tr + SAW_OUT + SAW_HANG)
		if t < hangEnd then return turn + UP * 0.15 * math.sin(t * 30), false end
		local kb = (t - hangEnd) / SAW_BACK
		local H = handOf(char) or turn
		if kb >= 1 then return H, kb > 1.6 end
		return turn:Lerp(H, kb * kb) - side * SAW_CURVE * math.sin(math.pi * kb), false
	end
	local function onSawStart(char)
		if not on9() or not fresh(char, "TenoSawStartedAt") then return end
		local t0 = num(char, "TenoSawStartedAt", serverNow())
		local g = part("TenoSawCharge", Enum.PartType.Ball, Vector3.one * 1.5, CFrame.new(0, -1000, 0), HOT, 0.5)
		local lastSpark = 0
		local sw, rest = spinJoint(char)
		follow(g, function(p)
			local t = serverNow() - t0
			local fore = char.Parent and char:FindFirstChild("ArmR_fore", true)
			if t > 0.4 or not fore then
				if sw and sw.Parent then sw.C0 = rest end
				return false
			end
			if sw and sw.Parent then sw.C0 = rest * CFrame.Angles(t * 40 * math.min(1, t / 0.15), 0, 0) end
			local c = fore.Position + fore.CFrame.ZVector * -0.42 * char:GetScale()
			p.CFrame = CFrame.new(c)
			p.Size = Vector3.one * (1.5 + 3.5 * math.min(1, t / 0.38) + 0.3 * math.sin(t * 60))
			if t - lastSpark > 0.08 then lastSpark = t embers9(c, 3, 4) end
			return true
		end)
	end
	local function onSaw(char)
		if not on9() or not fresh(char, "TenoSawReleasedAt") then return end
		local P0, P1, D = char:GetAttribute("TenoSawFrom"), char:GetAttribute("TenoSawFar"), char:GetAttribute("TenoSawDir")
		if typeof(P0) ~= "Vector3" or typeof(P1) ~= "Vector3" or typeof(D) ~= "Vector3" or D.Magnitude < 0.5 then return end
		D = Vector3.new(D.X, 0, D.Z).Unit
		local side = D:Cross(UP).Unit
		local tr = num(char, "TenoSawReleasedAt", serverNow())
		count("sawClaw")
		localHide(char, "tsaw", SAW_ROLES, true)
		flash(P0, 7)
		vring(P0, D, 4, HOT)
		embers9(P0, 10, 8)
		local disc = part("TenoSawDisc", Enum.PartType.Cylinder, Vector3.new(0.35, 4.2, 4.2), CFrame.new(P0), STEEL, 0)
		disc.Material = Enum.Material.Metal
		local rim = part("TenoSawRim", Enum.PartType.Cylinder, Vector3.new(0.2, 4.7, 4.7), CFrame.new(P0), HOT, 0)
		local glow = part("TenoSawGlow", Enum.PartType.Ball, Vector3.one * 5.5, CFrame.new(P0), HOT, 0.7)
		local teeth = {}
		for i = 1, 8 do
			local tth = part("TenoSawTooth", Enum.PartType.Block, Vector3.new(0.5, 0.7, 0.7), CFrame.new(P0), DARK, 0)
			tth.Material = Enum.Material.Metal
			teeth[i] = tth
		end
		local spin, lastT, lastFx, lastPos = 0, os.clock(), 0, P0
		local conn
		local function finish(at)
			if conn then conn:Disconnect() end
			disc:Destroy() rim:Destroy() glow:Destroy()
			for _, tth in ipairs(teeth) do tth:Destroy() end
			localHide(char, "tsaw", SAW_ROLES, false)
			if at then flash(at, 6) vring(at, D, 3, HOT) embers9(at, 10, 8) end
		end
		conn = RunService.RenderStepped:Connect(function()
			if not char.Parent or not on9() then finish(nil) return end
			local now = os.clock()
			local dt = now - lastT
			lastT = now
			local t = serverNow()
			local pos, done = sawPos(char, P0, P1, side, tr, t)
			if done or not pos then finish(handOf(char)) return end
			spin += dt * 40
			local cf = CFrame.lookAt(pos, pos + D) * CFrame.Angles(0, 0, 0.35) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(spin, 0, 0)
			disc.CFrame, rim.CFrame = cf, cf
			glow.CFrame = CFrame.new(pos)
			glow.Size = Vector3.one * (5.5 + 0.6 * math.sin(t * 70))
			for i, tth in ipairs(teeth) do
				local a = i * math.pi / 4
				tth.CFrame = cf * CFrame.new(0, 2.25 * math.cos(a), 2.25 * math.sin(a)) * CFrame.Angles(a + 0.6, 0, 0)
			end
			if (pos - lastPos).Magnitude > 0.4 then
				seg(lastPos, pos, 1.2, HOT, 0.25, 0.2)
				seg(lastPos, pos, 0.4, WHITE, 0.2, 0)
				lastPos = pos
			end
			if t - lastFx > 0.05 then
				lastFx = t
				local g = ground9(pos)
				if (pos - g).Magnitude < 9 then
					embers9(g + UP * 0.2, 3, 5)
					local sc = part("TenoScorch", Enum.PartType.Block, Vector3.new(0.7, 0.06, 1.6), CFrame.lookAt(g, g + D) + UP * 0.05, Color3.fromRGB(40, 30, 24), 0.2)
					sc.Material = Enum.Material.SmoothPlastic
					local hs = part("TenoScorchHot", Enum.PartType.Block, Vector3.new(0.4, 0.08, 1.4), sc.CFrame + UP * 0.02, ORANGE, 0)
					tw(sc, 1.5, {Transparency = 1})
					tw(hs, 0.6, {Transparency = 1})
					kill(sc, 1.55)
					kill(hs, 0.65)
				end
			end
		end)
	end
	local function onSawHit(char)
		if not on9() or not fresh(char, "TenoSawHitAt") then return end
		local p = char:GetAttribute("TenoSawHitPos")
		if typeof(p) ~= "Vector3" then return end
		local D = char:GetAttribute("TenoSawDir")
		D = typeof(D) == "Vector3" and D or UP
		count("sawHit")
		flash(p, 7)
		vring(p, D, 4.5, HOT)
		embers9(p, 16, 12, CORE)
		for j = 0, 2 do
			local a = p + Vector3.new(0, 1.2 - j * 0.6, 0) - D:Cross(UP).Unit * 2.4
			local b = p + Vector3.new(0, 0.5 - j * 0.6, 0) + D:Cross(UP).Unit * 2.4
			seg(a, b, 0.25, WHITE, 0.35, 0)
		end
	end
	local function onFaultHit(char)
		if not on9() or not fresh(char, "TenoFaultHitAt") then return end
		local p = char:GetAttribute("TenoFaultHitPos")
		if typeof(p) ~= "Vector3" then return end
		count("faultHit")
		hitBurst(p, UP)
	end

	local function watch9(char)
		char:GetAttributeChangedSignal("TenoFaultStartedAt"):Connect(function() onFaultStart(char) end)
		char:GetAttributeChangedSignal("TenoFaultAt"):Connect(function() onFault(char) end)
		char:GetAttributeChangedSignal("TenoFaultHitAt"):Connect(function() onFaultHit(char) end)
		char:GetAttributeChangedSignal("TenoSawStartedAt"):Connect(function() onSawStart(char) end)
		char:GetAttributeChangedSignal("TenoSawReleasedAt"):Connect(function() onSaw(char) end)
		char:GetAttributeChangedSignal("TenoSawHitAt"):Connect(function() onSawHit(char) end)
	end
	local function onPlayer9(p)
		p.CharacterAdded:Connect(watch9)
		if p.Character then watch9(p.Character) end
	end
	Players.PlayerAdded:Connect(onPlayer9)
	for _, p in ipairs(Players:GetPlayers()) do onPlayer9(p) end
	if BC then BC.watch(script, onPlayer9) end
end

-- v1.11 Teno Parts v2.0 build 2: Drill Burrow effects (MDA-634 / MDA-636, plan docs/plans/TENO_PARTS_v2.0.md Task 7; mockup
--   docs/mockups/teno_parts_anim_v0.6.html "A · Nose Dive"; Kepu 2026-12-10 13:04 "Drill Burrow: A Nose Dive"; TenoMovesServer 1.25,
--   TenoKitV2Server 1.2 / TenoKitLooksV2 1.3). Times from the character's TenoDrillStartedAt t0 (server time); E = TenoDrillEndAt when
--   it is >= t0 (the surface or the cancel):
--   * the bit (TPart_tdrill's KitV2_tdrill = the three stowed thirds, KitV2_tdrillLock = the assembled bit, held at Transparency 1 by
--     the server with KitV2LockT): t0 .. t0 + 0.35 the stowed thirds are hidden (LocalTransparencyModifier 1) and anchored local copies
--     slide from each stowed piece (TD_Head_* / TD_ArmL_* / TD_ArmR_* Blade / Edge / Root 0-3) onto its locked spot (TL_Blade0_* /
--     TL_Blade1_* / TL_Blade2_*), size too (smooth); then, until E + 0.3, the bit is shown locally (Transparency = KitV2LockT) and
--     spins (KitJoint_TL_Spin C0 = KitRestC0 x a turn about X at 40 rad/s); E + 0.3 .. E + 0.6 the copies slide back; then the thirds
--     show again. With no E after 6 s it ends as at E.
--   * the lock (t0 + 0.30 .. 0.65): a flash, sparks and a ring at the bit's tip (TL_Tip, else Head_beak); a crackling glow on the tip
--     until the dive.
--   * the dive (TenoDrillUnderAt): on the ground under the root a flash, rings, dust, rock chunks, embers and a column of dirt.
--   * under (TenoDrillUnder true): every BasePart of the character is held at LocalTransparencyModifier 1 (all viewers; given back
--     at the end: 1 for KitV2Hidden pieces, else 0); a dirt mound (ahead of the root, half under the ground), the spinning bit
--     poking out in front, a dark trail and a hot seam behind, dirt clods to both sides and tip embers follow the root.
--   * the surface (TenoDrillUpAt, TenoDrillEndWhy not "dead"; at TenoDrillUpPos): a flash, a ring of TenoDrillRadius and a white
--     ring of twice that, 8 rock slabs thrust up round it (6 studs out, then sink), a dirt column, embers and smoke; a hit burst
--     on each name in TenoDrillTargets.
--   Switch: script attribute TenoMovesFXDrillEnabled (default true, read at each stamp / frame; false = 1.10).
player:SetAttribute("TenoMovesFXVersion", "1.11")
player:SetAttribute("TenoMovesFXVersion", "1.12") -- v1.12 three drills (see the v1.12 note in the drill block)
if script:GetAttribute("TenoMovesFXDrillEnabled") == nil then script:SetAttribute("TenoMovesFXDrillEnabled", true) end
do
	local function onD() return on() and script:GetAttribute("TenoMovesFXDrillEnabled") ~= false end
	local UP = Vector3.yAxis
	local ORANGE, CORE, WHITE = Color3.fromRGB(255, 106, 26), Color3.fromRGB(255, 208, 138), Color3.new(1, 1, 1)
	local DIRT, DIRT2, ROCK, STEEL = Color3.fromRGB(92, 64, 40), Color3.fromRGB(59, 44, 28), Color3.fromRGB(122, 116, 106), Color3.fromRGB(201, 210, 220)
	local QUAD, OUT, IN = Enum.EasingStyle.Quad, Enum.EasingDirection.Out, Enum.EasingDirection.In
	local function tw(p, t, goal, style, dir) TweenService:Create(p, TweenInfo.new(t, style or QUAD, dir or OUT), goal):Play() end
	local function kill(p, t) task.delay(t, function() p:Destroy() end) end
	local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
	local function chunks(pos, n, speed, size, color)
		for i = 1, n do
			local a = i * 2.4 + math.random() * 0.8
			local sp = speed * (0.6 + math.random() * 0.6)
			local s = size * (0.6 + math.random() * 0.8)
			local p = part("TenoDrillChunk", Enum.PartType.Block, Vector3.one * s, CFrame.new(pos) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), color or ROCK, 0)
			p.Material = Enum.Material.Slate
			local out = Vector3.new(math.cos(a), 0, math.sin(a)) * sp
			local top = pos + out * 0.5 + UP * sp * 0.7
			local land = ground(pos + out)
			tw(p, 0.25, {CFrame = CFrame.new(top) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)})
			task.delay(0.25, function() if p.Parent then tw(p, 0.35, {CFrame = CFrame.new(land + UP * s / 2)}, QUAD, IN) end end)
			task.delay(0.6, function() if p.Parent then tw(p, 0.5, {Transparency = 1, Size = Vector3.one * s * 0.3}) end end)
			kill(p, 1.15)
		end
	end
	local function embers(pos, n, speed, color)
		for i = 1, n do
			local a = i * 2.399 + math.random()
			local sp = speed * (0.5 + math.random() * 0.8)
			local p = part("TenoDrillEmber", Enum.PartType.Block, Vector3.one * 0.4, CFrame.new(pos), color or ORANGE, 0)
			local to = pos + Vector3.new(math.cos(a) * sp * 0.6, 2 + math.random() * 4, math.sin(a) * sp * 0.6)
			tw(p, 0.55, {CFrame = CFrame.new(to) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), Size = Vector3.one * 0.12, Transparency = 1})
			kill(p, 0.6)
		end
	end
	local function column(at, n, height, width)
		for i = 1, n do
			local a = i * 2.399 + math.random()
			local s = (1.2 + math.random() * 1.4) * width
			local p = part("TenoDrillDirt", Enum.PartType.Ball, Vector3.one * s, CFrame.new(at + UP * s / 2), i % 3 == 0 and DIRT2 or DIRT, 0.05)
			p.Material = Enum.Material.SmoothPlastic
			local to = at + Vector3.new(math.cos(a) * width * 1.6, height * (0.5 + math.random() * 0.6), math.sin(a) * width * 1.6)
			tw(p, 0.45 + math.random() * 0.2, {CFrame = CFrame.new(to), Size = Vector3.one * s * 1.5})
			task.delay(0.5, function() if p.Parent then tw(p, 0.6, {CFrame = CFrame.new(ground(to) + UP * 0.3), Transparency = 1, Size = Vector3.one * s * 0.6}, QUAD, IN) end end)
			kill(p, 1.2)
		end
	end
	local function slabRing(at, r, h, n)
		for j = 0, n - 1 do
			local a = j * 2 * math.pi / n + 0.3
			local base = ground(at + Vector3.new(math.sin(a) * r, 0, math.cos(a) * r))
			local out = Vector3.new(math.sin(a), 0, math.cos(a))
			local cf = CFrame.lookAt(base, base + out) * CFrame.Angles(math.rad(-25), 0, 0)
			local p = part("TenoDrillSlab", Enum.PartType.Block, Vector3.new(2.4, h, 1.4), cf * CFrame.new(0, -h / 2, 0), ROCK, 0)
			p.Material = Enum.Material.Slate
			tw(p, 0.14, {CFrame = cf * CFrame.new(0, h / 2 - 0.4, 0)}, Enum.EasingStyle.Back, OUT)
			task.delay(0.8, function() if p.Parent then tw(p, 0.5, {CFrame = cf * CFrame.new(0, -h / 2, 0), Transparency = 0.4}, QUAD, IN) end end)
			kill(p, 1.35)
		end
	end
	local function boxes(char)
		local m = char:FindFirstChild("TPart_tdrill")
		return m and m:FindFirstChild("KitV2_tdrill"), m and m:FindFirstChild("KitV2_tdrillLock")
	end
	local function tipOf(char)
		local _, lock = boxes(char)
		local t = lock and lock:FindFirstChild("TL_Tip")
		if t and t:IsA("BasePart") then return t.Position end
		local b = char:FindFirstChild("Head_beak", true)
		return b and b:IsA("BasePart") and b.Position or nil
	end

	-- the bit: stowed thirds <-> the assembled drill ---------------------------------------------------------------------------
	local PAIRS = {{"TD_Head_", "TL_Blade0_"}, {"TD_ArmL_", "TL_Blade1_"}, {"TD_ArmR_", "TL_Blade2_"}}
	local function pieces(stowed, lock)
		local out = {}
		if not (stowed and lock) then return out end
		for _, pr in ipairs(PAIRS) do
			for _, kind in ipairs({"Blade", "Edge", "Root"}) do
				for i = 0, 3 do
					local a, b = stowed:FindFirstChild(pr[1] .. kind .. i), lock:FindFirstChild(pr[2] .. kind .. i)
					if a and b and a:IsA("BasePart") and b:IsA("BasePart") then table.insert(out, {a, b}) end
				end
			end
		end
		return out
	end
	local function setStowed(stowed, hide)
		if not stowed then return end
		for _, d in ipairs(stowed:GetDescendants()) do
			if d:IsA("BasePart") and not d.Name:find("^KitGroup_") then
				local v = hide and 1 or 0
				if d.LocalTransparencyModifier ~= v then d.LocalTransparencyModifier = v end
			end
		end
	end
	local function setLock(lock, show)
		if not lock then return end
		for _, d in ipairs(lock:GetDescendants()) do
			if d:IsA("BasePart") and not d.Name:find("^KitGroup_") then
				local v = show and (tonumber(d:GetAttribute("KitV2LockT")) or 0) or 1
				if d.Transparency ~= v then d.Transparency = v end
			end
		end
	end
	local active = {} -- [char] = t0 of the drill being drawn
	local function runBit(char, t0)
		active[char] = t0
		local stowed, lock = boxes(char)
		local pairsList = pieces(stowed, lock)
		local ghosts = {}
		for i, pr in ipairs(pairsList) do
			local g = part("TenoDrillGhost", Enum.PartType.Block, pr[1].Size, pr[1].CFrame, pr[1].Color, 0)
			g.Material = pr[1].Material
			ghosts[i] = g
		end
		local spinW = lock and lock:FindFirstChild("KitJoint_TL_Spin", true)
		local rest = spinW and spinW:IsA("Weld") and spinW:GetAttribute("KitRestC0")
		local spin, lastC = 0, os.clock()
		local holder = part("TenoDrillBit", Enum.PartType.Ball, Vector3.one * 0.05, CFrame.new(0, -1000, 0), WHITE, 1)
		local function place(u)
			for i, pr in ipairs(pairsList) do
				local g = ghosts[i]
				if u then
					g.Transparency = 0
					g.CFrame = pr[1].CFrame:Lerp(pr[2].CFrame, u)
					g.Size = pr[1].Size:Lerp(pr[2].Size, u)
				else
					g.Transparency = 1
				end
			end
		end
		follow(holder, function()
			local dt = os.clock() - lastC
			lastC = os.clock()
			local alive = char.Parent and active[char] == t0 and onD()
			local t = serverNow()
			local E = num(char, "TenoDrillEndAt", 0)
			if E < t0 then E = nil end
			if not E and t - t0 > 6 then E = t0 + 5.7 end
			local done = not alive or (E and t >= E + 0.6)
			if done then
				for _, g in ipairs(ghosts) do g:Destroy() end
				setLock(lock, false)
				setStowed(stowed, false)
				if spinW and spinW.Parent and typeof(rest) == "CFrame" then spinW.C0 = rest end
				if active[char] == t0 then active[char] = nil end
				return false
			end
			setStowed(stowed, true)
			if t < t0 + 0.35 then
				setLock(lock, false)
				place(smooth((t - t0) / 0.35))
			elseif not E or t < E + 0.3 then
				place(nil)
				setLock(lock, true)
				spin += dt * 40
				if spinW and spinW.Parent and typeof(rest) == "CFrame" then spinW.C0 = rest * CFrame.Angles(spin, 0, 0) end
			else
				setLock(lock, false)
				place(1 - smooth((t - E - 0.3) / 0.3))
			end
			return true
		end)
	end

	-- v1.12 drill look B "Three drills" (Kepu 2026-12-10 18:30; TenoKitV2Server 1.3 / TenoKitLooksV2 1.4 "tdrill3"): when the Teno's
	--   TPart_tdrill holds KitV2_tdrill3, each of its three bits (rigs TB_Nose / TB_ArmL / TB_ArmR) is shown locally (Transparency =
	--   KitV2LockT) and slides OUT of its own sheath over t0 .. t0 + 0.35 (smooth; KitJoint_TB_<mount> C0 = KitRestC0 x (-len x (1 - u),
	--   0, 0), len = TenoKitLooksV2.DRILL3_LEN x KitScale) while spinning about its axis at 40 rad/s; it stays out and spinning until
	--   E + 0.3, slides back in over E + 0.3 .. E + 0.6, then is hidden again and the joint is put back at rest. Nothing moves between
	--   body parts (the v1.11 stowed-thirds slide is not used for tdrill3). The lock flash, sparks and ring go off at all three tips.
	--   Switch: the same TenoMovesFXDrillEnabled.
	local LEN3 = {Nose = 2.4, ArmL = 1.77, ArmR = 1.77}
	local function drill3Box(char)
		local m = char:FindFirstChild("TPart_tdrill")
		return m and m:FindFirstChild("KitV2_tdrill3")
	end
	local runBitV111 = runBit
	runBit = function(char, t0)
		local box = drill3Box(char)
		if not box then return runBitV111(char, t0) end
		active[char] = t0
		local mounts = {}
		for tag, len in pairs(LEN3) do
			local w = box:FindFirstChild("KitJoint_TB_" .. tag, true)
			local rest = w and w:IsA("Weld") and w:GetAttribute("KitRestC0")
			if typeof(rest) == "CFrame" then
				local bits = {}
				for _, d in ipairs(box:GetDescendants()) do
					if d:IsA("BasePart") and d.Name:sub(1, #tag + 1) == tag .. "_" and d:GetAttribute("KitV2LockT") ~= nil then table.insert(bits, d) end
				end
				table.insert(mounts, {w = w, rest = rest, len = len * (tonumber(w:GetAttribute("KitScale")) or 1), bits = bits})
			end
		end
		local function show(on)
			for _, mt in ipairs(mounts) do
				for _, p in ipairs(mt.bits) do
					local v = on and (tonumber(p:GetAttribute("KitV2LockT")) or 0) or 1
					if p.Transparency ~= v then p.Transparency = v end
				end
			end
		end
		local spin, lastC = 0, os.clock()
		local holder = part("TenoDrillBit3", Enum.PartType.Ball, Vector3.one * 0.05, CFrame.new(0, -1000, 0), WHITE, 1)
		follow(holder, function()
			local dt = os.clock() - lastC
			lastC = os.clock()
			local t = serverNow()
			local E = num(char, "TenoDrillEndAt", 0)
			if E < t0 then E = nil end
			if not E and t - t0 > 6 then E = t0 + 5.7 end
			if not (char.Parent and active[char] == t0 and onD()) or (E and t >= E + 0.6) then
				show(false)
				for _, mt in ipairs(mounts) do if mt.w.Parent then mt.w.C0 = mt.rest end end
				if active[char] == t0 then active[char] = nil end
				return false
			end
			local u
			if t < t0 + 0.35 then u = smooth((t - t0) / 0.35)
			elseif not E or t < E + 0.3 then u = 1
			else u = 1 - smooth((t - E - 0.3) / 0.3) end
			spin += dt * 40
			show(true)
			for _, mt in ipairs(mounts) do
				if mt.w.Parent then mt.w.C0 = mt.rest * CFrame.new(-mt.len * (1 - u), 0, 0) * CFrame.Angles(spin, 0, 0) end
			end
			return true
		end)
	end
	local tipOfV111 = tipOf
	tipOf = function(char)
		local box = drill3Box(char)
		local t = box and box:FindFirstChild("Nose_Tip")
		if t and t:IsA("BasePart") then return t.Position end
		return tipOfV111(char)
	end
	local function armTips(char)
		local box, out = drill3Box(char), {}
		for _, n in ipairs({"ArmL_Tip", "ArmR_Tip"}) do
			local t = box and box:FindFirstChild(n)
			if t and t:IsA("BasePart") then table.insert(out, t.Position) end
		end
		return out
	end

	-- the lock flash and the crackling tip --------------------------------------------------------------------------------------
	local function onStart(char)
		if not onD() or not fresh(char, "TenoDrillStartedAt") then return end
		local t0 = num(char, "TenoDrillStartedAt", serverNow())
		count("drillLock")
		runBit(char, t0)
		task.delay(math.max(0, t0 + 0.3 - serverNow()), function()
			local tip = tipOf(char)
			if not tip or active[char] ~= t0 then return end
			flash(tip, 6)
			embers(tip, 14, 6, Color3.fromRGB(255, 176, 80))
			for _, at in ipairs(armTips(char)) do flash(at, 4) embers(at, 8, 5, Color3.fromRGB(255, 176, 80)) end -- v1.12
			local r = part("TenoDrillLockRing", Enum.PartType.Cylinder, Vector3.new(0.25, 1, 1), CFrame.new(tip) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 138, 43), 0.1)
			tw(r, 0.35, {Size = Vector3.new(0.25, 7, 7), Transparency = 1})
			kill(r, 0.4)
		end)
		local glow = part("TenoDrillTipGlow", Enum.PartType.Ball, Vector3.one * 2, CFrame.new(0, -1000, 0), Color3.fromRGB(255, 138, 43), 0.4)
		local lastE = 0
		follow(glow, function(p)
			local t = serverNow() - t0
			if t > 0.85 or active[char] ~= t0 or (char:GetAttribute("TenoDrillState") or "") == "" then return false end
			if t < 0.35 then p.Transparency = 1 return true end
			local tip = tipOf(char)
			if not tip then return false end
			p.Transparency = 0.4
			p.CFrame = CFrame.new(tip)
			p.Size = Vector3.one * (2 + 0.4 * math.sin(t * 50))
			if t - lastE > 0.08 then lastE = t embers(tip, 2, 3, CORE) end
			return true
		end)
	end

	-- the dive, the body hidden, the mound -----------------------------------------------------------------------------------
	local function flat3(v) local f = Vector3.new(v.X, 0, v.Z) return f.Magnitude > 1e-3 and f.Unit or Vector3.zAxis end
	local function onDive(char)
		if not onD() or not fresh(char, "TenoDrillUnderAt") then return end
		local r = char:FindFirstChild("HumanoidRootPart")
		if not r then return end
		count("drillDive")
		local s = char:GetScale()
		local g = ground(r.Position + flat3(r.CFrame.LookVector) * 4 * s)
		flash(g + UP * 2, 9)
		ring(g, 6 * s, CORE)
		task.delay(0.05, function() ring(g, 10 * s, Color3.fromRGB(255, 208, 138)) end)
		dust(g, 7 * s)
		chunks(g + UP, 8, 9, 1.0)
		embers(g + UP * 0.5, 14, 8)
		column(g, 16, 14 * s, 1.0 * s)
	end
	local hiddenChars = {}
	local function bodyRestore(char)
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				local v = d:GetAttribute("KitV2Hidden") == true and 1 or 0
				if d.LocalTransparencyModifier ~= v then d.LocalTransparencyModifier = v end
			end
		end
	end
	local function onUnder(char)
		local under = char:GetAttribute("TenoDrillUnder") == true
		if not under then
			if hiddenChars[char] then hiddenChars[char] = nil bodyRestore(char) end
			return
		end
		if not onD() or hiddenChars[char] then return end
		hiddenChars[char] = true
		local r = char:FindFirstChild("HumanoidRootPart")
		local s = char:GetScale()
		-- a Ball part is always a sphere (its smallest side); the mound is a Block with a sphere mesh so it can be long and low
		local mound = part("TenoDrillMound", Enum.PartType.Block, Vector3.new(7, 3, 10) * s, CFrame.new(0, -1000, 0), DIRT, 0)
		mound.Material = Enum.Material.Ground
		Instance.new("SpecialMesh", mound).MeshType = Enum.MeshType.Sphere
		local cap = part("TenoDrillMoundTop", Enum.PartType.Block, Vector3.new(4.5, 2, 6.5) * s, CFrame.new(0, -1000, 0), DIRT2, 0)
		cap.Material = Enum.Material.Ground
		Instance.new("SpecialMesh", cap).MeshType = Enum.MeshType.Sphere
		local bit = part("TenoDrillTip", Enum.PartType.Cylinder, Vector3.new(2.6, 1.2, 1.2) * s, CFrame.new(0, -1000, 0), STEEL, 0)
		bit.Material = Enum.Material.Metal
		local hot = part("TenoDrillTipHot", Enum.PartType.Ball, Vector3.one * 0.9 * s, CFrame.new(0, -1000, 0), ORANGE, 0)
		if script:GetAttribute("TenoMovesFXDrillNoBitEnabled") ~= false then bit.Transparency, hot.Transparency = 1, 1 end -- v1.13: no bit poking out
		local halo = part("TenoDrillHalo", Enum.PartType.Cylinder, Vector3.new(0.2, 4.4, 4.4) * s, CFrame.new(0, -1000, 0), CORE, 0.65)
		local lastTrail, lastClod, lastPos, spin = 0, 0, nil, 0
		follow(mound, function(p)
			if not (char.Parent and hiddenChars[char] and onD()) then
				cap:Destroy() bit:Destroy() hot:Destroy() halo:Destroy()
				if hiddenChars[char] then hiddenChars[char] = nil bodyRestore(char) end
				return false
			end
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") and d.LocalTransparencyModifier < 1 then d.LocalTransparencyModifier = 1 end
			end
			r = r and r.Parent and r or char:FindFirstChild("HumanoidRootPart")
			if not r then return true end
			local f = flat3(r.CFrame.LookVector)
			local g = ground(r.Position + f * 1.5 * s)
			local t = os.clock()
			spin += 0.7
			p.CFrame = CFrame.lookAt(g - UP * 0.4 * s, g - UP * 0.4 * s + f)
			cap.CFrame = CFrame.lookAt(g + UP * 0.4 * s - f * 0.6 * s, g + UP * 0.4 * s)
			local tipAt = ground(r.Position + f * 6 * s) + UP * 1.0 * s
			bit.CFrame = CFrame.lookAt(tipAt, tipAt + f + UP * 0.35) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(spin, 0, 0)
			hot.CFrame = CFrame.new(tipAt + (f + UP * 0.35).Unit * 1.4 * s)
			halo.CFrame = CFrame.new(g + UP * 0.15) * CFrame.Angles(0, 0, math.rad(90))
			halo.Size = Vector3.new(0.2, (4.4 + 0.8 * math.sin(t * 30)) * s, (4.4 + 0.8 * math.sin(t * 30)) * s)
			if t - lastTrail > 0.05 then
				lastTrail = t
				local back = ground(r.Position - f * 3 * s)
				if lastPos and (back - lastPos).Magnitude > 0.3 then
					local d = (back - lastPos).Magnitude
					local cf = CFrame.lookAt((back + lastPos) / 2 + UP * 0.08, back + UP * 0.08)
					local tr = part("TenoDrillTrail", Enum.PartType.Block, Vector3.new(2.2 * s, 0.12, d + 0.4), cf, DIRT2, 0)
					tr.Material = Enum.Material.Ground
					local hs = part("TenoDrillSeam", Enum.PartType.Block, Vector3.new(0.6 * s, 0.14, d + 0.3), cf + UP * 0.02, ORANGE, 0)
					tw(tr, 1.0, {Transparency = 1})
					tw(hs, 0.6, {Transparency = 1})
					kill(tr, 1.05)
					kill(hs, 0.65)
				end
				lastPos = back
			end
			if t - lastClod > 0.25 then
				lastClod = t
				local side = f:Cross(UP)
				chunks(g + side * 2.4 * s + UP, 2, 4, 0.7, DIRT)
				chunks(g - side * 2.4 * s + UP, 2, 4, 0.7, DIRT)
				embers(tipAt, 3, 4)
			end
			return true
		end)
	end

	-- the surface --------------------------------------------------------------------------------------------------------------
	local function onUp(char)
		if not onD() or not fresh(char, "TenoDrillUpAt") or char:GetAttribute("TenoDrillEndWhy") == "dead" then return end
		local at = char:GetAttribute("TenoDrillUpPos")
		if typeof(at) ~= "Vector3" then return end
		count("drillSurface")
		local s = char:GetScale()
		local R = math.max(4, num(char, "TenoDrillRadius", 10))
		flash(at + UP * 3, 14)
		ring(at, R, CORE)
		task.delay(0.05, function() ring(at, R * 2, WHITE) end)
		slabRing(at, 6 * s, 4.8 * s, 8)
		column(at, 26, 22 * s, 1.4 * s)
		chunks(at + UP, 10, 12, 1.2)
		embers(at + UP, 24, 12)
		dust(at, 10 * s)
		task.delay(0.1, function() puff(at, 8 * s, Color3.fromRGB(205, 196, 176)) end)
		for _, m in ipairs(namesOf(char, "TenoDrillTargets")) do
			local mr = m:FindFirstChild("HumanoidRootPart")
			if mr then
				flash(mr.Position + UP * 2, 8)
				embers(mr.Position + UP, 12, 9, CORE)
			end
		end
	end

	local function watchD(char)
		char:GetAttributeChangedSignal("TenoDrillStartedAt"):Connect(function() onStart(char) end)
		char:GetAttributeChangedSignal("TenoDrillUnderAt"):Connect(function() onDive(char) end)
		char:GetAttributeChangedSignal("TenoDrillUnder"):Connect(function() onUnder(char) end)
		char:GetAttributeChangedSignal("TenoDrillUpAt"):Connect(function() onUp(char) end)
		if char:GetAttribute("TenoDrillUnder") == true then task.defer(onUnder, char) end
	end
	local function onPlayerD(p)
		p.CharacterAdded:Connect(watchD)
		if p.Character then watchD(p.Character) end
	end
	Players.PlayerAdded:Connect(onPlayerD)
	for _, p in ipairs(Players:GetPlayers()) do onPlayerD(p) end
	if BC then BC.watch(script, onPlayerD) end
end

-- v1.13 (Kepu 2026-12-11 18:39 after playing the Teno: "theres a weird canon that is surfacing over the ground when i do that
--   burrowing move", "if i shield before burrowing it shows my purple teno above ground", "literally cant tell if they landed"):
--   * Drill Burrow, under: the steel bit (TenoDrillTip) and its hot tip ball no longer poke out in front of the mound (the picked
--     mockup "A · Nose Dive" shows only the racing dirt mound). Switch: script attribute TenoMovesFXDrillNoBitEnabled (default true,
--     read at each dive; false = 1.12).
--   * Shield Armor plates (TenoShieldPlate) are held at Transparency 1 while the character's TenoDrillUnder is true. Switch: script
--     attribute TenoMovesFXShieldUnderHideEnabled (default true, read every frame).
--   * Hit flash: every dino hit by Fault Line (TenoFaultHitName), Saw Claw (TenoSawHitName) or the burrow burst (TenoDrillTargets)
--     gets a white Highlight (fill 0 -> 1, outline 0 -> 1 over HIT_FLASH 0.35 s) and a "HIT" tag over it; Shield Armor's blocked hits
--     (TenoMudBlockAt) put a purple "BLOCKED" tag over the Teno (rising 3 studs, 0.6 s). Switch: script attribute
--     TenoMovesFXHitMarkEnabled (default true, read at each stamp). Diagnostics: TenoMovesFXLast "hitMark" / "blockMark".
player:SetAttribute("TenoMovesFXVersion", "1.13")
if script:GetAttribute("TenoMovesFXHitMarkEnabled") == nil then script:SetAttribute("TenoMovesFXHitMarkEnabled", true) end
if script:GetAttribute("TenoMovesFXDrillNoBitEnabled") == nil then script:SetAttribute("TenoMovesFXDrillNoBitEnabled", true) end
if script:GetAttribute("TenoMovesFXShieldUnderHideEnabled") == nil then script:SetAttribute("TenoMovesFXShieldUnderHideEnabled", true) end
do
	local HIT_FLASH = 0.35
	local PURPLE, WHITE = Color3.fromRGB(190, 120, 255), Color3.new(1, 1, 1)
	local function onM() return on() and script:GetAttribute("TenoMovesFXHitMarkEnabled") ~= false end
	local function modelNamed(name)
		if type(name) ~= "string" or name == "" then return nil end
		local pl = Players:FindFirstChild(name)
		if pl and pl:IsA("Player") and pl.Character then return pl.Character end
		local isl = workspace:FindFirstChild("DinoIsland")
		local b = isl and isl:FindFirstChild("Bots")
		local m = b and b:FindFirstChild(name)
		if m and m:IsA("Model") then return m end
		m = workspace:FindFirstChild(name)
		return (m and m:IsA("Model")) and m or nil
	end
	local function tag(model, text, color, rise, life)
		local root = model:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local anchor = part("TenoHitTag", Enum.PartType.Block, Vector3.one * 0.2, CFrame.new(root.Position + Vector3.new(0, model:GetExtentsSize().Y * 0.6, 0)), WHITE, 1)
		local g = Instance.new("BillboardGui")
		g.Size = UDim2.fromOffset(120, 40)
		g.AlwaysOnTop = true
		g.LightInfluence = 0
		g.Adornee = anchor
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(1, 1)
		l.Font = Enum.Font.GothamBlack
		l.TextScaled = true
		l.Text = text
		l.TextColor3 = color
		l.TextStrokeTransparency = 0.2
		l.Parent = g
		g.Parent = anchor
		local p0 = anchor.Position
		TweenService:Create(anchor, TweenInfo.new(life), {Position = p0 + Vector3.new(0, rise, 0)}):Play()
		TweenService:Create(l, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		task.delay(life + 0.05, function() anchor:Destroy() end)
	end
	local function hitMark(model)
		if not model then return end
		local h = Instance.new("Highlight")
		h.Name = "TenoHitFlash"
		h.Adornee = model
		h.FillColor, h.OutlineColor = WHITE, WHITE
		h.FillTransparency, h.OutlineTransparency = 0, 0
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = fx()
		TweenService:Create(h, TweenInfo.new(HIT_FLASH), {FillTransparency = 1, OutlineTransparency = 1}):Play()
		task.delay(HIT_FLASH + 0.05, function() h:Destroy() end)
		tag(model, "HIT", WHITE, 3, 0.5)
		count("hitMark")
	end
	local function watchM(char)
		char:GetAttributeChangedSignal("TenoFaultHitAt"):Connect(function()
			if onM() and fresh(char, "TenoFaultHitAt") then hitMark(modelNamed(char:GetAttribute("TenoFaultHitName"))) end
		end)
		char:GetAttributeChangedSignal("TenoSawHitAt"):Connect(function()
			if onM() and fresh(char, "TenoSawHitAt") then hitMark(modelNamed(char:GetAttribute("TenoSawHitName"))) end
		end)
		char:GetAttributeChangedSignal("TenoDrillUpAt"):Connect(function()
			if not (onM() and fresh(char, "TenoDrillUpAt")) or char:GetAttribute("TenoDrillEndWhy") == "dead" then return end
			for _, m in ipairs(namesOf(char, "TenoDrillTargets")) do hitMark(m) end
		end)
		char:GetAttributeChangedSignal("TenoMudBlockAt"):Connect(function()
			if onM() and fresh(char, "TenoMudBlockAt") then
				tag(char, "BLOCKED", PURPLE, 3, 0.6)
				count("blockMark")
			end
		end)
	end
	local function onPlayerM(p)
		p.CharacterAdded:Connect(watchM)
		if p.Character then watchM(p.Character) end
	end
	Players.PlayerAdded:Connect(onPlayerM)
	for _, p in ipairs(Players:GetPlayers()) do onPlayerM(p) end
	if BC then BC.watch(script, onPlayerM) end
end
