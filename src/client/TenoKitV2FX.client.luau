-- TenoKitV2FX v1.0 (Mecha Dino Arena) — Teno Kit v1.0 pass 2: the effects of the new Teno part looks (LocalScript in
-- StarterPlayerScripts; every client draws every Teno within DRAW_DIST). Kepu 2026-12-07 21:05 "Build" (mockup
-- docs/mockups/teno_kit_v1.0, artifact FKo7FxS8teST5hdLwx2WsS). Same approach as HerreraKitV2FX 1.0. Additive: it only moves
-- the KitV2_<key> rigs (KitJoint_<rig> welds, from KitRestC0) and recolours / hides kit pieces locally; every move script,
-- TenoMovesFX and TenoPartsAnim run as before. Reads the character stamps of TenoMovesServer / JumpServer:
--   tgrab (Pincer Tail): TenoGrabStartedAt -> the jaws open 30 deg (TG_JawL / TG_JawR about their up axis) and the amber lamps
--     heat; TenoGrabCatchAt -> they clamp (-12 deg) with an amber flash at the head; TenoGrabThrowAt / TenoGrabHeldUntil ->
--     they open again and settle. No catch within 1.2 s -> they close.
--   tmortar (Back Cannon): TenoMortarStartedAt -> the breech vent and muzzle glow heat; TenoMortarFiredAt -> the tube kicks
--     10 deg (TM_Elev), an orange flash and sparks at the bore, both rack boulders vanish for ROCK_RELOAD (2.4) s.
--   tstomp (Quake Hooves): TenoStompStartedAt -> the magma vents heat up to TenoStompAt; TenoStompAt -> a flash and sparks at
--     both soles, the vents cool over 1 s.
--   tbellow (Shriek Sacs): TenoBellowStartedAt -> the horn rings and resonator flare and pulse green; TenoBellowAt -> green
--     sound rings pour out of both horns for 1 s.
--   tchallenge (Alarm Beacon): the reflector turns (60 deg/s); TenoChallengeStartedAt -> it spins up (900 deg/s) and the core,
--     brow lamps and antenna tip blink red; TenoChallengeAt -> a red flash at the beacon.
--   tleap (Chicken-Leg Rams): JumpStartedAt / TenoLeapStartedAt -> the coils flare yellow with sparks at take-off;
--     TenoLeapLandedAt -> the heel lights flash.
--   tmud (Shield Mane): TenoMudCoatAt until TenoMudEndedAt / TenoMudUntil -> the fin tips, neck fin and nodes burn purple;
--     TenoMudBlockAt -> full glow and a purple flash at the spine plate.
--   Hide: every old piece marked KitV2Hidden by TenoKitV2Server is held at LocalTransparencyModifier 1 every frame
--     (TenoPartsAnim sets some old pieces' Transparency locally).
-- Switches (script attributes, default true, read every frame): TenoKitFXEnabled, TenoKitFX<Key>Enabled (Tgrab, Tmortar,
--   Tstomp, Tbellow, Tchallenge, Tleap, Tmud, Hide); a part turned off puts its kit back to the rest look.
-- Diagnostics (LocalPlayer): TenoKitFXVersion, TenoKitFXChars (Tenos drawn), TenoKitFXEvents (count), TenoKitFXLast
--   ("<key>:<event>").
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
local player = Players.LocalPlayer
player:SetAttribute("TenoKitFXVersion", VERSION)
if script:GetAttribute("TenoKitFXEnabled") == nil then script:SetAttribute("TenoKitFXEnabled", true) end
local FLAGS = {"Tgrab", "Tmortar", "Tstomp", "Tbellow", "Tchallenge", "Tleap", "Tmud", "Hide"}
for _, k in ipairs(FLAGS) do
	if script:GetAttribute("TenoKitFX" .. k .. "Enabled") == nil then script:SetAttribute("TenoKitFX" .. k .. "Enabled", true) end
end
local function on(flag)
	return script:GetAttribute("TenoKitFXEnabled") ~= false and script:GetAttribute("TenoKitFX" .. flag .. "Enabled") ~= false
end

local DRAW_DIST = 260
local C = {
	white = Color3.fromRGB(255, 255, 255), hot = Color3.fromRGB(255, 244, 214), amber = Color3.fromRGB(255, 178, 60),
	orange = Color3.fromRGB(255, 98, 18), smoke = Color3.fromRGB(196, 188, 214), violet = Color3.fromRGB(180, 140, 255),
	violetHot = Color3.fromRGB(232, 214, 255), cyan = Color3.fromRGB(127, 233, 255), cyanCore = Color3.fromRGB(224, 252, 255),
	copperHot = Color3.fromRGB(255, 150, 70), red = Color3.fromRGB(255, 48, 72), redOff = Color3.fromRGB(80, 18, 26),
	lime = Color3.fromRGB(156, 255, 58), limeCore = Color3.fromRGB(226, 255, 196), green = Color3.fromRGB(95, 209, 106),
	greenCore = Color3.fromRGB(200, 255, 210), lamp = Color3.fromRGB(255, 231, 176), dust = Color3.fromRGB(196, 180, 150),
	amberHot = Color3.fromRGB(255, 236, 190), magma = Color3.fromRGB(255, 98, 18), magmaHot = Color3.fromRGB(255, 214, 150),
	mint = Color3.fromRGB(98, 255, 154), mintCore = Color3.fromRGB(220, 255, 232), redHot = Color3.fromRGB(255, 190, 196),
	yellow = Color3.fromRGB(255, 211, 77), yellowHot = Color3.fromRGB(255, 248, 210), purple = Color3.fromRGB(150, 70, 255),
	purpleHot = Color3.fromRGB(226, 206, 255), rock = Color3.fromRGB(138, 132, 120),
}
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local fxFolder = Instance.new("Folder")
fxFolder.Name = "TenoKitFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("TenoKitFXEvents", events)
	player:SetAttribute("TenoKitFXLast", key .. ":" .. what)
end
local function now() return workspace:GetServerTimeNow() end
local function num(inst, a) local v = inst:GetAttribute(a) return type(v) == "number" and v or nil end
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
local function burstAt(pos, colors, n, speed, size, life, texture, accel, dir)
	local p = fxPart(Enum.PartType.Ball, Vector3.one * 0.2, dir and CFrame.lookAt(pos, pos + dir) or CFrame.new(pos), C.white, 1)
	local a = Instance.new("Attachment")
	a.Parent = p
	local pe = Instance.new("ParticleEmitter")
	pe.Color = colors
	pe.LightEmission = texture and 0 or 1
	if texture then pe.Texture = texture end
	pe.Lifetime = NumberRange.new(life * 0.6, life)
	pe.Speed = NumberRange.new(speed * 0.5, speed)
	if dir then
		pe.EmissionDirection = Enum.NormalId.Front
		pe.SpreadAngle = Vector2.new(18, 18)
	else
		pe.SpreadAngle = Vector2.new(180, 180)
	end
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, texture and size * 2 or 0)})
	pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, texture and 0.3 or 0), NumberSequenceKeypoint.new(1, 1)})
	pe.Drag = 3
	if accel then pe.Acceleration = accel end
	pe.Rate = 0
	pe.Parent = a
	pe:Emit(n)
	Debris:AddItem(p, life + 0.2)
	return pe
