-- DiloReworkFX v1.0 (Mecha Dino Arena) — Dilo Parts Rework v1.0 (MDA-643, plan docs/plans/DILO_PARTS_REWORK_v1.0.md Task 4):
-- the rigs and the effects of the three reworked Dilo parts (LocalScript in StarterPlayerScripts; every client draws every Dilo
-- within DRAW_DIST). Kepu 2026-12-10 22:44 "A A A. Build it" (docs/mockups/dilo_rework_films_v0.1: Dilo_rw_nova_A, Dilo_rw_blast_A,
-- Dilo_rw_wake_A; scene scripts dilokit a_rw_<part>_A.py + rw_<part>_parts.py are the source for every curve and number here).
-- Film frames are 24 fps; each beat below is "film frame (seconds from the stamp)". Every effect runs in server time
-- (workspace:GetServerTimeNow()), so a stamp that arrives late starts its effect part-way through. Sizes are the films' studs (the
-- x2 Dilo) x s2 = Model scale / 2; rig moves are the films' studs x k = KitV2Scale. Stamps from DiloMovesServer 1.21 (the plan's
-- stamp contract). Stamps already set when a model is first seen start nothing (rigs and effects key off stamps that changed).
-- RIGS (DiloKitLooksV2 1.1 keys, the KitV2_<key> box in DPart_dspine / dpump / djets; same joint code as DiloKitV2FX 1.0: each
--   KitJoint_<rig> weld's C0 = its KitRestC0 x the rig's own motion; nested rigs ride their parent's KitGroup, so a child only
--   gets its own motion). Glow = the box's Neon pieces lerp from KitBaseColor toward the part's hot colour (heat-up), and toward
--   0.45 x base below zero (the cool-down after firing).
--   dnova (Nova Carousel), DiloNovaAt = film 16, rings at DiloNovaRing1At (26) / DiloNovaRing2At (36) (predicted from DiloNovaWindup /
--     DiloNovaGap until they arrive): NA_Lift rises 0.75 (back-ease 16-22) and dips 0.16 / 0.12 at each ring, sinks at reload + 12-20;
--     NA_Deck1 spins up 1 turn (ease-in over the wind-up) and NA_Deck2 2 turns the other way to its ring, then both spin down
--     (tau ~7 f, stopping on a 30 deg step); the barbs NA_D<1|2>Barb<0-11> cock out 0.28 along their outward axis with a shiver,
--     hide at their ring (LocalTransparencyModifier) and slide back in at reload (ring 2 + 62 f, staggered k % 4); the glow
--     heats with the wind-up, flashes at each ring, cools after, pulses at reload; the barb tip collars glow apart.
--     DiloPartSpineServerResult "cancelled" before a ring (or DiloNovaRings 1 for ring 2): the parts that have not fired ease
--     back to rest over 0.3 s.
--   dblast (Bloom Vent), DiloBlastAt = film 20, jolt DiloBlastJoltAt (35): DBA_Rotor idles at 4 deg/f and spins up to 74 deg/f +
--     a kick at the jolt, spins down after; DBA_Petal0-3 unlatch (back-ease pop 0.18), bloom (0.55) and slam open at the jolt
--     (0.27 overshoot) = -118 deg about X, odd petals 0.6 f late, shut at jolt + 48-62; DBA_Fluid* drain to 15% length (press +
--     2 .. jolt) and refill (jolt + 40-90) by Size; glow heat-up to the jolt, flash at it.
--   dwake (Venom Ramjets), dash start = DiloJetsAt + DiloJetsDelay (or the owner's own DiloJetsLaunchState "dash"): the dash's
--     film frames -1..6 are fitted to DiloJetsTime, then real time; WA_Fan<L|R> idle at 9 deg/f, scream up (prime) and at the
--     brake; WA_Petal<L|R>0-5 pinch -6, snap to 30, flutter, flare to 78-80 at the brake (thrust reversers), close (spline keys of
--     the film); WA_Gimbal<L|R> tip -6 / +14 down at the burst, rock -16 at the brake, settle; glow 16 while thrusting, 8 reversing.
--   Old pieces marked KitV2Hidden in the same DPart model are held at LocalTransparencyModifier 1 (as DiloKitV2FX does for its keys).
-- EFFECTS (folder Workspace.DiloReworkFX_<player>; pooled band / ball parts are reused, every other short-lived instance is
--   destroyed at its end and also goes through Debris):
--   Barb Nova. Wind-up: a cyan dashed telegraph ring at DiloNovaKnockRadius (fades in 4 f, shrinks 8% and turns -12 deg, snaps out
--     3 f after ring 1); 12 cyan charge streaks sucked into the lower deck (17-26); a cyan PointLight on the lamp (300 -> 4000 at each
--     ring). Ring 1 (white): flash + bloom halo at the deck, a pressure ring at deck height (1.5 -> 16, 6 f), a white shock wall on
--     the ground (2 -> knock + 1.5, 5 -> 1.5 high, 7 f), a ground ring (-> knock + 1, 8 f), a thin front ring to DiloNovaRange over
--     DiloNovaFlight, a dust ring at knock - 1 (+3 f), 12 thrown chips; DiloNovaCount barbs (steel darts with a glow and a white
--     Trail) fly flat from the deck along the spine yaws (DiloNovaDir, i x 360/count), dip into the ground at the range and stick
--     (dust + sparks), fading out at reload + 8 f; the barbs of DiloNovaHits1 fly into their target (n per target, nearest yaws) with
--     a flash and sparks; every DiloNovaKnocked target gets a pop (white flash, sparks thrown away, dust at its feet) when the wall
--     reaches it. Ring 2 (cyan frost): cyan flash, pressure ring (-> 12), the frost ring to the range (holds 10 f), a faint frost disc,
--     26 frost glints on the ground as the ring passes, barbs offset 180/count deg with cyan trails (stuck to + 100 f), hits as
--     ring 1. Reload (ring 2 + 62 f): 4 steam puffs round the turret.
--     On a target's DiloFrostAt (until DiloFrostUntil): two cyan shackle rings at its feet (scale 1.6 -> 1 in 5 f, turning 96 and
--     -154 deg/s), 9 ice crystals on its body, frost motes falling, a cyan Highlight; all fade over the last 0.25 s.
--   Antidote Blast. Wind-up: mint intake streaks sucked into the vent (2 per frame, 21 .. jolt - 2), three charge rings shrinking
--     into it (+3, +7, +11 f), a thin white telegraph ring at DiloBlastKnockRadius (fades in to the jolt), the vent light (0 -> 600
--     -> 4000 at the jolt). Jolt: mint flash, the mint geyser column (to 19 studs, 12 f), two antidote smoke rings rolling up out of
--     the vent and out to DiloBlastRadius (22 f, the second 2 f late), a rim ring at vent height (18 f), a mint heal ring + disc on
--     the ground (+1 f), 14 mist billows rolling out, the white pressure wall (2.5 -> knock, 6 f) + shock ring + dust; 12 mint
--     sparks; vent steam (+14 .. +38 f). Every healed dino (the Dilo from DiloBlastHealed, squadmates on their DiloBlastHealAt, timed
--     by when the smoke ring reaches them): a mint flash (+ Highlight pulse), a heal column, rising + motes and "+N" (BillboardGui,
--     N = their DiloBlastHealed / DiloBlastHealHp number). Every DiloBlastHits enemy: a white pop when the wall reaches it.
--   Venom Wake (only while the Dilo's DiloWakeOn is true). Ignition: lime flash at each nozzle + prime sparks, two flame cones per
--     nozzle (core + outer, 7.5 / 4.2 long) with 3 flickering shock diamonds and green fire particles, a lime PointLight; a blast ring
--     (1.5 -> 12, 12 f), disc, dust and grit at the start; 2 lime afterimages (film 2, 4); white speed lines while it dashes
--     (DiloJetsTime). Brake (film 6): the flames swing out as reverse thrust (3.2 long), a flash per nozzle, two skid marks + skid dust
--     + a landing ring (8); nozzle smoke after (10 .. 40). The trail along DiloJetsFrom -> DiloJetsTo (on the ground, revealed behind
--     the Dilo as it dashes) until DiloJetsTrailUntil (dash end + 5 s until it arrives): a scorched strip 4 x s2 wide with round ends,
--     flickering neon rims and glowing patches, a hot front while it is laid, flickering flame tongues (one per 1.5 studs, taller when
--     new), fire licks, embers, toxic fumes, venom bubbles that swell and pop; it fades over its last 0.42 s with a puff line along it.
--     On a target's DiloWakeSlowAt (until DiloWakeSlowUntil): a splash at its feet + a lime flash the first time, venom bubbles boiling
--     off its body, green ooze at its feet, a lime Highlight.
-- Switches (script attributes, default true, read every frame / at each stamp): DiloReworkFXEnabled, DiloReworkFXNovaEnabled,
--   DiloReworkFXBlastEnabled, DiloReworkFXWakeEnabled. A part switched off puts its kit back to the rest look.
-- Diagnostics (LocalPlayer): DiloReworkFXVersion, DiloReworkFXEvents (count), DiloReworkFXLast ("<part>:<event>").
-- v1.1 (MDA-649, Kepu 2026-12-11 "Match the film" on the in-game vs film comparison): the Barb Nova lamp PointLight followed the
--   film's 4000 W flash as Brightness 10 (range 26 x k); in game that cyan light lit the grass round the Dilo bright green for about
--   0.8 s after each ring, where the film shows a white ring 1 and a cyan ring 2 and no green. Measured in Play: with the lamp light
--   off the green glow is gone and ring 1 reads white, ring 2 cyan. Fix: the lamp's Brightness is capped at script attribute
--   DiloReworkFXNovaLightMax (default 1.5; the wind-up glow, 0.75, is unchanged). Switch: script attribute
--   DiloReworkFXNovaLightCapEnabled (default true, read every frame; false = 1.0).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 Barb Nova lamp light capped
local player = Players.LocalPlayer
player:SetAttribute("DiloReworkFXVersion", VERSION)
player:SetAttribute("DiloReworkFXEvents", 0)
for _, k in ipairs({"DiloReworkFXEnabled", "DiloReworkFXNovaEnabled", "DiloReworkFXBlastEnabled", "DiloReworkFXWakeEnabled"}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, true) end
end
if script:GetAttribute("DiloReworkFXNovaLightCapEnabled") == nil then script:SetAttribute("DiloReworkFXNovaLightCapEnabled", true) end -- v1.1
if script:GetAttribute("DiloReworkFXNovaLightMax") == nil then script:SetAttribute("DiloReworkFXNovaLightMax", 1.5) end -- v1.1
local function on(part) -- "Nova" | "Blast" | "Wake"
	return script:GetAttribute("DiloReworkFXEnabled") ~= false and script:GetAttribute("DiloReworkFX" .. part .. "Enabled") ~= false
end

local DRAW_DIST = 260
local FPS = 24
local TAU = math.pi * 2
local C = {
	cyan = Color3.fromRGB(95, 232, 255), cyanHot = Color3.fromRGB(224, 252, 255), white = Color3.fromRGB(236, 250, 255),
	frost = Color3.fromRGB(80, 196, 255), ice = Color3.fromRGB(150, 224, 255), mote = Color3.fromRGB(176, 236, 255),
	mint = Color3.fromRGB(92, 255, 190), mintHot = Color3.fromRGB(222, 255, 240), mintW = Color3.fromRGB(200, 255, 230),
	shock = Color3.fromRGB(255, 250, 238), heal = Color3.fromRGB(111, 227, 107),
	lime = Color3.fromRGB(140, 255, 26), limeHot = Color3.fromRGB(236, 255, 200), venom = Color3.fromRGB(150, 255, 60),
	flame = Color3.fromRGB(124, 245, 40), flameCore = Color3.fromRGB(240, 255, 210), rim = Color3.fromRGB(120, 255, 50),
	ember = Color3.fromRGB(200, 255, 120), trail = Color3.fromRGB(22, 27, 16), skid = Color3.fromRGB(42, 42, 34),
	fume = Color3.fromRGB(150, 178, 110), dust = Color3.fromRGB(214, 200, 172), grit = Color3.fromRGB(120, 104, 84),
	steam = Color3.fromRGB(222, 240, 236), steel = Color3.fromRGB(201, 210, 220), chip = Color3.fromRGB(139, 123, 94),
	smoke = Color3.fromRGB(150, 160, 130),
}
local TEX = {smoke = "rbxasset://textures/particles/smoke_main.dds", spark = "rbxasset://textures/particles/sparkles_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds"}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "DiloReworkFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("DiloReworkFXEvents", events)
	player:SetAttribute("DiloReworkFXLast", key .. ":" .. what)
end
local warned = {}
local function warnOnce(where, err)
	if warned[where] then return end
	warned[where] = true
	warn("DiloReworkFX " .. where .. ": " .. tostring(err))
end
local function now() return workspace:GetServerTimeNow() end
local function num(inst, a) local v = inst:GetAttribute(a) return type(v) == "number" and v == v and v or nil end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function ease(t) t = clamp01(t) return t * t * (3 - 2 * t) end
local function rnd(a, b) return a + math.random() * (b - a) end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function unitOr(v, d) return v.Magnitude > 1e-4 and v.Unit or d end

-- the films' curve helpers (h_common.py / rw_wake_parts.py), in film frames ---------------------------------------------
local function sstep(a, b, f)
	if f <= a then return 0 end
	if f >= b then return 1 end
	local t = (f - a) / (b - a)
	return t * t * (3 - 2 * t)
end
local function backEase(a, b, f, over)
	if f <= a then return 0 end
	if f >= b then return 1 end
	local t = (f - a) / (b - a) - 1
	local s = 1.70158 * (over or 1.2)
	return t * t * ((s + 1) * t + s) + 1
end
local function pulse(f, t0, rise, decay)
	local t = f - t0
	if t < 0 then return 0 end
	if t < rise then return t / rise end
	return math.exp(-(t - rise) / decay)
end
local function env(f, a, b, ramp)
	return sstep(a, a + ramp, f) * (1 - sstep(b - ramp, b, f))
end
local function spl(f, keys) -- Catmull-Rom through {frame, value} keys, flat outside (rw_wake_parts.spl)
	local n = #keys
	if f <= keys[1][1] then return keys[1][2] end
	if f >= keys[n][1] then return keys[n][2] end
	local i = 1
	while not (keys[i][1] <= f and f <= keys[i + 1][1]) do i += 1 end
	local f0, v0, f1, v1 = keys[i][1], keys[i][2], keys[i + 1][1], keys[i + 1][2]
	local fm, vm, fp, vp
	if i > 1 then fm, vm = keys[i - 1][1], keys[i - 1][2] else fm, vm = f0 - (f1 - f0), v0 end
	if i + 2 <= n then fp, vp = keys[i + 2][1], keys[i + 2][2] else fp, vp = f1 + (f1 - f0), v1 end
	local h = f1 - f0
	local t = (f - f0) / h
	local m0 = (v1 - vm) / (f1 - fm) * h
	local m1 = (vp - v0) / (fp - f0) * h
	if v0 == vm then m0 = 0 end
	if v1 == vp then m1 = 0 end
	local t2, t3 = t * t, t * t * t
	return (2 * t3 - 3 * t2 + 1) * v0 + (t3 - 2 * t2 + t) * m0 + (-2 * t3 + 3 * t2) * v1 + (t3 - t2) * m1
end
local function keyLerp(f, keys) -- piecewise linear {frame, value}
	if f <= keys[1][1] then return keys[1][2] end
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if f <= b[1] then return a[2] + (b[2] - a[2]) * (f - a[1]) / (b[1] - a[1]) end
	end
	return keys[#keys][2]
end

-- ============================================================================================================== parts + pool
local FAR = CFrame.new(0, -1e4, 0)
local function newPart(shape, size, cf, color, transp, material)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf or FAR
	p.Color = color
	p.Material = material or Enum.Material.Neon
	p.Transparency = transp or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = fxFolder
	return p
end
-- pooled bare parts (no children) by shape: band segments, balls, discs, speed lines; released parts wait hidden far away
local POOL_MAX = 360
local pools = {}
local poolCount = 0 -- parts waiting in the pools
local function acquire(shape, color, material)
	local list = pools[shape]
	local p = list and table.remove(list)
	if p then poolCount -= 1 end
	while p and not p.Parent do
		p = table.remove(list)
		if p then poolCount -= 1 end
	end
	if p then
		p.Color = color
		p.Material = material or Enum.Material.Neon
		p.Transparency = 1
		return p
	end
	return newPart(shape, Vector3.one * 0.2, FAR, color, 1, material)
end
local function release(p)
	if not p.Parent then return end
	if poolCount >= POOL_MAX then p:Destroy() return end
	local list = pools[p.Shape]
	if not list then list = {} pools[p.Shape] = list end
	p.Transparency = 1
	p.CFrame = FAR
	list[#list + 1] = p
	poolCount += 1
end

-- ============================================================================================================== effect runner
-- effect(t0, life, update(f, e, dt), onEnd): runs in server time from t0 for life s (e = seconds since t0; before t0 it waits)
local FX = {}
local function effect(t0, life, update, onEnd)
	local f = {t0 = t0, life = life, update = update, onEnd = onEnd, parts = {}, pooled = {}}
	FX[#FX + 1] = f
	return f
end
local function own(f, inst, margin) -- destroyed at the effect's end; Debris as the safety net
	f.parts[#f.parts + 1] = inst
	Debris:AddItem(inst, math.max(0.2, f.t0 + f.life - now()) + (margin or 1))
	return inst
end
local function take(f, shape, color, material) -- a pooled part, given back at the effect's end
	local p = acquire(shape, color, material)
	f.pooled[#f.pooled + 1] = p
	return p
end
local function finish(f)
	if f.done then return end
	f.done = true
	if f.onEnd then pcall(f.onEnd, f) end
	for _, p in ipairs(f.parts) do if p.Parent then p:Destroy() end end
	for _, p in ipairs(f.pooled) do release(p) end
	f.parts, f.pooled = {}, {}
end
RunService.RenderStepped:Connect(function(dt)
	local t = now()
	local i = 1
	while i <= #FX do
		local f = FX[i]
		if f.done then
			table.remove(FX, i)
		else
			local e = t - f.t0
			if e >= 0 then
				if e > f.life then
					finish(f)
				elseif f.update then
					local ok, err = pcall(f.update, f, e, dt)
					if not ok then warnOnce("effect", err) finish(f) end
				end
			end
			i += 1
		end
	end
end)

-- ---------------------------------------------------------------- bands: n pooled blocks round a frame (local Z along the band)
local UNIT = {}
local function unitCircle(n)
	local u = UNIT[n]
	if u then return u end
	u = {}
	for i = 1, n do local a = (i - 1) / n * TAU u[i] = {math.sin(a), math.cos(a)} end
	UNIT[n] = u
	return u
end
local function newBand(f, n, color, material)
	local b = {n = n, parts = table.create(n), cfs = table.create(n)}
	for i = 1, n do b.parts[i] = take(f, Enum.PartType.Block, color, material) end
	return b
end
-- cf = the band's frame (its Y is the band's axis, the band's bottom sits on it); rx / rz radii; w radial width; h height;
-- tr transparency; fill = segment length / spacing (1.08 closed, < 1 dashed)
local function setBand(b, cf, rx, rz, w, h, tr, fill)
	local n, u = b.n, unitCircle(b.n)
	fill = fill or 1.08
	rx, rz = math.max(0.05, rx), math.max(0.05, rz)
	tr = tr >= 0.995 and 1 or math.max(0, tr)
	local hh = h / 2
	for i = 1, n do
		local s, c = u[i][1], u[i][2]
		local px, pz = s * rx, c * rz
		local tx, tz = c * rx, -s * rz
		local seg = math.sqrt(tx * tx + tz * tz) * TAU / n * fill
		local p = b.parts[i]
		local sz = Vector3.new(math.max(0.03, w), math.max(0.03, h), math.max(0.05, seg))
		if p.Size ~= sz then p.Size = sz end
		if p.Transparency ~= tr then p.Transparency = tr end
		b.cfs[i] = cf * CFrame.lookAt(Vector3.new(px, hh, pz), Vector3.new(px + tx, hh, pz + tz))
	end
	workspace:BulkMoveTo(b.parts, b.cfs, Enum.BulkMoveMode.FireCFrameChanged)
end
-- an expanding ring (ring_fx / nv_ring). o: n, color, material, cf (CFrame or fn(e)), r0, r1, w (or wRel x R), h, h1, a0, pw (ease
-- power, 2.2), apow (fade power, 1.3), hold (s at full radius before fading), fill, rz (ellipse ratio), yaw0, yawRate, alphaFn(e, t)
local function ringFx(t0, life, o)
	local f
	f = effect(t0, life + (o.hold or 0), function(_, e)
		local t = math.min(1, e / life)
		local R = o.r0 + (o.r1 - o.r0) * (1 - (1 - t) ^ (o.pw or 2.2))
		local w = o.wRel and o.wRel * R or o.w
		local h = (o.h or 0.12) + ((o.h1 or o.h or 0.12) - (o.h or 0.12)) * t
		local a
		if o.alphaFn then a = o.alphaFn(e, t)
		elseif (o.hold or 0) > 0 then a = e < life and o.a0 or o.a0 * (1 - (e - life) / o.hold)
		else a = o.a0 * (1 - t) ^ (o.apow or 1.3) end
		local cf = typeof(o.cf) == "function" and o.cf(e) or o.cf
		if not cf then return end
		if o.yaw0 or o.yawRate then cf = cf * CFrame.Angles(0, (o.yaw0 or 0) + (o.yawRate or 0) * e, 0) end
		setBand(f.band, cf, R, R * (o.rz or 1), w, h, 1 - a * (o.aMul or 1), o.fill)
	end)
	f.band = newBand(f, o.n or 32, o.color, o.material)
	return f
end
-- a shock wall (nv_wall / shock_wall): a translucent band + a bright lip at the ground
local function wallFx(t0, life, cf, r0, r1, h0, h1, color, a0)
	local function radius(t) return r0 + (r1 - r0) * (1 - (1 - t) ^ 2.4) end
	local body
	body = effect(t0, life, function(_, e)
		local t = math.min(1, e / life)
		local R, h, a = radius(t), h0 + (h1 - h0) * t, a0 * (1 - t) ^ 1.2
		-- the film's wall fades toward its top over a bright lip: lower band, dimmer upper band, lip
		setBand(body.band, cf, R, R, 0.12, h * 0.55, 1 - 0.42 * a)
		setBand(body.top, cf * CFrame.new(0, h * 0.55, 0), R * 1.02, R * 1.02, 0.1, h * 0.45, 1 - 0.16 * a)
		setBand(body.lip, cf, R, R, 0.3, 0.45, 1 - a)
	end)
	body.band = newBand(body, 24, color)
	body.lip = newBand(body, 24, color)
	body.top = newBand(body, 24, color)
end
-- a flat disc growing (disc_fx)
local function discFx(t0, life, cfFn, r0, r1, color, a0)
	local f
	f = effect(t0, life, function(_, e)
		local t = math.min(1, e / life)
		local R = r0 + (r1 - r0) * (1 - (1 - t) ^ 2)
		local cf = typeof(cfFn) == "function" and cfFn(e) or cfFn
		if not cf then return end
		f.p.Size = Vector3.new(0.06, 2 * R, 2 * R)
		f.p.CFrame = cf * CFrame.new(0, 0.03, 0) * CFrame.Angles(0, 0, math.pi / 2)
		f.p.Transparency = 1 - a0 * (1 - t)
	end)
	f.p = take(f, Enum.PartType.Cylinder, color)
end
-- a flash (flash_fx: full size at once, half at +2 f, gone at the end, fading) + a soft bloom halo; Eevee's bloom has no Roblox
-- twin, so the ball is 1.5 x the film's emitter and the halo 2.6 x
local function flash(t0, posFn, color, size, lifeF, light)
	local life = lifeF / FPS
	local f
	f = effect(t0, life, function(_, e)
		local pos = typeof(posFn) == "function" and posFn() or posFn
		if not pos then return end
		local t = e / life
		local s = e < 2 / FPS and 1 - 0.5 * e * FPS / 2 or 0.5 * (1 - (e - 2 / FPS) / math.max(0.01, life - 2 / FPS))
		local d = math.max(0.05, 1.5 * size * s)
		f.core.Size = Vector3.one * d
		f.core.CFrame = CFrame.new(pos)
		f.core.Transparency = t
		f.halo.Size = Vector3.one * (2.6 * size * (0.7 + 0.3 * t))
		f.halo.CFrame = CFrame.new(pos)
		f.halo.Transparency = 0.55 + 0.45 * t
		if f.l then f.l.Brightness = light * (1 - t) end
	end)
	f.core = take(f, Enum.PartType.Ball, color)
	f.halo = take(f, Enum.PartType.Ball, color)
	if light then
		f.l = own(f, Instance.new("PointLight"))
		f.l.Color, f.l.Range, f.l.Brightness, f.l.Shadows = color, size * 6, 0, false
		f.l.Parent = f.core
	end
	return f
end

-- ---------------------------------------------------------------- particles (built-in textures only)
-- o: tex, c0, c1, s0, s1, t0 (start transparency), life {a, b}, speed {a, b}, spread, accel, drag, light, rot, streak (velocity-
-- parallel + squash), shape / shapeStyle, rate
local function emitterOn(parent, o)
	local pe = Instance.new("ParticleEmitter")
	pe.Enabled = false
	pe.Texture = TEX[o.tex or "spark"]
	pe.Color = ColorSequence.new(o.c0, o.c1 or o.c0)
	pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, o.t0 or 0.1), NumberSequenceKeypoint.new(1, 1)})
	pe.Lifetime = NumberRange.new(o.life[1], o.life[2])
	pe.SpreadAngle = Vector2.new(o.spread or 180, o.spread or 180)
	pe.Acceleration = o.accel or Vector3.zero
	pe.Drag = o.drag or 0
	pe.LightEmission = o.light or 0
	pe.LightInfluence = (o.light or 0) > 0.5 and 0 or 1
	pe.EmissionDirection = Enum.NormalId.Front
	pe.Rotation = NumberRange.new(0, 360)
	pe.RotSpeed = NumberRange.new(-(o.rot or 40), o.rot or 40)
	if o.streak then
		pe.Orientation = Enum.ParticleOrientation.VelocityParallel
		pe.Squash = NumberSequence.new(o.streak)
		pe.Rotation = NumberRange.new(0, 0)
		pe.RotSpeed = NumberRange.new(0, 0)
	end
	if o.shape then pe.Shape, pe.ShapeStyle = o.shape, o.shapeStyle or Enum.ParticleEmitterShapeStyle.Volume end
	pe.Parent = parent
	return pe
end
local function setScale(pe, o, sc)
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, o.s0 * sc), NumberSequenceKeypoint.new(1, (o.s1 or o.s0 * 0.3) * sc)})
	pe.Speed = NumberRange.new(o.speed[1] * sc, o.speed[2] * sc)
	if o.accel then pe.Acceleration = o.accel * sc end
