-- TrooReworkFX v1.0 (Mecha Dino Arena) — Troodon Parts Rework v1.0 build 3 (MDA-658 / MDA-659 / MDA-660, plan
-- docs/plans/TROODON_PARTS_REWORK_v1.0.md T6-T8): the effects of the seven picked Troodon part looks (LocalScript in
-- StarterPlayerScripts; every client draws every Troodon within DRAW_DIST). Kepu 2026-12-11 14:53 picks, films
-- docs/mockups/troodon_vfx_films_v0.1 (Troo_rw_<part>_v0.1.mp4; scene scripts scripts/b_rw_<part>.py + t_rw_common.py are the
-- source for every curve and number here). Pattern and helpers copied from DiloReworkFX 1.1 (not edited): the effect runner in
-- server time, pooled parts, bands, rings, flashes, one-shot emitters. Film frames are 24 fps; sizes are the films' studs (the x2
-- Troodon) x s2 = Model scale / 2. The films' text tags and damage / heal numbers are explanation only and are not drawn.
-- Stamps: TrooMovesServer 1.17 (Arc Lantern, Sap Wall, Portal Rift), TrooSlotServer (Bloom Burst, Sleep Dart, Sentry Pod, Bloom
-- Tank pulse), TrooAttackServer (the Glow Pod zone the Bloom Tank changes). Stamps already set when a model is first seen start
-- nothing; a stamp older than 1.5 s starts nothing.
--   Arc Lantern · A Tesla tower: in flight (TrooLanternAt + 0.42 .. + TrooLanternFlight, the same arc TrooPartsFX's lantern
--     flies, homing on TrooLanternTrack) a crackling arc round it every frame + a volt spark trail (90 / s). Landing: a white flash,
--     a volt ground ring (1 -> 16, 12 f), 48 sparks, 12 smoke puffs, a scorch disc (-> 6, 4 f) with 8 glowing cracks (6-9 long,
--     fading over 50 f); the coil spike rises out of it (11 tall, back-ease 6 f; 4 stacked steel cylinders), 4 volt coils on it
--     (+2 f), a ball of lightning on top (2.4 across, +3 f) throwing a forked arc every 2 f, the tower light. The tower stands until
--     1.25 s after the last zap (1.5 s after landing at least) and sinks over 6 f. Each TrooLanternZapAt: forked bolts (a white
--     core with 3 branches + a volt glow bolt, re-drawn every frame for 8 f) from the tower top (the first) or the last target (the
--     chain) to the newest name in TrooLanternChainList, a white flash, a light, 30 sparks, 4 yellow stars orbiting its head
--     (+2 .. +24 f). TrooPartsFX keeps the lantern's flight, the stun crackle and the SHOCKED tag.
--   Sap Wall · B Resin crystal: the pod's drip trail (50 / s) on TrooPartsFX's flight; the splat (TrooSapAt + 0.34 + TrooSapFlight):
--     an amber flash, a thin ring (2 -> 40, 12 f), 60 spray drops, the light. Each wall in Workspace.TrooWalls (the server parts
--     are hidden locally, LocalTransparencyModifier): every segment rises as liquid amber from the centre out (stagger 0.05 s per
--     segment, back-ease 0.25 s), a top edge glow; a white sweep runs from the centre to both ends (0.5 s after the splat, 0.12 s
--     per segment) and each segment it passes hardens (a paler resin skin fades in over 4 f, the liquid thins) with 3 x 4 hexagon
--     facets popping onto its face (toward the troodon) and glints (3 / s); resin shards drop off both ends; a foot splash along
--     the base. Blocked hits (WallBlockedAt) flash; the last 0.5 s it shakes; when the wall goes its segments crumble with dust.
--   Portal Rift · B Space tear: end A tears open at TrooRiftA 0.15 s after TrooRiftAt (facing the run), end B at TrooRiftB on
--     TrooRiftOpenAt (facing along the path's end): a dark core (6.8 x 10.8, opening over 8 f), a jagged teal rim re-drawn every
--     2 f, crackles every 3 f, a distortion ring every 18 f (5 -> 13), a flash, a ground ring (1 -> 16), 36 sparks, motes (14 / s),
--     a light. On TrooRiftOpenAt the whole dashed line lies along TrooRiftPath (1.8 long every 3) with sparks rising off it
--     (30 / s). TrooRiftEndAt / TrooRiftCancelAt: the tears close over 0.35 s, the line fades over 0.6 s. TrooPartsFX keeps the
--     tail rings' glow / hiding and the traveller's entry flash.
--   Bloom Burst · A Giant flower: a pink spark trail on TrooSlotFX's bud flight; on TrooBurstLandAt at TrooBurstTo: 8 pink petals
--     (6.4 long) open out of the bud (back-ease 7 f, 80 -> 42 deg), sway, fold away at 34-42 f; a yellow core; a flash; pollen rings
--     (1 -> TrooPartBurstRadius, and + 3 f a yellow one to 0.85 of it); 40 pollen sparks; the light. Every boosted squadmate inside
--     (TrooBoostUntil ahead): 12 heal pluses spiral in to it, 10 more rise off it (+14 f), a pink heal column (+6 .. +32 f) and a
--     pink boost ring at its feet while TrooBoostUntil lasts.
--   Sleep Dart · A Dream mist: on TrooSleepFireAt (and TrooSleepSplitAt) a violet puff ring + flash at the muzzle, the dart with
--     a spiralling trail of 18 dots, a hit flash + 24 sparkles. On a sleeper's TrooSleepAt (until TrooSleepUntil, so a wake-up ends
--     it): a violet mist cloud round its head (26 puffs) and a mist stream (5 / s), a Z rising every 9 f, 3 stars orbiting its
--     head, a violet light. TrooSlotFX keeps the Zz tag and highlight.
--   Sentry Pod · C Laser sentry: an orange trail on TrooSlotFX's turret flight; landing (TrooSentryAt + 0.34 + TrooSentryFlight):
--     a flash, a dust ring (1 -> 14), 10 dust puffs. Each turret in Workspace.TrooSentries: leg sparks at TrooSentryOpenAt, then a
--     fan of 7 red laser beams (42 long, 5 deg apart) sweeping +-35 deg from its head until its first shot; each TrooSentryShotAt:
--     a red laser beam + white core from TrooSentryShotFrom to TrooSentryShotTo lit 4 f, a muzzle flash, a hot dot, 22 sparks,
--     smoke.
--   Bloom Tank · B Bubbling pool (only on a troodon with TrooPartBloomEnabled): on TrooZoneAt the splat (flash, ring to the
--     radius, 60 drops) and the pool until TrooZoneUntil: two lime discs (radius TrooZoneRadius x scale, opening over 7 f), a
--     glowing edge, ripples every 14 f, bubbles rising and growing (40 / s), pops (30 / s), vapour (9 / s), a light; it fades over
--     10 f. TrooBloomPulseAt: a wave ring (0.3 -> 1.15 of TrooBloomPulseRadius), a small flash, a spray wall of 110 drops.
-- Old looks: for each part switched on here this script sets LocalPlayer TrooReworkFXOwns_<lantern|sap|portal|burst|sleep|
--   sentry|bloom> = true; TrooPartsFX 1.9, TrooSlotFX 1.2 and TrooFX 1.4 then skip only their conflicting looks (see their
--   headers). A part switched off here sets its flag false and the old look comes back at the next event.
-- Switches (script attributes, default true, read at each event / every frame): TrooReworkFXEnabled, TrooReworkFXLanternEnabled,
--   TrooReworkFXSapEnabled, TrooReworkFXPortalEnabled, TrooReworkFXBurstEnabled, TrooReworkFXSleepEnabled,
--   TrooReworkFXSentryEnabled, TrooReworkFXBloomEnabled. Lights: TrooReworkFXLightCapEnabled (default true) caps every PointLight
--   at TrooReworkFXLightMax (default 1.5).
-- Diagnostics (LocalPlayer): TrooReworkFXVersion, TrooReworkFXEvents (count), TrooReworkFXLast ("<part>:<event>").
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
local player = Players.LocalPlayer
player:SetAttribute("TrooReworkFXVersion", VERSION)
player:SetAttribute("TrooReworkFXEvents", 0)
local PARTS = {"Lantern", "Sap", "Portal", "Burst", "Sleep", "Sentry", "Bloom"}
if script:GetAttribute("TrooReworkFXEnabled") == nil then script:SetAttribute("TrooReworkFXEnabled", true) end
for _, p in ipairs(PARTS) do
	if script:GetAttribute("TrooReworkFX" .. p .. "Enabled") == nil then script:SetAttribute("TrooReworkFX" .. p .. "Enabled", true) end
end
local function on(part)
	return script:GetAttribute("TrooReworkFXEnabled") ~= false and script:GetAttribute("TrooReworkFX" .. part .. "Enabled") ~= false
end
local function publishOwns()
	for _, p in ipairs(PARTS) do player:SetAttribute("TrooReworkFXOwns_" .. string.lower(p), on(p)) end
