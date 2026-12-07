-- PachyKitV2Server v1.0 (Mecha Dino Arena) — Pachy Kit v1.0 pass 1: the new part looks on the Pachy. Kepu 2026-12-04 21:54
-- "Next pachy" -> mockup docs/mockups/pachy_kit_v1.0 -> 22:55 "Looks good, let's build it". Additive: no part script changed;
-- every part script still builds its own "Mecha_*" model and runs as before. Same approach as RaptorKitV2Server 1.0.
-- When one of these models appears on a Pachy (player or bot), ServerStorage.DinoArcade.PachyKitLooksV2 adds "KitV2_<key>"
-- inside it and the old look pieces are held at Transparency 1 (attribute KitV2HidT; they stay as invisible anchors, so every
-- effect and script that finds them by name keeps working):
--   Mecha_HookArm -> hook (winch gauntlet on the right forearm; HookServer still hides the forearm and keeps its "Barrel")
--   Mecha_Legs -> legs (shin plates, pistons, heel vents)
--   Mecha_ServoDash -> servo (hip pods; Bell_L / _R moved to the new nozzle glow so the Exhaust flame / blast / light come out
--     of the new bells; .Position only: the WeldConstraint re-offsets that part alone)
--   Mecha_DomeVisor -> visor (goggles; the ForceField panels the visor builds while it is up are not touched)
--   Mecha_InkTank -> ink (shoulder cannon; Barrel moved so its "Muzzle" attachment, where the shot starts, is at the new bore)
--   Mecha_TetherLauncher -> tether (tail mortar; Barrel moved so its "Muzzle" is at the new muzzle ring)
--   Mecha_BloodVials -> blood (collar + vials; Nozzle_L / _R moved to the new nozzle tips so the "Spray" comes out there)
-- Med-Station (no look on the dino until now): Model "Mecha_MedCradle" on the back while the character's MedEnabled is true;
--   the carried pad (pieces "MS_Pad*") is hidden from a drop (MedDroppedAt) until MedReadyAt (the cooldown). A pad on the
--   ground (Workspace.MedStations.MedPad) gets the kit pad ("KitV2_med", anchored, opened to the pad's size) and its old
--   Base / Rim / Core are held at Transparency 1; the dashed Edge ring and the heal waves are unchanged.
-- Lab cards (ReplicatedStorage.LabPreviews): hookarm / mechalegs / servodash / visor / ink / tether / bloodrush / medstation
--   are rebuilt with the kit looks (attribute KitV2Preview), from a pachy mannequin and each script's BuildPreview_<id>.
-- Switches (script attributes, default true): PachyKitV2Enabled (all), PachyKitV2<Flag>Enabled per part (Hook, Legs, Servo,
--   Visor, Ink, Tether, Blood, Med), PachyKitV2LabEnabled. Read when a model appears (turning one off later keeps the dressed
--   models until the next build).
-- Diagnostics: script PachyKitV2ServerVersion, PachyKitV2Dressed (count), PachyKitV2LabCards; character KitV2_<key>
--   ("on" / "off" / "noModule" / "notPachy" / reason).
-- v1.1 (Studio test 2026-12-07: the ground kit pad came out 0.86 studs across on a 7-stud pad): MedStationServer 1.3 unfolds
--   the pad from 10% size over 0.3 s and 1.0 read the Base size at once. Now the old Base / Rim / Core are hidden at once,
--   the kit pad is built when the Base size has stopped changing (from 0.35 s, at most 1 s more) and fades in over 0.15 s.
--   Switch: script attribute PachyKitV2PadWaitEnabled (default true; false = 1.0).
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService") -- v1.1

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 ground pad built at the unfolded size
script:SetAttribute("PachyKitV2ServerVersion", VERSION)
if script:GetAttribute("PachyKitV2Enabled") == nil then script:SetAttribute("PachyKitV2Enabled", true) end

local KEYS = {
	Mecha_HookArm = {key = "hook", flag = "Hook", hide = {"Strap", "Buckle", "Socket", "Housing", "Rail", "Nut", "Spool", "RedRing", "Rod", "Yoke", "Shank", "Bend", "Barb", "Point", "Sleeve", "Claw", "Prong"}},
	Mecha_Legs = {key = "legs", flag = "Legs", hide = {"Cover", "Piston", "Vent"}},
	Mecha_ServoDash = {key = "servo", flag = "Servo", hide = {"Housing_", "Bell_"}},
	Mecha_DomeVisor = {key = "visor", flag = "Visor", hide = {"Rim_", "Lens_", "Plate", "Slit"}},
	Mecha_InkTank = {key = "ink", flag = "Ink", hide = {"Tank", "Window", "Cap", "Barrel"}},
	Mecha_TetherLauncher = {key = "tether", flag = "Tether", hide = {"Base", "Barrel", "Drum", "Tip"}},
	Mecha_BloodVials = {key = "blood", flag = "Blood", hide = {"Glass_", "Blood_", "CapTop_", "CapBottom_", "Nozzle_"}},
}
for _, f in ipairs({"Hook", "Legs", "Servo", "Visor", "Ink", "Tether", "Blood", "Med", "Lab"}) do
	if script:GetAttribute("PachyKitV2" .. f .. "Enabled") == nil then script:SetAttribute("PachyKitV2" .. f .. "Enabled", true) end
end

local Kit
local function kit()
	if Kit then return Kit end
	local arc = ServerStorage:FindFirstChild("DinoArcade")
	local m = arc and arc:FindFirstChild("PachyKitLooksV2")
	if m then
		local ok, r = pcall(require, m)
		if ok then Kit = r end
	end
	return Kit
end
local function enabled(flag)
	return script:GetAttribute("PachyKitV2Enabled") ~= false and script:GetAttribute("PachyKitV2" .. flag .. "Enabled") ~= false
end
local function bump()
	script:SetAttribute("PachyKitV2Dressed", (script:GetAttribute("PachyKitV2Dressed") or 0) + 1)
end
local function now() return workspace:GetServerTimeNow() end

-- keep a hidden old piece hidden if its script sets Transparency again
local function guard(model)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("KitV2HidT") ~= nil and not d:GetAttribute("KitV2Guarded") then
			d:SetAttribute("KitV2Guarded", true)
			d:GetPropertyChangedSignal("Transparency"):Connect(function()
				if d.Transparency ~= 1 and d:GetAttribute("KitV2HidT") ~= nil then d.Transparency = 1 end
			end)
		end
	end
end
local function centreOf(box, prefix)
	local sum, n = Vector3.zero, 0
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and d.Name:sub(1, #prefix) == prefix then sum += d.Position n += 1 end
	end
	return n > 0 and sum / n or nil
end
-- move part p (WeldConstraint-joined, so .Position moves only it) so that its attachment `at` lands on world point w
local function shiftPart(p, at, w)
	if not (p and p:IsA("BasePart") and w) then return end
	local from = (at and at:IsA("Attachment")) and at.WorldPosition or p.Position
	p.Position = p.Position + (w - from)
end

local AFTER = {}
AFTER.servo = function(model, box)
	for _, s in ipairs({"L", "R"}) do
		shiftPart(model:FindFirstChild("Bell_" .. s), nil, centreOf(box, "SD_BellGlow" .. s))
	end
end
AFTER.ink = function(model, box)
	local b = model:FindFirstChild("Barrel")
	local bore = box:FindFirstChild("IK_Bore")
	if b and bore then shiftPart(b, b:FindFirstChild("Muzzle"), bore.Position) end
end
AFTER.tether = function(model, box)
	local b = model:FindFirstChild("Barrel")
	local w = centreOf(box, "TS_MuzzleGlow")
	if b and w then shiftPart(b, b:FindFirstChild("Muzzle"), w) end
end
AFTER.blood = function(model, box)
	for _, s in ipairs({"L", "R"}) do
		local nz, cap = box:FindFirstChild("BR_Nozzle" .. s), box:FindFirstChild("BR_CapOut" .. s)
		if nz and cap then
			local out = (nz.Position - cap.Position).Unit
			shiftPart(model:FindFirstChild("Nozzle_" .. s), nil, nz.Position + out * (nz.Size.X / 2))
		end
	end
end

local function dressModel(char, model)
	local spec = KEYS[model.Name]
	if not spec then return end
	if model:FindFirstChild("KitV2_" .. spec.key) then return end
	if not enabled(spec.flag) then char:SetAttribute("KitV2_" .. spec.key, "off") return end
	local K = kit()
	if not K then char:SetAttribute("KitV2_" .. spec.key, "noModule") return end
	if not K.isPachy(char) then return end
	if spec.key == "visor" and model:GetAttribute("Goggles") ~= true then char:SetAttribute("KitV2_visor", "notGoggles") return end
	local box, why = K.dress(char, spec.key, model, {hide = spec.hide})
	if not box then char:SetAttribute("KitV2_" .. spec.key, why or "fail") return end
	guard(model)
	if AFTER[spec.key] then AFTER[spec.key](model, box) end
	char:SetAttribute("KitV2_" .. spec.key, "on")
	bump()
end

-- Med-Station cradle on the back
local function padShow(char)
	local holder = char:FindFirstChild("Mecha_MedCradle")
	local box = holder and holder:FindFirstChild("KitV2_med")
	if not box then return end
	local ready = tonumber(char:GetAttribute("MedReadyAt")) or 0
	local dropped = tonumber(char:GetAttribute("MedDroppedAt")) or -1
	local away = dropped > 0 and now() < ready
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("BasePart") and d.Name:sub(1, 6) == "MS_Pad" then
			d.Transparency = away and 1 or (d.Material == Enum.Material.Glass and 0.55 or 0)
		end
	end
	if away then
		task.delay(math.max(0.05, ready - now() + 0.05), function()
			if char.Parent then padShow(char) end
		end)
	end
end
local function refreshCradle(char)
	local holder = char:FindFirstChild("Mecha_MedCradle")
	local want = char:GetAttribute("MedEnabled") == true and enabled("Med")
	local K = want and kit()
	if not (want and K and K.isPachy(char)) then
		if holder then holder:Destroy() end
		return
	end
	if not holder then
		holder = Instance.new("Model")
		holder.Name = "Mecha_MedCradle"
		local box, why = K.dress(char, "med", holder, {})
		if not box then char:SetAttribute("KitV2_med", why or "fail") holder:Destroy() return end
		holder.Parent = char
		char:SetAttribute("KitV2_med", "on")
		bump()
	end
	padShow(char)
end

-- the pad on the ground
local function dressPad(pad)
	if not (pad:IsA("Model") and pad.Name == "MedPad") or pad:FindFirstChild("KitV2_med") then return end
	if not enabled("Med") then return end
	local K = kit()
	local base = pad:WaitForChild("Base", 2)
	if not (K and base and base:IsA("BasePart")) then return end
	if script:GetAttribute("PachyKitV2PadWaitEnabled") ~= false then -- v1.1
		-- MedStationServer 1.3 unfolds the pad: Base / Rim / Core grow from 10% to full size over 0.3 s (Back ease). The old
		-- pieces are hidden now and the kit pad is built once the Base has reached its full size (1.0 read the 10% size).
		for _, n in ipairs({"Base", "Rim", "Core"}) do
			local p = pad:FindFirstChild(n)
			if p and p:IsA("BasePart") and p:GetAttribute("KitV2HidT") == nil then
				p:SetAttribute("KitV2HidT", p.Transparency)
				p.Transparency = 1
			end
		end
		guard(pad)
		task.wait(0.35)
		local last, t0 = -1, os.clock()
		while os.clock() - t0 < 1 do
			local y = math.max(base.Size.Y, base.Size.Z)
			if math.abs(y - last) < 1e-3 then break end
			last = y
			task.wait(0.1)
		end
		if not pad.Parent or pad:FindFirstChild("KitV2_med") then return end
	end
	local d = math.max(base.Size.Y, base.Size.Z) -- a cylinder's diameter
	local k = d / 1.9 -- the kit pad is 1.9 studs across at k = 1
	local bottom = base.Position - Vector3.yAxis * (math.min(base.Size.X, d) / 2)
	local cf = CFrame.new(bottom + Vector3.yAxis * (0.21 * k + 0.02))
	local box = K.buildAt("med", "MS_Pad", "MS_Pad", cf, k)
	if not box then return end
	for _, p in ipairs(box:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide, p.CanQuery, p.CanTouch = false, false, false end
	end
	if script:GetAttribute("PachyKitV2PadWaitEnabled") ~= false then -- v1.1: the kit pad fades in (0.15 s)
		for _, p in ipairs(box:GetDescendants()) do
			if p:IsA("BasePart") then
				local tr = p.Transparency
				p.Transparency = 1
				TweenService:Create(p, TweenInfo.new(0.15), {Transparency = tr}):Play()
			end
		end
	end
	box.Parent = pad
	for _, n in ipairs({"Base", "Rim", "Core"}) do
		local p = pad:FindFirstChild(n)
		if p and p:IsA("BasePart") and p:GetAttribute("KitV2HidT") == nil then
			p:SetAttribute("KitV2HidT", p.Transparency)
			p.Transparency = 1
		end
	end
	guard(pad)
	bump()
end
task.spawn(function()
	local folder = workspace:WaitForChild("MedStations", 600)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(dressPad, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(dressPad, c) end
end)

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
	char:GetAttributeChangedSignal("MedEnabled"):Connect(function() refreshCradle(char) end)
	char:GetAttributeChangedSignal("Species"):Connect(function() refreshCradle(char) end)
	char:GetAttributeChangedSignal("MedReadyAt"):Connect(function() padShow(char) end)
	char:GetAttributeChangedSignal("MedDroppedAt"):Connect(function() padShow(char) end)
	task.defer(refreshCradle, char)
end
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

-- Lab cards
local CARDS = { -- pathId -> the BuildPreview function and the model it returns
	hookarm = {fn = "BuildPreview_hookarm", model = "Mecha_HookArm"}, mechalegs = {fn = "BuildPreview_mechalegs", model = "Mecha_Legs"},
	servodash = {fn = "BuildPreview_servodash", model = "Mecha_ServoDash"}, visor = {fn = "BuildPreview_visor", model = "Mecha_DomeVisor"},
	ink = {fn = "BuildPreview_ink", model = "Mecha_InkTank"}, tether = {fn = "BuildPreview_tether", model = "Mecha_TetherLauncher"},
	bloodrush = {fn = "BuildPreview_bloodrush", model = "Mecha_BloodVials"}, medstation = {pad = true},
}
local cardsDone = {}
local function mannequin()
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local b = da and da:FindFirstChild("DinoModelBuilder")
	local d = da and da:FindFirstChild("Models") and da.Models:FindFirstChild("PachyModelData")
	if not (b and d) then return nil end
	local m = require(b).build(require(d), {name = "KitLabMannequinPachy"})
	m:PivotTo(CFrame.new())
	return m
end
local function findFn(name)
	for _, d in ipairs(ServerScriptService:GetDescendants()) do
		if d:IsA("BindableFunction") and d.Name == name then return d end
	end
	return nil
end
local function cardModel(id)
	local c = CARDS[id]
	local K = kit()
	if not (c and K) then return nil end
	local box
	local m
	local ok, err = pcall(function()
		if c.pad then
			if not enabled("Med") then return end
			box = K.buildAt("med", "MS_Pad", "MS_Pad", CFrame.new(), 1)
			return
		end
		local spec = KEYS[c.model]
		if not (spec and enabled(spec.flag)) then return end
		m = mannequin()
		if not m then return end
		local fn = findFn(c.fn)
		local r = fn and fn:Invoke(m)
		if typeof(r) ~= "Instance" or not r:IsA("Model") then return end
		r.Parent = m
		box = K.dress(m, spec.key, r, {hide = spec.hide})
	end)
	if not ok then warn("PachyKitV2Server card " .. id .. ": " .. tostring(err)) end
	if not box then if m then m:Destroy() end return nil end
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
	if m then m:Destroy() end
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
	if script:GetAttribute("PachyKitV2LabEnabled") == false or script:GetAttribute("PachyKitV2Enabled") == false then return end
	local id = child.Name
	local model = cardModel(id)
	if not model then return end
	if child.Parent == folder then child:Destroy() end
	model.Parent = folder
	cardsDone[id] = true
	local ids = {}
	for k in pairs(cardsDone) do ids[#ids + 1] = k end
	table.sort(ids)
	script:SetAttribute("PachyKitV2LabCards", table.concat(ids, ","))
end
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("LabPreviews", 120)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(redoCard, folder, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(redoCard, folder, c) end
end)
