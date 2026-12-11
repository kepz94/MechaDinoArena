-- HerreraKitV2FX v1.0 (Mecha Dino Arena) — Herrera Kit v1.0 pass 2: the effects on the new part looks (LocalScript,
-- StarterPlayerScripts). Kepu 2026-12-07 15:44 "Okay next" -> mockup docs/mockups/herrera_kit_v1.0 -> 18:07 "Publish then build
-- Herrera kit". Same approach as PachyKitV2FX 1.0 / RaptorKitV2FX 1.1.
-- Additive and client only: draws on every client, for every character whose "HPart_<id>" models carry HerreraKitV2Server 1.0's
-- "KitV2_<key>" containers. Nothing here changes game state; it reads the replicated attributes the move scripts already write.
-- Kit joints (Weld KitJoint_<rig>, attribute KitRestC0) are moved on this client only; kit piece colours go back to their
-- KitBaseColor. The move scripts' own effects (HerreraMovesFX quills / smoke cloud / strobe rays / breaker bolts / caltrops /
-- goo blob, HerreraMissileFX, the adrenaline stim ring) are unchanged; this script animates the kit pieces around them.
--   old look   every old HPart piece marked KitV2Hidden is held at LocalTransparencyModifier 1 (HerreraPartsAnim and
--              HerreraMovesFX set some old pieces' Transparency / LocalTransparencyModifier locally).
--   quills     QuillWindupAt .. QuillStartedAt: both shoulder pods tilt up 22 degrees and the muzzle rings heat amber -> white;
--              from QuillStartedAt one orange flash per quill (QuillShot, 0.045 s apart, left / right in turn) at the tube
--              mouths; the pods settle 0.5 s after the last quill.
--   glider     the wings ride folded along the flanks as swords (spar back along the body; the canvas and the finger rods
--              faded out) and open while the character's Gliding is true (0.25 s open, 0.35 s fold; the canvas fades in as
--              they open); while gliding the tip lights pulse and leave amber sparks.
--   smoke      SmokeWindupAt (or SmokeStartedAt - 0.3) .. SmokeUntil: the louvres swing open 75 degrees and the vent rings go
--              bright violet; SmokeStartedAt: violet-grey jets from both vents for 1.2 s; the louvres close after SmokeUntil.
--   strobe     StrobeStartedAt .. + StrobeWindupTime: the 11 rim lamps light white one by one round the frill; StrobeAt: every
--              lamp and the hub flash white with a small flare each, then fade back over 0.5 s.
--   breaker    BreakerWindupAt .. + BreakerWindupTime: the orbs pulse white-cyan, the copper windings glow; BreakerAt: a cyan
--              flash at each orb and the base strip flares, fading over 0.5 s.
--   caltrops   CaltropDroppedAt: the drop flap swings open 70 degrees (0.12 s), holds 0.5 s and closes (0.25 s); the warning
--              light blinks for 1 s.
--   goo        GooFiredAt: the goo in both sacs flares and pulses (0.4 s), the nozzle ring flashes lime and a lime burst
--              leaves the jaw nozzle.
--   hadren     (Species Herrera) AdrenalineWindupAt / AdrenalineStartedAt: the plunger drives down; green pulses run down the
--              hose into the neck; the stim level drains to 10% by AdrenalineUntil and refills by AdrenalineReadyAt (the
--              plunger comes back up with it).
--   cmissile   CruiseLaunchAt: the cradle tilts up 30 degrees, an orange flash and smoke at the thruster, the missile on the
--              back is hidden until CruiseReadyAt (HerreraMissileFX flies the launched one); the cradle settles after 1.2 s.
-- Characters farther than DRAW_DIST (260) studs from the camera are skipped.
-- Switches (script attributes): HerreraKitFXEnabled (default true; false = nothing drawn, joints / colours restored, the old
--   pieces' local modifier left alone), HerreraKitFX<Key>Enabled for Quills, Glider, Smoke, Strobe, Breaker, Caltrops, Goo,
--   Hadren, Cmissile, Hide (the old look hiding) (default true).
-- Diagnostics (LocalPlayer attributes, this client): HerreraKitFXVersion, HerreraKitFXChars (kit characters drawn),
--   HerreraKitFXEvents (effects started), HerreraKitFXLast ("<key>:<event>").
-- v1.1 (MDA-650 follow-up: the same fluidSet as PachyKitV2FX 1.0, which moved the whole dino on the client). AI_Fluid (Hadren
--   adrenaline vial) is held by a WeldConstraint to its level group; setting its CFrame moved every welded part of the
--   Herrera on this client while the level was under full. Fix: placeFluid lets the WeldConstraint go, places the piece and
--   welds it again at the new offset. Switch: script attribute HerreraKitFXFluidWeldEnabled (default true, read per call;
--   false = 1.0). Diagnostic: LocalPlayer attribute HerreraKitFXFluidWeldMoves (written at most once a second).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 fluid pieces move on their own weld, not the whole dino
local player = Players.LocalPlayer
player:SetAttribute("HerreraKitFXVersion", VERSION)
if script:GetAttribute("HerreraKitFXEnabled") == nil then script:SetAttribute("HerreraKitFXEnabled", true) end
if script:GetAttribute("HerreraKitFXFluidWeldEnabled") == nil then script:SetAttribute("HerreraKitFXFluidWeldEnabled", true) end -- v1.1
local FLAGS = {"Quills", "Glider", "Smoke", "Strobe", "Breaker", "Caltrops", "Goo", "Hadren", "Cmissile", "Hide"}
for _, k in ipairs(FLAGS) do
	if script:GetAttribute("HerreraKitFX" .. k .. "Enabled") == nil then script:SetAttribute("HerreraKitFX" .. k .. "Enabled", true) end
end
local function on(flag)
	return script:GetAttribute("HerreraKitFXEnabled") ~= false and script:GetAttribute("HerreraKitFX" .. flag .. "Enabled") ~= false
end

local DRAW_DIST = 260
local C = {
	white = Color3.fromRGB(255, 255, 255), hot = Color3.fromRGB(255, 244, 214), amber = Color3.fromRGB(255, 178, 60),
	orange = Color3.fromRGB(255, 98, 18), smoke = Color3.fromRGB(196, 188, 214), violet = Color3.fromRGB(180, 140, 255),
	violetHot = Color3.fromRGB(232, 214, 255), cyan = Color3.fromRGB(127, 233, 255), cyanCore = Color3.fromRGB(224, 252, 255),
	copperHot = Color3.fromRGB(255, 150, 70), red = Color3.fromRGB(255, 48, 72), redOff = Color3.fromRGB(80, 18, 26),
	lime = Color3.fromRGB(156, 255, 58), limeCore = Color3.fromRGB(226, 255, 196), green = Color3.fromRGB(95, 209, 106),
	greenCore = Color3.fromRGB(200, 255, 210), lamp = Color3.fromRGB(255, 231, 176), dust = Color3.fromRGB(196, 180, 150),
}
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local fxFolder = Instance.new("Folder")
fxFolder.Name = "HerreraKitFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("HerreraKitFXEvents", events)
	player:SetAttribute("HerreraKitFXLast", key .. ":" .. what)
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
-- v1.1: put a fluid piece at cf. The piece is held to its level group by a WeldConstraint, so setting its CFrame moved the
--   whole dino (every welded part, the HumanoidRootPart too) on this client, a little more every frame while the level was
--   under full; with HerreraKitFXFluidWeldEnabled ~= false the weld is let go, the piece placed, and the weld made again at the new
--   offset, so only the piece moves. Switch off (or no enabled WeldConstraint, or an anchored piece) = 1.0 (CFrame set).
local fluidWeldMoves, fluidWeldNoteAt = 0, 0
local function placeFluid(part, cf)
	local wc
	if script:GetAttribute("HerreraKitFXFluidWeldEnabled") ~= false and not part.Anchored then
		for _, j in ipairs(part:GetJoints()) do
			if j:IsA("WeldConstraint") and j.Enabled then wc = j break end
		end
	end
	if wc then
		wc.Enabled = false
		part.CFrame = cf
		wc.Enabled = true
		fluidWeldMoves += 1
		local now = os.clock()
		if now - fluidWeldNoteAt >= 1 then
			fluidWeldNoteAt = now
			player:SetAttribute("HerreraKitFXFluidWeldMoves", fluidWeldMoves)
		end
	else
		part.CFrame = cf
	end
end
-- a fluid cylinder (long axis = its X) that shortens toward its level pivot
local function fluidSet(box, part, rig, level)
	local g = box:FindFirstChild("KitGroup_" .. rig)
	if not (part and g) then return end
	if part:GetAttribute("KitFullLen") == nil then
		part:SetAttribute("KitFullLen", part.Size.X)
		part:SetAttribute("KitRelCF", g.CFrame:ToObjectSpace(part.CFrame))
	end
	local full, rel = part:GetAttribute("KitFullLen"), part:GetAttribute("KitRelCF")
	local cf0 = g.CFrame * rel
	local out = cf0.Position - g.Position
	local len = math.max(0.01, full * clamp01(level))
	local dir = out.Magnitude > 1e-4 and out.Unit or cf0.RightVector
	if dir:Dot(cf0.RightVector) < 0 then dir = -cf0.RightVector else dir = cf0.RightVector end
	local base = cf0.Position - dir * (full / 2)
	local want = Vector3.new(len, part.Size.Y, part.Size.Z)
	if (part.Size - want).Magnitude > 1e-3 then part.Size = want end
	local cf = cf0 - cf0.Position + base + dir * (len / 2)
	if (part.Position - cf.Position).Magnitude > 1e-3 then placeFluid(part, cf) end -- v1.1 (was part.CFrame = cf)
	setLTM(part, level < 0.02 and 1 or 0)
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
	local f = box:FindFirstChild("AI_Fluid")
	if f and f:GetAttribute("KitFullLen") then fluidSet(box, f, "AI_Level", 1) end
end

-- per character state -----------------------------------------------------------------------------------------------
local chars = {} -- [char] = st
local function boxOf(st, key)
	local b = st.boxes[key]
	if b and b.Parent then return b end
	local m = st.char:FindFirstChild("HPart_" .. key)
	b = m and m:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function hrpOf(char) return char:FindFirstChild("HumanoidRootPart") end
local function modelX(char) local r = hrpOf(char) return r and r.CFrame.XVector or Vector3.xAxis end

-- QUILLS -------------------------------------------------------------------------------------------------------------
local QL_ORDER = {"L0", "R0", "L1", "R1", "L2"}
local function quillsStep(st, box, dt, t)
	local char = st.char
	local s0 = num(char, "QuillStartedAt") or -1e9
	local w0 = num(char, "QuillWindupAt")
	if not w0 or w0 > s0 or s0 - w0 > 3 then w0 = s0 - 0.25 end
	local shots = math.clamp(num(char, "QuillShot") or 5, 1, 12)
	local last = s0 + (shots - 1) * 0.045
	local up = 0
	if t >= w0 and t < last + 0.5 then up = ease((t - w0) / math.max(0.12, s0 - w0))
	elseif t >= last + 0.5 and t < last + 0.9 then up = 1 - ease((t - last - 0.5) / 0.4) end
	local x = modelX(char)
	turnRig(box, "QL_PodL", x, math.rad(22) * up)
	turnRig(box, "QL_PodR", x, math.rad(22) * up)
	if not st.qlRings then st.qlRings = pieces(box, "QL_Ring") st.qlStrips = pieces(box, "QL_Strip") end
	local heat = (t >= w0 and t < last + 0.3) and up or 0
	for _, p in ipairs(st.qlRings) do setColor(p, baseColor(p):Lerp(C.hot, heat)) end
	for _, p in ipairs(st.qlStrips) do setColor(p, baseColor(p):Lerp(C.hot, heat * 0.6)) end
	-- one flash per quill at the mouths, in turn
	if st.qlS0 ~= s0 then st.qlS0 = s0 st.qlFired = 0 end
	if t >= s0 and t < last + 0.2 and s0 > 0 then
		local due = math.min(shots, math.floor((t - s0) / 0.045) + 1)
		local k = scaleOf(box)
		while (st.qlFired or 0) < due do
			st.qlFired += 1
			local m = piece(box, "QL_Mouth" .. QL_ORDER[(st.qlFired - 1) % #QL_ORDER + 1])
			if m then
				flash(m.Position, C.orange, 0.3 * k, 1.1 * k, 0.15)
				if st.qlFired == 1 then note("quills", "volley") end
			end
		end
	end
end

-- GLIDER -------------------------------------------------------------------------------------------------------------
-- folded: the spar runs back along the flank (+Z, the Herrera faces -Z) and the canvas hangs down (rest +Z -> -Y)
local FOLD = {
	L = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, 1), Vector3.new(-1, 0, 0), Vector3.new(0, -1, 0)),
	R = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(0, -1, 0)),
}
local function gliderStep(st, box, dt, t)
	local char = st.char
	local gliding = char:GetAttribute("Gliding") == true
	local open = st.glOpen or 0
	if gliding then open = math.min(1, open + dt / 0.25) else open = math.max(0, open - dt / 0.35) end
	if gliding and not st.glWas then note("glider", "open") end
	st.glWas = gliding
	st.glOpen = open
	local u = ease(open)
	-- folded it is a sword along the flank: the canvas and the finger rods fade out (they fade back in as it opens)
	if not st.glFilm then
		st.glFilm = pieces(box, "GW_Canvas")
		for _, p in ipairs(pieces(box, "GW_Rod")) do st.glFilm[#st.glFilm + 1] = p end
	end
	for _, p in ipairs(st.glFilm) do setLTM(p, 1 - u) end
	for _, s in ipairs({"L", "R"}) do
		local w, rest = joint(box, "GW_Wing" .. s)
		if w then setJoint(w, rest, FOLD[s]:Lerp(CFrame.identity, u)) end
		local tip = piece(box, "GW_Tip" .. s)
		if tip then
			setColor(tip, gliding and baseColor(tip):Lerp(C.white, (math.sin(t * 12) + 1) / 2) or baseColor(tip))
			if gliding and open > 0.9 and (st.glSpark or 0) < t then
				local k = scaleOf(box)
				local sp = fxPart(Enum.PartType.Ball, Vector3.one * 0.25 * k, CFrame.new(tip.Position), C.amber, 0.2)
				tween(sp, 0.35, {Size = Vector3.one * 0.05 * k, Transparency = 1})
				Debris:AddItem(sp, 0.4)
			end
		end
	end
	if gliding and open > 0.9 and (st.glSpark or 0) < t then st.glSpark = t + 0.04 end
end

-- SMOKE --------------------------------------------------------------------------------------------------------------
local function smokeStep(st, box, dt, t)
	local char = st.char
	local s0 = num(char, "SmokeStartedAt") or -1e9
	local w0 = num(char, "SmokeWindupAt")
	if not w0 or w0 > s0 or s0 - w0 > 3 then w0 = s0 - 0.3 end
	local u0 = num(char, "SmokeUntil") or s0
	if u0 < s0 then u0 = s0 + 4 end
	local open = 0
	if t >= w0 and t < u0 then open = ease((t - w0) / 0.2)
	elseif t >= u0 and t < u0 + 0.3 then open = 1 - ease((t - u0) / 0.3) end
	local x = modelX(char)
	for _, s in ipairs({"L", "R"}) do
		for i = 0, 2 do turnRig(box, "SP_LouvreHinge" .. s .. i, x, math.rad(75) * open) end
		for _, ring in ipairs(pieces(box, "SP_VentRing" .. s)) do setColor(ring, baseColor(ring):Lerp(C.violetHot, open)) end
	end
	local g = piece(box, "SP_GaugeLit")
	if g then setColor(g, baseColor(g):Lerp(C.violetHot, open)) end
	-- jets for 1.2 s from SmokeStartedAt
	if t >= s0 and t < s0 + 1.2 and s0 > 0 and (st.spJet or 0) < t then
		st.spJet = t + 0.1
		if st.spS0 ~= s0 then st.spS0 = s0 note("smoke", "jets") end
		local k = scaleOf(box)
		for _, s in ipairs({"L", "R"}) do
			local v = piece(box, "SP_Vent" .. s)
			if v then
				local back = hrpOf(char) and hrpOf(char).CFrame.ZVector or Vector3.zAxis
				burstAt(v.Position + back * 0.2 * k, ColorSequence.new(C.smoke, C.violet), 4, 10 * k, 1.2 * k, 0.8, SMOKE, Vector3.new(0, 2, 0), back)
			end
		end
	end
end

-- STROBE -------------------------------------------------------------------------------------------------------------
local function strobeStep(st, box, dt, t)
	local char = st.char
	local s0 = num(char, "StrobeStartedAt") or -1e9
	local wt = num(char, "StrobeWindupTime") or 0.4
	local at = num(char, "StrobeAt") or -1e9
	if not st.sfLamps then
		st.sfLamps = {}
		for i = 0, 10 do local p = piece(box, "SF_Lamp" .. i) if p then st.sfLamps[#st.sfLamps + 1] = p end end
		table.sort(st.sfLamps, function(a, b) return a.Position.X < b.Position.X end) -- one side to the other
	end
	local hub = piece(box, "SF_HubLit")
	local n = #st.sfLamps
	local lit, glow = 0, 0
	if t >= s0 and t < s0 + wt and at < s0 then lit = math.floor(n * (t - s0) / math.max(0.05, wt)) + 1 end
	if t >= s0 and at >= s0 and t < at then lit = math.floor(n * (t - s0) / math.max(0.05, at - s0)) + 1 end
	if at > 0 and t >= at and t < at + 0.5 then glow = 1 - ease((t - at) / 0.5) lit = 0 end
	for i, p in ipairs(st.sfLamps) do
		local c = baseColor(p)
		if i <= lit then c = C.white end
		if glow > 0 then c = c:Lerp(C.white, glow) end
		setColor(p, c)
	end
	if hub then setColor(hub, baseColor(hub):Lerp(C.white, math.max(glow, lit > 0 and 0.6 or 0))) end
	if at > 0 and t >= at and t < at + 0.3 and st.sfAt ~= at then
		st.sfAt = at
		local k = scaleOf(box)
		for _, p in ipairs(st.sfLamps) do flash(p.Position, C.white, 0.3 * k, 1.4 * k, 0.25) end
		note("strobe", "flash")
	end
end

-- BREAKER ------------------------------------------------------------------------------------------------------------
local function breakerStep(st, box, dt, t)
	local char = st.char
	local w0 = num(char, "BreakerWindupAt") or -1e9
	local wt = num(char, "BreakerWindupTime") or 0.4
	local at = num(char, "BreakerAt") or -1e9
	local charge, after = 0, 0
	if t >= w0 and t < w0 + wt + 0.05 and at < w0 then charge = ease((t - w0) / math.max(0.05, wt)) end
	if at > 0 and t >= at and t < at + 0.5 then after = 1 - ease((t - at) / 0.5) end
	if not st.sbCoils then st.sbCoils = pieces(box, "SB_Coil") end
	for _, p in ipairs(st.sbCoils) do setColor(p, baseColor(p):Lerp(C.copperHot, math.max(charge, after))) end
	for _, s in ipairs({"L", "R"}) do
		local o = piece(box, "SB_Orb" .. s)
		if o then
			local pulse = charge > 0 and (math.sin(t * 40) + 1) / 2 or 0
			setColor(o, baseColor(o):Lerp(C.cyanCore, math.max(charge * pulse, after)))
		end
	end
	local lit = piece(box, "SB_BaseLit")
	if lit then setColor(lit, baseColor(lit):Lerp(C.white, math.max(charge * 0.5, after))) end
	if at > 0 and t >= at and t < at + 0.3 and st.sbAt ~= at then
		st.sbAt = at
		local k = scaleOf(box)
		for _, s in ipairs({"L", "R"}) do
			local o = piece(box, "SB_Orb" .. s)
			if o then
				flash(o.Position, C.cyan, 0.4 * k, 2.4 * k, 0.3)
				burstAt(o.Position, ColorSequence.new(C.cyanCore, C.cyan), 10, 14 * k, 0.25 * k, 0.35)
			end
		end
		note("breaker", "discharge")
	end
end

-- CALTROPS -----------------------------------------------------------------------------------------------------------
local function caltropsStep(st, box, dt, t)
	local char = st.char
	local d0 = num(char, "CaltropDroppedAt") or -1e9
	local open = 0
	if t >= d0 and t < d0 + 0.12 then open = ease((t - d0) / 0.12)
	elseif t >= d0 + 0.12 and t < d0 + 0.62 then open = 1
	elseif t >= d0 + 0.62 and t < d0 + 0.87 then open = 1 - ease((t - d0 - 0.62) / 0.25) end
	local f = rigFrame(box, "RC_FlapHinge")
	turnRig(box, "RC_FlapHinge", f and f.RightVector or modelX(char), math.rad(70) * open)
	local light = piece(box, "RC_Light")
	if light then
		local blink = t >= d0 and t < d0 + 1 and math.sin((t - d0) * 30) < 0
		setColor(light, blink and C.redOff or baseColor(light))
	end
	if t >= d0 and t < d0 + 0.3 and st.rcD0 ~= d0 and d0 > 0 then
		st.rcD0 = d0
		local ch = piece(box, "RC_Chute")
		if ch then burstAt(ch.Position, ColorSequence.new(C.dust), 6, 6 * scaleOf(box), 0.6 * scaleOf(box), 0.6, SMOKE) end
		note("caltrops", "drop")
	end
end

-- GOO ----------------------------------------------------------------------------------------------------------------
local function gooStep(st, box, dt, t)
	local char = st.char
	local g0 = num(char, "GooFiredAt") or -1e9
	local u = 0
	if t >= g0 and t < g0 + 0.4 then u = (1 - (t - g0) / 0.4) * (0.6 + 0.4 * math.sin((t - g0) * 50)) end
	for _, s in ipairs({"L", "R"}) do
		local g = piece(box, "GB_Goo" .. s)
		if g then setColor(g, baseColor(g):Lerp(C.limeCore, clamp01(u))) end
	end
	for _, ring in ipairs(pieces(box, "GB_MouthRing")) do setColor(ring, baseColor(ring):Lerp(C.white, clamp01(u))) end
	if t >= g0 and t < g0 + 0.3 and st.gbG0 ~= g0 and g0 > 0 then
		st.gbG0 = g0
		local m = piece(box, "GB_Mouth")
		local k = scaleOf(box)
		if m then
			flash(m.Position, C.lime, 0.3 * k, 1.3 * k, 0.2)
			burstAt(m.Position, ColorSequence.new(C.lime, C.limeCore), 10, 10 * k, 0.3 * k, 0.4, nil, Vector3.new(0, -20, 0))
		end
		note("goo", "spit")
	end
end

-- HADREN -------------------------------------------------------------------------------------------------------------
local function hadrenStep(st, box, dt, t)
	local char = st.char
	local a0 = num(char, "AdrenalineStartedAt") or -1e9
	local aw = num(char, "AdrenalineWindupAt")
	if not aw or aw > a0 or a0 - aw > 3 then aw = a0 - 0.2 end
	local au = num(char, "AdrenalineUntil") or a0
	if au <= a0 then au = a0 + 3 end
	local ar = num(char, "AdrenalineReadyAt") or au
	if ar < au then ar = au end
	local level, push = 1, 0
	if t >= aw and t < a0 then push = ease((t - aw) / math.max(0.05, a0 - aw)) end
	if t >= a0 and t < au then level = 1 - 0.9 * ease((t - a0) / (au - a0)) push = 1 end
	if t >= au and t < ar then
		local r = (t - au) / math.max(0.1, ar - au)
		level = 0.1 + 0.9 * r
		push = 1 - ease(r)
	end
	local k = scaleOf(box)
	local f = rigFrame(box, "AI_Plunger")
	slideRig(box, "AI_Plunger", f and -f.UpVector or -Vector3.yAxis, 0.35 * k * push)
	fluidSet(box, piece(box, "AI_Fluid"), "AI_Level", level)
	-- green pulses down the hose
	if not st.aiHose then
		st.aiHose = {}
		for _, n in ipairs({"AI_Hose0", "AI_Hose1", "AI_Hose2", "AI_Needle"}) do local p = piece(box, n) if p then st.aiHose[#st.aiHose + 1] = p end end
	end
	for i, p in ipairs(st.aiHose) do
		local tt = t - a0 - (i - 1) * 0.12
		local on1 = tt >= 0 and tt < 0.6 and (tt % 0.3) < 0.15
		if on1 then setColor(p, C.green) p.Material = Enum.Material.Neon
		elseif p.Material == Enum.Material.Neon and p.Name ~= "AI_Needle" then p.Material = Enum.Material.SmoothPlastic setColor(p, baseColor(p))
		elseif p.Name == "AI_Needle" and p.Material == Enum.Material.Neon then p.Material = Enum.Material.Metal setColor(p, baseColor(p)) end
	end
	local pip = piece(box, "AI_Pip")
	if pip then setColor(pip, (t >= a0 and t < au) and baseColor(pip):Lerp(C.greenCore, (math.sin(t * 20) + 1) / 2) or baseColor(pip)) end
	if t >= a0 and t < a0 + 0.3 and st.aiA0 ~= a0 and a0 > 0 then
		st.aiA0 = a0
		local n = piece(box, "AI_Needle")
		if n then burstAt(n.Position, ColorSequence.new(C.green, C.greenCore), 8, 6 * k, 0.2 * k, 0.4) end
		note("hadren", "inject")
	end
end

-- CRUISE MISSILE -----------------------------------------------------------------------------------------------------
local CM_MISSILE = {CM_Body = true, CM_Nose = true, CM_Band = true, CM_Fin0 = true, CM_Fin1 = true, CM_Fin2 = true,
	CM_Fin3 = true, CM_Nozzle = true, CM_Glow = true}
local function cmissileStep(st, box, dt, t)
	local char = st.char
	local l0 = num(char, "CruiseLaunchAt") or -1e9
	local rdy = num(char, "CruiseReadyAt") or (l0 + 25)
	local tilt = 0
	if t >= l0 - 0.25 and t < l0 then tilt = ease((t - l0 + 0.25) / 0.25)
	elseif t >= l0 and t < l0 + 1.2 then tilt = 1
	elseif t >= l0 + 1.2 and t < l0 + 1.7 then tilt = 1 - ease((t - l0 - 1.2) / 0.5) end
	turnRig(box, "CM_Cradle", modelX(char), math.rad(30) * tilt)
	local away = l0 > 0 and t >= l0 and t < rdy
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and (CM_MISSILE[d.Name] or (d.Name:sub(1, 8) == "CM_Band_")) then setLTM(d, away and 1 or 0) end
	end
	if l0 > 0 and t >= l0 and t < l0 + 0.4 and st.cmL0 ~= l0 then
		st.cmL0 = l0
		local g = piece(box, "CM_Glow")
		local k = scaleOf(box)
		if g then
			flash(g.Position, C.orange, 0.5 * k, 2.6 * k, 0.3)
			burstAt(g.Position, ColorSequence.new(C.dust), 12, 8 * k, 1 * k, 1, SMOKE, Vector3.new(0, 3, 0))
		end
		note("cmissile", "launch")
	end
	local nav = piece(box, "CM_Nav")
	if nav then setColor(nav, (math.sin(t * 6) > 0.6) and C.white or baseColor(nav)) end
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
	{key = "quills", flag = "Quills", fn = quillsStep},
	{key = "glider", flag = "Glider", fn = gliderStep},
	{key = "smoke", flag = "Smoke", fn = smokeStep},
	{key = "strobe", flag = "Strobe", fn = strobeStep},
	{key = "plating", flag = "Hide", fn = nil},
	{key = "breaker", flag = "Breaker", fn = breakerStep},
	{key = "caltrops", flag = "Caltrops", fn = caltropsStep},
	{key = "goo", flag = "Goo", fn = gooStep},
	{key = "hadren", flag = "Hadren", fn = hadrenStep},
	{key = "cmissile", flag = "Cmissile", fn = cmissileStep},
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
						if not ok and not st.warnedHide then st.warnedHide = true warn("HerreraKitV2FX hide: " .. tostring(err)) end
					end
					if s.fn then
						if on(s.flag) then
							wasOn[box] = true
							local ok, err = pcall(s.fn, st, box, dt, t)
							if not ok and not st.warned then st.warned = true warn("HerreraKitV2FX " .. s.key .. ": " .. tostring(err)) end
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
		player:SetAttribute("HerreraKitFXChars", count)
	end
end)
