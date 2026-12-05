-- RaptorKitV2FX v1.1 (Mecha Dino Arena) — Raptor Kit v1.0 pass 2: the effects on the new part looks (LocalScript,
-- StarterPlayerScripts). Kepu 2026-12-04 18:00 "do this exact quality pass over all the raptor parts for design, and vfx"
-- -> mockup docs/mockups/raptor_kit_v1.0 -> 19:11 "Okay let's build these" -> 19:46 "Yes finish the raptor first".
-- Additive and client only: draws on every client, for every character whose part models carry RaptorKitV2Server 1.0's
-- "KitV2_<key>" containers (and every Workspace "ShockMine" / "MineBurst" of MineServer). Nothing here changes game
-- state; it reads the replicated attributes the part servers already write. Kit joints (Weld KitJoint_<rig>, attribute
-- KitRestC0) are moved on this client only; kit piece colours go back to their KitBaseColor.
--   thrusters  fans spin (idle slow, fast while boosting: now < DashStartedAt + DashTime); ignition (fresh DashStartedAt):
--              white-amber flash at each nozzle + a dust ring and dust on the ground; while boosting each nozzle emits a
--              white-amber-orange core flame and its glow disc flickers white-hot; boost end: steam puffs from the
--              nozzles; status strips dim while DashChargesLeft is 0.
--   cannon     the three side cells are a charge meter (lit = (1 - (ScreechReadyAt - now) / ScreechCooldown) x 3, the
--              filling one blinks); coils dim while recharging; shot (fresh ScreechStartedAt): coils flash back to front,
--              crackling arcs between the three prongs, an expanding muzzle ring, recoil (pivot slides back, returns).
--              Any dino hit (fresh ScreechHitAt) gets electric arcs crawling over its body for its ScreechStunTime.
--   adrenaline (fresh AdrenalineUntil): plungers slam down, the vials drain over the effect and refill until
--              AdrenalineReadyAt (plungers rise with them); green pulses run down both hoses; the body glows green on a
--              0.9 s heartbeat (a Highlight), "+" heal crosses rise, an aura ring spreads at the feet.
--   shield     while EnergyShieldUntil > now: the four fins flare out, the lenses pulse, a hex force-field bubble
--              (ForceField material, the body's bounding box x 1.12) snaps up; a block (fresh EnergyShieldBlockAt)
--              flashes it white with sparks; at the end it shatters into hex shards.
--   cloak      fresh CloakStartedAt: a cyan scan ring sweeps head to tail; flank lenses brighten while cloaked (own view);
--              decloak: a burst of cyan motes.
--   blade      fresh PounceStartedAt: blade edges flare white-hot and cool back to orange; every rake (PounceLatchTicks /
--              PounceHitCount going up): orange slash arcs at both hands + sparks.
--   mine       thrown "ShockMine": its old Base / Ring / Mast / Light are hidden on this client (LocalTransparencyModifier
--              1, the TriggerRing zone stays) and the kit mine is drawn on it at MINE_SCALE (5): folded legs and a spin in
--              flight, legs snap down when it lands (MineState "arming" / "armed"), the LED blinks (0.8 s; 0.2 s while a
--              dino other than the owner is within 9 studs), a ring pulses out to the 6-stud trigger every 1.1 s. Core /
--              LED: yours blue, others red (MineColors 1.0's colours). Each "MineBurst": an electric dome, 6 bolts and a
--              ground shock ring.
--   missiles  (v1.1, RaptorKitV2Server 1.2's "Mecha_MicroMissiles" pod, MicroMissileServer 1.0) fresh MicroStartedAt: the front
--              cover flips up and the pod tilts up 16 degrees, each missile leaves its tube MicroOpenDelay (0.25) + i x 0.12 s
--              after it (muzzle flash + smoke; the pod missile is hidden on this client), the heat vents glow and cool, the cover
--              closes after 1.2 s; the missiles come back one by one as MicroReadyAt nears and the four ammo lights show the
--              ones loaded. Each "MicroBoom" (Workspace.MicroMissileFX): an orange blast, a ring, debris and smoke, and on a hit
--              the damage number.
-- Effects for another player's dino are not drawn while it is cloaked (except the shield, which ends a cloak anyway).
-- Characters farther than DRAW_DIST (260) studs from the camera are skipped.
-- Switches (script attributes): RaptorKitFXEnabled (default true; false = nothing drawn, joints / colours restored),
--   RaptorKitFX<Key>Enabled for Thrusters, Cannon, Adrenaline, Shield, Cloak, Blade, Mine (default true).
-- Diagnostics (LocalPlayer attributes, this client): RaptorKitFXVersion, RaptorKitFXChars (kit characters tracked),
--   RaptorKitFXEvents (effects started), RaptorKitFXLast ("<key>:<event>"), RaptorKitFXMines (mines drawn).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.1"
local player = Players.LocalPlayer
player:SetAttribute("RaptorKitFXVersion", VERSION)
if script:GetAttribute("RaptorKitFXEnabled") == nil then script:SetAttribute("RaptorKitFXEnabled", true) end
local KEYS = {"Thrusters", "Cannon", "Adrenaline", "Shield", "Cloak", "Blade", "Mine", "Missiles"} -- v1.1: + Missiles
for _, k in ipairs(KEYS) do
	if script:GetAttribute("RaptorKitFX" .. k .. "Enabled") == nil then script:SetAttribute("RaptorKitFX" .. k .. "Enabled", true) end
end
local function on(key)
	return script:GetAttribute("RaptorKitFXEnabled") ~= false and script:GetAttribute("RaptorKitFX" .. key .. "Enabled") ~= false
end

local DRAW_DIST = 260
local MINE_SCALE = 5
local MODEL_OF = {thrusters = "Mecha_Thrusters", cannon = "Mecha_ShockCannon", adrenaline = "Mecha_Adrenaline",
	shield = "Mecha_EnergyShield", cloak = "Mecha_Cloak", blade = "Mecha_Blade", mine = "Mecha_MineCradle",
	missiles = "Mecha_MicroMissiles"} -- v1.1

local C = {
	white = Color3.fromRGB(255, 255, 255), hot = Color3.fromRGB(255, 244, 214), amber = Color3.fromRGB(255, 178, 60),
	orange = Color3.fromRGB(255, 110, 30), glow = Color3.fromRGB(255, 138, 42), dust = Color3.fromRGB(196, 180, 150),
	steam = Color3.fromRGB(232, 236, 240), cyan = Color3.fromRGB(127, 233, 255), cyanCore = Color3.fromRGB(214, 250, 255),
	cellOff = Color3.fromRGB(26, 64, 74), green = Color3.fromRGB(95, 209, 106), greenCore = Color3.fromRGB(205, 255, 210),
	blue = Color3.fromRGB(90, 160, 255), blueCore = Color3.fromRGB(214, 232, 255), cloak = Color3.fromRGB(95, 243, 255),
	blade = Color3.fromRGB(255, 90, 60), strip = Color3.fromRGB(255, 178, 60), stripOff = Color3.fromRGB(90, 62, 26),
	slate = Color3.fromRGB(58, 67, 80), steel = Color3.fromRGB(142, 154, 168), dark = Color3.fromRGB(43, 47, 53),
	mineBlue = Color3.fromRGB(60, 130, 255), mineRed = Color3.fromRGB(255, 60, 50), shield = Color3.fromRGB(120, 190, 255),
}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "RaptorKitFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("RaptorKitFXEvents", events)
	player:SetAttribute("RaptorKitFXLast", key .. ":" .. what)
end
local function now() return workspace:GetServerTimeNow() end
local function lerp(a, b, t) return a + (b - a) * t end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function ease(t) t = clamp01(t) return t * t * (3 - 2 * t) end

local function fxPart(shape, size, cf, color, transp, mat)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.Neon
	p.Transparency = transp or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = fxFolder
	return p
end
local function tween(inst, t, props, style, dir)
	local tw = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function flash(pos, color, d0, d1, life)
	local p = fxPart(Enum.PartType.Ball, Vector3.one * d0, CFrame.new(pos), color, 0)
	tween(p, life, {Size = Vector3.one * d1, Transparency = 1})
	Debris:AddItem(p, life + 0.05)
	return p
end
-- a flat disc (cylinder lying flat) that grows and fades
local function disc(pos, color, d0, d1, life, t0, mat)
	local p = fxPart(Enum.PartType.Cylinder, Vector3.new(0.12, d0, d0), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), color, t0 or 0.3, mat)
	tween(p, life, {Size = Vector3.new(0.05, d1, d1), Transparency = 1})
	Debris:AddItem(p, life + 0.05)
	return p
end
local function burstAt(pos, colors, n, speed, size, life, texture)
	local p = fxPart(Enum.PartType.Ball, Vector3.one * 0.2, CFrame.new(pos), C.white, 1)
	local a = Instance.new("Attachment")
	a.Parent = p
	local pe = Instance.new("ParticleEmitter")
	pe.Color = colors
	pe.LightEmission = texture and 0 or 1
	if texture then pe.Texture = texture end
	pe.Lifetime = NumberRange.new(life * 0.6, life)
	pe.Speed = NumberRange.new(speed * 0.5, speed)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0)})
	pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, texture and 0.35 or 0), NumberSequenceKeypoint.new(1, 1)})
	pe.Drag = 4
	pe.Rate = 0
	pe.Parent = a
	pe:Emit(n)
	Debris:AddItem(p, life + 0.2)
	return pe
