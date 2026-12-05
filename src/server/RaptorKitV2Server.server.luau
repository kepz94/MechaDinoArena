-- RaptorKitV2Server v1.0 (Mecha Dino Arena) — Raptor Kit v1.0 looks on the live parts. Kepu 2026-12-04 18:00 "do this exact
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
local ServerStorage = game:GetService("ServerStorage")

local VERSION = "1.0"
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

local function dressModel(char, model)
	local spec = KEYS[model.Name]
	if not spec then return end
	if model:FindFirstChild("KitV2_" .. spec.key) then return end
	if not enabled(spec.flag) then char:SetAttribute("KitV2_" .. spec.key, "off") return end
	local K = kit()
	if not K then char:SetAttribute("KitV2_" .. spec.key, "noModule") return end
	if not K.isRaptor(char) then char:SetAttribute("KitV2_" .. spec.key, "notRaptor") return end
	if spec.key == "adrenaline" and not model:FindFirstChild("Tank_1") then char:SetAttribute("KitV2_" .. spec.key, "notTanks") return end
	local opts = {hide = spec.hide}
	if spec.key == "thrusters" then
		local L, R = model:FindFirstChild("Booster_L"), model:FindFirstChild("Booster_R")
		opts.mounts = {TH_PivotL = (L and L:FindFirstChild("BoosterHinge")) and L or nil, TH_PivotR = (R and R:FindFirstChild("BoosterHinge")) and R or nil}
	elseif spec.key == "cannon" then
		opts.mounts = {SC_Pivot = model:FindFirstChild("Pod")}
	end
	local box, why = K.dress(char, spec.key, model, opts)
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
	char:GetAttributeChangedSignal("Species"):Connect(function() refreshCradle(char) end)
	task.defer(refreshCradle, char)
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
