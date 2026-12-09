-- TrooKitV2FX v1.0 (Mecha Dino Arena) — Troodon Kit v1.0 pass 2: the effects of the new Troodon part looks (LocalScript in
-- StarterPlayerScripts; every client draws every Troodon within DRAW_DIST). Kepu 2026-12-08 17:21 "All good" (mockup
-- docs/mockups/troodon_kit_v1.0, artifact 4zKsYfDgfdpXEjcbJKK4Qe). Same approach as DiloKitV2FX 1.0. Additive: it only moves
-- the KitV2_<key> rigs (KitJoint_<rig> welds, from KitRestC0), recolours / hides kit pieces locally, draws local copies of
-- the kit rigs in flight and hides (LocalTransparencyModifier) the matching flying stand-ins of TrooPartsFX / TrooSlotFX
-- (their lights, trails and every other effect stay). Every move script, TrooPartsFX and TrooSlotFX run as before.
-- Away: TrooPartsFX / TrooSlotFX set the LocalTransparencyModifier of the old carried pieces (OPartRole carry / carry1 /
--   carry2 / shed; hidden by TrooKitV2Server) while a part is away; a kit rig hides while its old pieces are at 0.5 or more.
-- Flights: when a rig goes away, the new flying stand-in (a part in workspace.TrooPartsFX / TrooSlotFX near the rig or the
--   throw's start, added in the same moment) is taken as the anchor; a copy of the rig follows it (TrooKitFX_<player>) and
--   the anchor (and, for the lantern, its glass and cap) is hidden locally. The copy goes when the anchor goes.
--   omender (Mender Drone): TrooMenderAt -> the rotor (rig OM_Rotor, local Y) spins up over the 0.45 s wind-up, the core,
--     lens, guards and lamps heat green; the drone (OM_Drone) flies as the MenderDrone stand-in (x 2, rotor spinning,
--     facing its heading) and is back on the dock when TrooPartsFX shows the old pieces again. Idle: the rotor turns slowly.
--   olantern (Arc Lantern): TrooLanternAt -> the core and the live coil flicker blue over the 0.42 s wind-up; the lantern
--     (OL_Lantern) flies as the lantern core, swinging; idle: it sways a little.
--   osapwall (Sap Wall): TrooSapAt -> the sap heats amber over the 0.34 s wind-up; the pod (OS_Pod) flies as the sap pod.
--   oshed (Feather Shed): TrooShedAt -> the plate edges flash over the 0.15 s wind-up; when the plates go, both stacks
--     (OF_StackL / R) are flung out as spinning copies (0.7 s, fading) in place of TrooPartsFX's old-look plates (those are
--     hidden locally) and the stacks stay hidden until TrooPartsFX shows the old pieces again.
--   oportal (Feather Portal): TrooPortalAt (or the rift's first press, TrooRiftAt) -> the rings (OP_RingA / B, local Z)
--     spin up and glow teal; each ring hides when its old pieces go (carry1 / carry2); TrooPartsFX's FeatherRing portals and
--     rift look stay as they are.
--   obloom (Bloom Tank): the fluid and the valve wheel glow; each TrooBloomPulseAt -> full glow 0.3 s and a lime flash at
--     the nozzle.
--   oburst (Burst Bud), odome (Dome Puck), osentry (Back Turret): <prefix>At -> the bud core heats / the puck lens heats /
--     the turret glows over the 0.34 s throw wind-up; from the throw the rig (OU_Bud / OD_Puck / OT_Turret) flies as
--     TrooSlotFX's thrown ball (bud: upright, petals open when it lands; puck: turns 90 deg; turret: one roll) and stays
--     hidden until TrooSlotFX shows the old pieces again. Idle: the turret head (OT_Head) scans +-25 deg.
--   osleep (Sleep Dart): TrooSleepAt -> the band, sight and dart tip heat violet; TrooSleepFireAt -> a violet flash at the
--     muzzle, the loaded dart (OZ_Dart) flies as the dart ball (pointing along its flight) and is reloaded 0.8 s later.
-- Switches (script attributes, default true, read every frame): TrooKitFXEnabled, TrooKitFX<Key>Enabled (Omender, Olantern,
--   Osapwall, Oshed, Oportal, Obloom, Oburst, Odome, Osleep, Osentry, Fly); Fly = false: no flying copies, the stand-ins show.
--   A part turned off puts its kit back to the rest look.
-- Diagnostics (LocalPlayer): TrooKitFXVersion, TrooKitFXChars (Troodons drawn), TrooKitFXEvents (count), TrooKitFXLast
--   ("<key>:<event>"), TrooKitFXFlights (copies made).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
local player = Players.LocalPlayer
player:SetAttribute("TrooKitFXVersion", VERSION)
if script:GetAttribute("TrooKitFXEnabled") == nil then script:SetAttribute("TrooKitFXEnabled", true) end
local FLAGS = {"Omender", "Olantern", "Osapwall", "Oshed", "Oportal", "Obloom", "Oburst", "Odome", "Osleep", "Osentry", "Fly"}
for _, k in ipairs(FLAGS) do
	if script:GetAttribute("TrooKitFX" .. k .. "Enabled") == nil then script:SetAttribute("TrooKitFX" .. k .. "Enabled", true) end
end
local function on(flag)
	return script:GetAttribute("TrooKitFXEnabled") ~= false and script:GetAttribute("TrooKitFX" .. flag .. "Enabled") ~= false
end

local DRAW_DIST = 260
local THROW = 0.34 -- TrooSlotFX THROW_WINDUP
local C = {
	green = Color3.fromRGB(109, 255, 168), greenHot = Color3.fromRGB(226, 255, 236),
	blue = Color3.fromRGB(143, 216, 255), blueHot = Color3.fromRGB(232, 248, 255),
	amber = Color3.fromRGB(255, 180, 58), amberHot = Color3.fromRGB(255, 240, 205),
	gold = Color3.fromRGB(255, 210, 90), goldHot = Color3.fromRGB(255, 250, 225),
	teal = Color3.fromRGB(64, 240, 216), tealHot = Color3.fromRGB(215, 255, 250),
	lime = Color3.fromRGB(168, 255, 60), limeHot = Color3.fromRGB(238, 255, 210),
	pink = Color3.fromRGB(255, 111, 174), pinkHot = Color3.fromRGB(255, 226, 240),
	sky = Color3.fromRGB(90, 168, 255), skyHot = Color3.fromRGB(220, 236, 255),
	violet = Color3.fromRGB(184, 140, 255), violetHot = Color3.fromRGB(240, 230, 255),
	orange = Color3.fromRGB(255, 138, 42), orangeHot = Color3.fromRGB(255, 230, 200),
}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "TrooKitFX_" .. player.Name
fxFolder.Parent = workspace

local events, flights = 0, 0
local function note(key, what)
	events += 1
	player:SetAttribute("TrooKitFXEvents", events)
	player:SetAttribute("TrooKitFXLast", key .. ":" .. what)
end
local function now() return workspace:GetServerTimeNow() end
local function num(inst, a) local v = inst:GetAttribute(a) return type(v) == "number" and v or nil end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function ease(t) t = clamp01(t) return t * t * (3 - 2 * t) end

local function fxPart(shape, size, cf, color, transp)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Transparency = transp or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = fxFolder
	return p
end
local function flash(pos, color, d0, d1, life)
	local p = fxPart(Enum.PartType.Ball, Vector3.one * d0, CFrame.new(pos), color, 0)
	TweenService:Create(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Vector3.one * d1, Transparency = 1}):Play()
	Debris:AddItem(p, life + 0.05)
	return p