end
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"

local function groundBelow(pos, ignore)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = {ignore, fxFolder}
	local r = workspace:Raycast(pos, Vector3.new(0, -40, 0), rp)
	return r and r.Position or (pos - Vector3.new(0, 6, 0))
end

-- kit joints ---------------------------------------------------------------------------------------------------------
local function joint(box, rig)
	local g = box and box:FindFirstChild("KitGroup_" .. rig)
	local w = g and g:FindFirstChild("KitJoint_" .. rig)
	if w and w:IsA("Weld") then return w, w:GetAttribute("KitRestC0") end
	return nil
end
local function setJoint(w, rest, offset)
	if not (w and typeof(rest) == "CFrame") then return end
	local c0 = rest * offset
	if w.C0 ~= c0 then w.C0 = c0 end
end
local function resetBox(box)
	if not box then return end
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("Weld") and typeof(d:GetAttribute("KitRestC0")) == "CFrame" then d.C0 = d:GetAttribute("KitRestC0") end
		if d:IsA("BasePart") and typeof(d:GetAttribute("KitBaseColor")) == "Color3" then d.Color = d:GetAttribute("KitBaseColor") end
	end
	for _, d in ipairs(box:GetChildren()) do -- adrenaline fluid back to full
		local full = d:IsA("BasePart") and d:GetAttribute("KitFullLen")
		local g = full and box:FindFirstChild("KitGroup_" .. d.Name:gsub("^AD_Fluid", "AD_FluidRoot"))
		if g then
			d.Size = Vector3.new(full, d.Size.Y, d.Size.Z)
			d.Position = g.Position + g.CFrame.UpVector * (full / 2)
			d.Transparency = 0
		end
	end
end
local function baseColor(p) return typeof(p:GetAttribute("KitBaseColor")) == "Color3" and p:GetAttribute("KitBaseColor") or p.Color end
local function setColor(p, c) if p and p.Color ~= c then p.Color = c end end
local function setMat(p, m) if p and p.Material ~= m then p.Material = m end end

-- per character state -----------------------------------------------------------------------------------------------
local chars = {} -- [char] = st
local function hiddenToMe(char)
	if char == player.Character then return false end
	return (tonumber(char:GetAttribute("CloakedUntil")) or 0) > now()
end
local function boxOf(st, key)
	local b = st.boxes[key]
	if b and b.Parent then return b end
	local m = st.char:FindFirstChild(MODEL_OF[key])
	b = m and m:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function rootOf(char)
	local t = char:FindFirstChild("Torso")
	return (t and t:FindFirstChild("Root")) or char:FindFirstChild("HumanoidRootPart")
end

-- THRUSTERS -----------------------------------------------------------------------------------------------------------
local function nozzleFrame(box, side)
	local glow, bell, eng = box:FindFirstChild("TH_BellGlow" .. side), box:FindFirstChild("TH_Bell" .. side), box:FindFirstChild("TH_Engine" .. side)
	if not (glow and bell and eng) then return nil end
	local ax = bell.CFrame.RightVector
	if ax:Dot(bell.Position - eng.Position) < 0 then ax = -ax end
	return glow, ax
end
local function flameEmitters(st, box)
	st.th = st.th or {}
	for _, side in ipairs({"L", "R"}) do
		local glow, ax = nozzleFrame(box, side)
		local e = st.th[side]
		if glow and not (e and e.att and e.att.Parent == glow) then
			if e and e.att then e.att:Destroy() end
			local k = box:GetAttribute("KitV2Scale") or 1
			local att = Instance.new("Attachment")
			att.Name = "KitFlameAt"
			local la = glow.CFrame:VectorToObjectSpace(ax)
			att.CFrame = CFrame.lookAt(Vector3.zero, la)
			att.Parent = glow
			local core = Instance.new("ParticleEmitter")
			core.Name = "KitFlameCore"
			core.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.white), ColorSequenceKeypoint.new(0.3, C.hot),
				ColorSequenceKeypoint.new(0.65, C.amber), ColorSequenceKeypoint.new(1, C.orange)})
			core.LightEmission = 1
			core.EmissionDirection = Enum.NormalId.Front
			core.Lifetime = NumberRange.new(0.12, 0.2)
			core.Speed = NumberRange.new(16 * k, 22 * k)
			core.SpreadAngle = Vector2.new(6, 6)
			core.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.55 * k), NumberSequenceKeypoint.new(0.5, 0.42 * k), NumberSequenceKeypoint.new(1, 0.05)})
			core.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.9)})
			core.Rate = 0
			core.Enabled = true
			core.Parent = att
			local outer = Instance.new("ParticleEmitter")
			outer.Name = "KitFlameOuter"
			outer.Color = ColorSequence.new(C.amber, C.orange)
			outer.LightEmission = 0.8
			outer.EmissionDirection = Enum.NormalId.Front
			outer.Lifetime = NumberRange.new(0.18, 0.3)
			outer.Speed = NumberRange.new(10 * k, 16 * k)
			outer.SpreadAngle = Vector2.new(14, 14)
			outer.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8 * k), NumberSequenceKeypoint.new(1, 0.2 * k)})
			outer.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1)})
			outer.Rate = 0
			outer.Parent = att
			st.th[side] = {att = att, core = core, outer = outer}
		end
	end
end
local function thrustersIgnite(st, box)
	if hiddenToMe(st.char) then return end
	note("thrusters", "ignite")
	local k = box:GetAttribute("KitV2Scale") or 1
	for _, side in ipairs({"L", "R"}) do
		local glow, ax = nozzleFrame(box, side)
		if glow then
			flash(glow.Position + ax * 0.2 * k, C.hot, 0.5 * k, 2.6 * k, 0.2)
			burstAt(glow.Position, ColorSequence.new(C.white, C.amber), 10, 14 * k, 0.25 * k, 0.3, SPARK)
		end
	end
	local r = rootOf(st.char)
	if r then
		local g = groundBelow(r.Position, st.char)
		disc(g + Vector3.new(0, 0.1, 0), C.dust, 3 * k, 16 * k, 0.45, 0.25, Enum.Material.SmoothPlastic)
		burstAt(g + Vector3.new(0, 0.5, 0), ColorSequence.new(C.dust), 18, 16 * k, 2.2 * k, 0.7, SMOKE)
	end
end
local function thrustersStop(st, box)
	if hiddenToMe(st.char) then return end
	note("thrusters", "steam")
	local k = box:GetAttribute("KitV2Scale") or 1
	for _, side in ipairs({"L", "R"}) do
		local glow = nozzleFrame(box, side)
		if glow then burstAt(glow.Position, ColorSequence.new(C.steam), 8, 4 * k, 0.9 * k, 0.9, SMOKE) end
	end