end
publishOwns()
script.AttributeChanged:Connect(publishOwns)
-- lights: every PointLight here is capped at script attribute TrooReworkFXLightMax (default 1.5, read every frame) while
-- TrooReworkFXLightCapEnabled ~= false (default true): the films' 4000-9000 W keys lit the plaza floor in big coloured patches in
-- Play (the same fix as DiloReworkFX 1.1's lamp cap)
if script:GetAttribute("TrooReworkFXLightCapEnabled") == nil then script:SetAttribute("TrooReworkFXLightCapEnabled", true) end
if script:GetAttribute("TrooReworkFXLightMax") == nil then script:SetAttribute("TrooReworkFXLightMax", 1.5) end
local function capL(b)
	if script:GetAttribute("TrooReworkFXLightCapEnabled") == false then return b end
	return math.min(b, tonumber(script:GetAttribute("TrooReworkFXLightMax")) or 1.5)
end

local DRAW_DIST = 260
local FPS = 24
local TAU = math.pi * 2
local Y = Vector3.yAxis
local C = {
	white = Color3.fromRGB(236, 250, 255), cyan = Color3.fromRGB(95, 232, 255),
	volt = Color3.fromRGB(143, 217, 255), voltW = Color3.fromRGB(217, 242, 255), steel = Color3.fromRGB(142, 154, 168),
	scorch = Color3.fromRGB(8, 9, 12), smoke = Color3.fromRGB(115, 128, 143), star = Color3.fromRGB(255, 219, 102),
	amber = Color3.fromRGB(255, 158, 31), amberW = Color3.fromRGB(255, 219, 140), resin = Color3.fromRGB(255, 153, 31),
	resinHard = Color3.fromRGB(255, 204, 107), glint = Color3.fromRGB(255, 247, 217),
	teal = Color3.fromRGB(64, 240, 217), tealW = Color3.fromRGB(214, 255, 250), core = Color3.fromRGB(5, 13, 31),
	pink = Color3.fromRGB(255, 112, 173), pinkW = Color3.fromRGB(255, 209, 230), petal = Color3.fromRGB(255, 79, 158),
	petal2 = Color3.fromRGB(255, 134, 189), yellow = Color3.fromRGB(255, 230, 115), heal = Color3.fromRGB(125, 255, 176),
	violet = Color3.fromRGB(184, 140, 255), violetW = Color3.fromRGB(235, 219, 255), mist = Color3.fromRGB(158, 115, 242),
	zed = Color3.fromRGB(232, 220, 255), sleepStar = Color3.fromRGB(255, 230, 153),
	red = Color3.fromRGB(255, 48, 64), redW = Color3.fromRGB(255, 217, 217), orange = Color3.fromRGB(255, 138, 41),
	hot = Color3.fromRGB(255, 178, 102), dust = Color3.fromRGB(214, 200, 172), sdust = Color3.fromRGB(184, 168, 140),
	lime = Color3.fromRGB(168, 255, 61), limeW = Color3.fromRGB(230, 255, 178), pool = Color3.fromRGB(56, 140, 15),
	pool2 = Color3.fromRGB(102, 204, 31), bubble = Color3.fromRGB(191, 255, 115), vapour = Color3.fromRGB(178, 242, 115),
	grit = Color3.fromRGB(120, 104, 84), chip = Color3.fromRGB(139, 123, 94),
}
local TEX = {smoke = "rbxasset://textures/particles/smoke_main.dds", spark = "rbxasset://textures/particles/sparkles_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds"}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "TrooReworkFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("TrooReworkFXEvents", events)
	player:SetAttribute("TrooReworkFXLast", key .. ":" .. what)
end
local warned = {}
local function warnOnce(where, err)
	if warned[where] then return end
	warned[where] = true
	warn("TrooReworkFX " .. where .. ": " .. tostring(err))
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
		if f.l then f.l.Brightness = capL(light * (1 - t)) end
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
	voltSpark = {tex = "spark", c0 = C.voltW, c1 = C.volt, s0 = 0.9, s1 = 0.25, t0 = 0, life = {0.4, 0.9}, speed = {10, 26}, spread = 80, drag = 1.5, accel = Vector3.new(0, -30, 0), light = 1, streak = 2},
	voltTrail = {tex = "spark", c0 = C.volt, c1 = C.voltW, s0 = 0.5, s1 = 0.1, t0 = 0, life = {0.2, 0.4}, speed = {0.5, 2}, spread = 180, light = 1},
	smokeG = {tex = "smoke", c0 = C.smoke, s0 = 1.6, s1 = 5.5, t0 = 0.4, life = {1.1, 1.3}, speed = {3, 4.5}, spread = 15, drag = 1.2, rot = 25},
	drip = {tex = "spark", c0 = C.amber, c1 = C.resin, s0 = 0.5, s1 = 0.3, t0 = 0.1, life = {0.4, 0.7}, speed = {0, 2}, spread = 35, accel = Vector3.new(0, -20, 0), light = 0.6},
	spray = {tex = "spark", c0 = C.amberW, c1 = C.amber, s0 = 0.8, s1 = 0.4, t0 = 0, life = {0.6, 1.1}, speed = {12, 30}, spread = 70, drag = 0.6, accel = Vector3.new(0, -40, 0), light = 0.7, streak = 1.5},
	foot = {tex = "spark", c0 = C.amber, c1 = C.resin, s0 = 0.6, s1 = 0.25, t0 = 0, life = {0.4, 0.8}, speed = {3, 9}, spread = 60, accel = Vector3.new(0, -30, 0), light = 0.6},
	shard = {tex = "spark", c0 = C.amberW, c1 = C.amber, s0 = 1.3, s1 = 0.5, t0 = 0, life = {0.6, 1.1}, speed = {3, 8}, spread = 60, accel = Vector3.new(0, -30, 0), light = 0.8, rot = 90},
	glint = {tex = "spark", c0 = C.glint, c1 = C.amberW, s0 = 2.6, s1 = 0.2, t0 = 0, life = {0.25, 0.4}, speed = {0, 0}, spread = 0, light = 1, rot = 90},
	dust = {tex = "smoke", c0 = C.dust, s0 = 1.6, s1 = 4.2, t0 = 0.3, life = {0.8, 1.1}, speed = {1.5, 4}, spread = 25, drag = 1.5, accel = Vector3.new(0, 1.2, 0), rot = 30},
	tealSpark = {tex = "spark", c0 = C.tealW, c1 = C.teal, s0 = 0.9, s1 = 0.2, t0 = 0, life = {0.4, 0.9}, speed = {8, 18}, spread = 180, drag = 1.5, light = 1, streak = 1.5},
	tealMote = {tex = "spark", c0 = C.teal, c1 = C.tealW, s0 = 0.35, s1 = 0.1, t0 = 0, life = {0.6, 1.0}, speed = {1, 3}, spread = 40, light = 1},
	lineSpark = {tex = "spark", c0 = C.tealW, c1 = C.teal, s0 = 0.3, s1 = 0.08, t0 = 0, life = {0.5, 0.9}, speed = {1.5, 3.5}, spread = 40, light = 1},
	pinkTrail = {tex = "spark", c0 = C.pink, c1 = C.pinkW, s0 = 0.6, s1 = 0.1, t0 = 0, life = {0.25, 0.5}, speed = {0, 1}, spread = 180, light = 1},
	pollen = {tex = "spark", c0 = C.yellow, c1 = C.pinkW, s0 = 0.5, s1 = 0.2, t0 = 0, life = {0.6, 1.0}, speed = {14, 22}, spread = 12, drag = 2, light = 1},
	sparkle = {tex = "spark", c0 = C.violetW, c1 = C.violet, s0 = 0.9, s1 = 0.2, t0 = 0, life = {0.4, 0.8}, speed = {5, 10}, spread = 180, drag = 2, light = 1, rot = 90},
	mist = {tex = "smoke", c0 = C.mist, c1 = C.violet, s0 = 2.2, s1 = 5.5, t0 = 0.2, life = {1.8, 2.6}, speed = {3, 6}, spread = 180, drag = 2.5, accel = Vector3.new(0.6, 0.4, 0), light = 0.3, rot = 20},
	mist2 = {tex = "smoke", c0 = C.violet, c1 = C.mist, s0 = 2.0, s1 = 4.5, t0 = 0.35, life = {1.4, 2.0}, speed = {0.8, 1.6}, spread = 180, accel = Vector3.new(0.4, 0.3, 0), light = 0.3, rot = 20},
	orangeTrail = {tex = "spark", c0 = C.orange, c1 = C.hot, s0 = 0.5, s1 = 0.1, t0 = 0, life = {0.2, 0.35}, speed = {0, 1}, spread = 180, light = 1},
	sdust = {tex = "smoke", c0 = C.sdust, s0 = 1.6, s1 = 5.0, t0 = 0.45, life = {1.0, 1.1}, speed = {5, 7}, spread = 15, drag = 1.2, rot = 25},
	legSpark = {tex = "spark", c0 = C.hot, c1 = C.orange, s0 = 0.6, s1 = 0.2, t0 = 0, life = {0.3, 0.6}, speed = {6, 12}, spread = 15, accel = Vector3.new(0, -30, 0), light = 1, streak = 1.5},
	hitSpark = {tex = "spark", c0 = C.hot, c1 = C.orange, s0 = 0.7, s1 = 0.2, t0 = 0, life = {0.3, 0.6}, speed = {5, 12}, spread = 180, drag = 1, accel = Vector3.new(0, -25, 0), light = 1, streak = 1.5},
	smokeD = {tex = "smoke", c0 = Color3.fromRGB(128, 122, 122), s0 = 0.8, s1 = 2.6, t0 = 0.5, life = {0.7, 0.8}, speed = {1.5, 2.5}, spread = 20, drag = 1, rot = 25},
	limeSplash = {tex = "spark", c0 = C.lime, c1 = C.limeW, s0 = 0.7, s1 = 0.3, t0 = 0, life = {0.5, 1.0}, speed = {8, 22}, spread = 70, accel = Vector3.new(0, -30, 0), light = 0.6},
	limePop = {tex = "spark", c0 = C.limeW, c1 = C.lime, s0 = 0.35, s1 = 0.1, t0 = 0, life = {0.2, 0.4}, speed = {2, 5}, spread = 70, accel = Vector3.new(0, -12, 0), light = 1},
	vapour = {tex = "smoke", c0 = C.vapour, s0 = 4.0, s1 = 8.0, t0 = 0.65, life = {1.5, 2.2}, speed = {0.5, 1.2}, spread = 20, rot = 15},
	limeWall = {tex = "spark", c0 = C.lime, c1 = C.limeW, s0 = 0.8, s1 = 0.4, t0 = 0, life = {0.6, 1.0}, speed = {10, 20}, spread = 17, accel = Vector3.new(0, -30, 0), light = 0.6},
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

-- ============================================================================================================== Troodon helpers
local function backF(u, c) -- the films' back(): t_rw_common.back (c = 1.9)
	u = clamp01(u)
	c = c or 1.9
	return 1 + (c + 1) * (u - 1) ^ 3 + c * (u - 1) ^ 2
end
local function easeOut(u) u = clamp01(u) return 1 - (1 - u) ^ 3 end
local function arcPos(from, to, u, peak) return from:Lerp(to, u) + Vector3.new(0, 4 * peak * u * (1 - u), 0) end
local function once(t, fn) -- run fn once at server time t (or at the effect's end when the frame skipped past it)
	local f
	local function run()
		if f.did then return end
		f.did = true
		fn()
	end
	f = effect(t, 0.05, run, run)
end
local function isTroo(m) return m:GetAttribute("Species") == "Troodon" end
local function carryCentre(char, id) -- the carried piece's centre (OPart_<id> parts with an OPartRole of carry*), else the root
	local m = char:FindFirstChild("OPart_" .. id)
	local s, n = Vector3.zero, 0
	if m then
		for _, d in ipairs(m:GetDescendants()) do
			local role = d:IsA("BasePart") and d:GetAttribute("OPartRole")
			if type(role) == "string" and role:sub(1, 5) == "carry" then s += d.Position n += 1 end
		end
	end
	if n > 0 then return s / n end
	local r = hrpOf(char)
	return r and r.Position or char:GetPivot().Position
end
local function headOffset(m) -- above the head: the root + 0.42 x the model's height
	return Vector3.new(0, extentsOf(m).Y * 0.42, 0)
end
-- polylines: n pooled blocks between points (bolts, rims, beams)
local function newLine(f, n, color, material)
	local l = {n = n, parts = table.create(n), cfs = table.create(n)}
	for i = 1, n do l.parts[i] = take(f, Enum.PartType.Block, color, material) end
	return l
end
local function setLine(l, pts, w, tr)
	local m = #pts - 1
	tr = tr >= 0.995 and 1 or math.max(0, tr)
	for i = 1, l.n do
		local p = l.parts[i]
		if i <= m then
			local a, b = pts[i], pts[i + 1]
			local L = (b - a).Magnitude
			local sz = Vector3.new(math.max(0.03, w), math.max(0.03, w), math.max(0.05, L + w * 0.5))
			if p.Size ~= sz then p.Size = sz end
			if p.Transparency ~= tr then p.Transparency = tr end
			l.cfs[i] = L > 1e-4 and CFrame.lookAt((a + b) / 2, b) or CFrame.new(a)
		else
			if p.Transparency ~= 1 then p.Transparency = 1 end
			l.cfs[i] = FAR
		end
	end
	workspace:BulkMoveTo(l.parts, l.cfs, Enum.BulkMoveMode.FireCFrameChanged)
end
local function jag(a, b, n, jit) -- t_rw_common.jag_pts
	local pts = {a}
	for i = 1, n - 1 do
		local k = math.sin(math.pi * i / n) * jit
		pts[#pts + 1] = a:Lerp(b, i / n) + Vector3.new(rnd(-0.5, 0.5), rnd(-0.5, 0.5), rnd(-0.5, 0.5)) * k
	end
	pts[#pts + 1] = b
	return pts
end
-- forked bolts (t_rw_common.fork_bolts): a new jagged bolt every `every` frames + side branches; ends(e) -> a, b
local function boltFx(t0, life, ends, o)
	local every = o.every or 1
	local f
	f = effect(t0, life, function(_, e)
		local k = math.floor(e * FPS / every)
		if k == f.k then return end
		f.k = k
		local a, b = ends(e)
		local tr = o.trFn and o.trFn(e) or (o.tr or 0)
		if not (a and b) then
			setLine(f.main, {}, 0, 1)
			for _, l in ipairs(f.br) do setLine(l, {}, 0, 1) end
			return
		end
		local pts = jag(a, b, o.n, o.jit)
		setLine(f.main, pts, 2 * o.r, tr)
		for _, l in ipairs(f.br) do
			local i = math.random(2, math.max(2, o.n - 1))
			local d = Vector3.new(rnd(-0.5, 0.5), rnd(-0.2, 0.8), rnd(-0.5, 0.5)) * o.jit * 1.8
			setLine(l, jag(pts[i], pts[i] + d, 4, o.jit * 0.5), o.r, tr)
		end
	end)
	f.main = newLine(f, o.n, o.color)
	f.br = {}
	for i = 1, (o.branches or 0) do f.br[i] = newLine(f, 4, o.color) end
	return f
end
-- a light on an owned holder part (pooled parts stay bare); keys {frame, brightness}; fadeFn(e) -> 0..1
local function lightFx(t0, life, posFn, color, range, keys, fadeFn)
	local f
	f = effect(t0, life, function(_, e)
		local pos = typeof(posFn) == "function" and posFn(e) or posFn
		if not pos then f.l.Brightness = 0 return end
		f.h.CFrame = CFrame.new(pos)
		f.l.Brightness = capL(keyLerp(e * FPS, keys) * (fadeFn and fadeFn(e) or 1))
	end)
	f.h = own(f, newPart(Enum.PartType.Block, Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic))
	f.l = Instance.new("PointLight")
	f.l.Color, f.l.Range, f.l.Brightness, f.l.Shadows = color, range, 0, false
	f.l.Parent = f.h
	return f
end
-- camera-facing sprites from two crossed blocks: a plus (heal) or a four-point star
local function sprite(f, color)
	return {take(f, Enum.PartType.Block, color), take(f, Enum.PartType.Block, color)}
end
local function setSprite(sp, pos, size, tr, star)
	local face = CFrame.lookAt(pos, camPos())
	local w = star and 0.22 or 0.32
	local a = star and math.pi / 4 or 0
	tr = tr >= 0.995 and 1 or math.max(0, tr)
	for i = 1, 2 do
		local p = sp[i]
		local sz = i == 1 and Vector3.new(size * w, size, 0.05) or Vector3.new(size, size * w, 0.05)
		if p.Size ~= sz then p.Size = sz end
		if p.Transparency ~= tr then p.Transparency = tr end
		p.CFrame = face * CFrame.Angles(0, 0, a)
	end
end
local function emitRate(f, key, rate, dt, posFn, dir, sc)
	f.acc = (f.acc or 0) + rate * dt
	local n = math.floor(f.acc)
	if n <= 0 then return end
	f.acc -= n
	for _ = 1, n do
		local p = posFn()
		if p then emit(key, p, dir, 1, sc) end
	end
end
local function stamp(st, a) -- a time stamp that changed since the model was first seen
	local v = num(st.char, a)
	if v and v ~= st.base[a] then return v end
	return nil
end

-- ============================================================================================================== ARC LANTERN
local LANTERN_WINDUP, LANTERN_ARC, TOWER = 0.42, 6, 11
local function lanternLand(st, L, lp)
	local s2, land = L.s2, L.land
	local gp = Vector3.new(lp.X, groundY(lp, lp.Y - 0.8 * s2), lp.Z)
	L.gp = gp
	note("lantern", "land")
	flash(land, gp + Y * 2 * s2, C.voltW, 2.8 * s2, 5, 8)
	ringFx(land, 12 / FPS, {n = 40, color = C.volt, cf = CFrame.new(gp + Y * 0.3 * s2), r0 = s2, r1 = 16 * s2, w = 0.45 * s2, h = 0.1, a0 = 0.95})
	once(land, function()
		emit("voltSpark", gp + Y * s2, Y, 48, s2)
		for k = 0, 11 do
			local a = k / 12 * TAU
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			emit("smokeG", gp + d * 2 * s2 + Y * 0.8 * s2, (d * 3 + Y * 3.5), 1, s2)
		end
	end)
	local cracks = {}
	for k = 0, 7 do
		local a = k / 8 * TAU + 0.3
		cracks[#cracks + 1] = gp + Vector3.new(math.cos(a), 0, math.sin(a)) * rnd(6, 9) * s2
	end
	local T
	local function endT() return math.max(land + 1.5, (L.lastZap or land) + 1.25) end
	local function fade() return 1 - clamp01((now() - endT()) * FPS / 6) end
	T = effect(land, 40, function(_, e, dt)
		if not on("Lantern") or now() > endT() + 6 / FPS then T.life = e return end
		local fr = e * FPS
		local fd = fade()
		local h = TOWER * s2 * backF(fr / 6) * fd
		-- the spike: 4 stacked steel cylinders tapering to a point
		for j = 1, 4 do
			local p = T.spike[j]
			local z0, z1 = h * (j - 1) / 4, h * j / 4
			local r = 0.7 * s2 * (1 - (j - 0.5) / 4)
			p.Size = Vector3.new(math.max(0.05, z1 - z0), 2 * r, 2 * r)
			p.CFrame = CFrame.new(gp + Y * (z0 + z1) / 2) * CFrame.Angles(0, 0, math.pi / 2)
			p.Transparency = h > 0.05 and 0 or 1
		end
		for k = 0, 3 do
			local r = (0.55 - k * 0.08) * s2 * 1.3
			setBand(T.coils[k + 1], CFrame.new(gp + Y * h * (0.25 + 0.2 * k)), r, r, 0.14 * s2, 0.14 * s2, fr >= 2 and 0 or 1)
		end
		local top = gp + Y * (h + 0.6 * s2)
		L.top = top
		local bd = (2.4 + 0.5 * math.sin(fr * 2.1)) * s2 * fd
		T.ball.Size = Vector3.one * math.max(0.05, bd)
		T.ball.CFrame = CFrame.new(top)
		T.ball.Transparency = fr >= 3 and 0 or 1
		T.halo.Size = Vector3.one * math.max(0.05, bd * 1.9)
		T.halo.CFrame = CFrame.new(top)
		T.halo.Transparency = fr >= 3 and 0.75 or 1
		-- a forked arc off the ball every 2 f
		local k2 = math.floor(fr / 2)
		if k2 ~= T.k2 then
			T.k2 = k2
			if fr >= 3 then
				local tip = top + Vector3.new(rnd(-3, 3), rnd(-1.5, 3.5), rnd(-3, 3)) * s2
				local pts = jag(top, tip, 6, 1.2 * s2)
				setLine(T.arc, pts, 0.12 * s2, 0)
				setLine(T.arcB, jag(pts[3], pts[3] + Vector3.new(rnd(-1, 1), rnd(0, 1.5), rnd(-1, 1)) * 1.6 * s2, 4, 0.6 * s2), 0.07 * s2, 0)
			else
				setLine(T.arc, {}, 0, 1)
				setLine(T.arcB, {}, 0, 1)
			end
		end
		-- scorch disc + 8 glowing cracks
		local R = 6 * s2 * clamp01((fr + 1) / 4)
		T.scorch.Size = Vector3.new(0.06, math.max(0.05, 2 * R), math.max(0.05, 2 * R))
		T.scorch.CFrame = CFrame.new(gp + Y * 0.04) * CFrame.Angles(0, 0, math.pi / 2)
		T.scorch.Transparency = 1 - 0.85 * fd
		local cl = clamp01((fr + 1) / 4)
		local ca = math.max(0, 1 - fr / 50) * fd
		for i, ep in ipairs(cracks) do
			local q = gp:Lerp(ep, cl)
			local L2 = (q - gp).Magnitude
			local p = T.cracks[i]
			p.Size = Vector3.new(0.3 * s2, 0.15, math.max(0.05, L2))
			p.CFrame = L2 > 0.01 and CFrame.lookAt((gp + q) / 2 + Y * 0.07, q + Y * 0.07) or FAR
			p.Transparency = 1 - ca
		end
		T.l.Brightness = capL((fr < 6 and 5 - 2.5 * fr / 6 or 2.2) * fd)
		T.h.CFrame = CFrame.new(gp + Y * 8 * s2)
	end)
	T.spike = {}
	for j = 1, 4 do T.spike[j] = take(T, Enum.PartType.Cylinder, C.steel, Enum.Material.Metal) end
	T.coils = {}
	for k = 1, 4 do T.coils[k] = newBand(T, 16, C.volt) end
	T.ball = take(T, Enum.PartType.Ball, C.voltW)
	T.halo = take(T, Enum.PartType.Ball, C.volt)
	T.arc = newLine(T, 6, C.volt)
	T.arcB = newLine(T, 4, C.volt)
	T.scorch = take(T, Enum.PartType.Cylinder, C.scorch, Enum.Material.Slate)
	T.cracks = {}
	for i = 1, #cracks do T.cracks[i] = take(T, Enum.PartType.Block, C.volt) end
	T.h = own(T, newPart(Enum.PartType.Block, Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic), 45)
	T.l = Instance.new("PointLight")
	T.l.Color, T.l.Range, T.l.Brightness, T.l.Shadows = C.volt, 26 * s2, 0, false
	T.l.Parent = T.h
	L.tower = T
end
local function lanternPress(st)
	local at = stamp(st, "TrooLanternAt")
	local char = st.char
	if not (at and fresh(at) and on("Lantern") and isTroo(char) and near(char)) then return end
	local s2 = s2Of(char)
	local rel = at + LANTERN_WINDUP
	local flight = math.max(0.05, num(char, "TrooLanternFlight") or 0.55)
	local to0 = char:GetAttribute("TrooLanternTo")
	local trk = hrpOf(findModel(char:GetAttribute("TrooLanternTrack")))
	local L = {at = at, rel = rel, land = rel + flight, s2 = s2}
	st.lantern = L
	note("lantern", "press")
	local from
	local function toPos()
		local base = typeof(to0) == "Vector3" and to0 or from
		if not base then return nil end
		if trk and trk.Parent then return Vector3.new(trk.Position.X, base.Y + 0.8 * s2, trk.Position.Z) end
		return base + Y * 0.8 * s2
	end
	local F
	F = effect(rel, flight, function(_, e, dt)
		if not from then from = carryCentre(char, "olantern") end
		local to = toPos()
		if not to then return end
		local pos = arcPos(from, to, clamp01(e / flight), LANTERN_ARC * s2)
		F.last = pos
		local tip = pos + Vector3.new(rnd(-2.5, 2.5), rnd(-2, 2), rnd(-2.5, 2.5)) * s2
		setLine(F.crk, jag(pos, tip, 5, 0.8 * s2), 0.1 * s2, 0)
		emitRate(F, "voltTrail", 90, dt, function() return pos end, Y, s2)
	end, function()
		if st.lantern ~= L or not on("Lantern") then return end
		if not from then from = carryCentre(char, "olantern") end
		local lp = toPos()
		if lp then lanternLand(st, L, lp) end
	end)
	F.crk = newLine(F, 5, C.volt)
end
local function lanternZap(st)
	local z0 = stamp(st, "TrooLanternZapAt")
	local char = st.char
	if not (z0 and fresh(z0) and on("Lantern") and isTroo(char) and near(char)) then return end
	local list = string.split(tostring(char:GetAttribute("TrooLanternChainList") or ""), "|")
	local tgt = findModel(list[#list])
	local tr = hrpOf(tgt)
	if not tr then return end
	local prev = #list > 1 and hrpOf(findModel(list[#list - 1])) or nil
	local L = st.lantern
	local s2 = s2Of(char)
	if L then L.lastZap = math.max(L.lastZap or 0, z0) end
	note("lantern", "zap")
	local function from()
		if prev and prev.Parent then return prev.Position end
		if L and L.top then return L.top end
		if L and L.gp then return L.gp + Y * TOWER * s2 end
		local to = char:GetAttribute("TrooLanternTo")
		return typeof(to) == "Vector3" and to + Y * TOWER * s2 or nil
	end
	local function to() return tr.Parent and tr.Position or nil end
	boltFx(z0, 8 / FPS, function() return from(), to() end, {n = 12, jit = 3.2 * s2, r = 0.22 * s2, branches = 3, color = C.voltW})
	boltFx(z0, 8 / FPS, function() return from(), to() end, {n = 12, jit = 4.5 * s2, r = 0.12 * s2, color = C.volt})
	flash(z0, to, C.voltW, (#list > 1 and 3.15 or 2.1) * s2, 5, 6)
	lightFx(z0, 6 / FPS, function() return to() end, C.volt, 20 * s2, {{0, 6}, {6, 0}})
	once(z0, function() local p = to() if p then emit("voltSpark", p, Y, 30, s2) end end)
	local off = headOffset(tgt)
	local S
	S = effect(z0 + 2 / FPS, 22 / FPS, function(_, e)
		local fr = e * FPS + 2
		local h = tr.Parent and tr.Position + off or nil
		for k = 1, 4 do
			if h then
				local a = (z0 * FPS + fr) * 0.21 + (k - 1) * 1.57
				local p = h + Vector3.new(math.cos(a) * 2.8 * s2, 0.4 * s2 * math.sin(a * 2), math.sin(a) * 2.8 * s2)
				setSprite(S.st[k], p, 1.4 * s2, fr > 20 and (fr - 20) / 4 or 0, true)
			else
				setSprite(S.st[k], FAR.Position, 0.1, 1, true)
			end
		end
	end)
	S.st = {}
	for k = 1, 4 do S.st[k] = sprite(S, C.star) end
end

-- ============================================================================================================== SAP WALL
local SAP_WINDUP, SAP_ARC = 0.34, 7
local function sapPress(st)
	local at = stamp(st, "TrooSapAt")
	local char = st.char
	if not (at and fresh(at) and on("Sap") and isTroo(char) and near(char)) then return end
	local s2 = s2Of(char)
	local rel = at + SAP_WINDUP
	local flight = math.max(0.05, num(char, "TrooSapFlight") or 0.5)
	local to = char:GetAttribute("TrooSapTo")
	if typeof(to) ~= "Vector3" then return end
	local splat = rel + flight
	note("sap", "press")
	local from
	local F
	F = effect(rel, flight, function(_, e, dt)
		if not from then from = carryCentre(char, "osapwall") end
		local pos = arcPos(from, to + Y * 0.5, clamp01(e / flight), SAP_ARC * s2)
		emitRate(F, "drip", 50, dt, function() return pos end, -Y, s2)
	end)
	flash(splat, to + Y * 3 * s2, C.amberW, 6.3 * s2, 7, 10)
	ringFx(splat, 12 / FPS, {n = 56, color = C.amber, cf = CFrame.new(to + Y * 0.3 * s2), r0 = 2 * s2, r1 = 40 * s2, w = 0.3 * s2, h = 0.08, a0 = 0.85})
	once(splat, function() emit("spray", to + Y * s2, Y, 60, s2) end)
	lightFx(splat, 1.6, to + Y * 10 * s2, C.amber, 45 * s2, {{0, 6}, {10, 2}, {38, 0}})
end
local function watchWall(m)
	if not (m:IsA("Model") and m.Name == "SapWall" and on("Sap")) then return end
	local parts = {}
	for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then parts[#parts + 1] = p end end
	if #parts == 0 then return end
	local owner = findModel(m:GetAttribute("SapWallOwner"))
	if not owner then owner = workspace:FindFirstChild(tostring(m:GetAttribute("SapWallOwner") or "")) end
	local s2 = (owner and owner:IsA("Model")) and s2Of(owner) or 1
	local t0 = now()
	note("sap", "wall")
	-- the wall's frame (the parts share one frame: X along, Z across), as TrooPartsFX 1.1
	local cf0 = parts[1].CFrame
	local lo, hi, bottom, Hmax = math.huge, -math.huge, math.huge, 0
	for _, p in ipairs(parts) do
		local q = cf0:PointToObjectSpace(p.Position)
		lo, hi = math.min(lo, q.X - p.Size.X / 2), math.max(hi, q.X + p.Size.X / 2)
		bottom = math.min(bottom, q.Y - p.Size.Y / 2)
	end
	local width = hi - lo
	local base = cf0 * CFrame.new((lo + hi) / 2, bottom, 0)
	for _, p in ipairs(parts) do Hmax = math.max(Hmax, p.Size.Y) end
	local thick = parts[1].Size.Z
	local side = 1 -- the face toward the troodon
	local orr = owner and hrpOf(owner)
	if orr and base:PointToObjectSpace(orr.Position).Z < 0 then side = -1 end
	local SW = width / #parts
	local segs = {}
	local dMax = 0
	for _, p in ipairs(parts) do
		local q = base:PointToObjectSpace(p.Position)
		local d = math.abs(q.X) / math.max(0.01, SW)
		dMax = math.max(dMax, d)
		local foot = p.CFrame * CFrame.new(0, -p.Size.Y / 2, 0)
		segs[#segs + 1] = {p = p, foot = foot, size = p.Size, d = d, s0 = d * 0.05, cry = 0.5 + d * 0.12, hex = {}}
	end
	local cryEnd = 0.5 + dMax * 0.12
	local untilT = num(m, "SapWallUntil")
	local W
	local swept, shards, splashed = false, false, false
	W = effect(t0, 600, function(_, e, dt)
		if not m.Parent or not on("Sap") then
			if not m.Parent then
				-- crumble: the hardened segments fly off, dust + sparks along the wall
				local cr
				cr = effect(now(), 0.6, function(_, ce, cdt)
					for _, c in ipairs(cr.c) do
						c.v += Vector3.new(0, -30 * s2 * cdt, 0)
						c.cf = (c.cf + c.v * cdt) * CFrame.Angles(cdt * 2, 0, 0)
						c.part.CFrame = c.cf
						c.part.Size = c.s * (1 - ce / 0.6 * 0.8)
						c.part.Transparency = 0.3 + 0.7 * ce / 0.6
					end
				end)
				cr.c = {}
				for _, sg in ipairs(segs) do
					local pc = take(cr, Enum.PartType.Block, C.resinHard, Enum.Material.Glass)
					cr.c[#cr.c + 1] = {part = pc, cf = sg.foot * CFrame.new(0, sg.size.Y / 2, 0), s = sg.size,
						v = Vector3.new(rnd(-3, 3), rnd(4, 10), rnd(-3, 3)) * s2}
				end
				for i = 1, 8 do emit("dust", (base * CFrame.new(-width / 2 + width * (i - 0.5) / 8, 1, 0)).Position, Y, 1, s2) end
				emit("shard", base.Position + Y * Hmax * 0.4, Y, 14, s2)
			else
				for _, sg in ipairs(segs) do sg.p.LocalTransparencyModifier = 0 end
			end
			W.life = e
			return
		end
		local fr = e * FPS
		local shake = 0
		if untilT and untilT - now() < 0.5 then shake = math.sin(e * 70) * 0.08 * s2 end
		for _, sg in ipairs(segs) do
			if sg.p.LocalTransparencyModifier ~= 1 then sg.p.LocalTransparencyModifier = 1 end
			local Hp, Sx, Sz = sg.size.Y, sg.size.X, sg.size.Z
			local h = Hp * backF((e - sg.s0) / 0.25)
			if e < sg.s0 then h = 0 end
			local hv = math.max(0.05, h)
			sg.liq.Size = Vector3.new(math.max(0.1, Sx - 0.3 * s2), hv, Sz)
			sg.liq.CFrame = sg.foot * CFrame.new(shake, hv / 2, 0)
			sg.liq.Transparency = h <= 0.05 and 1 or (e < sg.cry + 3 / FPS and 0.3 or 0.8)
			local a = clamp01((e - sg.cry) / (4 / FPS))
			sg.hard.Size = Vector3.new(math.max(0.1, Sx - 0.3 * s2), hv, Sz * 1.08)
			sg.hard.CFrame = sg.liq.CFrame
			sg.hard.Transparency = h <= 0.05 and 1 or 1 - 0.72 * a
			sg.edge.Size = Vector3.new(Sx, 0.56 * s2, 0.3 * s2)
			sg.edge.CFrame = sg.foot * CFrame.new(shake, hv, side * (Sz / 2 + 0.1))
			sg.edge.Transparency = h > 0.2 * s2 and 0 or 1
			-- hex facets (film: 3 x 4 per segment, popping as the sweep passes, then still)
			local r = 0.16 * Sx
			for _, hx in ipairs(sg.hex) do
				if not hx.done then
					local q = e - (sg.cry + hx.lag)
					if q >= 0 then
						local qf = q * FPS
						local sc = qf < 3 and 1.19 * qf / 3 or (qf < 5 and 1.19 - 0.19 * (qf - 3) / 2 or 1)
						local alpha = 1 - 0.45 * clamp01(qf / 6)
						local cf = sg.foot * CFrame.new(hx.x * Sx, hx.z * Hp, side * (Sz / 2 + 0.08)) * CFrame.Angles(side * math.pi / 2, 0, 0)
						setBand(hx.band, cf, r * 0.866 * sc, r * 0.866 * sc, 0.13 * r + 0.05, 0.06, 1 - alpha, 1.1)
						if qf > 6 then hx.done = true end
					end
				end
			end
			-- glints after it hardens
			if e > sg.cry + 4 / FPS then
				emitRate(sg, "glint", 3, dt, function()
					return (sg.foot * CFrame.new(rnd(-0.5, 0.5) * Sx, rnd(0.07, 0.93) * Hp, side * (Sz / 2 + 0.3))).Position
				end, nil, s2)
			end
		end
		-- the sweep: two white bars from the centre to the ends
		local sw0 = 0.5
		local u = clamp01((e - sw0) / math.max(0.05, cryEnd - sw0))
		local sa = e < sw0 and 0 or (e <= cryEnd and 1 or math.max(0, 1 - (e - cryEnd) * FPS / 3))
		for i, sgn in ipairs({-1, 1}) do
			local b = W.sweep[i]
			b.Size = Vector3.new(1.2 * s2, Hmax, 0.25 * s2)
			b.CFrame = base * CFrame.new(sgn * u * width / 2, Hmax / 2, side * (thick / 2 + 0.25))
			b.Transparency = 1 - sa
		end
		if not shards and e >= cryEnd + 1 / FPS then
			shards = true
			for _, sgn in ipairs({-1, 1}) do
				for _ = 1, 13 do
					local p = (base * CFrame.new(sgn * (width / 2 - 0.5), rnd(3, 28) / 30 * Hmax, 0)).Position
					emit("shard", p, (base.RightVector * sgn + Y * 0.4), 2, s2)
				end
			end
		end
		if not splashed and fr >= 1 then
			splashed = true
			for _ = 1, 23 do
				local p = (base * CFrame.new(rnd(-0.5, 0.5) * width, 0.4 * s2, side * (thick / 2 + 0.5))).Position
				emit("foot", p, Y, 2, s2)
			end
		end
	end)
	W.sweep = {take(W, Enum.PartType.Block, C.white), take(W, Enum.PartType.Block, C.white)}
	for _, sg in ipairs(segs) do
		sg.liq = take(W, Enum.PartType.Block, C.resin, Enum.Material.Glass)
		sg.hard = take(W, Enum.PartType.Block, C.resinHard, Enum.Material.Glass)
		sg.edge = take(W, Enum.PartType.Block, C.amberW)
		for a_ = 0, 2 do
			for b_ = 0, 3 do
				sg.hex[#sg.hex + 1] = {band = newBand(W, 6, C.amberW), lag = math.abs(a_ - 1) * 1.5 / FPS,
					x = (3.6 + a_ * 6.4 + (b_ % 2) * 3.2) / 20 - 0.5, z = (3.8 + b_ * 7.2) / 30}
			end
		end
		sg.p:GetAttributeChangedSignal("WallBlockedAt"):Connect(function()
			local pos = sg.p:GetAttribute("WallBlockedPos")
			if typeof(pos) == "Vector3" and on("Sap") then
				flash(now(), pos, C.amberW, 1.6 * s2, 5, 4)
				emit("shard", pos, Y, 10, s2 * 0.6)
				note("sap", "blocked")
			end
		end)
	end
end

-- ============================================================================================================== PORTAL RIFT
local RIFT_TEAR_DELAY, CY = 0.15, 6.5
local function tearFx(C0, look, t0, s2)
	look = unitOr(flat(look or Vector3.zero), Vector3.zAxis)
	local centre = C0 + Y * CY * s2
	local fr0 = CFrame.lookAt(centre, centre + look)
	local T = {}
	local f
	f = effect(t0, 90, function(_, e, dt)
		local fr = e * FPS
		local g = easeOut(fr / 8)
		if T.closeAt then
			local c = (now() - T.closeAt) / 0.35
			if c >= 1 then f.life = e return end
			g *= 1 - easeOut(c)
		end
		f.core.Size = Vector3.new(math.max(0.05, 6.8 * s2 * g), math.max(0.05, 10.8 * s2 * g), 0.25 * s2)
		f.core.CFrame = fr0
		f.core.Transparency = g > 0.02 and 0.08 or 1
		local k = math.floor(fr / 2)
		if k ~= T.rimK then
			T.rimK = k
			local pts = {}
			for i = 0, 14 do
				local a = i / 14 * TAU
				local r = (1 + 0.32 * math.random()) * g
				pts[i + 1] = (fr0 * CFrame.new(math.cos(a) * 3.6 * s2 * r, math.sin(a) * 5.6 * s2 * r, 0)).Position
			end
			setLine(T.rim, pts, 0.44 * s2, g > 0.02 and 0 or 1)
		end
		local k3 = math.floor(fr / 3)
		if k3 ~= T.crkK then
			T.crkK = k3
			if fr >= 4 and g > 0.2 then
				local a = (fr0 * CFrame.new(rnd(-3.5, 3.5) * s2, rnd(-5.5, 5.5) * s2, 0)).Position
				local b = (fr0 * CFrame.new(rnd(-5, 5) * s2, rnd(-7, 7) * s2, rnd(-1, 1) * s2)).Position
				local pts = jag(a, b, 6, 1.4 * s2)
				setLine(T.crk, pts, 0.14 * s2, 0)
				setLine(T.crkB, jag(pts[3], pts[3] + Vector3.new(rnd(-1, 1), rnd(-0.4, 1.4), rnd(-1, 1)) * 2.5 * s2, 4, 0.7 * s2), 0.07 * s2, 0)
			else
				setLine(T.crk, {}, 0, 1)
				setLine(T.crkB, {}, 0, 1)
			end
		end
		local kd = math.floor((fr - 6) / 18)
		if fr >= 6 and kd ~= T.distK and not T.closeAt then
			T.distK = kd
			ringFx(now(), 18 / FPS, {n = 32, color = C.teal, cf = fr0 * CFrame.Angles(-math.pi / 2, 0, 0), r0 = 5 * s2, r1 = 13 * s2, w = 0.3 * s2, h = 0.1, a0 = 0.6})
		end
		if fr >= 4 and not T.closeAt then
			emitRate(T, "tealMote", 14, dt, function()
				return (fr0 * CFrame.new(rnd(-4, 4) * s2, rnd(-6, 6) * s2, rnd(-1, 1) * s2)).Position
			end, Y, s2)
		end
		f.l.Brightness = capL((fr < 8 and 9 - 5.5 * fr / 8 or 3.5) * g)
	end)
	f.core = own(f, newPart(Enum.PartType.Block, Vector3.one, FAR, C.core, 1, Enum.Material.SmoothPlastic), 95)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = f.core
	T.rim = newLine(f, 14, C.teal)
	T.crk = newLine(f, 6, C.tealW)
	T.crkB = newLine(f, 4, C.tealW)
	local lh = own(f, newPart(Enum.PartType.Block, Vector3.one * 0.2, fr0 * CFrame.new(0, 0, 2 * s2), C.white, 1, Enum.Material.SmoothPlastic), 95)
	f.l = Instance.new("PointLight")
	f.l.Color, f.l.Range, f.l.Brightness, f.l.Shadows = C.teal, 22 * s2, 0, false
	f.l.Parent = lh
	flash(t0, centre, C.tealW, 4.9 * s2, 7, 10)
	ringFx(t0, 14 / FPS, {n = 40, color = C.teal, cf = CFrame.new(C0 + Y * 0.3 * s2), r0 = s2, r1 = 16 * s2, w = 0.45 * s2, h = 0.1, a0 = 0.95})
	once(t0, function() emit("tealSpark", centre, Y, 36, s2) end)
	T.fx = f
	return T
end
local function riftLineFx(pts, t0, s2)
	local dashes = {}
	local step, len = 3 * s2, 1.8 * s2
	local total = 0
	local segs = {}
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		local L = (b - a).Magnitude
		if L > 0.01 then segs[#segs + 1] = {a = a, b = b, s = total, L = L} total += L end
	end
	local d = 0
	while d < total and #dashes < 160 do
		for _, sg in ipairs(segs) do
			if d >= sg.s and d < sg.s + sg.L then
				local u0, u1 = (d - sg.s) / sg.L, math.min(1, (d - sg.s + len) / sg.L)
				local p0, p1 = sg.a:Lerp(sg.b, u0) + Y * 0.45 * s2, sg.a:Lerp(sg.b, u1) + Y * 0.45 * s2
				dashes[#dashes + 1] = {p0, p1}
				break
			end
		end
		d += step
	end
	local Lf
	local placed = false
	Lf = effect(t0, 90, function(_, e, dt)
		local a = 1
		if Lf.closeAt then
			a = 1 - (now() - Lf.closeAt) / 0.6
			if a <= 0 then Lf.life = e return end
		end
		if not placed or Lf.closeAt then
			placed = true
			local cfs = table.create(#dashes)
			for i, dd in ipairs(dashes) do
				local p = Lf.parts[i]
				local L = (dd[2] - dd[1]).Magnitude
				p.Size = Vector3.new(0.5 * s2, 0.25 * s2, math.max(0.05, L))
				p.Transparency = 1 - a
				cfs[i] = L > 0.01 and CFrame.lookAt((dd[1] + dd[2]) / 2, dd[2]) or FAR
			end
			workspace:BulkMoveTo(Lf.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
		if not Lf.closeAt and total > 0 then
			emitRate(Lf, "lineSpark", 30, dt, function()
				local q = math.random() * total
				for _, sg in ipairs(segs) do
					if q <= sg.s + sg.L then return sg.a:Lerp(sg.b, (q - sg.s) / sg.L) + Y * 0.5 * s2 + Vector3.new(rnd(-0.75, 0.75), 0, rnd(-0.75, 0.75)) * s2 end
				end
				return nil
			end, Y, s2)
		end
	end)
	Lf.parts = {}
	for i = 1, #dashes do Lf.parts[i] = take(Lf, Enum.PartType.Block, C.teal) end
	return Lf
end
local function riftClose(st)
	local R = st.rift
	if not R then return end
	local t = now()
	if R.A and not R.A.closeAt then R.A.closeAt = t end
	if R.B and not R.B.closeAt then R.B.closeAt = t end
	if R.line and not R.line.closeAt then R.line.closeAt = t end
	st.rift = nil
end
local function riftPress(st)
	local at = stamp(st, "TrooRiftAt")
	local char = st.char
	if not (at and fresh(at) and on("Portal") and isTroo(char) and near(char)) then return end
	riftClose(st)
	local a = char:GetAttribute("TrooRiftA")
	local r = hrpOf(char)
	if typeof(a) ~= "Vector3" or not r then return end
	local s2 = s2Of(char)
	st.rift = {at = at, s2 = s2, A = tearFx(a, r.CFrame.LookVector, at + RIFT_TEAR_DELAY, s2)}
	note("portal", "tearA")
end
local function riftOpen(st)
	local t = stamp(st, "TrooRiftOpenAt")
	local char = st.char
	local R = st.rift
	if not (t and fresh(t) and R and on("Portal")) then return end
	local pts = {}
	for x, y, z in string.gmatch(tostring(char:GetAttribute("TrooRiftPath") or ""), "([%-%d%.e]+),([%-%d%.e]+),([%-%d%.e]+)") do
		pts[#pts + 1] = Vector3.new(tonumber(x), tonumber(y), tonumber(z))
	end
	local b = char:GetAttribute("TrooRiftB")
	if typeof(b) ~= "Vector3" then return end
	local look = #pts >= 2 and (pts[#pts] - pts[#pts - 1]) or (b - (char:GetAttribute("TrooRiftA") or b))
	R.B = tearFx(b, look, t, R.s2)
	if #pts >= 2 then R.line = riftLineFx(pts, t, R.s2) end
	note("portal", "tearB")
end
local function riftEnd(st, a)
	local t = stamp(st, a)
	if t and fresh(t) then riftClose(st) note("portal", "close") end
end

-- ============================================================================================================== BLOOM BURST
local THROW_WINDUP, THROW_PEAK = 0.34, 9
local function throwTrail(st, prefix, key, rate)
	local char = st.char
	local at = stamp(st, prefix .. "At")
	local from, to, flight = char:GetAttribute(prefix .. "From"), char:GetAttribute(prefix .. "To"), num(char, prefix .. "Flight")
	if not (at and fresh(at) and typeof(from) == "Vector3" and typeof(to) == "Vector3" and flight and isTroo(char) and near(char)) then return nil end
	local s2 = s2Of(char)
	local F
	F = effect(at + THROW_WINDUP, flight, function(_, e, dt)
		local pos = arcPos(from, to, clamp01(e / flight), THROW_PEAK * s2)
		emitRate(F, key, rate, dt, function() return pos end, Y, s2)
	end)
	return at + THROW_WINDUP + flight, to, s2
end
local function healFx(m, TO, land, s2)
	local r = hrpOf(m)
	if not r then return end
	local function feet() local g = groundUnder(m) return g or r.Position end
	-- 12 pluses spiral in to it
	for i = 1, 12 do
		local t0 = land + 2 / FPS + (i - 1) * 0.45 / 12
		local life = rnd(0.8, 1.1)
		local a0 = nil
		local P
		P = effect(t0, life, function(_, e)
			if not r.Parent then return end
			local c = feet()
			local v = flat(TO - c)
			a0 = a0 or math.atan2(v.Z, v.X)
			local u = e / life
			local r0 = v.Magnitude * 0.9
			local rr = r0 + (1.2 * s2 - r0) * easeOut(u)
			local a = a0 + 6 * e
			local p = c + Vector3.new(math.cos(a) * rr, (2 + 6 * u) * s2, math.sin(a) * rr)
			setSprite(P.sp, p, (1.6 - 0.6 * u) * s2, u > 0.7 and (u - 0.7) / 0.3 or 0)
		end)
		P.sp = sprite(P, C.heal)
	end
	-- 10 more rise off it (+14 f)
	for i = 1, 10 do
		local t0 = land + 14 / FPS + (i - 1) * 0.6 / 10
		local life = rnd(0.8, 1.1)
		local v = (Y + Vector3.new(rnd(-0.3, 0.3), 0, rnd(-0.3, 0.3))).Unit * rnd(5, 9) * s2
		local p0
		local P
		P = effect(t0, life, function(_, e)
			p0 = p0 or feet() + Y * 2 * s2
			local u = e / life
			setSprite(P.sp, p0 + v * e, (1.4 - 0.8 * u) * s2, u > 0.6 and (u - 0.6) / 0.4 or 0)
		end)
		P.sp = sprite(P, C.heal)
	end
	-- the pink heal column (+6 .. +32 f)
	local Cl
	Cl = effect(land + 6 / FPS, 26 / FPS, function(_, e)
		local u = e / (26 / FPS)
		Cl.p.Size = Vector3.new(16 * s2, 4 * s2, 4 * s2)
		Cl.p.CFrame = CFrame.new(feet() + Y * 8 * s2) * CFrame.Angles(0, 0, math.pi / 2)
		Cl.p.Transparency = 1 - 0.35 * (1 - u)
	end)
	Cl.p = take(Cl, Enum.PartType.Cylinder, C.pink)
	-- the boost ring while TrooBoostUntil lasts
	local B
	B = effect(land + 6 / FPS, 30, function(_, e)
		local u = num(m, "TrooBoostUntil") or 0
		local left = u - now()
		if left < -0.3 or not r.Parent or not on("Burst") then B.life = e return end
		local a = clamp01(e * FPS / 4) * clamp01(left / 0.3 + 1)
		local rr = (4.2 + 0.3 * math.sin(e * FPS * 0.5)) * s2
		setBand(B.band, CFrame.new(feet() + Y * 0.3 * s2), rr, rr, 0.3 * s2, 0.12, 1 - a)
	end)
	B.band = newBand(B, 32, C.pink)
end
local function burstLand(st)
	local land = stamp(st, "TrooBurstLandAt")
	local char = st.char
	if not (land and fresh(land) and on("Burst") and isTroo(char) and near(char)) then return end
	local TO = char:GetAttribute("TrooBurstTo")
	if typeof(TO) ~= "Vector3" then return end
	local R = num(char, "TrooPartBurstRadius") or 20
	local s2 = s2Of(char)
	note("burst", "land")
	local piv = TO + Y * 0.8 * s2
	local function g(fr) return fr < 0 and 0 or backF(fr / 7) * (1 - easeOut((fr - 34) / 8)) end
	local Fl
	Fl = effect(land, 44 / FPS, function(_, e)
		local fr = e * FPS
		local gv = g(fr)
		for k = 0, 7 do
			local p = Fl.pet[k + 1]
			local s = 3.2 * gv * s2
			local tilt = math.rad(80 - 38 * easeOut(fr / 7) + 4 * math.sin((land * FPS + fr) * 0.3 + k))
			local yaw = k / 8 * TAU + fr * 0.01
			local out = Vector3.new(math.cos(yaw), 0, math.sin(yaw))
			local axis = out * math.cos(tilt) + Y * math.sin(tilt)
			local len = 2 * s
			p.Size = Vector3.new(math.max(0.05, 0.9 * s), math.max(0.05, 0.16 * s), math.max(0.05, len))
			p.CFrame = CFrame.lookAt(piv + axis * len / 2, piv + axis * len)
			p.Transparency = gv > 0.01 and 0 or 1
		end
		local cd = 2.8 * gv * s2
		Fl.core.Size = Vector3.one * math.max(0.05, cd)
		Fl.core.CFrame = CFrame.new(TO + Y * 1.4 * s2)
		Fl.core.Transparency = gv > 0.01 and 0 or 1
	end)
	Fl.pet = {}
	for k = 1, 8 do
		local p = own(Fl, newPart(Enum.PartType.Block, Vector3.one, FAR, k % 2 == 0 and C.petal or C.petal2, 1, Enum.Material.SmoothPlastic))
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		Fl.pet[k] = p
	end
	Fl.core = take(Fl, Enum.PartType.Ball, C.yellow)
	flash(land, TO + Y * 2 * s2, C.pinkW, 2.8 * s2, 6, 6)
	ringFx(land, 12 / FPS, {n = 56, color = C.pinkW, cf = CFrame.new(TO + Y * 0.6 * s2), r0 = s2, r1 = R, w = 0.35 * s2, h = 0.1, a0 = 0.95})
	ringFx(land + 3 / FPS, 12 / FPS, {n = 48, color = C.yellow, cf = CFrame.new(TO + Y * 0.4 * s2), r0 = s2, r1 = R * 0.85, w = 0.28 * s2, h = 0.08, a0 = 0.9})
	once(land, function()
		for k = 0, 7 do
			local a = k / 8 * TAU
			emit("pollen", TO + Y * 1.5 * s2, Vector3.new(math.cos(a), 0.05, math.sin(a)), 5, s2)
		end
	end)
	lightFx(land, 42 / FPS, TO + Y * 6 * s2, C.pink, 30 * s2, {{0, 5}, {10, 2}, {40, 0}})
	task.delay(math.max(0, land + 0.08 - now()), function()
		for m in pairs(chars) do
			local r = hrpOf(m)
			if r and (num(m, "TrooBoostUntil") or 0) > land + 0.5 and flat(r.Position - TO).Magnitude <= R + 3 * s2 then
				healFx(m, TO, land, s2)
			end
		end
	end)
end

-- ============================================================================================================== SLEEP DART
local function dartFx(t0, from, to, flight, s2)
	flight = math.max(0.03, flight)
	local dir = unitOr(to - from, Vector3.zAxis)
	local side = unitOr(dir:Cross(Y), Vector3.xAxis)
	local up = side:Cross(dir)
	ringFx(t0, 6 / FPS, {n = 20, color = C.violetW, cf = CFrame.lookAt(from, from + dir) * CFrame.Angles(-math.pi / 2, 0, 0), r0 = 0.3 * s2, r1 = 2.6 * s2, w = 0.25 * s2, h = 0.1, a0 = 0.95})
	flash(t0, from, C.violetW, 1.4 * s2, 4)
	local flF = flight * FPS
	local D
	D = effect(t0, flight + 3 / FPS, function(_, e)
		local fr = e * FPS
		local u = clamp01(e / flight)
		D.dart.Size = Vector3.new(0.36 * s2, 0.36 * s2, 1.2 * s2)
		D.dart.CFrame = CFrame.lookAt(from:Lerp(to, u), from:Lerp(to, u) + dir)
		D.dart.Transparency = e < flight and 0 or 1
		for k = 0, 17 do
			local p = D.dots[k + 1]
			local uk = (fr - k * 0.15) / math.max(1, flF)
			if uk >= 0 and uk <= 1 then
				local a = uk * 30
				p.Size = Vector3.one * math.max(0.05, 0.5 * (1 - k / 18) * s2)
				p.CFrame = CFrame.new(from:Lerp(to, uk) + (side * math.cos(a) + up * math.sin(a)) * 0.7 * s2)
				p.Transparency = k / 18
			else
				p.Transparency = 1
			end
		end
	end)
	D.dart = take(D, Enum.PartType.Block, C.violet)
	D.dots = {}
	for k = 1, 18 do D.dots[k] = take(D, Enum.PartType.Ball, C.violet) end
	flash(t0 + flight, to, C.violetW, 3.5 * s2, 6, 8)
	once(t0 + flight, function() emit("sparkle", to, Y, 24, s2) end)
end
local function sleepFire(st)
	local t = stamp(st, "TrooSleepFireAt")
	local char = st.char
	if not (t and fresh(t) and on("Sleep") and isTroo(char) and near(char)) then return end
	local from, to, flight = char:GetAttribute("TrooSleepFrom"), char:GetAttribute("TrooSleepTo"), num(char, "TrooSleepFlight")
	if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" or not flight then return end
	dartFx(t, from, to, flight, s2Of(char))
	note("sleep", "fire")
end
local function sleepSplit(st)
	local t = stamp(st, "TrooSleepSplitAt")
	local char = st.char
	if not (t and fresh(t) and on("Sleep") and isTroo(char) and near(char)) then return end
	local from, to = char:GetAttribute("TrooSleepSplitFrom"), char:GetAttribute("TrooSleepSplitTo")
	if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" then return end
	dartFx(t, from, to, 0.2, s2Of(char))
	note("sleep", "split")
end
local function zLetter(t0, p, size, s2)
	local life = 30 / FPS
	local f
	f = effect(t0, life, function(_, e)
		local fr = e * FPS
		local sc = fr < 4 and fr / 4 or (fr > 25 and (30 - fr) / 5 or 1)
		f.h.CFrame = CFrame.new(p + Vector3.new(1.5 * s2, 6 * s2, 0) * (e / life))
		f.g.Size = UDim2.fromScale(math.max(0.01, size * sc), math.max(0.01, size * sc))
	end)
	f.h = own(f, newPart(Enum.PartType.Block, Vector3.one * 0.2, CFrame.new(p), C.white, 1, Enum.Material.SmoothPlastic))
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(0.01, 0.01)
	g.LightInfluence = 0
	g.Adornee = f.h
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.GothamBlack
	l.TextScaled = true
	l.Text = "Z"
	l.TextColor3 = C.zed
	l.TextStrokeColor3 = C.mist
	l.TextStrokeTransparency = 0.3
	l.Parent = g
	g.Parent = f.h
	f.g = g
end
local function sleepLook(st)
	local at = stamp(st, "TrooSleepAt")
	local m = st.char
	if not (at and fresh(at) and on("Sleep") and near(m)) then return end
	local r = hrpOf(m)
	local untilT = num(m, "TrooSleepUntil")
	if not (r and untilT and untilT > now()) then return end
	local byM = findModel(m:GetAttribute("TrooSleepBy"))
	local s2 = byM and s2Of(byM) or 1
	local off = headOffset(m)
	note("sleep", "asleep")
	local function head() return r.Parent and r.Position + off or nil end
	once(at, function() local h = head() if h then emit("mist", h, Y, 26, s2) end end)
	local S
	local zk = 0
	S = effect(at, 60, function(_, e, dt)
		local u = num(m, "TrooSleepUntil") or 0
		local h = head()
		if not h or not on("Sleep") or now() > u + 8 / FPS then S.life = e return end
		local fr = e * FPS
		local asleep = sstep(0, 10, fr) * (1 - clamp01((now() - u) * FPS / 8))
		for k = 0, 2 do
			local a = (at * FPS + fr) * 0.12 + k * 2.09
			local p = h + Vector3.new(math.cos(a) * 3.4 * s2, (1.2 + 0.3 * math.sin(a * 2)) * s2, math.sin(a) * 3.4 * s2)
			setSprite(S.st[k + 1], p, math.max(0.05, 1.3 * asleep * s2), asleep > 0.02 and 0 or 1, true)
		end
		if fr >= 8 and now() < u - 10 / FPS then emitRate(S, "mist2", 5, dt, function() return h end, Y, s2) end
		local kz = math.floor((fr - 6) / 9)
		if fr >= 6 and kz ~= S.zK and now() < u - 12 / FPS then
			S.zK = kz
			zLetter(now(), h + Vector3.new(((zk % 3) - 1) * 1.2 * s2, s2, 0), (1.2 + 0.4 * (zk % 3)) * s2, s2)
			zk += 1
		end
		S.h.CFrame = CFrame.new(h + Y * 2 * s2)
		S.l.Brightness = capL((fr < 8 and 6 - 4.2 * fr / 8 or 1.8) * asleep)
	end)
	S.st = {}
	for k = 1, 3 do S.st[k] = sprite(S, C.sleepStar) end
	S.h = own(S, newPart(Enum.PartType.Block, Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic), 62)
	S.l = Instance.new("PointLight")
	S.l.Color, S.l.Range, S.l.Brightness, S.l.Shadows = C.violet, 16 * s2, 0, false
	S.l.Parent = S.h
end

-- ============================================================================================================== SENTRY POD
local function sentryPress(st)
	if not on("Sentry") then return end
	local land, to, s2 = throwTrail(st, "TrooSentry", "orangeTrail", 60)
	if not land then return end
	note("sentry", "throw")
	flash(land, to + Y * 0.8 * s2, Color3.fromRGB(255, 230, 204), 2.8 * s2, 5, 6)
	ringFx(land, 10 / FPS, {n = 36, color = C.dust, material = Enum.Material.SmoothPlastic, cf = CFrame.new(to + Y * 0.2 * s2), r0 = s2, r1 = 14 * s2, w = 0.5 * s2, h = 0.12, a0 = 0.6})
	once(land, function()
		for k = 0, 9 do
			local a = k / 10 * TAU
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			emit("sdust", to + d * 2 * s2 + Y * 0.6 * s2, d * 6 + Y * 1.5, 1, s2)
		end
	end)
end
local function watchSentry(m)
	if not (m:IsA("Model") and on("Sentry")) then return end
	local openAt = num(m, "TrooSentryOpenAt") or now()
	if not fresh(openAt) then return end
	local owner = findModel(m:GetAttribute("TrooSentryOwner"))
	local s2 = owner and s2Of(owner) or 1
	local fwd = Vector3.zAxis
	if owner then
		local a, b = owner:GetAttribute("TrooSentryFrom"), owner:GetAttribute("TrooSentryTo")
		if typeof(a) == "Vector3" and typeof(b) == "Vector3" then fwd = unitOr(flat(b - a), fwd) end
	end
	local function headPos()
		local s, n = Vector3.zero, 0
		for _, p in ipairs(m:GetChildren()) do
			if p:IsA("BasePart") and p:GetAttribute("TrooSentryHead") == true then s += p.Position n += 1 end
		end
		if n > 0 then return s / n end
		return m:GetPivot().Position + Y * 2 * s2
	end
	local base = m:GetPivot().Position
	note("sentry", "open")
	once(openAt, function()
		for k = 0, 7 do
			local a = k / 8 * TAU
			emit("legSpark", base + Y * 0.4 * s2, Vector3.new(math.cos(a), 0.3, math.sin(a)), 3, s2)
		end
	end)
	local shot = false
	local Fan
	Fan = effect(openAt + 3 / FPS, 60, function(_, e)
		if shot or not m.Parent or not on("Sentry") or num(m, "TrooSentryEndAt") then Fan.life = e return end
		local fr = e * FPS + 3
		local h = headPos()
		for k = 0, 6 do
			local ang = math.rad(35 * math.sin(fr * 0.35) + (k - 3) * 5)
			local d = CFrame.Angles(0, ang, 0):VectorToWorldSpace(fwd)
			setLine(Fan.beams[k + 1], {h, h + d * 42 * s2 - Y * 1.5 * s2}, 0.12 * s2, 0.4)
		end
		Fan.h.CFrame = CFrame.new(h + Y * 1.5 * s2)
		Fan.l.Brightness = capL(1)
	end)
	Fan.beams = {}
	for k = 1, 7 do Fan.beams[k] = newLine(Fan, 1, C.red) end
	Fan.h = own(Fan, newPart(Enum.PartType.Block, Vector3.one * 0.2, FAR, C.white, 1, Enum.Material.SmoothPlastic), 62)
	Fan.l = Instance.new("PointLight")
	Fan.l.Color, Fan.l.Range, Fan.l.Brightness, Fan.l.Shadows = C.red, 12 * s2, 0, false
	Fan.l.Parent = Fan.h
	m:GetAttributeChangedSignal("TrooSentryShotAt"):Connect(function()
		local ts = num(m, "TrooSentryShotAt")
		if not (ts and fresh(ts) and on("Sentry")) then return end
		shot = true
		local from, to = m:GetAttribute("TrooSentryShotFrom"), m:GetAttribute("TrooSentryShotTo")
		if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" then return end
		note("sentry", "shot")
		local B
		B = effect(ts, 4 / FPS, function(_, e)
			local a = 1 - e * FPS / 4
			setLine(B.beam, {from, to}, 0.5 * s2, 1 - a)
			setLine(B.coreL, {from, to}, 0.18 * s2, 1 - a)
		end)
		B.beam = newLine(B, 1, C.red)
		B.coreL = newLine(B, 1, C.redW)
		flash(ts, from, C.redW, 1.5 * s2, 3)
		flash(ts, to, C.redW, 2 * s2, 5, 6)
		once(ts, function() emit("hitSpark", to, Y, 22, s2) end)
		once(ts + 1 / FPS, function() emit("smokeD", to, Y, 2, s2) end)
	end)
end

-- ============================================================================================================== BLOOM TANK
local function zoneStart(st)
	local at = stamp(st, "TrooZoneAt")
	local char = st.char
	if not (at and fresh(at) and on("Bloom") and isTroo(char) and char:GetAttribute("TrooPartBloomEnabled") == true and near(char)) then return end
	local untilT, c = num(char, "TrooZoneUntil"), char:GetAttribute("TrooZoneCenter")
	if not untilT or typeof(c) ~= "Vector3" or now() >= untilT then return end
	local R = math.max(0.5, num(char, "TrooZoneRadius") or 5) * char:GetScale()
	local s2 = s2Of(char)
	note("bloom", "pool")
	if now() - at < 0.3 then
		flash(at, c + Y * 2 * s2, C.limeW, 3.5 * s2, 6, 8)
		ringFx(at, 8 / FPS, {n = 56, color = C.lime, cf = CFrame.new(c + Y * 0.4 * s2), r0 = s2, r1 = R, w = 0.35 * s2, h = 0.1, a0 = 0.95})
		once(at, function() emit("limeSplash", c + Y * s2, Y, 60, s2) end)
	end
	local life0 = untilT - at
	local function inPool()
		local a, rr = math.random() * TAU, math.sqrt(math.random()) * R * 0.92
		return c + Vector3.new(math.cos(a) * rr, 0.3 * s2, math.sin(a) * rr)
	end
	local P
	local rip
	P = effect(at, life0 + 10 / FPS, function(_, e, dt)
		if not on("Bloom") then P.life = e return end
		local fr = e * FPS
		local u = num(char, "TrooZoneUntil") or untilT
		local alive = now() <= u and 1 or math.max(0, 1 - (now() - u) * FPS / 10)
		if now() > u + 10 / FPS then P.life = e return end
		local gR = R * easeOut(fr / 7)
		P.d1.Size = Vector3.new(0.1, math.max(0.05, 2 * gR), math.max(0.05, 2 * gR))
		P.d1.CFrame = CFrame.new(c + Y * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
		P.d1.Transparency = 1 - 0.6 * alive
		P.d2.Size = Vector3.new(0.1, math.max(0.05, 1.6 * gR), math.max(0.05, 1.6 * gR))
		P.d2.CFrame = CFrame.new(c + Y * 0.16) * CFrame.Angles(0, 0, math.pi / 2)
		P.d2.Transparency = 1 - 0.4 * alive
		setBand(P.edge, CFrame.new(c + Y * 0.2), gR, gR, 0.3 * s2, 0.15, 1 - alive)
		local kr = math.floor((fr - 4) / 14)
		if fr >= 4 and kr ~= rip and now() < u - 0.6 then
			rip = kr
			ringFx(now(), 22 / FPS, {n = 48, color = C.limeW, cf = CFrame.new(c + Y * 0.3 * s2), r0 = s2, r1 = R * 0.8, w = 0.2 * s2, h = 0.06, a0 = 0.5})
		end
		if fr >= 3 and now() < u - 4 / FPS then
			P.bacc = (P.bacc or 0) + 40 * dt
			while P.bacc >= 1 do
				P.bacc -= 1
				local p0 = inPool()
				local bl = rnd(0.5, 1.0)
				local sp = rnd(0.6, 1.6) * s2
				local b
				b = effect(now(), bl, function(_, be)
					local bu = be / bl
					b.p.Size = Vector3.one * (0.4 + 1.4 * bu) * s2
					b.p.CFrame = CFrame.new(p0 + Y * sp * be)
					b.p.Transparency = 0.4 + 0.6 * bu ^ 6
				end)
				b.p = take(b, Enum.PartType.Ball, C.bubble, Enum.Material.Glass)
			end
		end
		if fr >= 10 and now() < u - 2 / FPS then emitRate(P, "limePop", 30, dt, function() return inPool() + Y * rnd(0.8, 1.8) * s2 end, Y, s2) end
		if fr >= 2 and now() < u then
			P.vacc = (P.vacc or 0) + 9 * dt
			while P.vacc >= 1 do P.vacc -= 1 emit("vapour", inPool(), Y, 1, s2) end
		end
		P.l.Brightness = capL((fr < 8 and 4 - 2.5 * fr / 8 or 1.5) * alive)
	end)
	P.d1 = take(P, Enum.PartType.Cylinder, C.pool, Enum.Material.Glass)
	P.d2 = take(P, Enum.PartType.Cylinder, C.pool2, Enum.Material.Glass)
	P.edge = newBand(P, 64, C.limeW)
	P.h = own(P, newPart(Enum.PartType.Block, Vector3.one * 0.2, CFrame.new(c + Y * 6 * s2), C.white, 1, Enum.Material.SmoothPlastic), life0 + 2)
	P.l = Instance.new("PointLight")
	P.l.Color, P.l.Range, P.l.Brightness, P.l.Shadows = C.lime, math.max(16, R), 0, false
	P.l.Parent = P.h
end
local function bloomPulse(st)
	local t = stamp(st, "TrooBloomPulseAt")
	local char = st.char
	if not (t and fresh(t) and on("Bloom") and isTroo(char) and near(char)) then return end
	local c, R = char:GetAttribute("TrooBloomPulseCenter"), num(char, "TrooBloomPulseRadius")
	if typeof(c) ~= "Vector3" or not R then return end
	local s2 = s2Of(char)
	note("bloom", "pulse")
	ringFx(t, 14 / FPS, {n = 64, color = C.lime, cf = CFrame.new(c + Y * 0.6 * s2), r0 = 0.3 * R, r1 = 1.15 * R, w = 0.4 * s2, h = 0.2 * s2, a0 = 0.95})
	flash(t, c + Y * 3 * s2, C.limeW, 1.75 * s2, 6, 4)
	once(t, function()
		for i = 0, 21 do
			local a = i / 22 * TAU
			local rr = R * rnd(0.6, 1.0)
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			emit("limeWall", c + d * rr + Y * 0.5 * s2, d * 0.3 + Y, 5, s2)
		end
	end)
end

-- ============================================================================================================== tracking
local BASE_STAMPS = {"TrooLanternAt", "TrooLanternZapAt", "TrooSapAt", "TrooRiftAt", "TrooRiftOpenAt", "TrooRiftEndAt", "TrooRiftCancelAt",
	"TrooBurstAt", "TrooBurstLandAt", "TrooSleepFireAt", "TrooSleepSplitAt", "TrooSleepAt", "TrooSentryAt", "TrooZoneAt", "TrooBloomPulseAt"}
local function untrack(char)
	local st = chars[char]
	if not st then return end
	chars[char] = nil
	rayDirty = true
	for _, c in ipairs(st.conns) do c:Disconnect() end
	riftClose(st)
end
local function track(char)
	if chars[char] or not char:IsA("Model") then return end
	local st = {char = char, base = {}, conns = {}}
	for _, a in ipairs(BASE_STAMPS) do st.base[a] = char:GetAttribute(a) end
	chars[char] = st
	rayDirty = true
	local function sig(a, fn)
		st.conns[#st.conns + 1] = char:GetAttributeChangedSignal(a):Connect(function()
			local ok, err = pcall(fn, st, a)
			if not ok then warnOnce(a, err) end
		end)
	end
	sig("TrooLanternAt", lanternPress)
	sig("TrooLanternZapAt", lanternZap)
	sig("TrooSapAt", sapPress)
	sig("TrooRiftAt", riftPress)
	sig("TrooRiftOpenAt", riftOpen)
	sig("TrooRiftEndAt", riftEnd)
	sig("TrooRiftCancelAt", riftEnd)
	sig("TrooBurstAt", function(s) if on("Burst") then throwTrail(s, "TrooBurst", "pinkTrail", 70) end end)
	sig("TrooBurstLandAt", burstLand)
	sig("TrooSleepFireAt", sleepFire)
	sig("TrooSleepSplitAt", sleepSplit)
	sig("TrooSleepAt", sleepLook)
	sig("TrooSentryAt", sentryPress)
	sig("TrooZoneAt", zoneStart)
	sig("TrooBloomPulseAt", bloomPulse)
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
local function watchFolder(name, fn)
	task.spawn(function()
		local f = workspace:FindFirstChild(name) or workspace:WaitForChild(name, 1e6)
		if not f then return end
		f.ChildAdded:Connect(function(c)
			task.defer(function()
				local ok, err = pcall(fn, c)
				if not ok then warnOnce(name, err) end
			end)
		end)
	end)
end
watchFolder("TrooWalls", watchWall)
watchFolder("TrooSentries", watchSentry)