end

-- kit joints ---------------------------------------------------------------------------------------------------------
local function joint(box, rig)
	local g = box and box:FindFirstChild("KitGroup_" .. rig)
	local w = g and g:FindFirstChild("KitJoint_" .. rig)
	if w and w:IsA("Weld") then return w, w:GetAttribute("KitRestC0"), g end
	return nil
end
local function localRig(box, rig, offset)
	local w, rest = joint(box, rig)
	if not (w and typeof(rest) == "CFrame") then return end
	local c0 = rest * offset
	if w.C0 ~= c0 then w.C0 = c0 end
end
local function scaleOf(box) return tonumber(box:GetAttribute("KitV2Scale")) or 1 end
local function baseColor(p) return typeof(p:GetAttribute("KitBaseColor")) == "Color3" and p:GetAttribute("KitBaseColor") or p.Color end
local function setColor(p, c) if p and p.Color ~= c then p.Color = c end end
local function setLTM(p, v) if p and p.LocalTransparencyModifier ~= v then p.LocalTransparencyModifier = v end end
local function pieces(box, prefix)
	local out = {}
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and d.Name:sub(1, #prefix) == prefix and d.Name:sub(1, 9) ~= "KitGroup_" then out[#out + 1] = d end
	end
	return out
end
local function many(box, prefixes)
	local out = {}
	for _, pre in ipairs(prefixes) do
		for _, p in ipairs(pieces(box, pre)) do out[#out + 1] = p end
	end
	return out
end
local function centreOf(list)
	local sum, n = Vector3.zero, 0
	for _, p in ipairs(list) do sum += p.Position n += 1 end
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
-- the groups of a rig and every rig under it, and the pieces welded to them
local function rigTree(box, rig)
	local g0 = box:FindFirstChild("KitGroup_" .. rig)
	if not g0 then return nil end
	local groups = {[g0] = true}
	local grew = true
	while grew do
		grew = false
		for _, g in ipairs(box:GetChildren()) do
			if g:IsA("BasePart") and g.Name:sub(1, 9) == "KitGroup_" and not groups[g] then
				local w = g:FindFirstChildOfClass("Weld")
				if w and groups[w.Part0] then groups[g] = true grew = true end
			end
		end
	end
	local list = {}
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and d.Name:sub(1, 9) ~= "KitGroup_" then
			local wc = d:FindFirstChildOfClass("WeldConstraint")
			if wc and groups[wc.Part0] then list[#list + 1] = d end
		end
	end
	return {root = g0, groups = groups, list = list}
end

-- per character state -----------------------------------------------------------------------------------------------
local chars = {} -- [char] = st
local function cached(st, box, name, prefixes)
	local c = st.lists[name]
	if c and c.box == box then return c.list end
	local list = many(box, prefixes)
	st.lists[name] = {box = box, list = list}
	return list
end
local function tree(st, box, rig)
	local c = st.lists["tree_" .. rig]
	if c and c.box == box then return c.list end
	local tr = rigTree(box, rig)
	st.lists["tree_" .. rig] = {box = box, list = tr}
	return tr
end
local function boxOf(st, key)
	local b = st.boxes[key]
	if b and b.Parent then return b end
	local m = st.char:FindFirstChild("OPart_" .. key)
	b = m and m:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function hrpOf(char) return char:FindFirstChild("HumanoidRootPart") end
local function since(char, a) local v = num(char, a) return v or -1e9 end
local function glow(list, hot, u)
	for _, p in pairs(list) do if p then setColor(p, baseColor(p):Lerp(hot, clamp01(u))) end end
end
local function idle(t, phase) return 0.12 + 0.08 * math.sin(t * 2.2 + (phase or 0)) end
-- the old carried pieces of a role set (hidden by TrooKitV2Server; TrooPartsFX / TrooSlotFX set their LTM while away)
local function oldCarry(st, box, key, roles)
	local name = "old_" .. key .. "_" .. table.concat(roles, "_")
	local c = st.lists[name]
	local model = box.Parent
	if c and c.box == box then return c.list end
	local list = {}
	if model then
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and not d:IsDescendantOf(box) then
				local r = d:GetAttribute("OPartRole")
				for _, want in ipairs(roles) do if r == want then list[#list + 1] = d break end end
			end
		end
	end
	st.lists[name] = {box = box, list = list}
	return list
end
local function away(st, box, key, roles)
	for _, p in ipairs(oldCarry(st, box, key, roles)) do
		if p.LocalTransparencyModifier >= 0.5 then return true end
	end
	return false
end
local function hideTree(tr, hidden)
	if not tr then return end
	for _, p in ipairs(tr.list) do setLTM(p, hidden and 1 or 0) end
end

-- the stand-ins: recent parts in TrooPartsFX / TrooSlotFX ------------------------------------------------------------
local recent = {} -- {p, at (os.clock)}
local claimed = setmetatable({}, {__mode = "k"})
local function watchFolder(f)
	f.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then recent[#recent + 1] = {p = d, at = os.clock()} end
	end)
end
for _, n in ipairs({"TrooPartsFX", "TrooSlotFX"}) do
	local f = workspace:FindFirstChild(n)
	if f then watchFolder(f) end
end
workspace.ChildAdded:Connect(function(c)
	if c:IsA("Folder") and (c.Name == "TrooPartsFX" or c.Name == "TrooSlotFX") then watchFolder(c) end
end)
local function prune()
	local cut = os.clock() - 1.5
	local i = 1
	while i <= #recent do
		if recent[i].at < cut or not recent[i].p.Parent then table.remove(recent, i) else i += 1 end
	end
end
-- the nearest unclaimed recent part added after t0 (os.clock) that passes ok, within radius of pos
local function findAnchor(t0, pos, radius, ok)
	local best, bd, bat
	for _, e in ipairs(recent) do
		local p = e.p
		if e.at >= t0 and not claimed[p] and p.Parent and ok(p) then
			local d = (p.Position - pos).Magnitude
			if d <= radius and (not bd or d < bd) then best, bd, bat = p, d, e.at end
		end
	end
	return best, bat
end
local function hasChild(p, class) return p:FindFirstChildOfClass(class) ~= nil end
local function isBall(p) return p:IsA("Part") and p.Shape == Enum.PartType.Ball end

-- flying copies ----------------------------------------------------------------------------------------------------
-- copy of a rig tree; each copy part keeps its frame relative to F0 = the rig root's position + the body's rotation
local function makeCopy(tr, bodyRot, F)
	local origin = CFrame.new(tr.root.Position) * bodyRot
	local cp = {parts = {}, F = F}
	for _, p in ipairs(tr.list) do
		local c = p:Clone()
		for _, d in ipairs(c:GetChildren()) do d:Destroy() end
		c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
		c.Size = p.Size * F
		c.LocalTransparencyModifier = 0
		c.Color = baseColor(p)
		local rel = origin:ToObjectSpace(p.CFrame)
		rel = CFrame.new(rel.Position * F) * rel.Rotation
		local g = p:FindFirstChildOfClass("WeldConstraint")
		cp.parts[#cp.parts + 1] = {p = c, rel = rel, base = c.Transparency, group = g and g.Part0 and g.Part0.Name or ""}
		c.Parent = fxFolder
	end
	-- sub-rig pivots relative to F0 (for spinning parts of the copy)
	cp.pivots = {}
	for g in pairs(tr.groups) do
		local rel = origin:ToObjectSpace(g.CFrame)
		cp.pivots[g.Name] = CFrame.new(rel.Position * F) * rel.Rotation
	end
	flights += 1
	player:SetAttribute("TrooKitFXFlights", flights)
	return cp
end
local function placeCopy(cp, cf, transp, sub)
	for _, e in ipairs(cp.parts) do
		local rel = e.rel
		local sp = sub and sub[e.group]
		if sp then
			local pv = cp.pivots[e.group]
			if pv then rel = pv * sp * pv:Inverse() * rel end
		end
		e.p.CFrame = cf * rel
		local tt = math.max(e.base, transp or 0)
		if e.p.Transparency ~= tt then e.p.Transparency = tt end
	end
end
local function dropCopy(cp)
	if not cp then return end
	for _, e in ipairs(cp.parts) do e.p:Destroy() end
end
local function bodyRotOf(char)
	local r = hrpOf(char)
	return r and r.CFrame.Rotation or CFrame.identity
end

-- one flight: wait for the anchor, then follow it ------------------------------------------------------------------
-- spec: {rig, t0 (os.clock), pos, radius, ok, F, orient = "body" | "heading" | "velocity", spin(u, dt) -> sub table,
--   hideSiblings, hideModel, land(cp, lastCf, st)} ; stays pending for 0.5 s
local function startFlight(st, key, box, spec)
	if not on("Fly") then return end
	local fl = {spec = spec, box = box, key = key, t0 = spec.t0, born = os.clock()}
	local id = key .. ":" .. spec.rig
	local old = st.flights[id]
	if old then dropCopy(old.copy) end
	st.flights[id] = fl
end
local function stepFlight(st, id, fl, dt)
	local spec = fl.spec
	if not fl.anchor then
		local a, at = findAnchor(fl.t0 - 0.35, spec.pos, spec.radius, spec.ok)
		if a then
			claimed[a] = true
			fl.anchor, fl.anchorAt = a, at
			fl.hide = {a}
			if spec.hideModel and a.Parent and a.Parent:IsA("Model") then
				for _, d in ipairs(a.Parent:GetDescendants()) do if d:IsA("BasePart") and d ~= a then fl.hide[#fl.hide + 1] = d end end
			end
			if spec.hideSiblings then
				for _, e in ipairs(recent) do
					local p = e.p
					if p ~= a and not claimed[p] and p.Parent and math.abs(e.at - at) < 0.1 and p.Material ~= Enum.Material.Neon
						and p.Material ~= Enum.Material.ForceField and (p.Position - a.Position).Magnitude < spec.radius then
						claimed[p] = true
						fl.hide[#fl.hide + 1] = p
					end
				end
			end
			local tr = tree(st, fl.box, spec.rig)
			if not tr then st.flights[id] = nil return end
			fl.copy = makeCopy(tr, bodyRotOf(st.char), spec.F or 1)
			fl.bodyRot = bodyRotOf(st.char)
			fl.last = a.Position
			fl.u = 0
			note(fl.key, "fly")
		elseif os.clock() - fl.born > 0.5 then
			st.flights[id] = nil
			return
		else
			return
		end
	end
	local a = fl.anchor
	if not a.Parent or not on("Fly") then
		if spec.land and fl.lastCf and on("Fly") and not fl.landing then
			fl.landing = os.clock()
		end
		if fl.landing and os.clock() - fl.landing < 0.5 then
			spec.land(fl.copy, fl.lastCf, (os.clock() - fl.landing) / 0.5)
			return
		end
		dropCopy(fl.copy)
		st.flights[id] = nil
		return
	end
	for _, p in ipairs(fl.hide) do if p.Parent then setLTM(p, 1) end end
	local pos = a.Position
	local vel = (pos - fl.last) / math.max(dt, 1e-3)
	fl.last = pos
	fl.u += dt
	local rot = fl.bodyRot
	if spec.orient == "heading" then
		local lv = a.CFrame.LookVector
		local flat = Vector3.new(lv.X, 0, lv.Z)
		if flat.Magnitude > 1e-3 then rot = CFrame.lookAt(Vector3.zero, flat.Unit).Rotation end
	elseif spec.orient == "velocity" then
		if vel.Magnitude > 1 then rot = CFrame.lookAt(Vector3.zero, vel.Unit).Rotation fl.velRot = rot else rot = fl.velRot or rot end
	end
	local extra, sub = CFrame.identity, nil
	if spec.spin then extra, sub = spec.spin(fl.u, dt) end
	local cf = CFrame.new(pos) * rot * (extra or CFrame.identity)
	fl.lastCf = cf
	placeCopy(fl.copy, cf, a.Transparency, sub)
end

-- MENDER DRONE -----------------------------------------------------------------------------------------------------------
local function menderStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TrooMenderAt")
	local u = t - at
	local W = 0.45
	local rate, heat = 120, idle(t)
	if u >= 0 and u < W then rate, heat = 120 + 1300 * ease(u / W), 0.2 + 0.8 * ease(u / W)
	elseif u >= W and u < W + 0.3 then rate, heat = 1420, 1 - (u - W) / 0.3 * 0.6 end
	st.omAng = ((st.omAng or 0) + rate * dt) % 360
	localRig(box, "OM_Rotor", CFrame.Angles(0, math.rad(st.omAng), 0))
	glow(cached(st, box, "omGlow", {"OM_Core", "OM_Lens", "OM_Guard", "OM_Lamp"}), C.greenHot, heat)
	local gone = away(st, box, "omender", {"carry"})
	local tr = tree(st, box, "OM_Drone")
	hideTree(tr, gone)
	if gone and not st.omGone and tr then
		note("omender", "away")
		local k = scaleOf(box)
		startFlight(st, "omender", box, {rig = "OM_Drone", t0 = os.clock(), pos = tr.root.Position, radius = 12 * k, F = 2, orient = "heading",
			hideModel = true,
			ok = function(p) return p.Name == "Shell" and p.Parent ~= nil and p.Parent.Name == "MenderDrone" end,
			spin = function(uu) return nil, {KitGroup_OM_Rotor = CFrame.Angles(0, math.rad(uu * 1440 % 360), 0)} end})
	end
	st.omGone = gone
end

-- ARC LANTERN ------------------------------------------------------------------------------------------------------------
local function lanternStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TrooLanternAt")
	local u = t - at
	local W = 0.42
	local heat = idle(t, 1)
	if u >= 0 and u < W then heat = (0.4 + 0.6 * ease(u / W)) * (0.6 + 0.4 * math.sin(t * 60)) end
	glow(cached(st, box, "olGlow", {"OL_Core", "OL_Coil1"}), C.blueHot, heat)
	localRig(box, "OL_Lantern", CFrame.Angles(math.rad(4 * math.sin(t * 2.6)), 0, math.rad(3 * math.sin(t * 1.9))))
	local gone = away(st, box, "olantern", {"carry"})
	local tr = tree(st, box, "OL_Lantern")
	hideTree(tr, gone)
	if gone and not st.olGone and tr then
		note("olantern", "away")
		local k = scaleOf(box)
		local core = box:FindFirstChild("OL_Core")
		startFlight(st, "olantern", box, {rig = "OL_Lantern", t0 = os.clock(), pos = core and core.Position or tr.root.Position,
			radius = 8 * k, F = 1.15, orient = "body", hideSiblings = true,
			ok = function(p) return isBall(p) and p.Material == Enum.Material.Neon and hasChild(p, "PointLight") end,
			spin = function(uu) return CFrame.new(0, 0.575 * k, 0) * CFrame.Angles(math.rad(-30 * math.sin(math.min(uu / 0.6, 1) * math.pi)), 0, 0), nil end})
	end
	st.olGone = gone
end

-- SAP WALL ---------------------------------------------------------------------------------------------------------------
local function sapStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TrooSapAt")
	local u = t - at
	local W = 0.34
	local heat = idle(t, 2)
	if u >= 0 and u < W then heat = 0.3 + 0.7 * ease(u / W) end
	glow(cached(st, box, "osGlow", {"OS_Sap"}), C.amberHot, heat)
	local gone = away(st, box, "osapwall", {"carry"})
	local tr = tree(st, box, "OS_Pod")
	hideTree(tr, gone)
	if gone and not st.osGone and tr then
		note("osapwall", "away")
		local k = scaleOf(box)
		startFlight(st, "osapwall", box, {rig = "OS_Pod", t0 = os.clock(), pos = tr.root.Position, radius = 8 * k, F = 1, orient = "body",
			ok = function(p) return isBall(p) and p.Material == Enum.Material.Neon and hasChild(p, "PointLight") end,
			spin = function(uu) return CFrame.Angles(math.rad(uu * 540), 0, 0), nil end})
	end
	st.osGone = gone
end

-- FEATHER SHED -----------------------------------------------------------------------------------------------------------
local function shedFling(st, box, k)
	local r = hrpOf(st.char)
	local c = r and r.Position or box:GetPivot().Position
	for _, rig in ipairs({"OF_StackL", "OF_StackR"}) do
		local tr = tree(st, box, rig)
		if tr then
			for _, p in ipairs(tr.list) do
				local cl = p:Clone()
				for _, d in ipairs(cl:GetChildren()) do d:Destroy() end
				cl.Anchored, cl.CanCollide, cl.CanQuery, cl.CanTouch = true, false, false, false
				cl.LocalTransparencyModifier = 0
				cl.Color = baseColor(p)
				cl.Parent = fxFolder
				local dir = p.Position - c
				dir = Vector3.new(dir.X, 0, dir.Z)
				dir = (dir.Magnitude > 1e-3 and dir.Unit or Vector3.xAxis) + Vector3.new(0, 0.8, 0)
				local goal = p.CFrame + dir * 6 * k / 1 + Vector3.new(0, 0, 0)
				local side = rig == "OF_StackL" and 1 or -1
				TweenService:Create(cl, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{CFrame = goal * CFrame.Angles(0, 0, math.rad(260 * side)), Transparency = 1}):Play()
				Debris:AddItem(cl, 0.75)
			end
		end
	end
end
local function shedStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TrooShedAt")
	local u = t - at
	local heat = idle(t, 3)
	if u >= 0 and u < 0.15 then heat = 1 elseif u >= 0.15 and u < 0.45 then heat = 1 - (u - 0.15) / 0.3 end
	glow(cached(st, box, "ofGlow", {"OF_Edge"}), C.goldHot, heat)
	local gone = away(st, box, "oshed", {"shed"})
	hideTree(tree(st, box, "OF_StackL"), gone)
	hideTree(tree(st, box, "OF_StackR"), gone)
	if gone and not st.ofGone then
		note("oshed", "fling")
		local k = scaleOf(box)
		if on("Fly") then
			shedFling(st, box, k)
			-- TrooPartsFX's old-look plate copies, added with the hide: hidden here
			st.ofHideUntil = os.clock() + 0.8
			st.ofT0 = os.clock()
		end
	end
	if st.ofHideUntil and os.clock() < st.ofHideUntil then
		local r = hrpOf(char)
		local k = scaleOf(box)
		for _, e in ipairs(recent) do
			local p = e.p
			if p.Parent and math.abs(e.at - st.ofT0) < 0.25 and not claimed[p] and p.Material ~= Enum.Material.Neon
				and p.Material ~= Enum.Material.ForceField and r and (p.Position - r.Position).Magnitude < 10 * k then
				setLTM(p, 1)
			end
		end
	end
	st.ofGone = gone
end

-- FEATHER PORTAL ---------------------------------------------------------------------------------------------------------
local function portalStep(st, box, dt, t)
	local char = st.char
	local at = math.max(since(char, "TrooPortalAt"), since(char, "TrooRiftAt")) -- the rift's first press too
	local u = t - at
	local rate, heat = 0, idle(t, 4)
	if u >= 0 and u < 0.52 then rate, heat = 900 * ease(u / 0.52), 0.3 + 0.7 * ease(u / 0.52) end
	st.opAng = ((st.opAng or 0) + rate * dt) % 360
	if rate == 0 and st.opAng ~= 0 then st.opAng = 0 end
	localRig(box, "OP_RingA", CFrame.Angles(0, 0, math.rad(st.opAng)))
	localRig(box, "OP_RingB", CFrame.Angles(0, 0, math.rad(-st.opAng)))
	glow(cached(st, box, "opGlow", {"OP_Glow"}), C.tealHot, heat)
	local goneA = away(st, box, "oportal", {"carry1"})
	local goneB = away(st, box, "oportal", {"carry2"})
	hideTree(tree(st, box, "OP_RingA"), goneA)
	hideTree(tree(st, box, "OP_RingB"), goneB)
	if (goneA and not st.opA) or (goneB and not st.opB) then note("oportal", "away") end
	st.opA, st.opB = goneA, goneB
end

-- BLOOM TANK -------------------------------------------------------------------------------------------------------------
local function bloomStep(st, box, dt, t)
	local char = st.char
	local pa = since(char, "TrooBloomPulseAt")
	local heat = 0.25 + 0.15 * math.sin(t * 3.1)
	if t >= pa and t < pa + 0.3 then heat = 1 end
	glow(cached(st, box, "obGlow", {"OB_Fluid", "OB_Wheel"}), C.limeHot, heat)
	if t >= pa and t < pa + 1 and st.obP ~= pa then
		st.obP = pa
		note("obloom", "pulse")
		local nz = box:FindFirstChild("OB_Nozzle")
		local k = scaleOf(box)
		if nz then flash(nz.Position, C.lime, 0.6 * k, 3 * k, 0.3) end
	end
end

-- THROWS: Burst Bud / Dome Puck / Back Turret ----------------------------------------------------------------------------
local function throwStep(st, box, dt, t, key, prefix, rig, glowList, hot, ballColorOk, spin, land, windupFn)
	local char = st.char
	local at = since(char, prefix .. "At")
	local u = t - at
	local heat = idle(t, 5)
	if u >= 0 and u < THROW then heat = 0.3 + 0.7 * ease(u / THROW) elseif u >= THROW and u < THROW + 0.3 then heat = 1 - (u - THROW) / 0.3 * 0.7 end
	glow(cached(st, box, key .. "Glow", glowList), hot, heat)
	if windupFn then windupFn(u) end
	local old = away(st, box, key, {"carry"})
	-- TrooSlotFX hides the old pieces at the press; the kit rig stays for the wind-up and leaves at the throw
	local gone = old and not (u >= 0 and u < THROW)
	local tr = tree(st, box, rig)
	hideTree(tr, gone)
	local from = char:GetAttribute(prefix .. "From")
	if u >= THROW and u < THROW + 1.5 and st[key .. "Thrown"] ~= at and tr then
		st[key .. "Thrown"] = at
		note(key, "throw")
		local k = scaleOf(box)
		startFlight(st, key, box, {rig = rig, t0 = os.clock() - 0.05, pos = typeof(from) == "Vector3" and from or tr.root.Position,
			radius = 8 * k, F = 1.4, orient = "body",
			ok = function(p) return isBall(p) and p.Material == Enum.Material.Neon and hasChild(p, "Trail") end,
			spin = spin, land = land})
	end
end
local function burstStep(st, box, dt, t)
	throwStep(st, box, dt, t, "oburst", "TrooBurst", "OU_Bud", {"OU_Core", "OU_Vein"}, C.pinkHot, nil, nil,
		function(cp, cf, v)
			local sub = {}
			for i = 0, 3 do sub["KitGroup_OU_Petal" .. i] = CFrame.Angles(0, 0, math.rad(-100 * ease(v * 1.6))) end
			placeCopy(cp, cf, ease((v - 0.5) / 0.5), sub)
		end)
end
local function domeStep(st, box, dt, t)
	throwStep(st, box, dt, t, "odome", "TrooDome", "OD_Puck", {"OD_Lens"}, C.skyHot, nil,
		function(uu) return CFrame.Angles(0, 0, math.rad(90 * ease(uu / 0.6))), nil end, nil,
		function(u)
			local a = (u >= 0 and u < THROW) and 720 * ease(u / THROW) or 0
			localRig(box, "OD_Puck", CFrame.Angles(math.rad(a), 0, 0))
		end)
end
local function sentryStep(st, box, dt, t)
	-- idle: the head scans
	localRig(box, "OT_Head", CFrame.Angles(0, math.rad(25 * math.sin(t * 0.9)), 0))
	throwStep(st, box, dt, t, "osentry", "TrooSentry", "OT_Turret", {"OT_BaseGlow", "OT_DrumGlow", "OT_Visor"}, C.orangeHot, nil,
		function(uu) return CFrame.Angles(math.rad(360 * ease(uu / 0.6)), 0, 0), nil end)
end

-- SLEEP DART -------------------------------------------------------------------------------------------------------------
local function sleepStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TrooSleepAt")
	local fire = num(char, "TrooSleepFireAt")
	local heat = idle(t, 6)
	if t >= at and (not fire or fire < at or t < fire) and t - at < 2 then heat = 0.3 + 0.7 * ease((t - at) / 0.3) end
	if fire and t >= fire and t < fire + 0.2 then heat = 1 end
	glow(cached(st, box, "ozGlow", {"OZ_Band", "OZ_Sight", "OZ_DartTip"}), C.violetHot, heat)
	local tr = tree(st, box, "OZ_Dart")
	local reload = fire and t >= fire and t < fire + 0.8
	hideTree(tr, reload)
	-- the reload slides the dart back in
	local slide = (fire and t >= fire + 0.8 and t < fire + 1.0) and (1 - ease((t - fire - 0.8) / 0.2)) or 0
	localRig(box, "OZ_Dart", CFrame.new(0, 0, 0.35 * scaleOf(box) * slide))
	if fire and t >= fire and t < fire + 1 and st.ozF ~= fire and tr then
		st.ozF = fire
		note("osleep", "fire")
		local k = scaleOf(box)
		local mz = box:FindFirstChild("OZ_Muzzle")
		if mz then flash(mz.Position, C.violet, 0.4 * k, 2 * k, 0.15) end
		local from = char:GetAttribute("TrooSleepFrom")
		startFlight(st, "osleep", box, {rig = "OZ_Dart", t0 = os.clock() - 0.05, pos = typeof(from) == "Vector3" and from or tr.root.Position,
			radius = 8 * k, F = 2.5, orient = "velocity",
			ok = function(p) return isBall(p) and p.Material == Enum.Material.Neon and hasChild(p, "Trail") end})
	end
end

-- tracking -----------------------------------------------------------------------------------------------------------
local function track(char)
	if chars[char] or not char:IsA("Model") then return end
	chars[char] = {char = char, boxes = {}, lists = {}, flights = {}}
	char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then
			local st = chars[char]
			if st then for _, fl in pairs(st.flights) do dropCopy(fl.copy) end end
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
	if d:IsA("Humanoid") then scanHumanoid(d) end
end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") then scanHumanoid(d) end
end

local STEPS = {
	{key = "omender", flag = "Omender", fn = menderStep},
	{key = "olantern", flag = "Olantern", fn = lanternStep},
	{key = "osapwall", flag = "Osapwall", fn = sapStep},
	{key = "oshed", flag = "Oshed", fn = shedStep},
	{key = "oportal", flag = "Oportal", fn = portalStep},
	{key = "obloom", flag = "Obloom", fn = bloomStep},
	{key = "oburst", flag = "Oburst", fn = burstStep},
	{key = "odome", flag = "Odome", fn = domeStep},
	{key = "osleep", flag = "Osleep", fn = sleepStep},
	{key = "osentry", flag = "Osentry", fn = sentryStep},
}
local wasOn = {}
local lastCount = -1
RunService.RenderStepped:Connect(function(dt)
	prune()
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
					if on(s.flag) then
						wasOn[box] = true
						local ok, err = pcall(s.fn, st, box, dt, t)
						if not ok and not st.warned then st.warned = true warn("TrooKitV2FX " .. s.key .. ": " .. tostring(err)) end
					elseif wasOn[box] then
						wasOn[box] = nil
						resetBox(box)
					end
				end
			end
		end
		for id, fl in pairs(st.flights) do
			local ok, err = pcall(stepFlight, st, id, fl, dt)
			if not ok then
				dropCopy(fl.copy)
				st.flights[id] = nil
				if not st.warnedFly then st.warnedFly = true warn("TrooKitV2FX flight: " .. tostring(err)) end
			end
		end
		if any then count += 1 end
	end
	if count ~= lastCount then
		lastCount = count
		player:SetAttribute("TrooKitFXChars", count)
	end
end)