end
local function thrustersStep(st, box, dt, t)
	local char = st.char
	local started = tonumber(char:GetAttribute("DashStartedAt")) or 0
	local dur = tonumber(char:GetAttribute("DashTime")) or 1.37
	local boosting = t >= started and t < started + dur
	-- fans
	local target = boosting and 38 or 2.2
	st.fanSpeed = lerp(st.fanSpeed or 2.2, target, clamp01(dt * (boosting and 10 or 2.5)))
	st.fanAngle = ((st.fanAngle or 0) + st.fanSpeed * dt) % (2 * math.pi)
	for _, side in ipairs({"L", "R"}) do
		local w, rest = joint(box, "TH_Fan" .. side)
		setJoint(w, rest, CFrame.Angles(0, 0, st.fanAngle))
	end
	-- flame
	flameEmitters(st, box)
	local hidden = hiddenToMe(char)
	for _, side in ipairs({"L", "R"}) do
		local e = st.th and st.th[side]
		if e then
			e.core.Rate = (boosting and not hidden) and 70 or 0
			e.outer.Rate = (boosting and not hidden) and 40 or 0
		end
		local glow = box:FindFirstChild("TH_BellGlow" .. side)
		if glow then
			local c = boosting and C.hot:Lerp(C.amber, 0.5 + 0.5 * math.sin(t * 60)) or baseColor(glow)
			setColor(glow, c)
		end
	end
	if st.wasBoosting and not boosting then thrustersStop(st, box) end
	st.wasBoosting = boosting
	-- status strips
	local ready = (tonumber(char:GetAttribute("DashChargesLeft")) or 1) > 0
	for _, side in ipairs({"L", "R"}) do
		local s = box:FindFirstChild("TH_Strip" .. side)
		if s then setColor(s, ready and baseColor(s) or C.stripOff:Lerp(C.strip, 0.25 + 0.25 * math.sin(t * 6))) end
	end
end

-- CANNON --------------------------------------------------------------------------------------------------------------
local function tipAtt(box, i)
	local tip = box:FindFirstChild("SC_ProngTip" .. i)
	if not tip then return nil end
	local a = tip:FindFirstChild("KitArcAt")
	if not a then
		a = Instance.new("Attachment")
		a.Name = "KitArcAt"
		a.Parent = tip
	end
	return a
end
local function arcBeam(a0, a1, width, color)
	local b = Instance.new("Beam")
	b.Attachment0, b.Attachment1 = a0, a1
	b.Color = ColorSequence.new(color or C.cyanCore)
	b.LightEmission, b.LightInfluence = 1, 0
	b.Width0, b.Width1 = width, width
	b.Segments = 12
	b.FaceCamera = true
	b.Transparency = NumberSequence.new(0)
	b.Parent = a0
	return b
end
local function cannonFire(st, box)
	if hiddenToMe(st.char) then return end
	note("cannon", "fire")
	local k = box:GetAttribute("KitV2Scale") or 1
	st.recoilAt = os.clock()
	st.coilFlashAt = os.clock()
	local a = {tipAtt(box, 0), tipAtt(box, 1), tipAtt(box, 2)}
	if a[1] and a[2] and a[3] then
		local beams = {arcBeam(a[1], a[2], 0.07 * k), arcBeam(a[2], a[3], 0.07 * k), arcBeam(a[3], a[1], 0.07 * k)}
		st.arcs = {beams = beams, untilAt = os.clock() + 0.3}
		local mid = (a[1].WorldPosition + a[2].WorldPosition + a[3].WorldPosition) / 3
		local barrel = box:FindFirstChild("SC_Barrel")
		local ax = barrel and barrel.CFrame.RightVector or Vector3.new(0, 0, -1)
		local mz = box:FindFirstChild("SC_Muzzle")
		if mz and ax:Dot(mid - mz.Position) < 0 then ax = -ax end
		local ring = fxPart(Enum.PartType.Cylinder, Vector3.new(0.06, 0.6 * k, 0.6 * k), CFrame.lookAt(mid, mid + ax) * CFrame.Angles(0, math.rad(90), 0), C.cyan, 0.15)
		tween(ring, 0.28, {Size = Vector3.new(0.03, 4.2 * k, 4.2 * k), Transparency = 1})
		Debris:AddItem(ring, 0.35)
		flash(mid + ax * 0.3 * k, C.cyanCore, 0.4 * k, 2 * k, 0.16)
		burstAt(mid, ColorSequence.new(C.cyanCore, C.cyan), 14, 18 * k, 0.22 * k, 0.3, SPARK)
	end
end
local function cannonStep(st, box, dt, t)
	local char = st.char
	local cd = math.max(0.1, tonumber(char:GetAttribute("ScreechCooldown")) or 14)
	local readyAt = tonumber(char:GetAttribute("ScreechReadyAt")) or 0
	local p = clamp01(1 - (readyAt - t) / cd)
	local lit = p >= 1 and 3 or math.floor(p * 3)
	local blink = 0.5 + 0.5 * math.sin(t * 10)
	for i = 0, 2 do
		local cell = box:FindFirstChild("SC_Cell" .. i)
		if cell then
			if i < lit then setColor(cell, baseColor(cell)) setMat(cell, Enum.Material.Neon)
			elseif i == lit and p < 1 then setColor(cell, C.cellOff:Lerp(baseColor(cell), 0.35 + 0.5 * blink)) setMat(cell, Enum.Material.Neon)
			else setColor(cell, C.cellOff) setMat(cell, Enum.Material.SmoothPlastic) end
		end
	end
	-- coils: dim while recharging; flash back -> front on a shot
	local fl = st.coilFlashAt and (os.clock() - st.coilFlashAt) or 99
	for i = 0, 3 do
		local cc = (p >= 1) and C.cyan or C.cellOff:Lerp(C.cyan, 0.35 + 0.4 * p)
		local ti = fl - i * 0.035
		if ti >= 0 and ti < 0.16 then cc = C.white:Lerp(C.cyan, ti / 0.16) end
		for j = 0, 9 do
			local seg = box:FindFirstChild("SC_Coil" .. i .. "_" .. j)
			if seg then setColor(seg, cc) else break end
		end
	end
	-- recoil
	local w, rest = joint(box, "SC_Pivot")
	local k = box:GetAttribute("KitV2Scale") or 1
	local rt = st.recoilAt and (os.clock() - st.recoilAt) or 99
	local back = 0
	if rt < 0.05 then back = rt / 0.05 elseif rt < 0.4 then back = 1 - ease((rt - 0.05) / 0.35) end
	setJoint(w, rest, CFrame.new(0, 0, 0.35 * k * back))
	-- arcs
	if st.arcs then
		if os.clock() > st.arcs.untilAt then
			for _, b in ipairs(st.arcs.beams) do b:Destroy() end
			st.arcs = nil
		else
			for _, b in ipairs(st.arcs.beams) do
				b.CurveSize0 = (math.random() - 0.5) * 0.9 * k
				b.CurveSize1 = (math.random() - 0.5) * 0.9 * k
				b.Transparency = NumberSequence.new(math.random() < 0.2 and 0.7 or 0)
			end
		end
	end
end

