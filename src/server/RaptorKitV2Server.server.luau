-- RaptorKitV2Server v1.2 (Mecha Dino Arena) — Raptor Kit v1.0 looks on the live parts. Kepu 2026-12-04 18:00 "do this exact
-- quality pass over all the raptor parts for design, and vfx" -> mockup docs/mockups/raptor_kit_v1.0 -> 19:11 "Okay let's
-- build these". Pass 1 = the new LOOKS (the effects come in pass 2, Micro Missiles in pass 3).
-- Additive: no part script changes. When a part script builds its model on a Raptor (a Model named below appears in a
-- character), this script adds the redesigned pieces from ServerStorage.DinoArcade.RaptorKitLooksV2 1.0 (generated from the
-- Blender designs) into that model as "KitV2_<key>" and makes the old look pieces invisible. The old pieces stay as invisible
-- anchors so everything that finds them by name keeps working (the Thrusters swivel, the cannon's ShockMuzzle, the adrenaline
-- fluid, CloakFX's plates, the blade trails). A hidden piece is held at Transparency 1 (attribute KitV2HidT = its old value)
-- even when a script changes it later (CloakServer's Strip_ glow, ScreechServer's MuzzleGlow).
--   Mecha_Thrusters   -> "thrusters": hides Booster_ / Nozzle_ / Fin_; the new engines hang from the old Booster_L / _R (so
--                        they swivel with BoostPose when MechaServer's hinge is on); each FlameAt attachment and Jet_ part
--                        moves to the new nozzle bell's mouth (TH_BellGlowL / R; the glow disc first moves just past
--                        the bell's mouth, as the Roblox bell is a solid cylinder).
--   Mecha_ShockCannon -> "cannon": hides Pod / Barrel / Coil_ / MuzzleRing / MuzzleGlow; the cannon hangs from the old Pod;
--                        ShockMuzzle moves to the middle of the three prong tips (shots and the aim line start there).
--   Mecha_Adrenaline  -> "adrenaline" (shoulder-tank style only): hides Tank_ / Glass_ / TankCap_ / Tube.
--   Mecha_EnergyShield-> "shield": hides Emitter*.
--   Mecha_Cloak       -> "cloak": hides Plate_ / Fin_ / Strip_.
--   Mecha_Blade       -> "blade": hides Claw_ / ClawTip_ / Sickle / ArmBlade.
--   Shock Mine        -> "mine": while the character's MineEnabled is true, a Model "Mecha_MineCradle" holds the tail cradle
--                        with three mines; mines show for MineChargesLeft (front mine leaves first).
-- Only on a Raptor (RaptorKitLooksV2.isRaptor). Other dinos keep the old looks. Characters: every Humanoid's parent Model in
--   Workspace (players, and bots in the island's Bots folder).
-- Settings (script attributes, read at each dress): RaptorKitV2Enabled (default true; false = the old looks, applied to
--   models built after the change), RaptorKitV2<Key>Enabled per part (Thrusters, Cannon, Adrenaline, Shield, Cloak, Blade,
--   Mine; default true).
-- Diagnostics: script RaptorKitV2ServerVersion, RaptorKitV2Dressed (count); character KitV2_<key> ("on" / reason).
-- v1.1 (Raptor Kit pass 1b, Kepu 2026-12-04 19:46 "Yes finish the raptor first"): the Lab part cards show the kit looks.
--   LabPreviewServer 1.2 is unchanged; when it stores ReplicatedStorage.LabPreviews.<pathId> for thrusters, screech,
--   adrenaline, shield, cloak, blade or traps (and for those already stored at start), this script builds a raptor
--   mannequin (RaptorModelData via DinoModelBuilder, at the origin facing -Z, never in Workspace), has the part script's
--   BuildPreview build the old part on it, dresses it as above (traps: the tail cradle with three mines), and stores the
--   kit pieces in its place: same name, attributes PathId and LabPreviewSize (bounding box size), every part anchored,
--   no joints, centred on the origin like LabPreviewServer's clean, plus attribute KitV2Preview = true. A part whose
--   kit build fails keeps the old card model. Switch: script attribute RaptorKitV2LabEnabled (default true, read when a
--   card is stored; RaptorKitV2Enabled false or the part's RaptorKitV2<Key>Enabled false also keeps the old card).
--   Diagnostic: script RaptorKitV2LabCards (comma list of ids redone).
-- v1.2 (Raptor Kit pass 3, Micro Missiles; RaptorKitLooksV2 1.1 "missiles" rows): while a Raptor's MicroEnabled is true
--   (SkillEffects 1.65) a Model "Mecha_MicroMissiles" holds the left-shoulder launcher pod ("KitV2_missiles"; MicroMissileServer 1.0
--   fires from its Pod_TubeHole0..3, RaptorKitV2FX 1.1 animates it); removed when MicroEnabled goes false. Lab card: a
--   BindableFunction "BuildPreview_mmissile" under this script (LabPreviewServer 1.2 plug-and-play, PreviewBody "Raptor") builds the
--   pod on the mannequin it is given. Switch: script attribute RaptorKitV2MissilesEnabled (default true; false = no pod, no card).
--   Character diagnostic KitV2_missiles.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local VERSION = "1.2"
script:SetAttribute("RaptorKitV2ServerVersion", VERSION)
if script:GetAttribute("RaptorKitV2Enabled") == nil then script:SetAttribute("RaptorKitV2Enabled", true) end

local KEYS = {
	Mecha_Thrusters = {key = "thrusters", flag = "Thrusters", hide = {"Booster_", "Nozzle_", "Fin_"}},
	Mecha_ShockCannon = {key = "cannon", flag = "Cannon", hide = {"Pod", "Barrel", "Coil_", "MuzzleRing", "MuzzleGlow"}},
	Mecha_Adrenaline = {key = "adrenaline", flag = "Adrenaline", hide = {"Tank_", "Glass_", "TankCap_", "Tube"}},
	Mecha_EnergyShield = {key = "shield", flag = "Shield", hide = {"Emitter"}},
	Mecha_Cloak = {key = "cloak", flag = "Cloak", hide = {"Plate_", "Fin_", "Strip_"}},
	Mecha_Blade = {key = "blade", flag = "Blade", hide = {"Claw_", "ClawTip_", "Sickle", "ArmBlade"}},
}
for _, v in pairs(KEYS) do
	if script:GetAttribute("RaptorKitV2" .. v.flag .. "Enabled") == nil then script:SetAttribute("RaptorKitV2" .. v.flag .. "Enabled", true) end
end
if script:GetAttribute("RaptorKitV2MineEnabled") == nil then script:SetAttribute("RaptorKitV2MineEnabled", true) end
if script:GetAttribute("RaptorKitV2MissilesEnabled") == nil then script:SetAttribute("RaptorKitV2MissilesEnabled", true) end -- v1.2

local Kit
local function kit()
	if Kit then return Kit end
	local arc = ServerStorage:FindFirstChild("DinoArcade")
	local m = arc and arc:FindFirstChild("RaptorKitLooksV2")
	if m then
		local ok, r = pcall(require, m)
		if ok then Kit = r end
	end
	return Kit
end
local function enabled(flag)
	return script:GetAttribute("RaptorKitV2Enabled") ~= false and script:GetAttribute("RaptorKitV2" .. flag .. "Enabled") ~= false
end
local function bump()
	script:SetAttribute("RaptorKitV2Dressed", (script:GetAttribute("RaptorKitV2Dressed") or 0) + 1)
end

-- hold the hidden old pieces at Transparency 1
local function guard(model)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("KitV2HidT") ~= nil then
			d:GetPropertyChangedSignal("Transparency"):Connect(function()
				if d.Transparency ~= 1 and d:GetAttribute("KitV2HidT") ~= nil then d.Transparency = 1 end
			end)
		end
	end
end

local function moveAttachment(at, worldPos)
	if at and at:IsA("Attachment") then at.WorldPosition = worldPos end
end

local function afterThrusters(model, box)
	for _, side in ipairs({"L", "R"}) do
		local nz = model:FindFirstChild("Nozzle_" .. side)
		local at = nz and nz:FindFirstChild("FlameAt")
		local glow = box:FindFirstChild("TH_BellGlow" .. side)
		local bell = box:FindFirstChild("TH_Bell" .. side)
		local eng = box:FindFirstChild("TH_Engine" .. side)
		if glow and bell and eng then
			-- the Roblox bell is a solid cylinder (the Blender bell is open), so the glow disc sits just past its mouth
			local ax = bell.CFrame.RightVector
			if ax:Dot(bell.Position - eng.Position) < 0 then ax = -ax end
			glow.Position = bell.Position + ax * (bell.Size.X / 2 + glow.Size.X / 2 + 0.01) -- .Position: only this part moves
		end
		if at and glow then
			local old = at.WorldPosition
			local new = glow.Position
			moveAttachment(at, new)
			local jet = model:FindFirstChild("Jet_" .. side)
			if jet then jet.Position = jet.Position + (new - old) end -- .Position: only Jet_ moves (its WeldConstraint re-offsets);
			-- .CFrame would move the whole character assembly
		end
	end
end
local function afterCannon(model, box)
	local pod = model:FindFirstChild("Pod")
	local mz = pod and pod:FindFirstChild("ShockMuzzle")
	local sum, n = Vector3.zero, 0
	for i = 0, 2 do
		local t = box:FindFirstChild("SC_ProngTip" .. i)
		if t then sum += t.Position n += 1 end
	end
	if mz and n > 0 then moveAttachment(mz, sum / n) end
end

local function optsFor(spec, model)
	local opts = {hide = spec.hide}
	if spec.key == "thrusters" then
		local L, R = model:FindFirstChild("Booster_L"), model:FindFirstChild("Booster_R")
		opts.mounts = {TH_PivotL = (L and L:FindFirstChild("BoosterHinge")) and L or nil, TH_PivotR = (R and R:FindFirstChild("BoosterHinge")) and R or nil}
	elseif spec.key == "cannon" then
		opts.mounts = {SC_Pivot = model:FindFirstChild("Pod")}
	end
	return opts
end

local function dressModel(char, model)
	local spec = KEYS[model.Name]
	if not spec then return end
	if model:FindFirstChild("KitV2_" .. spec.key) then return end
	if not enabled(spec.flag) then char:SetAttribute("KitV2_" .. spec.key, "off") return end
	local K = kit()
	if not K then char:SetAttribute("KitV2_" .. spec.key, "noModule") return end
	if not K.isRaptor(char) then char:SetAttribute("KitV2_" .. spec.key, "notRaptor") return end
	if spec.key == "adrenaline" and not model:FindFirstChild("Tank_1") then char:SetAttribute("KitV2_" .. spec.key, "notTanks") return end
	local box, why = K.dress(char, spec.key, model, optsFor(spec, model))
	if not box then char:SetAttribute("KitV2_" .. spec.key, why or "fail") return end
	guard(model)
	if spec.key == "thrusters" then afterThrusters(model, box)
	elseif spec.key == "cannon" then afterCannon(model, box) end
	char:SetAttribute("KitV2_" .. spec.key, "on")
	bump()
end

-- the mine cradle on the tail (no part script builds a body part for the Shock Mine)
local function cradleShow(char, holder)
	local box = holder and holder:FindFirstChild("KitV2_mine")
	if not box then return end
	local left = math.clamp(math.floor(tonumber(char:GetAttribute("MineChargesLeft")) or 3), 0, 3)
	for i = 0, 2 do
		local visible = i >= 3 - left
		for _, d in ipairs(box:GetDescendants()) do
			if d:IsA("BasePart") and d.Name:sub(1, 8) == ("SM_Mine" .. i) then
				d.Transparency = visible and (d.Material == Enum.Material.Glass and 0.55 or 0) or 1
			end
		end
	end
end
local function refreshCradle(char)
	local holder = char:FindFirstChild("Mecha_MineCradle")
	local want = char:GetAttribute("MineEnabled") == true and enabled("Mine")
	local K = want and kit()
	if not (want and K and K.isRaptor(char)) then
		if holder then holder:Destroy() end
		return
	end
	if not holder then
		holder = Instance.new("Model")
		holder.Name = "Mecha_MineCradle"
		local box, why = K.dress(char, "mine", holder, {})
		if not box then char:SetAttribute("KitV2_mine", why or "fail") holder:Destroy() return end
		holder.Parent = char
		char:SetAttribute("KitV2_mine", "on")
		bump()
	end
	cradleShow(char, holder)
end

-- v1.2: the Micro Missiles pod (no part script builds a body part for it)
local function refreshPod(char)
	local holder = char:FindFirstChild("Mecha_MicroMissiles")
	local want = char:GetAttribute("MicroEnabled") == true and enabled("Missiles")
	local K = want and kit()
	if not (want and K and K.isRaptor(char)) then
		if holder then holder:Destroy() end
		return
	end
	if holder then return end
	holder = Instance.new("Model")
	holder.Name = "Mecha_MicroMissiles"
	local box, why = K.dress(char, "missiles", holder, {})
	if not box then char:SetAttribute("KitV2_missiles", why or "fail") holder:Destroy() return end
	holder.Parent = char
	char:SetAttribute("KitV2_missiles", "on")
	bump()
end

local watched = setmetatable({}, {__mode = "k"})
local function watchChar(char)
	if watched[char] then return end
	if not char:FindFirstChildOfClass("Humanoid") then return end
	watched[char] = true
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Model") and KEYS[c.Name] then task.defer(dressModel, char, c) end
	end
	char.ChildAdded:Connect(function(c)
		if c:IsA("Model") and KEYS[c.Name] then task.defer(dressModel, char, c) end
	end)
	char:GetAttributeChangedSignal("MineEnabled"):Connect(function() refreshCradle(char) end)
	char:GetAttributeChangedSignal("MineChargesLeft"):Connect(function() cradleShow(char, char:FindFirstChild("Mecha_MineCradle")) end)
	char:GetAttributeChangedSignal("Species"):Connect(function() refreshCradle(char) refreshPod(char) end)
	char:GetAttributeChangedSignal("MicroEnabled"):Connect(function() refreshPod(char) end) -- v1.2
	task.defer(refreshCradle, char)
	task.defer(refreshPod, char) -- v1.2
end

-- players and bots (bots live in a folder on the island): every Humanoid's parent Model, wherever it is
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then
		task.defer(function()
			local ch = d.Parent
			if ch and ch:IsA("Model") then watchChar(ch) end
		end)
	end
end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") then watchChar(d.Parent) end
end

-- v1.1: Lab part cards ----------------------------------------------------------------------------------------------
if script:GetAttribute("RaptorKitV2LabEnabled") == nil then script:SetAttribute("RaptorKitV2LabEnabled", true) end
local CARDS = { -- pathId -> the part script and its model name (traps: the mine cradle, built here)
	thrusters = {script = "MechaServer", model = "Mecha_Thrusters"}, screech = {script = "ScreechServer", model = "Mecha_ShockCannon"},
	adrenaline = {script = "AdrenalineServer", model = "Mecha_Adrenaline"}, shield = {script = "EnergyShieldServer", model = "Mecha_EnergyShield"},
	cloak = {script = "CloakServer", model = "Mecha_Cloak"}, blade = {script = "BladeServer", model = "Mecha_Blade"},
	traps = {mine = true},
}
local cardsDone = {}
local function mannequin()
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local b = da and da:FindFirstChild("DinoModelBuilder")
	local d = da and da:FindFirstChild("Models") and da.Models:FindFirstChild("RaptorModelData")
	if not (b and d) then return nil end
	local m = require(b).build(require(d), {name = "KitLabMannequin"})
	m:PivotTo(CFrame.new())
	return m
end
local function cardModel(id)
	local c = CARDS[id]
	local K = kit()
	if not (c and K) then return nil end
	local m = mannequin()
	if not m then return nil end
	local box
	local ok, err = pcall(function()
		if c.mine then
			if not enabled("Mine") then return end
			local holder = Instance.new("Model")
			holder.Name = "Mecha_MineCradle"
			holder.Parent = m
			box = K.dress(m, "mine", holder, {})
		else
			local spec = KEYS[c.model]
			if not (spec and enabled(spec.flag)) then return end
			local s = ServerScriptService:FindFirstChild(c.script, true)
			local fn = s and s:FindFirstChild("BuildPreview")
			local r = fn and fn:Invoke(m)
			if typeof(r) ~= "Instance" or not r:IsA("Model") then return end
			r.Parent = m
			if spec.key == "adrenaline" and not r:FindFirstChild("Tank_1") then return end
			box = K.dress(m, spec.key, r, optsFor(spec, r))
		end
	end)
	if not ok then warn("RaptorKitV2Server card " .. id .. ": " .. tostring(err)) end
	if not box then m:Destroy() return nil end
	box.Parent = nil
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
	end
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	m:Destroy()
	local cf, size = box:GetBoundingBox()
	box.WorldPivot = CFrame.new(cf.Position)
	box:PivotTo(CFrame.new())
	box.Name = id
	box:SetAttribute("PathId", id)
	box:SetAttribute("LabPreviewSize", size)
	box:SetAttribute("KitV2Preview", true)
	return box
end
local function redoCard(folder, child)
	if not CARDS[child.Name] or child:GetAttribute("KitV2Preview") == true then return end
	if script:GetAttribute("RaptorKitV2LabEnabled") == false or script:GetAttribute("RaptorKitV2Enabled") == false then return end
	local id = child.Name
	local model = cardModel(id)
	if not model then return end
	if child.Parent == folder then child:Destroy() end
	model.Parent = folder
	cardsDone[id] = true
	local ids = {}
	for k in pairs(cardsDone) do ids[#ids + 1] = k end
	table.sort(ids)
	script:SetAttribute("RaptorKitV2LabCards", table.concat(ids, ","))
end
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("LabPreviews", 120)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(redoCard, folder, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(redoCard, folder, c) end
end)

-- v1.2: the Micro Missiles Lab card (LabPreviewServer 1.2 finds BuildPreview_<pathId> under ServerScriptService)
do
	local fn = script:FindFirstChild("BuildPreview_mmissile") or Instance.new("BindableFunction")
	fn.Name = "BuildPreview_mmissile"
	fn:SetAttribute("PreviewBody", "Raptor")
	fn.OnInvoke = function(body)
		if typeof(body) ~= "Instance" or not body:IsA("Model") or not enabled("Missiles") then return nil end
		local K = kit()
		if not K then return nil end
		local holder = Instance.new("Model")
		holder.Name = "Mecha_MicroMissiles"
		holder.Parent = body
		local box = K.dress(body, "missiles", holder, {})
		if not box then holder:Destroy() return nil end
		return holder
	end
	fn.Parent = script
end