end
-- shared one-shot emitters: each sits on its own hidden holder that hops to the spot before :Emit (reused, never destroyed)
local EM = {
	dust = {tex = "smoke", c0 = C.dust, s0 = 1.6, s1 = 4.2, t0 = 0.3, life = {0.8, 1.1}, speed = {1.5, 4}, spread = 25, drag = 1.5, accel = Vector3.new(0, 1.2, 0), rot = 30},
	steam = {tex = "smoke", c0 = C.steam, s0 = 0.6, s1 = 2.4, t0 = 0.35, life = {0.8, 0.95}, speed = {2, 3.5}, spread = 15, drag = 1, accel = Vector3.new(0, 1, 0), rot = 25},
	mist = {tex = "smoke", c0 = C.mint, c1 = C.mintW, s0 = 2, s1 = 6, t0 = 0.45, life = {1.0, 1.3}, speed = {3, 5}, spread = 12, drag = 0.6, light = 0.3, rot = 20},
	fume = {tex = "smoke", c0 = C.fume, s0 = 1.2, s1 = 4.4, t0 = 0.5, life = {1.1, 1.4}, speed = {1.5, 3}, spread = 20, drag = 1, rot = 25},
	smoke = {tex = "smoke", c0 = C.smoke, s0 = 0.5, s1 = 2.2, t0 = 0.45, life = {0.9, 1.1}, speed = {2, 3}, spread = 18, drag = 1, accel = Vector3.new(0, 1, 0), rot = 25},
	sparkW = {tex = "spark", c0 = C.white, c1 = C.cyan, s0 = 0.5, s1 = 0.1, t0 = 0, life = {0.35, 0.5}, speed = {7, 12}, spread = 70, accel = Vector3.new(0, -30, 0), light = 1, streak = 2},
	sparkC = {tex = "spark", c0 = C.cyanHot, c1 = C.frost, s0 = 0.5, s1 = 0.1, t0 = 0, life = {0.35, 0.5}, speed = {7, 12}, spread = 70, accel = Vector3.new(0, -30, 0), light = 1, streak = 2},
	sparkM = {tex = "spark", c0 = C.mintW, c1 = C.mint, s0 = 0.55, s1 = 0.1, t0 = 0, life = {0.45, 0.6}, speed = {10, 17}, spread = 35, accel = Vector3.new(0, -30, 0), light = 1, streak = 2},
	sparkL = {tex = "spark", c0 = C.ember, c1 = C.lime, s0 = 0.5, s1 = 0.1, t0 = 0, life = {0.3, 0.45}, speed = {4, 9}, spread = 60, accel = Vector3.new(0, -30, 0), light = 1, streak = 2},
	sparkS = {tex = "spark", c0 = C.shock, c1 = C.white, s0 = 0.55, s1 = 0.1, t0 = 0, life = {0.35, 0.45}, speed = {6, 11}, spread = 45, accel = Vector3.new(0, -30, 0), light = 1, streak = 2},
	muzzle = {tex = "spark", c0 = C.white, c1 = C.cyan, s0 = 1.1, s1 = 0.2, t0 = 0, life = {0.1, 0.16}, speed = {3, 6}, spread = 25, light = 1},
	glint = {tex = "spark", c0 = C.cyanHot, c1 = C.frost, s0 = 1.0, s1 = 0.05, t0 = 0, life = {0.6, 1.1}, speed = {0, 0}, spread = 0, light = 1, rot = 90},
	drop = {tex = "spark", c0 = C.ember, c1 = C.venom, s0 = 0.4, s1 = 0.1, t0 = 0, life = {0.3, 0.4}, speed = {4, 7}, spread = 50, accel = Vector3.new(0, -30, 0), light = 1, streak = 1.5},
	splash = {tex = "spark", c0 = C.ember, c1 = C.venom, s0 = 0.55, s1 = 0.1, t0 = 0, life = {0.35, 0.45}, speed = {6, 9}, spread = 50, accel = Vector3.new(0, -30, 0), light = 1, streak = 2},
}
local emitters = {}
local function emit(key, pos, dir, n, sc)
	local o = EM[key]
	if not o or n <= 0 then return end
	local e = emitters[key]
	if not (e and e.h.Parent) then
		local h = newPart(Enum.PartType.Block, Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic)
		h.Name = "Emit_" .. key
		e = {h = h, pe = emitterOn(h, o), sc = nil}
		emitters[key] = e
	end
	sc = sc or 1
	if e.sc ~= sc then e.sc = sc setScale(e.pe, o, sc) end
	e.h.CFrame = CFrame.lookAt(pos, pos + unitOr(dir or Vector3.yAxis, Vector3.yAxis))
	e.pe:Emit(n)
end
-- a continuous emitter on a holder part owned by an effect
local function streamOn(f, o, sc, size, margin)
	local h = own(f, newPart(Enum.PartType.Block, size or Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic), margin or 2.5)
	local pe = emitterOn(h, o)
	setScale(pe, o, sc or 1)
	pe.Rate = 0
	pe.Enabled = true
	return h, pe
end