-- stun arcs on any dino hit by the cannon
local stunArcs = {} -- [char] = {beams, atts, untilAt, nextAt}
local function stunStart(char)
	local dur = tonumber(char:GetAttribute("ScreechStunTime")) or 1.1
	if dur <= 0 then return end
	if hiddenToMe(char) then return end
	local parts = {}
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Size.Magnitude > 1 and d.Name ~= "HumanoidRootPart" and not d:FindFirstAncestor("Hitboxes") then
			parts[#parts + 1] = d
		end
	end
	if #parts < 2 then return end
	local s = stunArcs[char]
	if s then s.untilAt = os.clock() + dur return end
	s = {parts = parts, atts = {}, beams = {}, untilAt = os.clock() + dur, nextAt = 0}
	for i = 1, 24 do
		local a = Instance.new("Attachment")
		a.Name = "KitStunAt"
		a.Parent = parts[math.random(1, #parts)]
		s.atts[i] = a
	end
	for i = 1, 12 do s.beams[i] = arcBeam(s.atts[i * 2 - 1], s.atts[i * 2], 0.22, i % 2 == 0 and C.cyan or C.cyanCore) end
	stunArcs[char] = s
	note("cannon", "stun")
end
local function stunStep()
	local c = os.clock()
	for char, s in pairs(stunArcs) do
		if c > s.untilAt or not char.Parent then
			for _, a in ipairs(s.atts) do a:Destroy() end
			stunArcs[char] = nil
		elseif c >= s.nextAt then
			s.nextAt = c + 0.07
			for i = 1, #s.atts, 2 do -- each arc crawls over one body part (both ends on its surface)
				local p = s.parts[math.random(1, #s.parts)]
				if p.Parent then
					local h = p.Size / 2
					-- one end on a face of the part, the other jumps 0.6-1.4 studs off it (so no arc hides inside the body)
					local v = Vector3.new((math.random() * 2 - 1) * h.X, (math.random() * 2 - 1) * h.Y, (math.random() * 2 - 1) * h.Z)
					local nrm
					local ax, sg = math.random(1, 3), (math.random() < 0.5 and -1 or 1)
					if ax == 1 then v = Vector3.new(h.X * sg, v.Y, v.Z) nrm = Vector3.new(sg, 0, 0)
					elseif ax == 2 then v = Vector3.new(v.X, h.Y * sg, v.Z) nrm = Vector3.new(0, sg, 0)
					else v = Vector3.new(v.X, v.Y, h.Z * sg) nrm = Vector3.new(0, 0, sg) end
					local jit = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
					for j = i, i + 1 do
						local a = s.atts[j]
						if a.Parent ~= p then a.Parent = p end
						a.Position = (j == i) and v or (v + nrm * (0.6 + math.random() * 0.8) + jit)
					end
				end
			end
			for _, b in ipairs(s.beams) do
				b.CurveSize0, b.CurveSize1 = (math.random() - 0.5) * 1.6, (math.random() - 0.5) * 1.6
				b.Transparency = NumberSequence.new(math.random() < 0.25 and 1 or 0)
			end
		end
	end
end

-- ADRENALINE ----------------------------------------------------------------------------------------------------------
local function hosePath(box, side)
	local pts = {}
	local i = 1
	while true do
		local p = box:FindFirstChild("AD_Hose" .. side .. "_" .. i)
		if not p then break end
		local half = p.CFrame.RightVector * (p.Size.X / 2 - p.Size.Y / 2)
		local a, b = p.Position - half, p.Position + half
		if i == 1 then
			-- the vial end is the one nearer the vial base
			local base = box:FindFirstChild("AD_Base" .. side)
			if base and (b - base.Position).Magnitude < (a - base.Position).Magnitude then a, b = b, a end
			pts[#pts + 1] = a
		else
			local last = pts[#pts]
			if (b - last).Magnitude < (a - last).Magnitude then a, b = b, a end
		end
		pts[#pts + 1] = b
		i += 1
	end
	return pts
end
local function along(pts, f)
	if #pts < 2 then return pts[1] end
	local total = 0
	for i = 1, #pts - 1 do total += (pts[i + 1] - pts[i]).Magnitude end
	local d = f * total
	for i = 1, #pts - 1 do
		local s = (pts[i + 1] - pts[i]).Magnitude
		if d <= s then return pts[i]:Lerp(pts[i + 1], s > 0 and d / s or 0) end
		d -= s
	end
	return pts[#pts]
end
local function adrenalineStart(st, box)
	st.adSlamAt = os.clock()
	if hiddenToMe(st.char) then return end
	note("adrenaline", "inject")
	local k = box:GetAttribute("KitV2Scale") or 1
	local r = rootOf(st.char)
	if r then
		local g = groundBelow(r.Position, st.char)
		disc(g + Vector3.new(0, 0.12, 0), C.green, 2 * k, 14 * k, 0.6, 0.2)
		task.delay(0.18, function() disc(g + Vector3.new(0, 0.12, 0), C.greenCore, 2 * k, 10 * k, 0.5, 0.4) end)
	end
	for _, s in ipairs({"-1", "1"}) do
		local knob = box:FindFirstChild("AD_Knob" .. s)
		if knob then flash(knob.Position, C.greenCore, 0.3 * k, 1.2 * k, 0.18) end
	end
end
local function healCross(char, k)
	local r = rootOf(char)
	if not r then return end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(72, 72)
	bb.LightInfluence = 0
	bb.AlwaysOnTop = false
	bb.Adornee = r
	local off = Vector3.new((math.random() - 0.5) * 4 * k, 1 + math.random() * 2 * k, (math.random() - 0.5) * 4 * k)
	bb.StudsOffsetWorldSpace = off
	local tl = Instance.new("TextLabel")
	tl.BackgroundTransparency = 1
	tl.Size = UDim2.fromScale(1, 1)
	tl.Text = "+"
	tl.Font = Enum.Font.FredokaOne
	tl.TextScaled = true
	tl.TextColor3 = C.green
	tl.TextStrokeColor3 = Color3.fromRGB(20, 60, 24)
	tl.TextStrokeTransparency = 0
	tl.Parent = bb
	bb.Parent = player:FindFirstChildOfClass("PlayerGui") or fxFolder
	tween(bb, 0.9, {StudsOffsetWorldSpace = off + Vector3.new(0, 3.5 * k, 0)})
	tween(tl, 0.9, {TextTransparency = 1, TextStrokeTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Debris:AddItem(bb, 1)
end
local function adrenalineStep(st, box, dt, t)
	local char = st.char
	local untilAt = tonumber(char:GetAttribute("AdrenalineUntil")) or 0
	local dur = math.max(0.1, tonumber(char:GetAttribute("AdrenalineTime")) or 3)
	local readyAt = tonumber(char:GetAttribute("AdrenalineReadyAt")) or 0
	local startAt = untilAt - dur
	local active = t >= startAt and t < untilAt
	local level
	if active then level = 1 - clamp01((t - startAt) / dur)
	elseif t >= untilAt and t < readyAt then level = clamp01((t - untilAt) / math.max(0.1, readyAt - untilAt))
	else level = 1 end
	local k = box:GetAttribute("KitV2Scale") or 1
	-- fluid
	for _, s in ipairs({"-1", "1"}) do
		local fl = box:FindFirstChild("AD_Fluid" .. s)
		local g = box:FindFirstChild("KitGroup_AD_FluidRoot" .. s)
		if fl and g then
			fl:SetAttribute("KitFullLen", fl:GetAttribute("KitFullLen") or fl.Size.X)
			local full = fl:GetAttribute("KitFullLen")
			local len = math.max(0.03, full * level)
			if math.abs(fl.Size.X - len) > 0.002 then
				fl.Size = Vector3.new(len, fl.Size.Y, fl.Size.Z)
				fl.Position = g.Position + g.CFrame.UpVector * (len / 2) -- .Position: only the fluid moves
			end
			fl.Transparency = level < 0.04 and 1 or 0
		end
	end
	-- plungers: slam down at the start, ride up with the refill
	local slam = st.adSlamAt and clamp01((os.clock() - st.adSlamAt) / 0.1) or 1
	local down = active and slam or (1 - level)
	if not active and level >= 1 then down = 0 end
	for _, s in ipairs({"-1", "1"}) do
		local w, rest = joint(box, "AD_Plunger" .. s)
		setJoint(w, rest, CFrame.new(0, -0.32 * k * down, 0))
	end
	-- active: hose pulses, heartbeat glow, crosses
	local hidden = hiddenToMe(char)
	if active and not hidden then
		st.adPulses = st.adPulses or {}
		st.adNextPulse = st.adNextPulse or 0
		if os.clock() >= st.adNextPulse then
			st.adNextPulse = os.clock() + 0.14
			for _, s in ipairs({"-1", "1"}) do
				local p = fxPart(Enum.PartType.Ball, Vector3.one * 0.22 * k, CFrame.new(), C.greenCore, 0)
				table.insert(st.adPulses, {p = p, side = s, t0 = os.clock()})
			end
		end
		st.adNextCross = st.adNextCross or 0
		if os.clock() >= st.adNextCross then
			st.adNextCross = os.clock() + 0.22
			healCross(char, k)
		end
		if not (st.adHL and st.adHL.Parent) then
			local hl = Instance.new("Highlight")
			hl.Name = "KitAdrenalineGlow"
			hl.FillColor = C.green
			hl.OutlineColor = C.greenCore
			hl.DepthMode = Enum.HighlightDepthMode.Occluded
			hl.Adornee = char
			hl.Parent = fxFolder
			st.adHL = hl
		end
		local beat = (t - startAt) % 0.9
		local pulse = math.exp(-beat * 9) + 0.6 * math.exp(-math.max(0, beat - 0.18) * 9) * (beat > 0.18 and 1 or 0)
		st.adHL.FillTransparency = 0.8 - 0.5 * clamp01(pulse)
		st.adHL.OutlineTransparency = 0.6 - 0.5 * clamp01(pulse)
	elseif st.adHL then
		st.adHL:Destroy()
		st.adHL = nil
	end
	if st.adPulses then
		local paths = {}
		for i = #st.adPulses, 1, -1 do
			local q = st.adPulses[i]
			local f = (os.clock() - q.t0) / 0.38
			if f >= 1 or not active then
				q.p:Destroy()
				table.remove(st.adPulses, i)
			else
				paths[q.side] = paths[q.side] or hosePath(box, q.side)
				local pos = along(paths[q.side], f)
				if pos then q.p.CFrame = CFrame.new(pos) end
			end
		end
	end
end

-- SHIELD --------------------------------------------------------------------------------------------------------------
local function bubbleCF(st)
	local r = rootOf(st.char)
	if not (r and st.shOffset) then return nil end
	return r.CFrame * st.shOffset
end
local function shieldUp(st, box)
	note("shield", "up")
	local char = st.char
	local r = rootOf(char)
	if not r then return end
	local cf, size = char:GetBoundingBox()
	st.shOffset = r.CFrame:ToObjectSpace(cf)
	st.shSize = size * 1.12
	if st.shBubble then st.shBubble:Destroy() end
	local b = fxPart(Enum.PartType.Block, st.shSize * 0.3, cf, C.shield, 0, Enum.Material.ForceField)
	b.Name = "KitShieldBubble"
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = b
	st.shBubble = b
	st.shUpAt = os.clock()
	local k = box:GetAttribute("KitV2Scale") or 1
	for _, s in ipairs({"L", "R"}) do
		local lens = box:FindFirstChild("SH_Lens" .. s)
		if lens then flash(lens.Position, C.blueCore, 0.3 * k, 1.6 * k, 0.2) end
	end
end
local function shieldBlock(st)
	if not st.shBubble then return end
	note("shield", "block")
	st.shBlockAt = os.clock()
	local cf = bubbleCF(st)
	if cf then
		burstAt(cf.Position, ColorSequence.new(C.blueCore, C.blue), 24, 22, 0.4, 0.4, SPARK)
	end
end
local function shieldShatter(st)
	local b = st.shBubble
	st.shBubble = nil
	if not b then return end
	note("shield", "shatter")
	local cf, size = b.CFrame, b.Size
	b:Destroy()
	if hiddenToMe(st.char) then return end
	for i = 1, 16 do
		local dir = Vector3.new(math.random() * 2 - 1, math.random() * 1.6 - 0.4, math.random() * 2 - 1)
		if dir.Magnitude < 0.05 then dir = Vector3.new(0, 1, 0) end
		dir = dir.Unit
		local pos = cf * (cf:VectorToObjectSpace(dir) * size / 2)
		local sh = fxPart(Enum.PartType.Cylinder, Vector3.new(0.08, 0.9, 0.9), CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, math.rad(90), 0), C.blue, 0.1)
		tween(sh, 0.55, {CFrame = sh.CFrame + dir * (6 + math.random() * 5) + Vector3.new(0, -2, 0), Transparency = 1, Size = Vector3.new(0.05, 0.3, 0.3)})
		Debris:AddItem(sh, 0.6)
	end
	local fb = fxPart(Enum.PartType.Block, size, cf, C.blueCore, 0.2, Enum.Material.ForceField) -- soft blue pop
	local fm = Instance.new("SpecialMesh")
	fm.MeshType = Enum.MeshType.Sphere
	fm.Parent = fb
	tween(fb, 0.25, {Size = size * 1.25, Transparency = 1})
	Debris:AddItem(fb, 0.3)
end
local function shieldStep(st, box, dt, t)
	local char = st.char
	local untilAt = tonumber(char:GetAttribute("EnergyShieldUntil")) or 0
	local up = t < untilAt and (tonumber(char:GetAttribute("EnergyShieldStartedAt")) or 0) <= t
	if up and not st.shBubble then shieldUp(st, box) end
	if not up and st.shBubble then shieldShatter(st) end
	st.shFlare = lerp(st.shFlare or 0, up and 1 or 0, clamp01(dt * (up and 16 or 6)))
	for _, s in ipairs({"L", "R"}) do
		local sign = s == "L" and 1 or -1
		for i = 0, 1 do
			local w, rest = joint(box, "SH_FinHinge" .. s .. i)
			setJoint(w, rest, CFrame.Angles(0, 0, math.rad(55) * sign * st.shFlare))
		end
		local lens = box:FindFirstChild("SH_Lens" .. s)
		if lens then setColor(lens, up and C.blue:Lerp(C.blueCore, 0.5 + 0.5 * math.sin(t * 9)) or baseColor(lens)) end
	end
	local b = st.shBubble
	if b then
		local cf = bubbleCF(st)
		local ut = os.clock() - (st.shUpAt or 0)
		local sc = ut < 0.12 and lerp(0.3, 1.08, ut / 0.12) or (ut < 0.22 and lerp(1.08, 1, (ut - 0.12) / 0.1) or 1)
		local bt = os.clock() - (st.shBlockAt or -9)
		if bt < 0.25 then sc = sc * (1 + 0.06 * (1 - bt / 0.25)) end
		local size = st.shSize * sc
		if b.Size ~= size then b.Size = size end
		if cf then b.CFrame = cf end
		local left = untilAt - t
		local flicker = (left < 0.5 and math.floor(t * 20) % 2 == 0) and 0.6 or 0
		b.Color = bt < 0.2 and C.white:Lerp(C.shield, bt / 0.2) or C.shield
		b.Transparency = flicker
	end
end

-- CLOAK ---------------------------------------------------------------------------------------------------------------
local function cloakScan(st)
	note("cloak", "scan")
	local char = st.char
	local cf, size = char:GetBoundingBox()
	local r = rootOf(char)
	if not r then return end
	local look = r.CFrame.LookVector
	-- the root's look is the model's -Z rotated; use the head side as "front"
	local head = char:FindFirstChild("Head")
	local hr = head and head:FindFirstChild("Root")
	if hr then
		local d = hr.Position - cf.Position
		d = Vector3.new(d.X, 0, d.Z)
		if d.Magnitude > 0.5 then look = d.Unit end
	end
	local halfLen = math.max(size.X, size.Z) / 2
	local radius = size.Y * 0.62
	local n = 20
	local segs = {}
	for i = 1, n do
		segs[i] = fxPart(Enum.PartType.Block, Vector3.new(0.12, 0.12, 2 * math.pi * radius / n * 1.1), CFrame.new(), C.cloak, 0)
	end
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		local f = (os.clock() - t0) / 0.5
		if f >= 1 or not char.Parent then
			con:Disconnect()
			for _, s in ipairs(segs) do s:Destroy() end
			return
		end
		local c2 = char:GetBoundingBox()
		local center = c2.Position + look * lerp(halfLen, -halfLen, ease(f))
		local base = CFrame.lookAt(center, center + look)
		for i, s in ipairs(segs) do
			local a = (i / n) * 2 * math.pi
			s.CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(0, radius, 0) * CFrame.Angles(0, math.rad(90), 0)
			s.Transparency = f > 0.8 and (f - 0.8) / 0.2 or 0
		end
	end)
end
local function cloakEnd(st)
	if hiddenToMe(st.char) then return end
	note("cloak", "decloak")
	local cf, size = st.char:GetBoundingBox()
	for i = 1, 3 do
		local p = cf * Vector3.new((math.random() - 0.5) * size.X * 0.6, (math.random() - 0.5) * size.Y * 0.6, (math.random() - 0.5) * size.Z * 0.6)
		burstAt(p, ColorSequence.new(C.white, C.cloak), 16, 10, 0.35, 0.6, SPARK)
	end
end
local function cloakStep(st, box, dt, t)
	local char = st.char
	local cloaked = (tonumber(char:GetAttribute("CloakedUntil")) or 0) > t
	if st.wasCloaked and not cloaked then cloakEnd(st) end
	st.wasCloaked = cloaked
	for _, s in ipairs({"L", "R"}) do
		for i = 0, 4 do
			local lens = box:FindFirstChild("CL_Lens" .. s .. i)
			if lens then setColor(lens, cloaked and C.white:Lerp(C.cloak, 0.4 + 0.3 * math.sin(t * 8 + i)) or baseColor(lens)) end
		end
	end
	local tip = box:FindFirstChild("CL_MastTip")
	if tip then setColor(tip, (cloaked and math.floor(t * 4) % 2 == 0) and C.white or baseColor(tip)) end
end

-- BLADE ---------------------------------------------------------------------------------------------------------------
local function isEdge(n) return n:sub(-1) == "e" or n:sub(-4) == "_tip" or n:find("Light") ~= nil or n:find("ToeTip") ~= nil end
local function bladeFlare(st)
	if hiddenToMe(st.char) then return end
	note("blade", "flare")
	st.bladeFlareAt = os.clock()
end
local function bladeRake(st, box)
	if hiddenToMe(st.char) then return end
	note("blade", "rake")
	local k = box:GetAttribute("KitV2Scale") or 1
	local r = rootOf(st.char)
	for _, side in ipairs({"L", "R"}) do
		local tip = box:FindFirstChild("BC_Blade" .. side .. "1_tip")
		local knuckle = box:FindFirstChild("BC_Knuckle" .. side)
		if tip and knuckle and r then
			local center = knuckle.Position
			local radius = math.max(0.8 * k, (tip.Position - center).Magnitude)
			local side3 = r.CFrame.RightVector
			local fwd = (tip.Position - center)
			fwd = (fwd - side3 * fwd:Dot(side3))
			if fwd.Magnitude < 0.01 then fwd = r.CFrame.LookVector end
			fwd = fwd.Unit
			local up = side3:Cross(fwd)
			local n = 9
			for i = 0, n - 1 do
				local a0 = math.rad(-70 + 140 * i / n)
				local a1 = math.rad(-70 + 140 * (i + 1) / n)
				local p0 = center + (fwd * math.cos(a0) + up * math.sin(a0)) * radius * 1.7
				local p1 = center + (fwd * math.cos(a1) + up * math.sin(a1)) * radius * 1.7
				local len = (p1 - p0).Magnitude
				local wdt = 0.3 * k * (1 - math.abs(i - n / 2) / n)
				local seg = fxPart(Enum.PartType.Block, Vector3.new(wdt, wdt * 0.6, len), CFrame.lookAt((p0 + p1) / 2, p1), i % 2 == 0 and C.hot or C.blade, 0)
				local delay = i * 0.012
				seg.Transparency = 1
				task.delay(delay, function()
					if seg.Parent then
						seg.Transparency = 0
						tween(seg, 0.2, {Transparency = 1, Size = seg.Size * Vector3.new(0.4, 0.4, 1)})
					end
				end)
				Debris:AddItem(seg, 0.3 + delay)
			end
			burstAt(tip.Position, ColorSequence.new(C.hot, C.blade), 12, 18 * k, 0.2 * k, 0.32, SPARK)
		end
	end
end
local function bladeStep(st, box, dt, t)
	local ft = st.bladeFlareAt and (os.clock() - st.bladeFlareAt) or 99
	if ft > 1.2 and st.bladeCool then return end
	st.bladeCool = ft > 1.2
	local f = ft < 0.12 and 1 or clamp01(1 - (ft - 0.12) / 1)
	for _, p in ipairs(box:GetChildren()) do
		if p:IsA("BasePart") and isEdge(p.Name) then
			setColor(p, baseColor(p):Lerp(C.hot, f))
		end
	end
end

-- MICRO MISSILES (v1.1) ------------------------------------------------------------------------------------------------
local MM_OPEN, MM_STAGGER = 0.25, 0.12
local function missileParts(box, i)
	local list = {}
	for _, p in ipairs(box:GetChildren()) do
		if p:IsA("BasePart") and p.Name:sub(1, 9) == ("Missile" .. i .. "_") then list[#list + 1] = p end
	end
	return list
end
local function missilesStep(st, box, dt, t)
	local char = st.char
	local k = box:GetAttribute("KitV2Scale") or 1
	local started = tonumber(char:GetAttribute("MicroStartedAt"))
	local ft = started and (t - started) or 99
	local n = math.clamp(math.floor(tonumber(char:GetAttribute("MicroCount")) or 4), 1, 4)
	local cd = math.max(0.5, tonumber(char:GetAttribute("MicroCooldown")) or 14)
	local readyAt = tonumber(char:GetAttribute("MicroReadyAt")) or 0
	local prog = clamp01(1 - (readyAt - t) / cd)
	-- cover + tilt
	local lastOut = MM_OPEN + (n - 1) * MM_STAGGER
	local open = 0
	if ft >= 0 and ft < 0.18 then open = ease(ft / 0.18)
	elseif ft >= 0.18 and ft < lastOut + 0.8 then open = 1
	elseif ft >= lastOut + 0.8 and ft < lastOut + 1.1 then open = 1 - ease((ft - lastOut - 0.8) / 0.3) end
	local w, rest = joint(box, "Pod_ShutterPivot")
	setJoint(w, rest, CFrame.Angles(math.rad(110 * open), 0, 0))
	local tilt = 0
	if ft >= 0 and ft < 0.2 then tilt = ease(ft / 0.2) elseif ft >= 0.2 and ft < 1.2 then tilt = 1 elseif ft >= 1.2 and ft < 1.6 then tilt = 1 - ease((ft - 1.2) / 0.4) end
	local wp, rp = joint(box, "Pod_Pivot")
	setJoint(wp, rp, CFrame.Angles(math.rad(16 * tilt), 0, 0))
	-- missiles: gone once fired, back one by one as the recharge fills
	st.mmShown = st.mmShown or {true, true, true, true}
	local hidden = hiddenToMe(char)
	for i = 0, 3 do
		local fired = ft >= 0 and ft < cd + 1 and i < n and ft >= MM_OPEN + i * MM_STAGGER
		local loaded = (not fired) or prog >= (i + 1) / 4
		if fired and prog >= 1 then loaded = true end
		if not loaded or st.mmShown[i + 1] ~= loaded then -- every frame while hidden (CloakFX's restore puts LTM back to 0)
			for _, p in ipairs(missileParts(box, i)) do p.LocalTransparencyModifier = loaded and 0 or 1 end
		end
		if st.mmShown[i + 1] ~= loaded then
			st.mmShown[i + 1] = loaded
			if not loaded and not hidden and ft < lastOut + 0.3 then
				local hole = box:FindFirstChild("Pod_TubeHole" .. i)
				local shell = box:FindFirstChild("Pod_Shell")
				if hole then
					local fwd = shell and shell.CFrame.LookVector or Vector3.zero
					flash(hole.Position + fwd * 0.2 * k, C.hot, 0.3 * k, 1.4 * k, 0.14)
					burstAt(hole.Position + fwd * 0.3 * k, ColorSequence.new(C.steam), 6, 6 * k, 0.8 * k, 0.6, SMOKE)
				end
			end
		end
		local light = box:FindFirstChild("Pod_AmmoLight" .. i)
		if light then
			setColor(light, loaded and baseColor(light) or C.dark)
			setMat(light, loaded and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		end
	end
	-- heat vents
	local heat = (ft >= 0 and ft < 3) and clamp01(1 - (ft - 0.4) / 2.6) or 0
	for i = 0, 2 do
		local v = box:FindFirstChild("Pod_Vent" .. i)
		if v then
			if heat > 0.05 then setMat(v, Enum.Material.Neon) setColor(v, C.dark:Lerp(C.glow, heat))
			else setMat(v, Enum.Material.SmoothPlastic) setColor(v, baseColor(v)) end
		end
	end
end
local function microBoom(p)
	if not on("Missiles") then return end
	note("missiles", "boom")
	local pos = p.Position
	flash(pos, C.hot, 0.6, 4.2, 0.22)
	flash(pos, C.orange, 1, 5.5, 0.32)
	burstAt(pos, ColorSequence.new(C.hot, C.orange), 14, 22, 0.5, 0.35, SPARK)
	burstAt(pos, ColorSequence.new(Color3.fromRGB(90, 90, 96)), 8, 7, 2.2, 0.9, SMOKE)
	for i = 1, 6 do
		local d = fxPart(Enum.PartType.Block, Vector3.one * (0.25 + math.random() * 0.25), CFrame.new(pos) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), C.slate, 0, Enum.Material.SmoothPlastic)
		local v = Vector3.new(math.random() - 0.5, 0.6 + math.random(), math.random() - 0.5).Unit * (6 + math.random() * 6)
		tween(d, 0.5, {CFrame = d.CFrame + v, Transparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		Debris:AddItem(d, 0.55)
	end
	local g = groundBelow(pos + Vector3.new(0, 1, 0), fxFolder)
	if (pos - g).Magnitude < 6 then disc(g + Vector3.new(0, 0.1, 0), C.orange, 1, 7, 0.35, 0.3) end
	local dealt = tonumber(p:GetAttribute("MicroDamage")) or 0
	if dealt > 0 then
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(70, 46)
		bb.LightInfluence = 0
		bb.AlwaysOnTop = true
		local anchor = fxPart(Enum.PartType.Ball, Vector3.one * 0.1, CFrame.new(pos + Vector3.new(0, 1.5, 0)), C.white, 1)
		bb.Adornee = anchor
		local tl = Instance.new("TextLabel")
		tl.BackgroundTransparency = 1
		tl.Size = UDim2.fromScale(1, 1)
		tl.Text = tostring(math.floor(dealt + 0.5))
		tl.Font = Enum.Font.FredokaOne
		tl.TextScaled = true
		tl.TextColor3 = Color3.fromRGB(255, 235, 200)
		tl.TextStrokeColor3 = Color3.fromRGB(150, 30, 20)
		tl.TextStrokeTransparency = 0
		tl.Parent = bb
		bb.Parent = player:FindFirstChildOfClass("PlayerGui") or fxFolder
		tween(anchor, 0.8, {CFrame = anchor.CFrame + Vector3.new(0, 3, 0)})
		tween(tl, 0.8, {TextTransparency = 1, TextStrokeTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Debris:AddItem(bb, 0.85)
		Debris:AddItem(anchor, 0.85)
	end
end

-- MINES ---------------------------------------------------------------------------------------------------------------
-- the kit mine in its own space (SM_Mine0 pivot = origin; Roblox axes; sizes of RaptorKitLooksV2 1.0 x MINE_SCALE)
local MINE_PARTS = {
	{n = "Body", shape = "C", d = 0.578, h = 0.17, y = 0, c = "slate", m = Enum.Material.Metal},
	{n = "Dome", shape = "C", d = 0.289, h = 0.068, y = 0.102, c = "dark", m = Enum.Material.Metal},
	{n = "Core", shape = "C", d = 0.187, h = 0.034, y = 0.145, c = "core", m = Enum.Material.Neon},
	{n = "LED", shape = "B", s = Vector3.new(0.06, 0.04, 0.06), x = 0.202, y = 0.085, c = "led", m = Enum.Material.Neon},
}
local MINE_LEGS = { -- hinge position (x, y, z) and yaw (degrees) of the hinge's +X (the leg points along it)
	{0.225, -0.042, -0.13, 30}, {-0.225, -0.042, -0.13, 150}, {0, -0.042, 0.26, -90},
}
local mines = {} -- [model] = state
local mineCount = 0
local function mineColors(model)
	local mine = model:GetAttribute("MineOwner") == player.Name
	return mine and C.mineBlue or C.mineRed
end
local function buildMine(model)
	local S = MINE_SCALE
	local st = {model = model, parts = {}, legs = {}, t0 = os.clock()}
	local main = mineColors(model)
	for _, d in ipairs(MINE_PARTS) do
		local col = d.c == "slate" and C.slate or (d.c == "dark" and C.dark or main)
		local p
		if d.shape == "C" then
			p = fxPart(Enum.PartType.Cylinder, Vector3.new(d.h * S, d.d * S, d.d * S), CFrame.new(), col, 0, d.m)
		else
			p = fxPart(Enum.PartType.Block, d.s * S, CFrame.new(), col, 0, d.m)
		end
		p.CastShadow = d.m ~= Enum.Material.Neon
		p.Name = "KitMine_" .. d.n
		st.parts[#st.parts + 1] = {p = p, d = d}
	end
	-- rim: ring of boxes
	local n = 12
	local rad, tube = (0.323 - 0.0325) * S, 0.065 * S
	for i = 0, n - 1 do
		local a = i / n * 2 * math.pi
		local p = fxPart(Enum.PartType.Block, Vector3.new(tube, tube, 2 * math.pi * rad / n * 1.1), CFrame.new(), C.steel, 0, Enum.Material.Metal)
		p.Name = "KitMine_Rim"
		st.parts[#st.parts + 1] = {p = p, rim = a, rad = rad}
	end
	for _, L in ipairs(MINE_LEGS) do
		local p = fxPart(Enum.PartType.Block, Vector3.new(0.255, 0.043, 0.051) * S, CFrame.new(), Color3.fromRGB(123, 133, 144), 0, Enum.Material.Metal)
		p.Name = "KitMine_Leg"
		st.legs[#st.legs + 1] = {p = p, L = L}
	end
	for _, nm in ipairs({"Base", "Ring", "Mast", "Light"}) do
		local q = model:FindFirstChild(nm)
		if q and q:IsA("BasePart") then q.LocalTransparencyModifier = 1 end
	end
	mines[model] = st
	mineCount += 1
	player:SetAttribute("RaptorKitFXMines", mineCount)
	note("mine", "drawn")
	return st
end
local function dropMine(model)
	local st = mines[model]
	if not st then return end
	for _, q in ipairs(st.parts) do q.p:Destroy() end
	for _, q in ipairs(st.legs) do q.p:Destroy() end
	if st.ringPulse then st.ringPulse:Destroy() end
	mines[model] = nil
	if model.Parent then
		for _, nm in ipairs({"Base", "Ring", "Mast", "Light"}) do
			local q = model:FindFirstChild(nm)
			if q and q:IsA("BasePart") then q.LocalTransparencyModifier = 0 end
		end
	end
end
local function nearDino(pos, ownerName, dist)
	for _, plr in ipairs(Players:GetPlayers()) do
		local ch = plr.Character
		if ch and plr.Name ~= ownerName then
			local r = rootOf(ch)
			if r and (r.Position - pos).Magnitude < dist then return true end
		end
	end
	local island = workspace:FindFirstChild("DinoIsland")
	local bots = island and island:FindFirstChild("Bots", true)
	if bots then
		for _, b in ipairs(bots:GetChildren()) do
			if b:IsA("Model") and b.Name ~= ownerName then
				local ok, piv = pcall(b.GetPivot, b)
				if ok and (piv.Position - pos).Magnitude < dist then return true end
			end
		end
	end
	return false
end
local function mineStep(model, st, t)
	local base = model:FindFirstChild("Base")
	if not (base and base:IsA("BasePart")) then return end
	local S = MINE_SCALE
	local state = model:GetAttribute("MineState")
	local landed = state == "arming" or state == "armed"
	if landed and not st.landedAt then
		st.landedAt = os.clock()
		disc(base.Position - Vector3.new(0, 0.15, 0), C.dust, 1.5, 7, 0.35, 0.3, Enum.Material.SmoothPlastic)
	end
	local spin = landed and (st.yaw or 0) or (os.clock() - st.t0) * 9
	st.yaw = spin
	local center = base.Position + Vector3.new(0, landed and 0.35 or 0, 0)
	local frame = CFrame.new(center) * CFrame.Angles(0, spin, 0)
	local cyl = CFrame.Angles(0, 0, math.rad(90))
	local main = mineColors(model)
	local blinkOn = true
	if state == "armed" then
		local fast = nearDino(center, model:GetAttribute("MineOwner"), 9)
		local per = fast and 0.2 or 0.8
		blinkOn = (os.clock() % per) < per * 0.5
		if os.clock() >= (st.nextRing or 0) then
			st.nextRing = os.clock() + 1.1
			disc(base.Position - Vector3.new(0, 0.18, 0), main, 1, 12, 0.9, 0.35)
		end
	elseif state == "arming" then
		blinkOn = (os.clock() % 0.3) < 0.15
	end
	for _, q in ipairs(st.parts) do
		if q.rim then
			q.p.CFrame = frame * CFrame.Angles(0, q.rim, 0) * CFrame.new(q.rad, 0, 0)
		else
			local d = q.d
			local cf = frame * CFrame.new((d.x or 0) * S, d.y * S, 0)
			q.p.CFrame = d.shape == "C" and (cf * cyl) or cf
			if d.c == "led" then q.p.Color = blinkOn and main or C.dark end
			if d.c == "core" then q.p.Color = main end
		end
	end
	local dep = st.landedAt and ease((os.clock() - st.landedAt) / 0.18) or 0
	for _, g in ipairs(st.legs) do
		local L = g.L
		local hinge = frame * CFrame.new(L[1] * S, L[2] * S, L[3] * S) * CFrame.Angles(0, math.rad(L[4]), 0)
		local leg = hinge * CFrame.Angles(0, 0, math.rad(-38 * dep)) * CFrame.new(0.1275 * S, 0, 0)
		g.p.CFrame = leg
	end
end
local function mineBurst(p)
	if not on("Mine") then return end
	note("mine", "blast")
	local pos = p.Position
	local col = p:GetAttribute("MineOwner") == player.Name and C.mineBlue or C.mineRed
	local dome = fxPart(Enum.PartType.Ball, Vector3.one * 2, CFrame.new(pos), col, 0.1, Enum.Material.ForceField)
	tween(dome, 0.42, {Size = Vector3.one * 13, Transparency = 1})
	Debris:AddItem(dome, 0.5)
	local g = groundBelow(pos + Vector3.new(0, 1, 0), fxFolder)
	disc(g + Vector3.new(0, 0.1, 0), col, 2, 18, 0.5, 0.2)
	local center = fxPart(Enum.PartType.Ball, Vector3.one * 0.3, CFrame.new(pos), col, 1)
	local a0 = Instance.new("Attachment")
	a0.Parent = center
	for i = 1, 6 do
		local ang = (i / 6) * 2 * math.pi + math.random() * 0.5
		local endP = fxPart(Enum.PartType.Ball, Vector3.one * 0.2, CFrame.new(g + Vector3.new(math.cos(ang) * 6, 0.2, math.sin(ang) * 6)), col, 1)
		local a1 = Instance.new("Attachment")
		a1.Parent = endP
		local b = arcBeam(a0, a1, 0.25, C.white:Lerp(col, 0.4))
		b.CurveSize0, b.CurveSize1 = (math.random() - 0.5) * 6, (math.random() - 0.5) * 6
		task.delay(0.08, function() if b.Parent then b.CurveSize0, b.CurveSize1 = (math.random() - 0.5) * 6, (math.random() - 0.5) * 6 end end)
		Debris:AddItem(endP, 0.22)
	end
	Debris:AddItem(center, 0.22)
end

-- tracking ------------------------------------------------------------------------------------------------------------
local WATCH = {
	DashStartedAt = function(st) local b = boxOf(st, "thrusters") if b and on("Thrusters") then thrustersIgnite(st, b) end end,
	ScreechStartedAt = function(st) local b = boxOf(st, "cannon") if b and on("Cannon") then cannonFire(st, b) end end,
	AdrenalineUntil = function(st)
		local b = boxOf(st, "adrenaline")
		local u = tonumber(st.char:GetAttribute("AdrenalineUntil")) or 0
		if b and on("Adrenaline") and u > now() then adrenalineStart(st, b) end
	end,
	EnergyShieldBlockAt = function(st) if on("Shield") then shieldBlock(st) end end,
	CloakStartedAt = function(st)
		local b = boxOf(st, "cloak")
		if b and on("Cloak") and (tonumber(st.char:GetAttribute("CloakedUntil")) or 0) > now() then cloakScan(st) end
	end,
	PounceStartedAt = function(st) local b = boxOf(st, "blade") if b and on("Blade") then bladeFlare(st) end end,
	PounceLatchTicks = function(st, old, new)
		local b = boxOf(st, "blade")
		if b and on("Blade") and (tonumber(new) or 0) > (tonumber(old) or 0) then bladeRake(st, b) end
	end,
	PounceHitCount = function(st, old, new)
		local b = boxOf(st, "blade")
		if b and on("Blade") and (tonumber(new) or 0) > (tonumber(old) or 0) then bladeRake(st, b) end
	end,
}
local function track(char)
	if chars[char] or not char:IsA("Model") then return end
	local st = {char = char, boxes = {}, last = {}}
	chars[char] = st
	for a, fn in pairs(WATCH) do
		st.last[a] = char:GetAttribute(a)
		char:GetAttributeChangedSignal(a):Connect(function()
			local old = st.last[a]
			local new = char:GetAttribute(a)
			st.last[a] = new
			if script:GetAttribute("RaptorKitFXEnabled") == false then return end
			local ok, err = pcall(fn, st, old, new)
			if not ok then warn("RaptorKitV2FX " .. a .. ": " .. tostring(err)) end
		end)
	end
	char:GetAttributeChangedSignal("ScreechHitAt"):Connect(function()
		if on("Cannon") then pcall(stunStart, char) end
	end)
	char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then
			if st.shBubble then st.shBubble:Destroy() end
			if st.adHL then st.adHL:Destroy() end
			chars[char] = nil
		end
	end)
end
local function scanHumanoid(h)
	task.defer(function()
		local ch = h.Parent
		if ch and ch:IsA("Model") then track(ch) end
	end)
end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then scanHumanoid(d)
	elseif d:IsA("Model") and d.Name == "ShockMine" and d.Parent == workspace then
		task.defer(function() if d.Parent and on("Mine") and not mines[d] then pcall(buildMine, d) end end)
	elseif d:IsA("BasePart") and d.Name == "MineBurst" and d.Parent == workspace then
		task.defer(function() pcall(mineBurst, d) end)
	elseif d:IsA("BasePart") and d.Name == "MicroBoom" and d.Parent and d.Parent.Name == "MicroMissileFX" then -- v1.1
		task.defer(function() pcall(microBoom, d) end)
	end
end)
workspace.ChildRemoved:Connect(function(c) if mines[c] then dropMine(c) end end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") then scanHumanoid(d) end
end
for _, c in ipairs(workspace:GetChildren()) do
	if c:IsA("Model") and c.Name == "ShockMine" then task.defer(function() if on("Mine") then pcall(buildMine, c) end end) end
end

local STEPS = {
	{key = "thrusters", flag = "Thrusters", fn = thrustersStep},
	{key = "cannon", flag = "Cannon", fn = cannonStep},
	{key = "adrenaline", flag = "Adrenaline", fn = adrenalineStep},
	{key = "shield", flag = "Shield", fn = shieldStep},
	{key = "cloak", flag = "Cloak", fn = cloakStep},
	{key = "blade", flag = "Blade", fn = bladeStep},
	{key = "missiles", flag = "Missiles", fn = missilesStep}, -- v1.1
}
local wasOn = {}
local lastCount = -1
RunService.RenderStepped:Connect(function(dt)
	local t = now()
	local cam = workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.zero
	local count = 0
	for char, st in pairs(chars) do
		local r = rootOf(char)
		local any = false
		if r and (r.Position - camPos).Magnitude < DRAW_DIST then
			for _, s in ipairs(STEPS) do
				local box = boxOf(st, s.key)
				if box then
					any = true
					local id = s.key
					if on(s.flag) then
						wasOn[box] = true
						local ok, err = pcall(s.fn, st, box, dt, t)
						if not ok and not st.warned then st.warned = true warn("RaptorKitV2FX " .. id .. ": " .. tostring(err)) end
					elseif wasOn[box] then
						wasOn[box] = nil
						resetBox(box)
						if id == "shield" and st.shBubble then st.shBubble:Destroy() st.shBubble = nil end
						if id == "adrenaline" and st.adHL then st.adHL:Destroy() st.adHL = nil end
					end
				end
			end
		end
		if any then count += 1 end
	end
	if count ~= lastCount then
		lastCount = count
		player:SetAttribute("RaptorKitFXChars", count)
	end
	stunStep()
	for model, st in pairs(mines) do
		if not model.Parent or not on("Mine") then dropMine(model)
		else
			local ok, err = pcall(mineStep, model, st, t)
			if not ok and not st.warned then st.warned = true warn("RaptorKitV2FX mine: " .. tostring(err)) end
		end
	end
end)