end

-- kit joints ---------------------------------------------------------------------------------------------------------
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
local function restFrame(w, rest)
	return w.Part0 and typeof(rest) == "CFrame" and w.Part0.CFrame * rest or nil
end
-- turn a rig about a world axis through its pivot / slide it along a world direction (both in its rest frame)
local function turnRig(box, rig, worldAxis, angle)
	local w, rest = joint(box, rig)
	local f = w and restFrame(w, rest)
	if not f then return end
	if angle == 0 or worldAxis.Magnitude < 1e-6 then setJoint(w, rest, CFrame.identity) return end
	setJoint(w, rest, CFrame.fromAxisAngle(f:VectorToObjectSpace(worldAxis.Unit), angle))
end
local function slideRig(box, rig, worldDir, dist)
	local w, rest = joint(box, rig)
	local f = w and restFrame(w, rest)
	if not f then return end
	if dist == 0 or worldDir.Magnitude < 1e-6 then setJoint(w, rest, CFrame.identity) return end
	setJoint(w, rest, CFrame.new(f:VectorToObjectSpace(worldDir.Unit) * dist))
end
local function rigFrame(box, rig) -- the rig's rest frame in world space
	local w, rest = joint(box, rig)
	return w and restFrame(w, rest)
end
local function scaleOf(box) return tonumber(box:GetAttribute("KitV2Scale")) or 1 end
local function baseColor(p) return typeof(p:GetAttribute("KitBaseColor")) == "Color3" and p:GetAttribute("KitBaseColor") or p.Color end
local function setColor(p, c) if p and p.Color ~= c then p.Color = c end end
local function setLTM(p, v) if p and p.LocalTransparencyModifier ~= v then p.LocalTransparencyModifier = v end end
local function pieces(box, prefix)
	local out = {}
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and d.Name:sub(1, #prefix) == prefix then out[#out + 1] = d end
	end
	return out
end
local function piece(box, name) local p = box:FindFirstChild(name) return p and p:IsA("BasePart") and p or nil end
local function centreOf(box, prefix)
	local sum, n = Vector3.zero, 0
	for _, d in ipairs(pieces(box, prefix)) do sum += d.Position n += 1 end
	return n > 0 and sum / n or nil
end
local function resetBox(box)
	if not box then return end
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("Weld") and typeof(d:GetAttribute("KitRestC0")) == "CFrame" then d.C0 = d:GetAttribute("KitRestC0") end
		if d:IsA("BasePart") then
			if typeof(d:GetAttribute("KitBaseColor")) == "Color3" then d.Color = d:GetAttribute("KitBaseColor") end
			d.LocalTransparencyModifier = 0
		end
	end
end

-- per character state -----------------------------------------------------------------------------------------------
local chars = {} -- [char] = st
local function boxOf(st, key)
	local b = st.boxes[key]
	if b and b.Parent then return b end
	local m = st.char:FindFirstChild("TPart_" .. key)
	b = m and m:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function hrpOf(char) return char:FindFirstChild("HumanoidRootPart") end
local function modelX(char) local r = hrpOf(char) return r and r.CFrame.XVector or Vector3.xAxis end
local function since(char, a) local v = num(char, a) return v or -1e9 end
local function glow(list, base, hot, u)
	for _, p in pairs(list) do if p then setColor(p, (base or baseColor(p)):Lerp(hot, clamp01(u))) end end
end

-- TAIL GRAB (Pincer Tail): the jaws open at the press, clamp at the catch, open again at the throw ----------------------
local function grabStep(st, box, dt, t)
	local char = st.char
	local s0 = since(char, "TenoGrabStartedAt")
	local c0 = since(char, "TenoGrabCatchAt")
	if c0 < s0 then c0 = -1e9 end
	local r0 = math.max(since(char, "TenoGrabThrowAt"), since(char, "TenoGrabHeldUntil"))
	if r0 < c0 or r0 < s0 then r0 = -1e9 end -- a throw from an earlier grab is stale
	local ang, hot = 0, 0
	if t >= s0 and t < s0 + 4 then
		ang = 30 * ease((t - s0) / 0.15)
		hot = ease((t - s0) / 0.15)
		if c0 > 0 and t >= c0 then ang = 30 - 42 * ease((t - c0) / 0.08) end
		if r0 > 0 and t >= r0 then
			local u = (t - r0) / 0.15
			ang = -12 + 42 * ease(u)
			if t >= r0 + 0.35 then ang = 30 * (1 - ease((t - r0 - 0.35) / 0.5)) hot = 1 - ease((t - r0 - 0.35) / 0.5) end
		end
		if c0 < 0 and t > s0 + 1.2 then ang = 30 * (1 - ease((t - s0 - 1.2) / 0.4)) hot = 1 - ease((t - s0 - 1.2) / 0.4) end
	end
	for _, s in ipairs({{"L", 1}, {"R", -1}}) do
		local f = rigFrame(box, "TG_Jaw" .. s[1])
		if f then turnRig(box, "TG_Jaw" .. s[1], f.UpVector, s[2] * math.rad(ang)) end
	end
	glow(pieces(box, "TG_Lamp"), nil, C.amberHot, hot)
	glow(pieces(box, "TG_JawGlow"), nil, C.amberHot, hot)
	if c0 > 0 and st.tgC ~= c0 and t >= c0 then
		st.tgC = c0
		note("tgrab", "clamp")
		local h = piece(box, "TG_Head")
		if h then flash(h.Position, C.amber, 1.5 * scaleOf(box), 6 * scaleOf(box), 0.3) end
	elseif s0 > 0 and st.tgS ~= s0 and t >= s0 then
		st.tgS = s0
		note("tgrab", "open")
	end
end

-- BOULDER MORTAR (Back Cannon): the breech heats while it winds up, the tube kicks, the rack's boulders go and reload ----
local ROCK_RELOAD = 2.4
local function mortarStep(st, box, dt, t)
	local char = st.char
	local s0 = since(char, "TenoMortarStartedAt")
	local f0 = since(char, "TenoMortarFiredAt")
	local heat = 0
	if t >= s0 and s0 > f0 - 3 and t < f0 + 0.6 then heat = ease((t - s0) / 0.35) end
	if f0 > 0 and t >= f0 and t < f0 + 0.6 then heat = math.max(heat, 1 - ease((t - f0) / 0.6)) end
	glow({piece(box, "TM_Vent")}, nil, C.magmaHot, heat)
	glow(pieces(box, "TM_Glow"), nil, C.magmaHot, heat)
	local kick = 0
	if f0 > 0 and t >= f0 and t < f0 + 0.45 then
		local u = (t - f0) / 0.45
		kick = u < 0.15 and ease(u / 0.15) or 1 - ease((u - 0.15) / 0.85)
	end
	turnRig(box, "TM_Elev", modelX(char), math.rad(10) * kick)
	local gone = f0 > 0 and t >= f0 and t < f0 + ROCK_RELOAD
	for _, n in ipairs({"TM_RockL", "TM_RockR"}) do setLTM(piece(box, n), gone and 1 or 0) end
	if f0 > 0 and st.tmF ~= f0 and t >= f0 then
		st.tmF = f0
		note("tmortar", "fire")
		local b = piece(box, "TM_Bore")
		if b then
			local k = scaleOf(box)
			flash(b.Position, C.orange, 1.5 * k, 7 * k, 0.3)
			burstAt(b.Position, ColorSequence.new(C.amber, C.orange), 14, 22 * k, 0.4 * k, 0.4, nil, nil, b.CFrame.UpVector)
		end
	end
end

-- STOMP (Quake Hooves): the boots heat to magma while it rears, a flash at both soles at the slam ----------------------
local function stompStep(st, box, dt, t)
	local char = st.char
	local s0 = since(char, "TenoStompStartedAt")
	local h0 = since(char, "TenoStompAt")
	if h0 < s0 then h0 = s0 + 0.6 end
	local heat = 0
	if t >= s0 and t < h0 + 1.0 then heat = ease((t - s0) / math.max(0.2, h0 - s0)) end
	if t >= h0 and t < h0 + 1.0 then heat = 1 - ease((t - h0 - 0.2) / 0.8) end
	glow(pieces(box, "TS_Vent"), C.magma, C.magmaHot, heat)
	if h0 > 0 and st.tsH ~= h0 and t >= h0 and t < h0 + 1 then
		st.tsH = h0
		note("tstomp", "slam")
		local k = scaleOf(box)
		for _, n in ipairs({"TS_SoleL", "TS_SoleR"}) do
			local p = piece(box, n)
			if p then
				flash(p.Position, C.orange, 1.2 * k, 6 * k, 0.35)
				burstAt(p.Position, ColorSequence.new(C.magmaHot, C.magma), 10, 18 * k, 0.3 * k, 0.5, nil, Vector3.new(0, -30, 0))
			end
		end
	end
end

-- HERD BELLOW (Shriek Sacs): the horn rings and the resonator flare green, sound bursts pour out of both horns ---------
local function bellowStep(st, box, dt, t)
	local char = st.char
	local s0 = since(char, "TenoBellowStartedAt")
	local b0 = since(char, "TenoBellowAt")
	if b0 < s0 then b0 = s0 end
	local u = 0
	if t >= s0 and t < b0 + 1.6 then u = ease((t - s0) / 0.25) * (t > b0 + 1.0 and 1 - ease((t - b0 - 1.0) / 0.6) or 1) end
	local pulse = 0.75 + 0.25 * math.sin(t * 18)
	glow(pieces(box, "TB_Ring"), nil, C.mintCore, u * pulse)
	glow({piece(box, "TB_ResGlow")}, nil, C.mintCore, u * pulse)
	if b0 > 0 and t >= b0 and t < b0 + 1.0 and (st.tbNext or 0) < t then
		st.tbNext = t + 0.18
		if st.tbB ~= b0 then st.tbB = b0 note("tbellow", "call") end
		local k = scaleOf(box)
		for _, n in ipairs({"TB_ConeL", "TB_ConeR"}) do
			local p = piece(box, n)
			if p then
				local out = p.CFrame.RightVector
				local hr = hrpOf(char)
				if hr and out:Dot(p.Position - hr.Position) < 0 then out = -out end
				local ring = fxPart(Enum.PartType.Cylinder, Vector3.new(0.1 * k, 1.2 * k, 1.2 * k),
					CFrame.lookAt(p.Position, p.Position + out) * CFrame.Angles(0, math.rad(90), 0), C.mint, 0.2)
				tween(ring, 0.5, {Size = Vector3.new(0.05 * k, 4.5 * k, 4.5 * k), CFrame = ring.CFrame + out * 3 * k, Transparency = 1})
				Debris:AddItem(ring, 0.55)
			end
		end
	end
end

-- CHALLENGE CALL (Alarm Beacon): the reflector turns all the time, spins up and the lamps pulse red at the call --------
local function challengeStep(st, box, dt, t)
	local char = st.char
	local s0 = since(char, "TenoChallengeStartedAt")
	local c0 = since(char, "TenoChallengeAt")
	if c0 < s0 then c0 = s0 + 0.6 end
	local fast = 0
	if t >= s0 and t < c0 + 2.0 then fast = ease((t - s0) / 0.3) * (t > c0 + 1.2 and 1 - ease((t - c0 - 1.2) / 0.8) or 1) end
	st.tcA = ((st.tcA or 0) + dt * math.rad(60 + 840 * fast)) % (2 * math.pi)
	local f = rigFrame(box, "TC_Spin")
	if f then turnRig(box, "TC_Spin", f.UpVector, st.tcA) end
	local blink = fast > 0 and (0.5 + 0.5 * math.sin(t * 22)) or 0
	glow({piece(box, "TC_Core"), piece(box, "TC_AntennaTip"), piece(box, "TC_BrowL"), piece(box, "TC_BrowR")}, nil, C.redHot, blink * fast)
	if c0 > 0 and st.tcC ~= c0 and t >= c0 and t < c0 + 1 then
		st.tcC = c0
		note("tchallenge", "call")
		local p = piece(box, "TC_Core")
		if p then flash(p.Position, C.red, 1 * scaleOf(box), 7 * scaleOf(box), 0.35) end
	end
end

-- HYDRAULIC LEAP (Chicken-Leg Rams): the coils charge at the jump, burst at take-off, the heel lights flash at landing --
local function leapStep(st, box, dt, t)
	local char = st.char
	local j0 = math.max(since(char, "JumpStartedAt"), since(char, "TenoLeapStartedAt"))
	local l0 = since(char, "TenoLeapLandedAt")
	local coil = 0
	if t >= j0 and t < j0 + 0.8 then coil = 1 - ease((t - j0 - 0.15) / 0.65) end
	local heel = 0
	if l0 > 0 and t >= l0 and t < l0 + 0.6 then heel = 1 - ease((t - l0) / 0.6) end
	glow(pieces(box, "TL_Coil"), nil, C.yellowHot, coil)
	glow(pieces(box, "TL_HeelGlow"), nil, C.yellowHot, math.max(coil * 0.5, heel))
	if j0 > 0 and st.tlJ ~= j0 and t >= j0 and t < j0 + 0.5 then
		st.tlJ = j0
		note("tleap", "launch")
		local k = scaleOf(box)
		for _, n in ipairs({"TL_CoilL1", "TL_CoilR1"}) do
			local ring = pieces(box, n)[1]
			if ring then burstAt(ring.Position, ColorSequence.new(C.yellowHot, C.yellow), 8, 14 * k, 0.3 * k, 0.4, nil, nil, Vector3.new(0, -1, 0)) end
		end
	end
	if l0 > 0 and st.tlL ~= l0 and t >= l0 and t < l0 + 0.5 then
		st.tlL = l0
		note("tleap", "land")
	end
end

-- SHIELD ARMOR (Shield Mane): the fins and nodes burn purple while the shield is up, flash on each blocked hit --------
local function mudStep(st, box, dt, t)
	local char = st.char
	local s0 = since(char, "TenoMudStartedAt")
	local c0 = since(char, "TenoMudCoatAt")
	local e0 = since(char, "TenoMudEndedAt")
	local u0 = since(char, "TenoMudUntil")
	local b0 = since(char, "TenoMudBlockAt")
	local stop = (e0 > c0) and e0 or math.max(u0, c0 + 1)
	local up = c0 > 0 and t >= math.max(s0, c0 - 2) and t < stop
	local u = up and (0.7 + 0.3 * math.sin(t * 6)) or 0
	if b0 > 0 and t >= b0 and t < b0 + 0.3 then u = 1 end
	local list = pieces(box, "TA_FinTip")
	for _, n in ipairs({"TA_NeckFinTip", "TA_NodeCoreL", "TA_NodeCoreR"}) do local p = piece(box, n) if p then list[#list + 1] = p end end
	for _, p in ipairs(pieces(box, "TA_NodeRing")) do list[#list + 1] = p end
	glow(list, nil, C.purpleHot, u)
	if c0 > 0 and st.taC ~= c0 and t >= c0 and t < c0 + 1 then st.taC = c0 note("tmud", "shield") end
	if b0 > 0 and st.taB ~= b0 and t >= b0 and t < b0 + 1 then
		st.taB = b0
		note("tmud", "block")
		local p = piece(box, "TA_Spine")
		if p then flash(p.Position, C.purple, 1.5 * scaleOf(box), 8 * scaleOf(box), 0.3) end
	end
end

-- the old look: keep every hidden old piece hidden on this client ------------------------------------------------------
local function hideOld(st, key, box)
	local model = box.Parent
	if not model then return end
	local list = st.hidden[key]
	if not list or list.model ~= model then
		list = {model = model}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("KitV2Hidden") == true then list[#list + 1] = d end
		end
		st.hidden[key] = list
	end
	for _, p in ipairs(list) do setLTM(p, 1) end
end

-- tracking -----------------------------------------------------------------------------------------------------------
local function track(char)
	if chars[char] or not char:IsA("Model") then return end
	chars[char] = {char = char, boxes = {}, hidden = {}}
	char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then chars[char] = nil end
	end)
end
local function scanHumanoid(h)
	task.defer(function()
		local ch = h.Parent
		if ch and ch:IsA("Model") then track(ch) end
	end)
end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then scanHumanoid(d) end
end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") then scanHumanoid(d) end
end

local STEPS = {
	{key = "tgrab", flag = "Tgrab", fn = grabStep},
	{key = "tmortar", flag = "Tmortar", fn = mortarStep},
	{key = "tstomp", flag = "Tstomp", fn = stompStep},
	{key = "tbellow", flag = "Tbellow", fn = bellowStep},
	{key = "tchallenge", flag = "Tchallenge", fn = challengeStep},
	{key = "tleap", flag = "Tleap", fn = leapStep},
	{key = "tmud", flag = "Tmud", fn = mudStep},
}
local wasOn = {}
local lastCount = -1
RunService.RenderStepped:Connect(function(dt)
	local t = now()
	local cam = workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.zero
	local count = 0
	for char, st in pairs(chars) do
		local r = hrpOf(char)
		local any = false
		if r and (r.Position - camPos).Magnitude < DRAW_DIST then
			for _, s in ipairs(STEPS) do
				local box = boxOf(st, s.key)
				if box then
					any = true
					if on("Hide") then
						local ok, err = pcall(hideOld, st, s.key, box)
						if not ok and not st.warnedHide then st.warnedHide = true warn("TenoKitV2FX hide: " .. tostring(err)) end
					end
					if s.fn then
						if on(s.flag) then
							wasOn[box] = true
							local ok, err = pcall(s.fn, st, box, dt, t)
							if not ok and not st.warned then st.warned = true warn("TenoKitV2FX " .. s.key .. ": " .. tostring(err)) end
						elseif wasOn[box] then
							wasOn[box] = nil
							resetBox(box)
						end
					end
				end
			end
		end
		if any then count += 1 end
	end
	if count ~= lastCount then
		lastCount = count
		player:SetAttribute("TenoKitFXChars", count)
	end
end)