-- ---------------------------------------------------------------- a streak flying from a point into a moving target
local function streakFx(t0, lifeF, fromFn, toFn, color, width, len0, len1, a0, a1)
	local life = lifeF / FPS
	local f
	f = effect(t0, life, function(_, e)
		local a, b = fromFn(), toFn()
		if not (a and b) then return end
		local t = (e / life) ^ 1.4
		local p = a:Lerp(b, t)
		local d = unitOr(b - p, Vector3.yAxis)
		local L = len0 + (len1 - len0) * (e / life)
		f.p.Size = Vector3.new(width, width, L)
		f.p.CFrame = CFrame.lookAt(p, p + d) * CFrame.new(0, 0, L / 2)
		f.p.Transparency = 1 - (a0 + (a1 - a0) * (e / life))
	end)
	f.p = take(f, Enum.PartType.Block, color)
end

-- ---------------------------------------------------------------- thrown chips (nv_debris / debris)
local function chipsFx(t0, center, n, spd, up, sizeR, groundY, lifeF, color)
	local life = lifeF / FPS
	local f
	f = effect(t0, life, function(_, e)
		for _, c in ipairs(f.c) do
			local p = c.p0 + c.v * e + Vector3.new(0, -0.5 * 30 * e * e, 0)
			if p.Y < groundY + 0.1 then p = Vector3.new(p.X, groundY + 0.1, p.Z) end
			local k = e * FPS
			local sc = k < lifeF - 4 and 1 or math.max(0, (lifeF - k) / 4)
			c.part.Size = Vector3.one * math.max(0.05, c.s * sc)
			c.part.CFrame = CFrame.new(p) * CFrame.Angles(c.w.X * k, c.w.Y * k, c.w.Z * k)
			c.part.Transparency = 0
		end
	end)
	f.c = {}
	for i = 1, n do
		local a = math.random() * TAU
		local d = Vector3.new(math.sin(a), 0, math.cos(a))
		local p = take(f, Enum.PartType.Block, (color or (i % 2 == 0 and C.grit or C.chip)), Enum.Material.Slate)
		f.c[i] = {part = p, p0 = center + d * rnd(3, 5) * sizeR + Vector3.new(0, 0.3, 0), v = d * rnd(spd[1], spd[2]) + Vector3.new(0, rnd(up[1], up[2]), 0),
			s = rnd(0.25, 0.45) * sizeR * 1.4, w = Vector3.new(rnd(-0.6, 0.6), rnd(-0.6, 0.6), rnd(-0.6, 0.6))}
	end
end

-- ============================================================================================================== world helpers
local chars = {} -- [model] = st
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local rayDirty = true
local function groundY(p, fallback)
	if rayDirty then
		rayDirty = false
		local list = {fxFolder}
		for m in pairs(chars) do list[#list + 1] = m end
		rayParams.FilterDescendantsInstances = list
	end
	local hit = workspace:Raycast(p + Vector3.new(0, 4, 0), Vector3.new(0, -70, 0), rayParams)
	return hit and hit.Position.Y or fallback
end
local function hrpOf(m) return m and m:FindFirstChild("HumanoidRootPart") end
local function feetY(m)
	local r = hrpOf(m)
	if not r then return 0 end
	local hum = m:FindFirstChildOfClass("Humanoid")
	return r.Position.Y - r.Size.Y / 2 - (hum and hum.HipHeight or 0)
end
local function s2Of(m) return (m:IsA("Model") and m:GetScale() or 2) / 2 end
local function camPos() local cam = workspace.CurrentCamera return cam and cam.CFrame.Position or Vector3.zero end
local function near(m)
	local r = hrpOf(m)
	return r ~= nil and (r.Position - camPos()).Magnitude < DRAW_DIST
end
local function fresh(v) return v ~= nil and math.abs(now() - v) < 1.5 end
local function groundUnder(m) -- ground point under a model's root (ray, else its feet)
	local r = hrpOf(m)
	if not r then return nil end
	local fy = feetY(m)
	return Vector3.new(r.Position.X, groundY(r.Position, fy), r.Position.Z)
end
local function findModel(name)
	if type(name) ~= "string" or name == "" then return nil end
	local pl = Players:FindFirstChild(name)
	if pl and pl:IsA("Player") and pl.Character then return pl.Character end
	for m in pairs(chars) do if m.Name == name then return m end end
	return nil
end
local function parseList(s) -- "a=1|b|c=2" -> {{name = "a", n = 1}, {name = "b"}, ...}
	local out = {}
	if type(s) ~= "string" then return out end
	for item in string.gmatch(s, "[^|]+") do
		local name, v = item:match("^(.-)=(.*)$")
		if name then out[#out + 1] = {name = name, n = tonumber(v)} else out[#out + 1] = {name = item} end
	end
	return out
end
-- the biggest visible body parts of a model (crystals, bubbles, afterimages); cached a few seconds
local bodyCache = setmetatable({}, {__mode = "k"})
local function bodyParts(m, maxN)
	local c = bodyCache[m]
	if c and os.clock() - c.at < 5 and c.max >= maxN then return c.list end
	local all = {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.9 and d.Size.Magnitude > 0.4 then
			all[#all + 1] = d
		end
	end
	table.sort(all, function(a, b) return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z end)
	local list = {}
	for i = 1, math.min(maxN, #all) do list[i] = all[i] end
	bodyCache[m] = {at = os.clock(), max = maxN, list = list}
	return list
end
local function extentsOf(m)
	local ok, v = pcall(function() return m:GetExtentsSize() end)
	return ok and v or Vector3.new(6, 8, 10)
end
local function feetOf(m) -- the two foot points (segments FootL / FootR, else beside the root on the ground)
	local out = {}
	for _, n in ipairs({"FootL", "FootR"}) do
		local s = m:FindFirstChild(n)
		local p = s and (s:IsA("BasePart") and s or s:FindFirstChild("Root"))
		if p and p:IsA("BasePart") then out[#out + 1] = p.Position end
	end
	if #out == 0 then
		local r = hrpOf(m)
		if r then
			local g = feetY(m)
			for _, sx in ipairs({1, -1}) do out[#out + 1] = Vector3.new(r.Position.X, g, r.Position.Z) + r.CFrame.RightVector * sx * 1.2 end
		end
	end
	return out
end
local function highlightFx(t0, life, m, color, fillMax, fadeIn, fadeOut, untilFn)
	local f
	f = effect(t0, life, function(_, e)
		local untl = untilFn and untilFn() or (t0 + life)
		local left = untl - (t0 + e)
		local a = math.min(1, e / math.max(0.01, fadeIn)) * clamp01(left / math.max(0.01, fadeOut))
		f.h.FillTransparency = 1 - fillMax * a
		f.h.OutlineTransparency = 1 - 0.6 * a
		if untilFn then f.life = math.max(f.life, untl - t0 + 0.05) end
	end)
	local h = own(f, Instance.new("Highlight"), untilFn and 30 or 1)
	h.FillColor, h.OutlineColor = color, color
	h.FillTransparency, h.OutlineTransparency = 1, 1
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = m
	h.Parent = fxFolder
	f.h = h
	return f
end

-- ============================================================================================================== kit joints
-- (same code as DiloKitV2FX 1.0)
local function joint(box, rig)
	local g = box and box:FindFirstChild("KitGroup_" .. rig)
	local w = g and g:FindFirstChild("KitJoint_" .. rig)
	if w and w:IsA("Weld") then return w, w:GetAttribute("KitRestC0"), g end
	return nil
end
local function setJoint(w, rest, offset)
	if not (w and typeof(rest) == "CFrame") then return end
	local c0 = rest * offset
	if w.C0 ~= c0 then w.C0 = c0 end
end
-- a rig turned / moved in its own rest frame
local function localRig(box, rig, offset)
	local w, rest = joint(box, rig)
	if w then setJoint(w, rest, offset) end
end
local function scaleOf(box) return tonumber(box:GetAttribute("KitV2Scale")) or 1 end
local function baseColor(p) return typeof(p:GetAttribute("KitBaseColor")) == "Color3" and p:GetAttribute("KitBaseColor") or p.Color end
local function setColor(p, c) if p and p.Color ~= c then p.Color = c end end
local function setLTM(p, v) if p and p.LocalTransparencyModifier ~= v then p.LocalTransparencyModifier = v end end
local function cachedList(st, box, name, build)
	local c = st.lists[name]
	if c and c.box == box then return c.list end
	local list = build()
	st.lists[name] = {box = box, list = list}
	return list
end
-- the box's Neon pieces (optionally only / not those starting with a prefix)
local function neonList(st, box, name, only, skip)
	return cachedList(st, box, name, function()
		local out = {}
		for _, d in ipairs(box:GetChildren()) do
			if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
				local ok = true
				if only then ok = false for _, pre in ipairs(only) do if d.Name:sub(1, #pre) == pre then ok = true end end end
				if skip then for _, pre in ipairs(skip) do if d.Name:sub(1, #pre) == pre then ok = false end end end
				if ok then out[#out + 1] = d end
			end
		end
		return out
	end)
end
-- the pieces welded to a rig's KitGroup
local function rigPieces(st, box, rig)
	return cachedList(st, box, "rig_" .. rig, function()
		local g = box:FindFirstChild("KitGroup_" .. rig)
		local out = {}
		if g then
			for _, d in ipairs(box:GetChildren()) do
				if d:IsA("BasePart") then
					local wc = d:FindFirstChildOfClass("WeldConstraint")
					if wc and wc.Part0 == g then out[#out + 1] = d end
				end
			end
		end
		return out
	end)
end
local function glow(list, hot, u)
	for _, p in ipairs(list) do
		local b = baseColor(p)
		if u >= 0 then setColor(p, b:Lerp(hot, clamp01(u))) else setColor(p, b:Lerp(Color3.new(b.R * 0.45, b.G * 0.45, b.B * 0.45), clamp01(-u))) end
	end
end
local function resetBox(st, box)
	if not box then return end
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("Weld") and typeof(d:GetAttribute("KitRestC0")) == "CFrame" then d.C0 = d:GetAttribute("KitRestC0") end
		if d:IsA("BasePart") then
			if typeof(d:GetAttribute("KitBaseColor")) == "Color3" then d.Color = d:GetAttribute("KitBaseColor") end
			d.LocalTransparencyModifier = 0
			local bs = st.baseSize[d]
			if bs and d.Size ~= bs then d.Size = bs end
		end
		if d:IsA("PointLight") and d.Name == "DiloReworkLight" then d.Brightness = 0 end
	end
end
local function boxOf(st, key, partId)
	local b = st.boxes[key]
	if b and b.Parent then return b end
	local m = st.char:FindFirstChild("DPart_" .. partId)
	b = (m and m:FindFirstChild("KitV2_" .. key)) or st.char:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function hideOld(st, key, box)
	local model = box.Parent
	if not model or model == st.char then return end
	local list = st.hidden[key]
	if not list or list.model ~= model then
		list = {model = model}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("KitV2Hidden") == true and not d:IsDescendantOf(box) then list[#list + 1] = d end
		end
		st.hidden[key] = list
	end
	for _, p in ipairs(list) do setLTM(p, 1) end
end
local function rigLight(st, key, parent, color, range)
	local l = st.lights[key]
	if l and l.Parent == parent then return l end
	if l then l:Destroy() end
	l = Instance.new("PointLight")
	l.Name = "DiloReworkLight"
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, 0, false
	l.Parent = parent
	st.lights[key] = l
	return l
end
local function stamp(st, a) -- a time stamp that changed since the model was first seen
	local v = num(st.char, a)
	if v and v ~= st.base[a] then return v end
	return nil
end

-- ============================================================================================================== BARB NOVA
local NP = 16 -- the film's press frame
local function novaTimes(st)
	local char = st.char
	local at = stamp(st, "DiloNovaAt")
	if not at then return nil end
	local W = num(char, "DiloNovaWindup") or 0.42
	local G = num(char, "DiloNovaGap") or 0.4
	local r1 = stamp(st, "DiloNovaRing1At")
	if not r1 or r1 < at then r1 = at + W end
	local r2 = stamp(st, "DiloNovaRing2At")
	if not r2 or r2 < r1 then r2 = r1 + G end
	local cut = st.novaCut
	if cut and cut < at then cut = nil end
	return at, r1, r2, cut
end
local function novaSpin(f, fire, turns, sgn)
	if f <= NP then return 0 end
	local W = math.max(1, fire - NP)
	local full = 360 * turns
	if f <= fire then return sgn * full * ((f - NP) / W) ^ 2 end
	local w = 2 * full / W -- spins down after firing (tau 7 f), stretched to stop on a 30 deg step (the barbs' spacing)
	local extra = math.ceil((full + w * 7) / 30) * 30 - full
	return sgn * (full + extra * (1 - math.exp(-(f - fire) / (extra / w))))
end
local function barbSlide(f, k, fire, REL)
	if f < fire then return 0.28 * backEase(NP + 2, NP + 6, f, 1.2) + 0.04 * math.sin(f * 3.3 + k) * env(f, NP + 4, fire, 2), false end
	local r0 = REL + 2 + k % 4
	return -0.9 + 0.9 * sstep(r0, r0 + 6, f), f < r0
end
-- a barb rig's outward axis in its own frame (from its rest place on the deck)
local function barbAxis(st, box, rig)
	return cachedList(st, box, "ax_" .. rig, function()
		local _, rest = joint(box, rig)
		if typeof(rest) ~= "CFrame" then return {Vector3.zero} end
		local p = rest.Position
		local out = unitOr(Vector3.new(p.X, 0, p.Z), Vector3.zAxis)
		return {rest:VectorToObjectSpace(out)}
	end)[1]
end
local function novaStep(st, box, dt, t)
	local at, r1, r2, cut = novaTimes(st)
	local k = scaleOf(box)
	local f, R1, R2, REL = -1e9, 26, 36, 98
	if at and t - at < 7 then
		f = NP + (t - at) * FPS
		R1, R2 = NP + (r1 - at) * FPS, NP + (r2 - at) * FPS
		REL = R2 + 62
	end
	-- cut short: what has not fired eases back from where it was
	local f1, w1, f2, w2 = f, 1, f, 1
	local fired1, fired2 = true, true
	if cut and t >= cut then
		local fc = NP + (cut - at) * FPS
		local w = 1 - ease((t - cut) / 0.3)
		if cut < r1 then fired1, f1, w1 = false, fc, w end
		if cut < r2 then fired2, f2, w2 = false, fc, w end
	end
	-- a one-ring Nova (DiloNovaRings 1): the upper deck never fires, it eases back after ring 1's time + the gap
	if at and fired2 and (num(st.char, "DiloNovaRings") or 2) < 2 then
		fired2, f2, w2 = false, math.min(f, R2 - 0.01), 1 - ease((t - r2) / 0.3)
	end
	local lift = (0.75 * backEase(NP, NP + 6, f1, 1.4) * (1 - sstep(REL + 12, REL + 20, f1))
		- 0.16 * pulse(f1, R1, 1, 4) - 0.12 * pulse(f1, R2, 1, 4)) * w1
	localRig(box, "NA_Lift", CFrame.new(0, lift * k, 0))
	local a1 = fired1 and novaSpin(f, R1, 1, 1) or novaSpin(math.min(f1, R1), R1, 1, 1) * w1
	local a2 = fired2 and novaSpin(f, R2, 2, -1) or novaSpin(math.min(f2, R2), R2, 2, -1) * w2
	localRig(box, "NA_Deck1", CFrame.Angles(0, math.rad(a1 % 360), 0))
	localRig(box, "NA_Deck2", CFrame.Angles(0, math.rad(a2 % 360), 0))
	for d = 1, 2 do
		local fire = d == 1 and R1 or R2
		local fired = d == 1 and fired1 or fired2
		local fd, wd = d == 1 and f1 or f2, d == 1 and w1 or w2
		for kk = 0, 11 do
			local rig = "NA_D" .. d .. "Barb" .. kk
			local s, hidden
			if fired then s, hidden = barbSlide(f, kk, fire, REL)
			else s, hidden = barbSlide(math.min(fd, fire - 0.01), kk, fire, REL) s, hidden = s * wd, false end
			if f < -1e8 then s, hidden = 0, false end
			localRig(box, rig, CFrame.new(barbAxis(st, box, rig) * s * k))
			for _, p in ipairs(rigPieces(st, box, rig)) do setLTM(p, hidden and 1 or 0) end
		end
	end
	-- glow (the cool-down after ring 2 runs below base)
	local E = 2.5 + 3.5 * env(f1, NP, R2 + 2, 3) * (0.8 + 0.2 * math.sin(f1 * 2.1)) + 16 * pulse(f1, R1, 1, 4) * (fired1 and 1 or 0)
		+ 16 * pulse(f, R2, 1, 4) * (fired2 and 1 or 0) - 1.6 * env(f, R2 + 8, REL, 6) * (fired2 and 1 or 0) + 7 * pulse(f, REL + 6, 2, 6)
	glow(neonList(st, box, "naGlow", nil, {"NA_D1Tip", "NA_D2Tip"}), C.cyanHot, (E - 2.5) / 14 * w1)
	local Et = 2.0 * env(f1, NP, R2 + 2, 3) * w1 + 3 * pulse(f, REL + 6, 2, 6)
	glow(neonList(st, box, "naTip", {"NA_D1Tip", "NA_D2Tip"}), C.cyanHot, Et / 3)
	-- the lamp light (NA_Light: 300 before ring 1, 4000 at each ring)
	local lamp = box:FindFirstChild("NA_Lamp") or box:FindFirstChild("KitGroup_NA_Lift")
	if lamp then
		local l = rigLight(st, "nova", lamp, C.cyan, 26 * k)
		local e = 0
		if f > -1e8 then
			e = keyLerp(f, {{NP, 0}, {R1 - 1, 300}, {R1, fired1 and 4000 or 300}, {R1 + 5, 300}, {R2, fired2 and 4000 or 300}, {R2 + 6, 200}, {R2 + 20, 0}})
			if cut and t >= cut then e *= w1 end
		end
		l.Brightness = e / 400
		if script:GetAttribute("DiloReworkFXNovaLightCapEnabled") ~= false then -- v1.1: no green grass under the rings
			l.Brightness = math.min(l.Brightness, tonumber(script:GetAttribute("DiloReworkFXNovaLightMax")) or 1.5)
		end
	end
end

-- the deck's barb launch points + flat directions: the server's lines (DiloNovaDir, yaw i x 360/count + the ring's offset) from
-- the deck's centre at its barbs' radius (the kit's deck if it is worn, else where the Carousel sits on the back)
local function novaShots(st, deck, count, dir0, offsetDeg)
	local char = st.char
	local box = boxOf(st, "dnova", "dspine")
	local r = hrpOf(char)
	local s2 = s2Of(char)
	local shots = {}
	local c, rad
	local dg = box and box:FindFirstChild("KitGroup_NA_Deck" .. deck)
	if dg then
		local _, rest = joint(box, "NA_D" .. deck .. "Barb0")
		local k = scaleOf(box)
		rad = (typeof(rest) == "CFrame" and flat(rest.Position).Magnitude or (deck == 1 and 1.5 or 1.3) * k) + 0.95 * k
		c = dg.Position
	elseif r then
		c = r.CFrame * Vector3.new(0, (deck == 1 and 4.2 or 4.9) * s2, 1.25 * s2)
		rad = (deck == 1 and 2.45 or 2.25) * s2
	else
		return shots, nil
	end
	for i = 0, count - 1 do
		local d = CFrame.Angles(0, math.rad(offsetDeg + i * 360 / count), 0):VectorToWorldSpace(dir0)
		shots[#shots + 1] = {p0 = c + d * rad, dir = d}
	end
	return shots, c
end
-- one volley: barbs fly flat out to the range and stick, or into the targets that took hits
local function barbVolley(st, t0, ring, shots, center, gy, range, flight, hits, stickEnd, s2)
	local trailColor = ring == 1 and ColorSequence.new(C.white, C.cyan) or ColorSequence.new(C.cyanHot, C.frost)
	local sparkKey = ring == 1 and "sparkW" or "sparkC"
	-- assign the hits: n barbs per target, the nearest yaws
	local free = {}
	for i = 1, #shots do free[i] = true end
	for _, h in ipairs(hits) do
		local m = findModel(h.name)
		local r = hrpOf(m)
		if r then
			local td = unitOr(flat(r.Position - center), nil)
			if td then
				local order = {}
				for i, s in ipairs(shots) do if free[i] then order[#order + 1] = i end end
				table.sort(order, function(a, b) return shots[a].dir:Dot(td) > shots[b].dir:Dot(td) end)
				for j = 1, math.min(h.n or 1, 3, #order) do
					free[order[j]] = false
					shots[order[j]].hit = r
				end
			end
		end
	end
	local speed = range / math.max(0.05, flight)
	local f
	f = effect(t0, math.max(flight, stickEnd - t0) + 0.05, function(_, e)
		local parts, cfs = f.list, f.cfs
		local n = 0
		for _, b in ipairs(f.b) do
			local pos, dir, tr, gtr = nil, nil, 0, 0
			if b.hit then
				if not b.done then
					local tgt = b.hit.Parent and b.hit.Position or b.last
					local u = math.min(1, e / b.fl)
					local p1 = tgt or b.p0
					local c1 = b.p0 + b.dir * 3 * s2
					pos = b.p0 * (1 - u) ^ 2 + c1 * 2 * u * (1 - u) + p1 * u * u
					dir = unitOr(2 * (1 - u) * (c1 - b.p0) + 2 * u * (p1 - c1), b.dir)
					b.last = p1
					if u >= 1 then
						b.done = true
						flash(now(), pos, C.white, 2.6 * s2, 5, 2)
						emit(sparkKey, pos, Vector3.yAxis, 8, s2)
						b.trail.Enabled = false
					end
				end
				if b.done then tr, gtr = 1, 1 pos = b.last or b.p0 dir = b.dir end
			else
				local u = math.min(1, e / flight)
				local uu = u ^ 0.8
				if u < 1 then
					pos = b.p0 * (1 - uu) ^ 2 + b.c1 * 2 * uu * (1 - uu) + b.p1 * uu * uu
					dir = unitOr(2 * (1 - uu) * (b.c1 - b.p0) + 2 * uu * (b.p1 - b.c1), b.dir)
					b.lastDir = dir
				else
					if not b.stuck then
						b.stuck = true
						b.trail.Enabled = false
						emit("dust", Vector3.new(b.p1.X, b.p1.Y + 0.4, b.p1.Z), Vector3.new(b.dir.X, 1.2, b.dir.Z), 1, s2 * 0.6)
						emit(sparkKey, b.p1 + Vector3.new(0, 0.3, 0), b.dir + Vector3.new(0, 1.5, 0), 2, s2 * 0.8)
						local d = b.lastDir or b.dir
						d = Vector3.new(d.X, math.min(d.Y, -0.35), d.Z).Unit
						b.stickDir = d
					end
					dir = b.stickDir
					pos = b.p1 - dir * 0.25 * s2
					local left = stickEnd - (t0 + e)
					local fade = clamp01(1 - left / (8 / FPS))
					tr, gtr = fade, 0.15 + 0.85 * fade
				end
			end
			n += 1
			parts[n], cfs[n] = b.body, CFrame.lookAt(pos, pos + dir)
			n += 1
			parts[n], cfs[n] = b.glow, CFrame.new(pos - dir * 0.6 * s2)
			b.body.Transparency, b.glow.Transparency = tr, gtr
		end
		workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end)
	f.b, f.list, f.cfs = {}, {}, {}
	for _, s in ipairs(shots) do
		local body = own(f, newPart(Enum.PartType.Block, Vector3.new(0.3, 0.3, 1.7) * s2, CFrame.new(s.p0), C.steel, 1, Enum.Material.Metal))
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = body
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, 0.16 * s2, 0.5 * s2), Vector3.new(0, -0.16 * s2, 0.5 * s2)
		a0.Parent, a1.Parent = body, body
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Color = trailColor
		tr.LightEmission = 1
		tr.LightInfluence = 0
		tr.FaceCamera = true
		tr.Lifetime = 0.09
		tr.MinLength = 0
		tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.25)})
		tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		tr.Parent = body
		local gl = take(f, Enum.PartType.Ball, ring == 1 and C.white or C.cyan)
		gl.Size = Vector3.new(0.45, 0.45, 0.45) * s2
		local p1 = center + s.dir * range
		p1 = Vector3.new(p1.X, groundY(p1, gy) + 0.35 * s2, p1.Z)
		local b = {body = body, glow = gl, trail = tr, p0 = s.p0, dir = s.dir, p1 = p1, c1 = s.p0 + s.dir * 6 * s2 + Vector3.new(0, 0.6 * s2, 0)}
		if s.hit then
			b.hit = s.hit
			b.fl = math.max(0.03, (s.hit.Position - s.p0).Magnitude / speed)
		end
		f.b[#f.b + 1] = b
		emit("muzzle", s.p0, s.dir, 3, s2)
	end
end
-- a target thrown by a ring / the jolt: a white pop when the wave reaches it
local function popAt(t0, m, center, s2)
	local r = hrpOf(m)
	if not r then return end
	local away = unitOr(flat(r.Position - center), Vector3.xAxis)
	flash(t0, function() return r.Parent and r.Position - away * 2 * s2 or nil end, C.shock, 3 * s2, 5, 2)
	local f
	f = effect(t0, 0.05, function()
		if f.did then return end
		f.did = true
		if not r.Parent then return end
		emit("sparkS", r.Position - away * 2 * s2, away + Vector3.new(0, 0.7, 0), 8, s2)
		local g = groundUnder(m)
		if g then emit("dust", g + Vector3.new(0, 0.5, 0), away + Vector3.new(0, 0.6, 0), 4, s2 * 0.7) end
	end)
end
local function novaPress(st)
	local char = st.char
	local at = num(char, "DiloNovaAt")
	st.novaCut = nil
	if not (at and on("Nova") and fresh(at) and near(char)) then return end
	local r = hrpOf(char)
	if not r then return end
	local s2 = s2Of(char)
	local W = num(char, "DiloNovaWindup") or 0.42
	local KR = num(char, "DiloNovaKnockRadius") or 14
	local r1 = at + W
	-- the telegraph (nv_telegraph: 24 dashes, fades in over 4 f, shrinks 8% and turns -12 deg to the ring, then grows 6% a frame
	-- and is gone 3 f after it)
	local f0 = at + 1 / FPS
	local winF = math.max(1, (r1 - f0) * FPS)
	local tel
	tel = effect(f0, (r1 - f0) + 3 / FPS, function(_, e)
		local g = groundUnder(char)
		if not (g and r.Parent) then return end
		local fr = e * FPS
		local tt = math.min(1, fr / winF)
		local sc = fr <= winF and 1 + 0.08 * (1 - tt) or 1 + 0.06 * (fr - winF)
		local a
		if fr < winF then a = 0.75 * sstep(0, 4, fr) * (0.7 + 0.3 * math.sin(fr * 1.7)) else a = 0.75 * math.max(0, 1 - (fr - winF) / 3) end
		local cf = CFrame.new(g + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, math.rad(r.Orientation.Y - 12 * tt), 0)
		setBand(tel.band, cf, KR * sc, KR * sc, 0.45 * s2, 0.08, 1 - a, 0.55)
	end)
	tel.band = newBand(tel, 24, C.cyan)
	-- charge streaks sucked into the lower deck (nv_converge: 12, 5 f each, r 2.5 - 4.5)
	local function deckPos()
		local box = boxOf(st, "dnova", "dspine")
		local g = box and box:FindFirstChild("KitGroup_NA_Deck1")
		if g then return g.Position end
		return r.Parent and r.CFrame * Vector3.new(0, 4.2 * s2, 1.25 * s2) or nil
	end
	for i = 0, 11 do
		local d = unitOr(Vector3.new(rnd(-1, 1), rnd(-0.2, 1), rnd(-1, 1)), Vector3.yAxis)
		local rr = rnd(2.5, 4.5) * s2
		local fs = 1 + math.floor(math.max(0, winF - 4) * i / 12)
		local p0 = nil
		streakFx(at + fs / FPS, 5, function()
			local c = deckPos()
			if not c then return nil end
			p0 = p0 or c + d * rr
			return p0
		end, deckPos, C.cyan, 0.12 * s2, 1.1 * s2, 0.2 * s2, 0.9, 0.5)
	end
	note("nova", "press")
end
local function novaRing(st, ring)
	local char = st.char
	local rt = num(char, ring == 1 and "DiloNovaRing1At" or "DiloNovaRing2At")
	if not (rt and on("Nova") and fresh(rt) and near(char)) then return end
	local r = hrpOf(char)
	if not r then return end
	local s2 = s2Of(char)
	local count = math.max(1, math.floor(num(char, "DiloNovaCount") or 12))
	local range = num(char, "DiloNovaRange") or 44
	local KR = num(char, "DiloNovaKnockRadius") or 14
	local flight = num(char, "DiloNovaFlight") or 8 / FPS
	local dir0 = char:GetAttribute("DiloNovaDir")
	dir0 = typeof(dir0) == "Vector3" and unitOr(flat(dir0), nil) or unitOr(flat(r.CFrame.LookVector), -Vector3.zAxis)
	local g = groundUnder(char) or r.Position
	local gcf = CFrame.new(g + Vector3.new(0, 0.05, 0))
	local shots, top = novaShots(st, ring, count, dir0, ring == 1 and 0 or 180 / count)
	top = top or (r.Position + Vector3.new(0, 4 * s2, 0))
	local stickEnd
	if ring == 1 then
		-- RING 1: the kinetic ring (nv_ring1_fx)
		flash(rt, top, C.white, 2.6 * s2, 4, 6)
		ringFx(rt, 6 / FPS, {n = 24, color = C.white, cf = CFrame.new(top), r0 = 1.5 * s2, r1 = 16 * s2, w = 0.35 * s2, h = 0.08, a0 = 0.6})
		wallFx(rt, 7 / FPS, gcf, 2 * s2, KR + 1.5 * s2, 5 * s2, 1.5 * s2, C.white, 0.55)
		ringFx(rt, 8 / FPS, {n = 32, color = C.white, cf = gcf * CFrame.new(0, 0.06, 0), r0 = 2 * s2, r1 = KR + 1 * s2, w = 1.2 * s2, h = 0.08, a0 = 0.9, pw = 2.2, apow = 0.8})
		ringFx(rt, math.max(0.1, flight), {n = 48, color = C.white, cf = gcf * CFrame.new(0, 0.04, 0), r0 = 3 * s2, r1 = range, w = 0.45 * s2, h = 0.06, a0 = 0.8, pw = 1.6, apow = 0.8})
		effect(rt + 3 / FPS, 0.05, function(fx)
			if fx.did then return end
			fx.did = true
			for i = 0, 17 do -- nv_dust_ring at knock - 1
				local a = TAU * i / 18 + rnd(-0.1, 0.1)
				local d = Vector3.new(math.sin(a), 0, math.cos(a))
				local p = g + d * (KR - s2) * rnd(0.85, 1.05) + Vector3.new(0, 0.6 * s2, 0)
				emit("dust", p, d * 4 + Vector3.new(0, rnd(0.8, 2), 0), 1, s2 * rnd(0.8, 1.2))
			end
		end)
		chipsFx(rt + 1 / FPS, g, 12, {10 * s2, 18 * s2}, {8 * s2, 14 * s2}, s2, g.Y, 16)
		stickEnd = rt + (num(char, "DiloNovaGap") or 0.4) + 70 / FPS -- reload + 8 f (reload = ring 2 + 62 f)
		-- the knocked: a pop when the wall reaches them
		for _, h in ipairs(parseList(char:GetAttribute("DiloNovaKnocked"))) do
			local m = findModel(h.name)
			local mr = hrpOf(m)
			if mr then popAt(rt + clamp01((flat(mr.Position - g)).Magnitude / (KR + 1.5 * s2)) * 7 / FPS, m, g, s2Of(m)) end
		end
	else
		-- RING 2: the frost ring (nv_ring2_fx)
		flash(rt, top, C.cyan, 2.6 * s2, 4, 6)
		ringFx(rt, 6 / FPS, {n = 24, color = C.cyan, cf = CFrame.new(top), r0 = 1.5 * s2, r1 = 12 * s2, w = 0.4 * s2, h = 0.08, a0 = 0.9})
		ringFx(rt, math.max(0.1, flight), {n = 56, color = C.frost, cf = gcf * CFrame.new(0, 0.08, 0), r0 = 2 * s2, r1 = range, w = 1.3 * s2, h = 0.08, a0 = 0.95, pw = 1.6, hold = 10 / FPS})
		discFx(rt, flight + 10 / FPS, gcf, 2 * s2, range, C.frost, 0.12)
		local glints = {}
		for i = 1, 26 do
			local R = range - 2 * s2
			local rr = R * math.sqrt(rnd(0.05, 1))
			local a = rnd(0, TAU)
			local p = g + Vector3.new(math.sin(a) * rr, 0, math.cos(a) * rr)
			glints[i] = {t = (2 + math.floor(rr / R * 8) + math.random(0, 3)) / FPS, p = Vector3.new(p.X, groundY(p, g.Y) + 0.15, p.Z)}
		end
		effect(rt, 40 / FPS, function(_, e)
			for _, gl in ipairs(glints) do
				if not gl.did and e >= gl.t then
					gl.did = true
					emit("glint", gl.p, Vector3.yAxis, 1, s2 * rnd(0.8, 1.3))
				end
			end
		end)
		stickEnd = rt + 100 / FPS
		-- the reload puffs (ring 2 + 62 f): 4 vents round the turret
		local fv
		fv = effect(rt + 63 / FPS, 0.2, function(_, e)
			local box = boxOf(st, "dnova", "dspine")
			local base = box and box:FindFirstChild("KitGroup_NA_Lift")
			if not base or not r.Parent then return end
			for kk = 0, 3 do
				local key = "v" .. kk
				if not fv[key] and e >= kk / FPS then
					fv[key] = true
					local a = math.rad(45 + 90 * kk)
					local d = base.CFrame:VectorToWorldSpace(Vector3.new(math.sin(a), 0, math.cos(a)))
					emit("steam", base.Position + d * 1.1 * s2 + base.CFrame.UpVector * 0.7 * s2, d * 1.5 + Vector3.new(0, 2, 0), 2, s2)
				end
			end
		end)
	end
	barbVolley(st, rt, ring, shots, flat(top) + Vector3.new(0, g.Y, 0), g.Y, range, flight,
		parseList(char:GetAttribute(ring == 1 and "DiloNovaHits1" or "DiloNovaHits2")), stickEnd, s2)
	note("nova", "ring" .. ring)
end
-- the frost on a slowed target (nv_frost)
local function frostOn(ts)
	local m = ts.char
	local at = num(m, "DiloFrostAt")
	if not (at and on("Nova") and fresh(at) and near(m)) then return end
	local function untilT() return num(m, "DiloFrostUntil") or (at + 1.5) end
	if ts.frost and not ts.frost.done then ts.frost.life = math.max(ts.frost.life, untilT() - ts.frost.t0 + 0.05) return end
	local r = hrpOf(m)
	if not r then return end
	local ext = extentsOf(m)
	local s2 = s2Of(m)
	local R = math.clamp(math.max(ext.X, ext.Z) * 0.24, 1.6, 8)
	local f
	f = effect(at, math.max(0.3, untilT() - at + 0.05), function(_, e)
		if not r.Parent then f.life = 0 return end
		local u = untilT()
		f.life = math.max(f.life, u - at + 0.05)
		local fr = e * FPS
		local left = u - (at + e)
		local a = 0.9 * clamp01(left / 0.25)
		local g = Vector3.new(r.Position.X, feetY(m), r.Position.Z)
		local look = unitOr(flat(r.CFrame.LookVector), -Vector3.zAxis)
		local base = CFrame.lookAt(g, g + look)
		local sc = 1 + 0.6 * (1 - sstep(0, 5, fr))
		setBand(f.sh1, base * CFrame.new(0, 0.35 * s2, 0) * CFrame.Angles(0, math.rad(4 * fr), 0), R * sc, R * sc * 1.5, 0.26 * s2, 0.26 * s2, 1 - a, 1.06)
		setBand(f.sh2, base * CFrame.new(0, 0.6 * s2, 0) * CFrame.Angles(0, math.rad(-6.4 * fr), 0), R * 1.19 * sc, R * 1.19 * sc * 1.5, 0.14 * s2, 0.14 * s2, 1 - a * 0.9, 0.7)
		-- crystals: pop in over 3 f, hold, shrink over the last 4 f (0.17 s)
		local parts, cfs = {}, {}
		for i, c in ipairs(f.ice) do
			if c.on.Parent then
				local grow = sstep(i % 3, 3 + i % 3, fr) * clamp01(left / (4 / FPS))
				c.p.Size = c.size * math.max(0.02, grow)
				c.p.Transparency = grow > 0.02 and 0.25 or 1
				parts[#parts + 1], cfs[#cfs + 1] = c.p, c.on.CFrame * c.off
			end
		end
		if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
		f.mh.CFrame = CFrame.new(r.Position)
		f.me.Rate = left > 0.3 and 9 or 0
	end)
	f.sh1 = newBand(f, 28, C.frost)
	f.sh2 = newBand(f, 28, C.frost)
	f.ice = {}
	local body = bodyParts(m, 12)
	for i = 1, math.min(9, #body) do
		local bp = body[i]
		local sz = bp.Size
		local n = unitOr(Vector3.new(rnd(-1, 1), rnd(0.3, 1), rnd(-1, 1)), Vector3.yAxis)
		-- a diamond prism standing out of the surface along n (the film's ice spikes: 0.66 wide, 1.1 long x their scale)
		local off = CFrame.new(n.X * sz.X * 0.5, n.Y * sz.Y * 0.5, n.Z * sz.Z * 0.5) * CFrame.lookAt(Vector3.zero, n)
			* CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, math.rad(45), 0)
		local sc = rnd(0.45, 0.8) * s2
		local p = take(f, Enum.PartType.Block, C.ice)
		f.ice[#f.ice + 1] = {p = p, on = bp, off = off * CFrame.new(0, 0.45 * sc, 0), size = Vector3.new(0.6 * sc, 1.25 * sc, 0.6 * sc)}
	end
	f.mh, f.me = streamOn(f, {tex = "spark", c0 = C.mote, c1 = C.frost, s0 = 0.35, s1 = 0.1, t0 = 0, life = {0.45, 0.6}, speed = {0, 0.5},
		accel = Vector3.new(0, -9, 0), light = 1, shape = Enum.ParticleEmitterShape.Box}, s2, Vector3.new(ext.X * 0.6, ext.Y * 0.4, ext.Z * 0.6))
	highlightFx(at, 0.3, m, C.frost, 0.22, 0.1, 0.25, untilT)
	ts.frost = f
	note("nova", "frost")
end

-- ============================================================================================================== ANTIDOTE BLAST
local BP = 20 -- the film's press frame
local function blastBloom(f, J)
	local crack = 0.18 * backEase(BP + 1, BP + 4, f, 2.0)
	local grow = 0.55 * sstep(BP + 4, J - 1, f)
	local slam = 0.27 * backEase(J - 1, J + 2, f, 2.2)
	return (crack + grow + slam) * (1 - sstep(J + 48, J + 62, f))
end
local function blastTimes(st)
	local char = st.char
	local at = stamp(st, "DiloBlastAt")
	if not at then return nil end
	local jolt = stamp(st, "DiloBlastJoltAt")
	if not jolt or jolt < at then jolt = at + (num(char, "DiloBlastWindup") or 0.62) end
	return at, jolt
end
local function blastStep(st, box, dt, t)
	local at, jolt = blastTimes(st)
	local f, J = -1e9, 35
	if at and t - at < 7 then f = BP + (t - at) * FPS J = BP + (jolt - at) * FPS end
	local w = 4
	if f > -1e8 then w = 4 + 70 * sstep(BP, J, f) ^ 1.6 + 30 * pulse(f, J, 1, 10) - 60 * sstep(J + 12, J + 60, f) * sstep(BP, J, f) end
	st.rotA = ((st.rotA or 0) + math.max(4, w) * dt * FPS) % 360
	localRig(box, "DBA_Rotor", CFrame.Angles(0, math.rad(st.rotA), 0))
	for kk = 0, 3 do
		local b = f > -1e8 and blastBloom(f - (kk % 2) * 0.6, J) or 0
		localRig(box, "DBA_Petal" .. kk, CFrame.Angles(math.rad(-118 * b), 0, 0))
	end
	local lvl = 1
	if f > -1e8 then lvl = 1 - 0.85 * sstep(BP + 2, J, f) + 0.85 * sstep(J + 40, J + 90, f) end
	for _, p in ipairs(cachedList(st, box, "dbaFluid", function()
		local out = {}
		for _, d in ipairs(box:GetChildren()) do if d:IsA("BasePart") and d.Name:sub(1, 9) == "DBA_Fluid" then out[#out + 1] = d end end
		return out
	end)) do
		local bs = st.baseSize[p]
		if not bs then bs = p.Size st.baseSize[p] = bs end
		local sz = Vector3.new(bs.X * math.max(0.05, lvl), bs.Y, bs.Z) -- a Cylinder part's length is its X
		if (p.Size - sz).Magnitude > 1e-3 then p.Size = sz end
	end
	local E = 0
	if f > -1e8 then E = 9 * sstep(BP, J, f) * (0.8 + 0.2 * math.sin(f * 1.7)) + 22 * pulse(f, J, 1, 6) - 6 * sstep(J + 4, J + 20, f) * sstep(BP, J, f) end
	glow(neonList(st, box, "dbaGlow"), C.mintHot, E / 16)
	local rot = box:FindFirstChild("KitGroup_DBA_Rotor")
	if rot then
		local l = rigLight(st, "blast", rot, C.mint, 28 * scaleOf(box))
		l.Brightness = f > -1e8 and keyLerp(f, {{BP, 0}, {J - 1, 600}, {J, 4000}, {J + 8, 400}, {J + 30, 0}}) / 400 or 0
	end
end
local function ventPos(st)
	local char = st.char
	local box = boxOf(st, "dblast", "dpump")
	local rot = box and box:FindFirstChild("KitGroup_DBA_Rotor")
	if rot then return rot.Position + rot.CFrame.UpVector * 0.2 * scaleOf(box), rot.CFrame.UpVector end
	local t1 = char:FindFirstChild("Tail1")
	local root = t1 and t1:FindFirstChild("Root")
	if root and root:IsA("BasePart") then return root.Position + Vector3.new(0, 2 * s2Of(char), 0), Vector3.yAxis end
	local r = hrpOf(char)
	return r and r.Position + Vector3.new(0, 3 * s2Of(char), 0) or nil, Vector3.yAxis
end
-- a dino healed: mint flash + Highlight pulse, heal column, + motes, "+N"
local lastHeal = setmetatable({}, {__mode = "k"})
local function plusMote(t0, center, r, s2)
	local life = 26 / FPS
	local a = rnd(0, TAU)
	local rr = rnd(0.3, 1) * r
	local p0 = center + Vector3.new(math.sin(a) * rr, 1 * s2 + rnd(0, 2.5) * s2, math.cos(a) * rr)
	local rise = 7 * s2 * rnd(0.7, 1.2)
	local sz = 1.0 * s2 * rnd(0.75, 1.25)
	local yaw0 = rnd(0, 3)
	local f
	f = effect(t0, life, function(_, e)
		local t = e / life
		local sc = sz * (e < 3 / FPS and e * FPS / 3 or (t < 0.77 and 1 or 0.9 * (1 - (t - 0.77) / 0.23)))
		local cf = CFrame.new(p0 + Vector3.new(0, rise * t, 0)) * CFrame.Angles(0, yaw0 + 2.5 * t, 0)
		local tr = 0.8 * t
		f.a.Size = Vector3.new(sc, 0.3 * sc, 0.3 * sc)
		f.b.Size = Vector3.new(0.3 * sc, sc, 0.3 * sc)
		f.c.Size = Vector3.new(0.3 * sc, 0.3 * sc, sc)
		workspace:BulkMoveTo({f.a, f.b, f.c}, {cf, cf, cf}, Enum.BulkMoveMode.FireCFrameChanged)
		f.a.Transparency, f.b.Transparency, f.c.Transparency = tr, tr, tr
	end)
	f.a = take(f, Enum.PartType.Block, C.mint)
	f.b = take(f, Enum.PartType.Block, C.mint)
	f.c = take(f, Enum.PartType.Block, C.mint)
end
local function numberPop(t0, m, text, color)
	local r = hrpOf(m)
	if not r then return end
	local ext = extentsOf(m)
	local s2 = s2Of(m)
	local life = 1.5
	local f
	f = effect(t0, life, function(_, e)
		local t = e / life
		f.g.StudsOffsetWorldSpace = Vector3.new(0, ext.Y * 0.55 + 2.4 * s2 * (1 - (1 - t) ^ 2), 0)
		local pop = 0.6 + 0.4 * clamp01(e / 0.1) + 0.18 * pulse(e * FPS, 2, 1, 3)
		f.g.Size = UDim2.fromOffset(120 * pop, 48 * pop)
		local tr = t < 0.7 and 0 or (t - 0.7) / 0.3
		f.l.TextTransparency = tr
		f.l.TextStrokeTransparency = 0.25 + 0.75 * tr
	end)
	local g = own(f, Instance.new("BillboardGui"))
	g.Name = "DiloReworkNumber"
	g.AlwaysOnTop = true
	g.LightInfluence = 0
	g.MaxDistance = DRAW_DIST
	g.Size = UDim2.fromOffset(72, 29)
	g.Adornee = r
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextScaled = true
	l.TextColor3 = color
	l.TextStrokeColor3 = Color3.fromRGB(16, 42, 24)
	l.TextStrokeTransparency = 1
	l.TextTransparency = 1
	l.Text = text
	l.Parent = g
	g.Parent = fxFolder
	f.g, f.l = g, l
end
local function healFx(t0, m, hp)
	if not near(m) then return end
	local r = hrpOf(m)
	if not r then return end
	if lastHeal[m] and math.abs(lastHeal[m] - t0) < 0.5 then return end
	lastHeal[m] = t0
	local s2 = s2Of(m)
	local ext = extentsOf(m)
	local R = math.clamp(math.max(ext.X, ext.Z) * 0.3, 2.5, 5.5)
	local H = math.clamp(ext.Y * 1.3, 8, 18)
	flash(t0, function() return r.Parent and r.Position or nil end, C.mintW, 2.6 * s2, 6, 2)
	highlightFx(t0, 0.4, m, C.mint, 0.6, 1 / FPS, 0.35)
	-- heal column (heal_column: r x (0.8 -> 1.1), height 0.3 -> 1.2 x, 16 f)
	local col
	col = effect(t0 + 1 / FPS, 16 / FPS, function(_, e)
		if not r.Parent then return end
		local t = e / (16 / FPS)
		local g = Vector3.new(r.Position.X, feetY(m) + 0.1, r.Position.Z)
		local rr = R * (0.8 + 0.3 * t)
		local h = H * (0.3 + 0.9 * (1 - (1 - t) ^ 2))
		local a = 0.75 * (1 - t) ^ 1.1
		setBand(col.body, CFrame.new(g), rr, rr, 0.1, h, 1 - 0.4 * a)
		setBand(col.lip, CFrame.new(g), rr, rr, 0.25, 0.5, 1 - a)
	end)
	col.body = newBand(col, 24, C.mint)
	col.lip = newBand(col, 24, C.mintW)
	for _ = 1, 10 do
		plusMote(t0 + 1 / FPS + math.random(0, 8) / FPS, Vector3.new(r.Position.X, feetY(m), r.Position.Z), R * 0.8, s2)
	end
	if hp and hp > 0 then numberPop(t0 + 3 / FPS, m, "+" .. tostring(math.floor(hp + 0.5)), C.heal) end
end
local function blastPress(st)
	local char = st.char
	local at = num(char, "DiloBlastAt")
	if not (at and on("Blast") and fresh(at) and near(char)) then return end
	local r = hrpOf(char)
	if not r then return end
	local s2 = s2Of(char)
	local J = at + (num(char, "DiloBlastWindup") or 0.62)
	local KR = num(char, "DiloBlastKnockRadius") or 14
	local vent = function() return (ventPos(st)) end
	-- intake streaks: 2 per frame from press + 1 f to jolt - 2 f (5 f each, from 5 - 7.5 studs)
	local nF = math.floor((J - at) * FPS) - 3
	for fr = 1, nF do
		for _ = 1, 2 do
			local a = rnd(0, TAU)
			local el = rnd(-0.2, 0.9)
			local d = Vector3.new(math.cos(a) * math.cos(el), math.sin(el), math.sin(a) * math.cos(el))
			local rr = rnd(5, 7.5) * s2
			local p0 = nil
			streakFx(at + fr / FPS, 5, function()
				local v = vent()
				if not v then return nil end
				p0 = p0 or v + d * rr
				return p0
			end, vent, C.mint, 0.13 * s2, 0.8 * s2, 3.2 * s2, 0.15, 0.55)
		end
	end
	-- charge rings shrinking into the vent (3.2 -> 0.9, 6 f, at +3 / +7 / +11 f)
	for kk = 0, 2 do
		ringFx(at + (3 + 4 * kk) / FPS, 6 / FPS, {n = 24, color = C.mint, r0 = 3.2 * s2, r1 = 0.9 * s2, wRel = 0.1, h = 0.1, a0 = 0.8,
			cf = function()
				local v, up = ventPos(st)
				if not v then return nil end
				return CFrame.lookAt(v, v + up) * CFrame.Angles(-math.pi / 2, 0, 0)
			end})
	end
	-- the telegraph: a thin white ring at the knock radius, fading in to the jolt
	local winF = (J - at) * FPS - 2
	winF = math.max(1, winF)
	ringFx(at + 2 / FPS, J - at - 1 / FPS, {n = 48, color = C.shock, r0 = KR * 0.92, r1 = KR, pw = 1, w = 0.2 * s2, h = 0.06,
		cf = function() local g = groundUnder(char) return g and CFrame.new(g + Vector3.new(0, 0.12, 0)) or nil end,
		alphaFn = function(e) local fr = e * FPS return 0.55 * clamp01(fr / winF) * (0.7 + 0.3 * math.sin(fr * 1.3)) end})
	note("blast", "press")
end
local function smokeRing(t0, st, g, vh, Rmax, tube, a0, spin0, s2)
	local life = 22 / FPS
	local n = 20
	local f
	f = effect(t0, life, function(_, e)
		local t = math.min(1, e / life)
		local ez = 1 - (1 - t) ^ 3.2
		local R = 2 * s2 + (Rmax - 2 * s2) * ez
		local zc = vh + 3.5 * s2 * math.sin(math.pi * math.min(1, t * 1.6)) * (1 - t) - (vh - 2 * s2) * ez
		local d = math.max(0.3, 2 * tube * R * 1.3)
		local tr = 1 - 0.5 * a0 * (1 - t ^ 1.6)
		local u = unitCircle(n)
		local spin = t * 1.2 + spin0
		local cs, sn = math.cos(spin), math.sin(spin)
		for i = 1, n do
			local x, z = u[i][1] * R, u[i][2] * R
			local p = f.b[i]
			p.Size = Vector3.one * d
			p.Transparency = tr
			f.cfs[i] = CFrame.new(g + Vector3.new(x * cs - z * sn, zc, x * sn + z * cs))
		end
		workspace:BulkMoveTo(f.b, f.cfs, Enum.BulkMoveMode.FireCFrameChanged)
		-- soft edges: two mist puffs on the ring each frame
		local fr = math.floor(e * FPS)
		if fr ~= f.lastF and t < 0.85 then
			f.lastF = fr
			for _ = 1, 2 do
				local a = rnd(0, TAU)
				local out = Vector3.new(math.sin(a), 0, math.cos(a))
				emit("mist", g + out * R + Vector3.new(0, zc, 0), out + Vector3.new(0, -0.2, 0), 1, s2 * math.max(0.6, R / (12 * s2)))
			end
		end
	end)
	f.b, f.cfs = {}, {}
	for i = 1, n do f.b[i] = take(f, Enum.PartType.Ball, i % 2 == 0 and C.mint or C.mintW) end
end
local function blastJolt(st)
	local char = st.char
	local jt = num(char, "DiloBlastJoltAt")
	if not (jt and on("Blast") and fresh(jt) and near(char)) then return end
	local r = hrpOf(char)
	if not r then return end
	local s2 = s2Of(char)
	local RAD = num(char, "DiloBlastRadius") or 25
	local KR = num(char, "DiloBlastKnockRadius") or 14
	local v = ventPos(st) or r.Position
	local g = groundUnder(char) or r.Position
	local gcf = CFrame.new(g)
	local vh = v.Y - g.Y
	-- the jolt at the vent: flash + geyser column
	flash(jt, function() local p = ventPos(st) return p and p + Vector3.new(0, 0.8 * s2, 0) or nil end, C.mintW, 3.2 * s2, 5, 8)
	local gy
	gy = effect(jt, 13 / FPS, function(_, e)
		local t = math.min(1, e * FPS / 12)
		local base = (ventPos(st) or v) - Vector3.new(0, 0.3 * s2, 0)
		local rr = (0.6 + 0.9 * t) * s2
		local h = (3 + 16 * (1 - (1 - t) ^ 3)) * s2
		local a = 0.6 * (1 - t) ^ 1.2
		gy.o.Size = Vector3.new(h, 2 * rr, 2 * rr)
		gy.o.CFrame = CFrame.new(base + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		gy.o.Transparency = 1 - 0.75 * a
		gy.c.Size = Vector3.new(h * 0.92, rr * 0.8, rr * 0.8)
		gy.c.CFrame = gy.o.CFrame
		gy.c.Transparency = 1 - a
	end)
	gy.o = take(gy, Enum.PartType.Cylinder, C.mint)
	gy.c = take(gy, Enum.PartType.Cylinder, C.mintW)
	-- the antidote smoke rings (2), the rim ring, the heal ring + disc, mist billows
	local center = Vector3.new(r.Position.X, g.Y, r.Position.Z)
	smokeRing(jt, st, center, vh, RAD, 0.14, 0.85, 0, s2)
	smokeRing(jt + 2 / FPS, st, center, vh, RAD, 0.1, 0.6, 1, s2)
	ringFx(jt, 18 / FPS, {n = 40, color = C.mintW, cf = CFrame.new(center + Vector3.new(0, vh + 0.5 * s2, 0)), r0 = 1.5 * s2, r1 = RAD, wRel = 0.05, h = 0.1, a0 = 0.8})
	ringFx(jt + 1 / FPS, 12 / FPS, {n = 40, color = C.mint, cf = gcf * CFrame.new(0, 0.18, 0), r0 = 2 * s2, r1 = RAD, wRel = 0.1, h = 0.1, a0 = 0.9})
	discFx(jt + 1 / FPS, 16 / FPS, gcf * CFrame.new(0, 0.1, 0), 2 * s2, RAD, C.mint, 0.22)
	local billows = {}
	for kk = 0, 13 do
		local a = TAU * kk / 14 + rnd(-0.15, 0.15)
		local rr = rnd(5, 13)
		billows[#billows + 1] = {t = (2 + math.floor(rr / 4)) / FPS, a = a, rr = rr * s2, z = rnd(2.5, 6) * s2}
	end
	effect(jt, 6 / FPS, function(_, e)
		for _, b in ipairs(billows) do
			if not b.did and e >= b.t then
				b.did = true
				local out = Vector3.new(math.sin(b.a), 0, math.cos(b.a))
				emit("mist", center + out * b.rr + Vector3.new(0, b.z, 0), out * 5 + Vector3.new(0, -1.5, 0), 2, s2 * 1.4)
			end
		end
	end)
	-- the enemy side: a low white pressure wall, a shock ring, dust (14 studs)
	wallFx(jt, 6 / FPS, gcf, 2.5 * s2, KR, 3.2 * s2, 1.6 * s2, C.shock, 0.95)
	ringFx(jt, 6 / FPS, {n = 32, color = C.shock, cf = gcf * CFrame.new(0, 0.25, 0), r0 = 2.5 * s2, r1 = KR + 0.5 * s2, wRel = 0.24, h = 0.1, a0 = 0.95})
	local dust = {}
	for i = 0, 19 do
		local a = TAU * (i + rnd(-0.3, 0.3)) / 20
		local rr = rnd(0.75, 1)
		dust[#dust + 1] = {t = math.floor(6 * (1 - (1 - rr) ^ 0.6) * 0.6 + 0.5) / FPS, a = a, R = 3 * s2 + (KR - 3 * s2) * rr}
	end
	effect(jt, 6 / FPS, function(_, e)
		for _, d in ipairs(dust) do
			if not d.did and e >= d.t then
				d.did = true
				local out = Vector3.new(math.sin(d.a), 0, math.cos(d.a))
				emit("dust", g + out * d.R + Vector3.new(0, 0.4, 0), out * rnd(1.5, 3) + Vector3.new(0, 1.6, 0), 1, s2 * rnd(0.8, 1.2))
			end
		end
	end)
	emit("sparkM", v, Vector3.yAxis, 12, s2)
	-- vent steam as it spins down (+14 .. +38 f)
	for kk = 0, 4 do
		local fs
		fs = effect(jt + (14 + kk * 6) / FPS, 0.05, function()
			if fs.did then return end
			fs.did = true
			local p = ventPos(st)
			local rr = hrpOf(char)
			if p and rr then emit("steam", p + Vector3.new(0, 0.6 * s2, 0), rr.CFrame.LookVector * 0.8 + Vector3.new(0, 3, 0), 2, s2) end
		end)
	end
	-- the healed (the Dilo first) and the thrown
	local healed = parseList(char:GetAttribute("DiloBlastHealed"))
	if healed[1] then healFx(jt + 1 / FPS, char, healed[1].n) end
	for i = 2, #healed do
		local m = findModel(healed[i].name)
		local mr = hrpOf(m)
		if m and mr and m ~= char then
			local d = flat(mr.Position - r.Position).Magnitude
			healFx(jt + 1 / FPS + 0.375 * clamp01(d / 24), m, healed[i].n)
		end
	end
	for _, h in ipairs(parseList(char:GetAttribute("DiloBlastHits"))) do
		local m = findModel(h.name)
		local mr = hrpOf(m)
		if mr then popAt(jt + clamp01(flat(mr.Position - g).Magnitude / KR) * 6 / FPS, m, g, s2Of(m)) end
	end
	note("blast", "jolt")
end
-- a squadmate's own stamp (DiloBlastHealHp, DiloBlastHealAt last): timed by the nearest Dilo that just jolted
local function blastHealAt(ts)
	local m = ts.char
	local at = num(m, "DiloBlastHealAt")
	if not (at and on("Blast") and fresh(at)) then return end
	local r = hrpOf(m)
	if not r then return end
	-- (the server writes this before the Dilo's DiloBlastJoltAt, so the jolt is found from the press: DiloBlastAt + windup)
	local delay, best = 0, 1e9
	for c in pairs(chars) do
		local ba = num(c, "DiloBlastAt")
		local cr = hrpOf(c)
		if c ~= m and ba and cr and math.abs(ba + (num(c, "DiloBlastWindup") or 0.62) - at) < 0.6 then
			local d = flat(cr.Position - r.Position).Magnitude
			if d < best then best = d delay = 0.375 * clamp01(d / 24) end
		end
	end
	healFx(at + 1 / FPS + delay, m, num(m, "DiloBlastHealHp"))
	note("blast", "heal")
end

-- ============================================================================================================== VENOM WAKE
local GIMK = {{-21, 0}, {-2, 0}, {0, -6}, {1, 14}, {5, 12}, {6, -10}, {8, -16}, {12, 4}, {18, -2}, {24, 0}, {128, 0}}
local PETK = {{-21, 0}, {-3, 0}, {-1, -6}, {0, 30}, {2, 24}, {5, 26}, {6, 78}, {9, 80}, {13, 18}, {18, -3}, {24, 0}, {128, 0}}
local function wThrust(ff) return sstep(-1, 0, ff) * (1 - sstep(5, 6, ff)) end
local function wReverse(ff) return sstep(5, 6, ff) * (1 - sstep(10, 16, ff)) end
local function wPrime(ff) return env(ff, -3, 7, 2) end
-- the film frame (L = 0) of a dash at server time t: film -1..6 fitted to the dash's time, then 24 fps
local function wakeFF(st, t)
	local t0, T = st.wakeT0, st.wakeT or 0.25
	if not t0 then return nil end
	local u = t - t0
	if u > 6 or u < -1 then return nil end
	if u < 0 then return -1 + u * FPS end
	if u < T then return -1 + 7 * u / T end
	return 6 + (u - T) * FPS
end
local function wakeU(st, ff) -- inverse: seconds after the dash start of film frame ff
	local T = st.wakeT or 0.25
	if ff <= 6 then return math.max(0, (ff + 1) / 7 * T) end
	return T + (ff - 6) / FPS
end
local function nozzles(st, box)
	local char = st.char
	local r = hrpOf(char)
	if not r then return {} end
	local s2 = s2Of(char)
	local out = {}
	for _, sd in ipairs({"L", "R"}) do
		local th = box and box:FindFirstChild("WA_Throat" .. sd)
		local cw = box and box:FindFirstChild("WA_Cowl" .. sd)
		local p, back
		if th and cw then
			back = unitOr(th.Position - cw.Position, -r.CFrame.LookVector)
			p = th.Position + back * 0.1 * s2
		else
			local sx = sd == "L" and 1 or -1
			p = r.CFrame * Vector3.new(sx * 2.78 * s2, 2.05 * s2, 3.34 * s2)
			back = -r.CFrame.LookVector
		end
		local rv = r.CFrame.RightVector
		out[#out + 1] = {p = p, back = back, out = rv * ((p - r.Position):Dot(rv) >= 0 and 1 or -1), sd = sd}
	end
	return out
end
-- the plume kit: per Dilo, built once and reused (2 flame cones + 3 shock diamonds + fire per nozzle, a light)
local function plumeKit(st)
	local pk = st.plume
	if pk and pk.ok then return pk end
	if pk then for _, p in ipairs(pk.all) do p:Destroy() end end
	pk = {ok = true, all = {}, noz = {}}
	for i = 1, 2 do
		local n = {}
		local function mk(color, tr)
			local p = newPart(Enum.PartType.Block, Vector3.one, FAR, color, 1)
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
			pk.all[#pk.all + 1] = p
			return p, tr
		end
		n.outer = mk(C.flame)
		n.core = mk(C.flameCore)
		n.dia = {}
		for j = 1, 3 do
			local d = newPart(Enum.PartType.Cylinder, Vector3.one, FAR, C.flameCore, 1)
			pk.all[#pk.all + 1] = d
			n.dia[j] = d
		end
		local h = newPart(Enum.PartType.Block, Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic)
		pk.all[#pk.all + 1] = h
		n.h = h
		n.pe = emitterOn(h, {tex = "fire", c0 = C.flameCore, c1 = C.flame, s0 = 2, s1 = 0.4, t0 = 0.1, life = {0.15, 0.25}, speed = {30, 45}, spread = 7, light = 1})
		n.pe.Rate = 0
		n.pe.Enabled = true
		pk.noz[i] = n
	end
	local lh = newPart(Enum.PartType.Block, Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic)
	pk.all[#pk.all + 1] = lh
	pk.lh = lh
	pk.light = Instance.new("PointLight")
	pk.light.Color, pk.light.Brightness, pk.light.Shadows = C.lime, 0, false
	pk.light.Parent = lh
	st.plume = pk
	return pk
end
local function plumeStep(st, box, ff, s2)
	local pk = st.plume
	if not ff then
		if pk and pk.shown then
			pk.shown = false
			for _, n in ipairs(pk.noz) do
				n.outer.Transparency, n.core.Transparency = 1, 1
				for _, d in ipairs(n.dia) do d.Transparency = 1 end
				n.pe.Rate = 0
			end
			pk.light.Brightness = 0
		end
		return
	end
	pk = plumeKit(st)
	pk.shown = true
	local th, rv = wThrust(ff), wReverse(ff)
	local parts, cfs = {}, {}
	for i, z in ipairs(nozzles(st, box)) do
		local n = pk.noz[i]
		if not n then break end
		-- flame cones: 7.5 / 4.2 long along the exhaust while thrusting (x1.4 long, x1.5 wide on the first frame), out and
		-- forward as reverse thrust (3.2 long) at the brake
		local d, Lg, W, show = z.back, 0, 0, false
		if th > 0.01 then
			local boost = (ff >= 0 and ff < 1) and 1 or 0
			Lg = 7.5 * th * (1 + 0.12 * math.sin(ff * 2.3)) * (1 + 0.4 * boost)
			W = 1.05 * (0.9 + 0.1 * th) * (1 + 0.5 * boost)
			show = true
		elseif rv > 0.01 then
			d = unitOr(-z.back * 0.6 + z.out * 0.8 + Vector3.new(0, 0.25, 0), z.back)
			Lg, W, show = 3.2 * rv, 0.8 * rv, true
		end
		Lg, W = Lg * s2, W * s2
		if show and Lg > 0.05 then
			local base = CFrame.lookAt(z.p, z.p + d)
			n.outer.Size = Vector3.new(W * 1.15, W * 1.15, Lg)
			n.outer.Transparency = 0.35
			parts[#parts + 1], cfs[#cfs + 1] = n.outer, base * CFrame.new(0, 0, -Lg * 0.42)
			local L2 = Lg * 0.56 * (th > 0.01 and (1 + 0.12 * math.sin(ff * 2.3 + 1)) or 1)
			n.core.Size = Vector3.new(W * 0.62, W * 0.62, L2)
			n.core.Transparency = 0.05
			parts[#parts + 1], cfs[#cfs + 1] = n.core, base * CFrame.new(0, 0, -L2 * 0.42)
			n.h.CFrame = base
			n.pe.Rate = th > 0.01 and 140 or 60
			n.pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2 * s2 * math.max(th, rv)), NumberSequenceKeypoint.new(1, 0.4 * s2)})
		else
			n.outer.Transparency, n.core.Transparency = 1, 1
			n.pe.Rate = 0
		end
		-- shock diamonds along the exhaust, flickering every frame
		for j, dd in ipairs(n.dia) do
			local s_ = 0.45 * th * (1 - 0.2 * (j - 1)) * (0.8 + 0.4 * ((math.floor(ff) + j) % 2))
			if s_ > 0.02 then
				dd.Size = Vector3.new(0.18 * s2, 2 * s_ * s2 * 1.4, 2 * s_ * s2 * 1.4)
				dd.Transparency = 0.15
				local pp = z.p + z.back * (1.4 + 1.6 * (j - 1)) * s2
				parts[#parts + 1], cfs[#cfs + 1] = dd, CFrame.lookAt(pp, pp + z.back) * CFrame.Angles(0, math.pi / 2, 0)
			else
				dd.Transparency = 1
			end
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
	-- the plume light: 9000 at the burst, 5000 at +5, 1500 at +7, out at +10
	local r = hrpOf(st.char)
	if r then
		pk.lh.CFrame = CFrame.new(r.Position - r.CFrame.LookVector * 4 * s2 - Vector3.new(0, 2 * s2, 0))
		pk.light.Range = 30 * s2
		pk.light.Brightness = keyLerp(ff, {{-1, 0}, {0, 9000}, {5, 5000}, {7, 1500}, {10, 0}}) / 900
	end
end
local function wakeStep(st, box, dt, t)
	local ff = wakeFF(st, t)
	local warp = 1
	if ff and ff > -1 and ff < 6 then warp = 7 / math.max(0.05, (st.wakeT or 0.25) * FPS) end
	local rate = 9
	if ff then rate = 9 + 70 * wPrime(ff) + 30 * wReverse(ff) + 20 * (1 - sstep(10, 40, ff)) * sstep(0, 1, ff) end
	st.fanA = ((st.fanA or 0) + rate * dt * FPS * warp) % 360
	local gim = ff and spl(ff, GIMK) or 0
	for _, sd in ipairs({"L", "R"}) do
		localRig(box, "WA_Fan" .. sd, CFrame.Angles(0, 0, -math.rad(st.fanA))) -- the film's local Y spin = Roblox local -Z
		localRig(box, "WA_Gimbal" .. sd, CFrame.Angles(math.rad(gim), 0, 0))
		for kk = 0, 5 do
			local a = ff and (spl(ff, PETK) + 2 * math.sin(ff * 1.7 + kk) * wThrust(ff)) or 0
			localRig(box, "WA_Petal" .. sd .. kk, CFrame.Angles(math.rad(a), 0, 0))
		end
	end
	local E = 0
	if ff then E = 5 * env(ff, -3, 1, 2) + 16 * wThrust(ff) + 8 * wReverse(ff) + 3 * sstep(8, 30, ff) * (1 - sstep(30, 60, ff)) end
	glow(neonList(st, box, "waGlow"), C.limeHot, E / 16)
end
-- speed lines while it dashes (speed_lines: 4 per film frame, 10 studs, 6 f each)
local function speedLines(st, t0, s2)
	local f
	local made = 0
	f = effect(t0, 2, function(_, e, _dt)
		local char = st.char
		local r = hrpOf(char)
		local T = st.wakeT or 0.25
		f.life = T + 0.4
		if r and e < T then
			local want = math.floor(e / (T / 7) * 4) + 4
			local dir = st.wakeDir or unitOr(flat(r.CFrame.LookVector), -Vector3.zAxis)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local gy = feetY(char)
			while made < want and made < 40 do
				made += 1
				local p = take(f, Enum.PartType.Block, C.white)
				local sg = math.random() < 0.5 and -1 or 1
				local pos = Vector3.new(r.Position.X, gy, r.Position.Z) + side * sg * rnd(2.5, 7) * s2 + dir * rnd(-3, 5) * s2 + Vector3.new(0, rnd(2, 14) * s2, 0)
				f.lines[#f.lines + 1] = {p = p, b = e, cf = CFrame.lookAt(pos, pos + dir)}
			end
		end
		for _, l in ipairs(f.lines) do
			local a = (e - l.b) * FPS
			if a < 6 then
				local u = a / 5
				l.p.Size = Vector3.new(0.1 * s2 * (1 - 0.4 * u), 0.1 * s2 * (1 - 0.4 * u), 10 * s2 * (1 + 0.4 * u))
				l.p.CFrame = l.cf
				l.p.Transparency = 1 - 0.55 * math.max(0, 1 - u)
			else
				l.p.Transparency = 1
			end
		end
	end)
	f.lines = {}
end
-- lime afterimages of the body (ghost_mesh): the biggest body parts as Neon copies, 0.7 -> 1 over 7 f
local function afterimage(st, t0)
	local f
	f = effect(t0, 10 / FPS, function(_, e)
		if not f.made then
			f.made = true
			for _, bp in ipairs(bodyParts(st.char, 36)) do
				if bp:IsA("Part") and bp.LocalTransparencyModifier < 1 then
					local p = newPart(bp.Shape, bp.Size, bp.CFrame, C.lime, 0.7)
					own(f, p)
				end
			end
		end
		local tr = 0.7 + 0.3 * clamp01(e * FPS / 7)
		for _, p in ipairs(f.parts) do p.Transparency = tr end
	end)
end
-- ignition: everything that does not need the dash's end point
local function wakeIgnite(st, t0)
	local char = st.char
	local s2 = s2Of(char)
	local box = boxOf(st, "dwake", "djets")
	for _, z in ipairs(nozzles(st, box)) do
		local sd = z.sd
		local function nozFn()
			for _, zz in ipairs(nozzles(st, boxOf(st, "dwake", "djets"))) do if zz.sd == sd then return zz.p end end
			return nil
		end
		emit("sparkL", z.p, z.back * 6 + Vector3.new(0, 2.5, 0), 5, s2)
		flash(t0 + wakeU(st, 0), nozFn, C.lime, 1.5 * s2, 4, 4)
		flash(t0 + wakeU(st, 6), nozFn, C.lime, 1.4 * s2, 4, 3)
		for kk = 0, 6 do -- the hot nozzles smoke after the stop
			local fs
			fs = effect(t0 + wakeU(st, 10 + kk * 5), 0.05, function()
				if fs.did then return end
				fs.did = true
				local p = nozFn()
				if p then emit("smoke", p, Vector3.new(rnd(-0.6, 0.6), 2.5, rnd(-0.6, 0.6)), 1, s2 * 0.8) end
			end)
		end
	end
	speedLines(st, t0 + wakeU(st, 0), s2)
	for _, gf in ipairs({2, 4}) do afterimage(st, t0 + wakeU(st, gf)) end
	note("wake", "ignite")
end
-- the scorched, burning trail (5 s): strip + rims + patches + tongues + fire / embers / fumes + bubbles + the puff line
local function wakeTrail(st, t0, from, to, s2)
	local char = st.char
	local d = flat(to - from)
	local len = d.Magnitude
	if len < 2 then return end
	local dir = d.Unit
	local W = 4 * s2
	local hgt = (function() local r = hrpOf(char) return r and (r.Position.Y - feetY(char)) or 8 * s2 end)()
	local nSeg = math.clamp(math.ceil(len / 6), 1, 16)
	local knots = {}
	for i = 0, nSeg do
		local p = from:Lerp(to, i / nSeg)
		knots[i] = Vector3.new(p.X, groundY(p, p.Y - hgt) + 0.06, p.Z)
	end
	local function at(u) -- ground point at distance u along the trail
		local x = math.clamp(u / len, 0, 1) * nSeg
		local i = math.min(nSeg - 1, math.floor(x))
		return knots[i]:Lerp(knots[i + 1], x - i)
	end
	local function untilT() return st.wakeUntil or (t0 + (st.wakeT or 0.25) + 5) end
	local f
	f = effect(t0, 7, function(_, e)
		local tNow = t0 + e
		local U = untilT()
		f.life = math.max(0.5, U - t0 + 1.2)
		local T = st.wakeT or 0.25
		local ur = e < T and len * (1 - (1 - e / T) ^ 1.6) or len
		local fade = 1 - sstep(U - 10 / FPS, U, tNow)
		local flick = 0.85 + 0.15 * math.sin(e * FPS * 0.5)
		local aBase = flick * fade
		-- strip, rims, patches
		for i, s in ipairs(f.seg) do
			local vis = ur >= s.u0 and fade > 0
			s.base.Transparency = vis and 1 - 0.92 * aBase or 1
			for j, rim in ipairs(s.rims) do
				rim.Transparency = vis and 1 - fade * (0.55 + 0.35 * math.noise(e * 3, i * 0.7, j)) or 1
			end
			for j, pt in ipairs(s.patches) do
				pt.Transparency = vis and 1 - fade * math.clamp(0.25 + 0.6 * math.noise(e * 0.9, i * 1.3 + j * 0.37, 7.1) + 0.3, 0, 0.85) or 1
			end
		end
		for j, cap in ipairs(f.caps) do cap.Transparency = (j == 1 or ur >= len - 0.5) and fade > 0 and 1 - 0.95 * fade or 1 end
		-- the hot front while it is laid, gone 8 f after
		local fa = e < T and 0.75 or 0.75 * (1 - clamp01((e - T) * FPS / 8))
		if fa > 0.01 then
			local p = at(math.max(0, ur - 1.25 * s2))
			f.front.Size = Vector3.new(W * 0.92, 0.18, 2.5 * s2)
			f.front.CFrame = CFrame.lookAt(p + Vector3.new(0, 0.1, 0), p + Vector3.new(0, 0.1, 0) + dir)
			f.front.Transparency = 1 - fa
		else
			f.front.Transparency = 1
		end
		-- flame tongues: born as the trail passes them, flicker, gutter over the last 14 f
		local parts, cfs = {}, {}
		local age = 1 - sstep(U - 14 / FPS, U, tNow)
		local fr = e * FPS
		for _, tg in ipairs(f.tongues) do
			if ur >= tg.u and age > 0.01 then
				if not tg.b then tg.b = fr end
				local boost = 1.8 - 0.8 * sstep(tg.b, tg.b + 10, fr)
				local h = tg.h0 * boost * age * (0.65 + 0.35 * math.sin(fr * tg.sp + tg.ph) + 0.15 * math.sin(fr * 2.7 * tg.sp + tg.ph))
				h = math.max(0.05, h) * s2
				local wd = (0.75 * age + 0.05) * s2
				tg.p.Size = Vector3.new(wd, h, wd)
				tg.p.Transparency = 0.1
				parts[#parts + 1], cfs[#cfs + 1] = tg.p, tg.cf * CFrame.new(0, h * 0.32, 0)
			else
				tg.p.Transparency = 1
			end
		end
		if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
		-- fire licks, embers, fumes on each revealed segment (rates by its length)
		local live = tNow < U - 10 / FPS
		for _, s in ipairs(f.seg) do
			local onSeg = live and ur >= s.u0
			s.fire.Rate = onSeg and 26 * s.L / (6 * s2) or 0
			s.ember.Rate = onSeg and 3 * s.L / (6 * s2) or 0
			s.fume.Rate = onSeg and 2.4 * s.L / (6 * s2) or 0
		end
		-- venom bubbles: swell 7 - 14 f and pop (droplets)
		if live and e > T and tNow - (f.lastBub or 0) > 0.22 then
			f.lastBub = tNow
			local u = rnd(1, len - 1)
			local p = at(u) + Vector3.new(-dir.Z, 0, dir.X) * rnd(-1.6, 1.6) * s2
			local lifeB = math.random(7, 14) / FPS
			local rB = rnd(0.25, 0.55) * s2
			local bub
			bub = effect(tNow, lifeB, function(_, eb)
				local tb = eb / lifeB
				local sz = rB * (0.25 + 0.75 * math.sin(tb * math.pi * 0.5)) * 2
				bub.p.Size = Vector3.new(sz, sz * 0.8, sz)
				bub.p.CFrame = CFrame.new(p + Vector3.new(0, sz * 0.25, 0))
				bub.p.Transparency = 0.1
			end, function()
				emit("drop", p + Vector3.new(0, rB * 0.6, 0), Vector3.yAxis, 2, s2)
			end)
			bub.p = take(bub, Enum.PartType.Ball, C.venom)
		end
		-- the last gasp: a puff line along it (8 puffs, from 8 f before the end)
		if not f.puffed and tNow >= U - 8 / FPS then
			f.puffed = true
			for kk = 0, 7 do
				local fp
				fp = effect(tNow + (kk % 3) / FPS, 0.05, function()
					if fp.did then return end
					fp.did = true
					emit("fume", at((kk + 0.5) / 8 * len) + Vector3.new(0, 0.6 * s2, 0), Vector3.yAxis, 2, s2 * 1.1)
				end)
			end
		end
	end)
	-- build
	f.seg = {}
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local ember = {tex = "spark", c0 = C.ember, c1 = C.lime, s0 = 0.35, s1 = 0.1, t0 = 0, life = {0.5, 0.6}, speed = {5, 9}, spread = 15, light = 1, streak = 1.5,
		shape = Enum.ParticleEmitterShape.Box}
	local fire = {tex = "fire", c0 = C.flameCore, c1 = C.flame, s0 = 1.1, s1 = 0.3, t0 = 0.2, life = {0.3, 0.45}, speed = {3, 6}, spread = 10, light = 1,
		shape = Enum.ParticleEmitterShape.Box}
	local fume = {tex = "smoke", c0 = C.fume, s0 = 1, s1 = 4.2, t0 = 0.55, life = {1.2, 1.45}, speed = {1, 2}, spread = 25, drag = 0.5, rot = 25,
		shape = Enum.ParticleEmitterShape.Box}
	for i = 1, nSeg do
		local a, b = knots[i - 1], knots[i]
		local L = (b - a).Magnitude
		local cf = CFrame.lookAt((a + b) / 2, b)
		local s = {u0 = (i - 1) / nSeg * len, L = L}
		s.base = take(f, Enum.PartType.Block, C.trail, Enum.Material.SmoothPlastic)
		s.base.Size = Vector3.new(W, 0.1, L + 0.08)
		s.base.CFrame = cf
		s.rims = {}
		for j, sx in ipairs({1, -1}) do
			local rim = take(f, Enum.PartType.Block, C.rim)
			rim.Size = Vector3.new(0.3 * s2, 0.14, L + 0.08)
			rim.CFrame = cf * CFrame.new(sx * (W / 2 - 0.15 * s2), 0.03, 0)
			s.rims[j] = rim
		end
		s.patches = {}
		for j = 1, 3 do
			local pt = take(f, Enum.PartType.Cylinder, C.rim)
			local dia = rnd(0.8, 1.9) * s2
			pt.Size = Vector3.new(0.05, dia, dia * rnd(1, 1.8))
			pt.CFrame = cf * CFrame.new(rnd(-1, 1) * (W / 2 - dia / 2 - 0.3 * s2), 0.06, rnd(-0.45, 0.45) * L) * CFrame.Angles(0, 0, math.pi / 2)
			s.patches[j] = pt
		end
		local h
		h, s.fire = streamOn(f, fire, s2, Vector3.new(W - 0.8 * s2, 0.3, L), 60)
		h.CFrame = cf * CFrame.new(0, 0.2, 0) * CFrame.Angles(math.pi / 2, 0, 0) -- the emitters' Front = up
		s.ember = emitterOn(h, ember)
		setScale(s.ember, ember, s2)
		s.ember.Rate = 0
		s.ember.Enabled = true
		s.fume = emitterOn(h, fume)
		setScale(s.fume, fume, s2)
		s.fume.Rate = 0
		s.fume.Enabled = true
		h.Size = Vector3.new(W - 0.8 * s2, L, 0.3) -- rotated: the box's Y runs along the trail, Z is up
		f.seg[i] = s
	end
	f.caps = {}
	for j, p in ipairs({knots[0], knots[nSeg]}) do
		local cap = take(f, Enum.PartType.Cylinder, C.trail, Enum.Material.SmoothPlastic)
		cap.Size = Vector3.new(0.1, W, W)
		cap.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
		f.caps[j] = cap
	end
	f.front = take(f, Enum.PartType.Block, C.flameCore)
	f.tongues = {}
	local nT = math.clamp(math.floor(len / 1.5), 4, 44)
	for i = 1, nT do
		local u = math.clamp((i - 0.5) / nT * len + rnd(-0.8, 0.8), 0.3, len - 0.3)
		local p = at(u) + side * rnd(-1.6, 1.6) * s2
		local tg = {u = u, h0 = rnd(1.4, 3.0), ph = rnd(0, TAU), sp = rnd(0.7, 1.3),
			cf = CFrame.new(p) * CFrame.Angles(0, rnd(0, TAU), 0) * CFrame.Angles(math.rad(rnd(-12, 12)), 0, 0)}
		tg.p = own(f, newPart(Enum.PartType.Block, Vector3.one, FAR, i % 3 == 0 and C.flameCore or C.flame, 1), 60)
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = tg.p
		f.tongues[i] = tg
	end
	st.wakeTrailFx = f
	note("wake", "trail")
end
-- the dash's end beats: blast ring + dust + grit at the start, skid marks + dust + a landing ring at the stop
local function wakePath(st, t0, from, to)
	local char = st.char
	local s2 = s2Of(char)
	local d = flat(to - from)
	if d.Magnitude < 1 then return end
	local dir = d.Unit
	local perp = Vector3.new(-dir.Z, 0, dir.X)
	local hgt = (function() local r = hrpOf(char) return r and (r.Position.Y - feetY(char)) or 8 * s2 end)()
	local S = Vector3.new(from.X, groundY(from, from.Y - hgt), from.Z)
	local E = Vector3.new(to.X, groundY(to, to.Y - hgt), to.Z)
	local tb = t0 + wakeU(st, 0)
	ringFx(tb, 12 / FPS, {n = 40, color = C.lime, cf = CFrame.new(S + Vector3.new(0, 0.25, 0)), r0 = 1.5 * s2, r1 = 12 * s2, wRel = 0.44, h = 0.1, a0 = 0.95})
	discFx(tb, 6 / FPS, CFrame.new(S + Vector3.new(0, 0.12, 0)), 1 * s2, 5 * s2, C.limeHot, 0.35)
	local fd
	fd = effect(t0 + wakeU(st, 1), 0.05, function()
		if fd.did then return end
		fd.did = true
		for kk = 0, 9 do
			local a = TAU * kk / 10
			local o = Vector3.new(math.cos(a), 0, math.sin(a))
			emit("dust", S + o * 2.5 * s2 + Vector3.new(0, 0.8 * s2, 0), o * 5 - dir * 3 + Vector3.new(0, 2, 0), 1, s2 * 1.1)
		end
	end)
	chipsFx(tb, S, 8, {4 * s2, 8 * s2}, {5 * s2, 11 * s2}, s2 * 0.7, S.Y, 12, C.grit)
	-- the stop: skids (0.7 x 5.5 x 2 studs each), skid dust thrown forward, a landing ring
	for _, sx in ipairs({1, -1}) do
		local p = E + perp * (1.45 * sx * s2) - dir * 2.6 * s2
		local cf = CFrame.lookAt(p + Vector3.new(0, 0.05, 0), p + Vector3.new(0, 0.05, 0) + dir)
		local sk
		sk = effect(t0 + wakeU(st, 7), 6, function(_, e)
			local U = st.wakeUntil or (t0 + (st.wakeT or 0.25) + 5)
			sk.life = math.max(0.5, U - sk.t0 + 0.6)
			local g = 0.4 + 0.6 * clamp01(e * FPS / 2)
			local fade = 1 - clamp01((sk.t0 + e - U) / 0.6 + 1)
			sk.p.Size = Vector3.new(1.4 * s2, 0.06, 11 * s2 * g)
			sk.p.CFrame = cf
			sk.p.Transparency = 1 - 0.9 * fade
		end)
		sk.p = take(sk, Enum.PartType.Block, C.skid, Enum.Material.SmoothPlastic)
	end
	for kk = 0, 8 do
		local fs
		fs = effect(t0 + wakeU(st, 6 + math.floor(kk / 3)), 0.05, function()
			if fs.did then return end
			fs.did = true
			local sd = (kk % 2) * 2 - 1
			local p = E + perp * (sd * rnd(1, 2.5) * s2) + Vector3.new(0, 0.6 * s2, 0)
			emit("dust", p, dir * rnd(4, 8) + perp * sd * rnd(1, 4) + Vector3.new(0, 1.5, 0), 1, s2)
		end)
	end
	ringFx(t0 + wakeU(st, 8), 12 / FPS, {n = 32, color = C.limeHot, cf = CFrame.new(E + Vector3.new(0, 0.2, 0)), r0 = 1 * s2, r1 = 8 * s2, wRel = 0.28, h = 0.08, a0 = 0.9})
	note("wake", "path")
end
local function wakeStart(st, t0)
	local char = st.char
	st.wakeT0 = t0
	st.wakeT = num(char, "DiloJetsTime") or st.wakeT or 0.25
	st.wakeUntil = nil
	st.wakeIgnited = false
	if not (on("Wake") and near(char)) then return end
	st.wakeIgnited = true
	local ok, err = pcall(wakeIgnite, st, t0)
	if not ok then warnOnce("wakeIgnite", err) end
end
local function wakeJets(st)
	local char = st.char
	local at = num(char, "DiloJetsAt")
	if not at or char:GetAttribute("DiloWakeOn") ~= true or char:GetAttribute("DiloJetsResult") ~= "dash" then return end
	local t0 = at + (num(char, "DiloJetsDelay") or 0)
	-- the owner already started it on its own press (DiloJetsLaunchState "dash")
	if st.ownStart and math.abs(st.ownStart - t0) < 1 then
		t0 = st.ownStart
		st.wakeT = num(char, "DiloJetsTime") or st.wakeT
	else
		if not fresh(at) then return end
		wakeStart(st, t0)
	end
	st.ownStart = nil
	local from, to = char:GetAttribute("DiloJetsFrom"), char:GetAttribute("DiloJetsTo")
	if not (on("Wake") and near(char) and typeof(from) == "Vector3" and typeof(to) == "Vector3") then return end
	st.wakeDir = unitOr(flat(to - from), nil)
	if not st.wakeIgnited then
		st.wakeIgnited = true
		wakeIgnite(st, t0)
	end
	wakePath(st, t0, from, to)
	wakeTrail(st, t0, from, to, s2Of(char))
end
local function wakeLaunchState(st) -- the owner's client: start on its own press, before the server's stamp
	local char = st.char
	if char ~= player.Character or char:GetAttribute("DiloJetsLaunchState") ~= "dash" or char:GetAttribute("DiloWakeOn") ~= true then return end
	local t0 = now()
	st.ownStart = t0
	wakeStart(st, t0)
end
local function wakeTrailUntil(st)
	local u = num(st.char, "DiloJetsTrailUntil")
	if u and st.wakeT0 and u > st.wakeT0 then st.wakeUntil = u end
end
-- a target on the trail (DiloWakeSlowUntil, DiloWakeSlowAt last)
local function wakeSlow(ts)
	local m = ts.char
	local at = num(m, "DiloWakeSlowAt")
	if not (at and on("Wake") and fresh(at) and near(m)) then return end
	local function untilT() return num(m, "DiloWakeSlowUntil") or (at + 1.5) end
	if ts.venom and not ts.venom.done then ts.venom.life = math.max(ts.venom.life, untilT() - ts.venom.t0 + 0.4) return end
	local r = hrpOf(m)
	if not r then return end
	local s2 = s2Of(m)
	-- the first touch: a splash at each foot, a lime flash
	for _, fp in ipairs(feetOf(m)) do
		emit("splash", Vector3.new(fp.X, feetY(m) + 0.3, fp.Z), Vector3.yAxis, 5, s2)
		ringFx(at, 10 / FPS, {n = 16, color = C.lime, cf = CFrame.new(Vector3.new(fp.X, feetY(m) + 0.15, fp.Z)), r0 = 0.5 * s2, r1 = 3 * s2, wRel = 0.16, h = 0.06, a0 = 0.95})
	end
	flash(at, function() return r.Parent and r.Position + Vector3.new(0, 2 * s2, 0) or nil end, C.lime, 2.4 * s2, 6, 2)
	local f
	f = effect(at, math.max(0.3, untilT() - at + 0.4), function(_, e)
		if not r.Parent then f.life = 0 return end
		local tNow = at + e
		local live = tNow < untilT()
		f.life = math.max(f.life, untilT() - at + 0.4)
		local fr = math.floor(e * FPS)
		if live and fr ~= f.lastF then
			f.lastF = fr
			-- venom bubbles boiling off the body (every 2 f, rise 2.6 over 10 f)
			if fr % 2 == 0 then
				local body = bodyParts(m, 8)
				local bp = body[math.random(1, math.max(1, #body))]
				if bp then
					local p0 = bp.Position + Vector3.new(rnd(-1, 1), rnd(0.5, 1.5), rnd(-1, 1)) * s2
					local drift = Vector3.new(rnd(-0.5, 0.5), 2.6, rnd(-0.5, 0.5)) * s2
					local sz = rnd(0.24, 0.48) * s2
					local b
					b = effect(tNow, 10 / FPS, function(_, eb)
						local tb = eb / (10 / FPS)
						b.p.Size = Vector3.one * sz * (1 + 0.5 * tb)
						b.p.CFrame = CFrame.new(p0 + drift * tb)
						b.p.Transparency = 0.15 + 0.5 * tb
					end)
					b.p = take(b, Enum.PartType.Ball, C.venom)
				end
			end
			-- green ooze clinging to its feet (every 3 f, sinking 1.3 over 8 f)
			if fr % 3 == 0 then
				for _, fp in ipairs(feetOf(m)) do
					local p0 = Vector3.new(fp.X, math.max(fp.Y, feetY(m)), fp.Z) + Vector3.new(rnd(-0.3, 0.3), 0, rnd(-0.3, 0.3)) * s2
					local sz = rnd(0.24, 0.4) * s2
					local o
					o = effect(tNow, 8 / FPS, function(_, eo)
						local to = eo / (8 / FPS)
						o.p.Size = Vector3.one * sz * (1 - 0.4 * to)
						o.p.CFrame = CFrame.new(p0 - Vector3.new(0, 1.3 * s2 * to, 0))
						o.p.Transparency = 0.1
					end)
					o.p = take(o, Enum.PartType.Ball, C.lime)
				end
			end
		end
	end)
	highlightFx(at, 0.4, m, C.lime, 0.28, 0.1, 0.3, untilT)
	ts.venom = f
	note("wake", "slow")
end

-- ============================================================================================================== tracking
local function untrack(char)
	local st = chars[char]
	if not st then return end
	chars[char] = nil
	rayDirty = true
	for _, c in ipairs(st.conns) do c:Disconnect() end
	if st.plume then for _, p in ipairs(st.plume.all) do p:Destroy() end st.plume = nil end
	for _, l in pairs(st.lights) do l:Destroy() end
end
local BASE_STAMPS = {"DiloNovaAt", "DiloNovaRing1At", "DiloNovaRing2At", "DiloBlastAt", "DiloBlastJoltAt", "DiloJetsAt"}
local function track(char)
	if chars[char] or not char:IsA("Model") then return end
	local st = {char = char, boxes = {}, hidden = {}, lists = {}, base = {}, conns = {}, baseSize = {}, lights = {}}
	for _, a in ipairs(BASE_STAMPS) do st.base[a] = char:GetAttribute(a) end
	chars[char] = st
	rayDirty = true
	local function sig(a, fn)
		st.conns[#st.conns + 1] = char:GetAttributeChangedSignal(a):Connect(function()
			local ok, err = pcall(fn, st)
			if not ok then warnOnce(a, err) end
		end)
	end
	-- the Dilo's own stamps
	sig("DiloNovaAt", novaPress)
	sig("DiloNovaRing1At", function(s) novaRing(s, 1) end)
	sig("DiloNovaRing2At", function(s) novaRing(s, 2) end)
	sig("DiloPartSpineServerResult", function(s)
		if s.char:GetAttribute("DiloPartSpineServerResult") == "cancelled" and stamp(s, "DiloNovaAt") then s.novaCut = now() note("nova", "cancelled") end
	end)
	sig("DiloBlastAt", blastPress)
	sig("DiloBlastJoltAt", blastJolt)
	sig("DiloJetsAt", wakeJets)
	sig("DiloJetsLaunchState", wakeLaunchState)
	sig("DiloJetsTrailUntil", wakeTrailUntil)
	-- stamps on any dino as a target
	sig("DiloFrostAt", frostOn)
	sig("DiloBlastHealAt", blastHealAt)
	sig("DiloWakeSlowAt", wakeSlow)
	st.conns[#st.conns + 1] = char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then untrack(char) end
	end)
end
local function scanHumanoid(h)
	task.defer(function()
		local ch = h.Parent
		if ch and ch:IsA("Model") and ch:IsDescendantOf(workspace) then track(ch) end
	end)
end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then scanHumanoid(d) end
end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") then scanHumanoid(d) end
end

-- ============================================================================================================== the rigs, every frame
local STEPS = {
	{key = "dnova", id = "dspine", part = "Nova", fn = novaStep},
	{key = "dblast", id = "dpump", part = "Blast", fn = blastStep},
	{key = "dwake", id = "djets", part = "Wake", fn = wakeStep},
}
local wasOn = setmetatable({}, {__mode = "k"})
RunService.RenderStepped:Connect(function(dt)
	local t = now()
	local cp = camPos()
	for char, st in pairs(chars) do
		local r = hrpOf(char)
		if r and (r.Position - cp).Magnitude < DRAW_DIST then
			for _, s in ipairs(STEPS) do
				local box = boxOf(st, s.key, s.id)
				if box then
					if script:GetAttribute("DiloReworkFXEnabled") ~= false then
						local ok, err = pcall(hideOld, st, s.key, box)
						if not ok then warnOnce("hide", err) end
					end
					if on(s.part) then
						wasOn[box] = true
						local ok, err = pcall(s.fn, st, box, dt, t)
						if not ok then warnOnce(s.key, err) end
					elseif wasOn[box] then
						wasOn[box] = nil
						resetBox(st, box)
					end
				end
			end
			-- the plumes (with or without the kit: nozzles fall back to the root)
			local ok, err = pcall(function()
				local ff = on("Wake") and wakeFF(st, t) or nil
				if ff and (ff < -1 or ff > 16) then ff = nil end
				if ff or st.plume then plumeStep(st, boxOf(st, "dwake", "djets"), ff, s2Of(char)) end
			end)
			if not ok then warnOnce("plume", err) end
		elseif st.plume and st.plume.shown then
			pcall(plumeStep, st, nil, nil, 1)
		end
	end
end)
