-- TrooKitV2Server v1.0 (Mecha Dino Arena) — Troodon Kit v1.0 pass 1: the new part looks on the Troodon. Kepu 2026-12-08 16:29
-- "Publish then next" -> mockup docs/mockups/troodon_kit_v1.0 (artifact 4zKsYfDgfdpXEjcbJKK4Qe) -> 17:21 "All good".
-- Additive: no part script changed; TrooPartsServer still builds every "OPart_<id>" model and every move script runs as
-- before. Same approach as DiloKitV2Server 1.0.
-- When one of these models appears on a Troodon (a character with Species "Troodon"),
-- ServerStorage.DinoArcade.TrooKitLooksV2 adds "KitV2_<key>" inside it and every old look piece of that model is held at
-- Transparency 1 (attribute KitV2HidT = the old value when it was visible) and marked KitV2Hidden = true. The old pieces keep
-- their LocalTransparencyModifier free: TrooPartsFX / TrooSlotFX set it on the carried pieces while a part is away, and
-- TrooKitV2FX reads it to hide the matching kit rig.
-- The old pieces stay as invisible anchors, so every effect and script that finds them keeps working; the carried pieces
-- the effects start from are moved onto the new kit (their OPartJoint Weld's C0, so the character is never moved):
--   OPart_omender -> omender (Mender Drone; the "carry" pieces -> the drone shell OM_Shell: the windup glow and the drone's
--     take-off)
--   OPart_olantern -> olantern (Arc Lantern; "carry" -> the lantern core OL_Core: the windup arcs and the flying lantern)
--   OPart_osapwall -> osapwall (Sap Wall; "carry" -> the sap ball OS_Sap: the windup glow and the pod's flight)
--   OPart_oshed -> oshed (Feather Shed)
--   OPart_oportal -> oportal (Feather Portal; "carry1" -> the ring A hoop OP_HoopA, "carry2" -> the ring B hoop OP_HoopB:
--     the rings' flights)
--   OPart_obloom -> obloom (Bloom Tank), OPart_oburst -> oburst (Burst Bud), OPart_odome -> odome (Dome Puck),
--   OPart_osleep -> osleep (Sleep Dart), OPart_osentry -> osentry (Back Turret): their throws / shots start at the server's
--     hand / head points, nothing moved.
-- Lab cards (ReplicatedStorage.LabPreviews): the 10 ids are rebuilt with the kit looks (attribute KitV2Preview), from a
--   Troodon mannequin and TrooPartsServer's BuildPreview_<id>.
-- Switches (script attributes, default true): TrooKitV2Enabled (all), TrooKitV2<Flag>Enabled per part (Omender, Olantern,
--   Osapwall, Oshed, Oportal, Obloom, Oburst, Odome, Osleep, Osentry), TrooKitV2LabEnabled, TrooKitV2MoveEnabled (the moves
--   above; false = the effects start at the old spots). Read when a model appears.
-- Diagnostics: script TrooKitV2ServerVersion, TrooKitV2Dressed (count), TrooKitV2LabCards, TrooKitV2Moved (pieces moved);
--   character KitV2_<key> ("on" / "off" / "noModule" / reason).
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local VERSION = "1.0"
if script:GetAttribute("TrooKitV2NewPartsEnabled") ~= false then VERSION = "1.1" end -- v1.1 Orbit Pods + Swap Pod looks
script:SetAttribute("TrooKitV2ServerVersion", VERSION)
if script:GetAttribute("TrooKitV2Enabled") == nil then script:SetAttribute("TrooKitV2Enabled", true) end

local IDS = {"omender", "olantern", "osapwall", "oshed", "oportal", "obloom", "oburst", "odome", "osleep", "osentry"}
-- v1.1 (Troodon new parts v1.0 Task 5, MDA-668, plan docs/plans/TROODON_NEW_PARTS_v1.0.md): two more ids, dressed the same way
--   from TrooKitLooksV2 1.1's appended rows: OPart_oorbit -> oorbit (Orbit Pods: the Back drum on the right thigh), OPart_oswap ->
--   oswap (Swap Pod: the Crest beacon on the head); their OPart models (TrooPartsServer 1.3) carry no old look, so nothing is hidden
--   and nothing moved. Lab cards for both. Switches (script attributes, default true): TrooKitV2NewPartsEnabled (read at start;
--   false = 1.0), TrooKitV2OorbitEnabled, TrooKitV2OswapEnabled (read when a model appears).
if script:GetAttribute("TrooKitV2NewPartsEnabled") == nil then script:SetAttribute("TrooKitV2NewPartsEnabled", true) end
if script:GetAttribute("TrooKitV2NewPartsEnabled") ~= false then
	table.insert(IDS, "oorbit")
	table.insert(IDS, "oswap")
	for _, f in ipairs({"Oorbit", "Oswap"}) do
		if script:GetAttribute("TrooKitV2" .. f .. "Enabled") == nil then script:SetAttribute("TrooKitV2" .. f .. "Enabled", true) end
	end
end
local KEYS = {}
for _, id in ipairs(IDS) do
	KEYS["OPart_" .. id] = {key = id, flag = id:sub(1, 1):upper() .. id:sub(2)}
end
for _, f in ipairs({"Omender", "Olantern", "Osapwall", "Oshed", "Oportal", "Obloom", "Oburst", "Odome", "Osleep", "Osentry", "Lab", "Move"}) do
	if script:GetAttribute("TrooKitV2" .. f .. "Enabled") == nil then script:SetAttribute("TrooKitV2" .. f .. "Enabled", true) end
end

local Kit
local function kit()
	if Kit then return Kit end
	local arc = ServerStorage:FindFirstChild("DinoArcade")
	local m = arc and arc:FindFirstChild("TrooKitLooksV2")
	if m then
		local ok, r = pcall(require, m)
		if ok then Kit = r else warn("TrooKitV2Server: " .. tostring(r)) end
	end
	return Kit
end
local function enabled(flag)
	return script:GetAttribute("TrooKitV2Enabled") ~= false and script:GetAttribute("TrooKitV2" .. flag .. "Enabled") ~= false
end
local function bump(a)
	script:SetAttribute(a, (script:GetAttribute(a) or 0) + 1)
end

-- hide every old piece of the model (outside the kit box); keep a hidden piece hidden if its script sets Transparency again
local function hideOld(model, box)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and not d:IsDescendantOf(box) then
			d:SetAttribute("KitV2Hidden", true)
			if d.Transparency < 1 then
				d:SetAttribute("KitV2HidT", d.Transparency)
				d.Transparency = 1
			end
			if not d:GetAttribute("KitV2Guarded") then
				d:SetAttribute("KitV2Guarded", true)
				d:GetPropertyChangedSignal("Transparency"):Connect(function()
					if d.Transparency ~= 1 and d:GetAttribute("KitV2Hidden") == true then d.Transparency = 1 end
				end)
			end
		end
	end
end

-- the old role pieces (OPartRole, anywhere in the model, as TrooPartsFX reads them)
local function rolePieces(model, role)
	local out = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("OPartRole") == role then out[#out + 1] = d end
	end
	return out
end
-- move a piece to a world point: through its OPartJoint Weld (Part1 = Part0 * C0 * C1^-1), or .Position on a WeldConstraint
local function moveTo(p, w)
	if not (p and w) then return end
	local j = p:FindFirstChild("OPartJoint")
	if j and j:IsA("Weld") then
		if not j.Part0 then return end
		local target = CFrame.new(w) * p.CFrame.Rotation
		j.C0 = j.Part0.CFrame:ToObjectSpace(target) * j.C1
	else
		p.Position = w
	end
	bump("TrooKitV2Moved")
end
-- the centre of every kit piece whose name starts with prefix (a ring is several segment parts)
local function kitPos(box, prefix)
	local sum, n = Vector3.zero, 0
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("BasePart") and d.Name:sub(1, #prefix) == prefix and d.Name:sub(1, 9) ~= "KitGroup_" then sum += d.Position n += 1 end
	end
	return n > 0 and sum / n or nil
end

local AFTER = {}
local function moveRole(model, box, role, prefix)
	local w = kitPos(box, prefix)
	for _, p in ipairs(rolePieces(model, role)) do moveTo(p, w) end
end
AFTER.omender = function(model, box) moveRole(model, box, "carry", "OM_Shell") end
AFTER.olantern = function(model, box) moveRole(model, box, "carry", "OL_Core") end
AFTER.osapwall = function(model, box) moveRole(model, box, "carry", "OS_Sap") end
AFTER.oportal = function(model, box)
	moveRole(model, box, "carry1", "OP_HoopA")
	moveRole(model, box, "carry2", "OP_HoopB")
end

local function dressModel(char, model)
	local spec = KEYS[model.Name]
	if not spec then return end
	if model:FindFirstChild("KitV2_" .. spec.key) then return end
	if not enabled(spec.flag) then char:SetAttribute("KitV2_" .. spec.key, "off") return end
	local K = kit()
	if not K then char:SetAttribute("KitV2_" .. spec.key, "noModule") return end
	if not K.isTroo(char) then return end
	local box, why = K.dress(char, spec.key, model, {})
	if not box then char:SetAttribute("KitV2_" .. spec.key, why or "fail") return end
	hideOld(model, box)
	if AFTER[spec.key] and script:GetAttribute("TrooKitV2MoveEnabled") ~= false then
		local ok, err = pcall(AFTER[spec.key], model, box, char)
		if not ok then warn("TrooKitV2Server " .. spec.key .. ": " .. tostring(err)) end
	end
	char:SetAttribute("KitV2_" .. spec.key, "on")
	bump("TrooKitV2Dressed")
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
local CARD_IDS = {}
for _, id in ipairs(IDS) do CARD_IDS[id] = "OPart_" .. id end
local cardsDone = {}
local function mannequin()
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local b = da and da:FindFirstChild("DinoModelBuilder")
	local d = da and da:FindFirstChild("Models") and da.Models:FindFirstChild("TroodonModelData")
	if not (b and d) then return nil end
	local m = require(b).build(require(d), {name = "KitLabMannequinTroo"})
	m:SetAttribute("Species", "Troodon")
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
	local K = kit()
	local spec = KEYS[CARD_IDS[id] or ""]
	if not (K and spec and enabled(spec.flag)) then return nil end
	local box, m
	local ok, err = pcall(function()
		m = mannequin()
		if not m then return end
		local fn = findFn("BuildPreview_" .. id)
		local r = fn and fn:Invoke(m)
		if typeof(r) ~= "Instance" or not r:IsA("Model") then return end
		r.Parent = m
		box = K.dress(m, spec.key, r, {})
	end)
	if not ok then warn("TrooKitV2Server card " .. id .. ": " .. tostring(err)) end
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
	if not CARD_IDS[child.Name] or child:GetAttribute("KitV2Preview") == true then return end
	if script:GetAttribute("TrooKitV2LabEnabled") == false or script:GetAttribute("TrooKitV2Enabled") == false then return end
	local id = child.Name
	local model = cardModel(id)
	if not model then return end
	if child.Parent == folder then child:Destroy() end
	model.Parent = folder
	cardsDone[id] = true
	local ids = {}
	for k in pairs(cardsDone) do ids[#ids + 1] = k end
	table.sort(ids)
	script:SetAttribute("TrooKitV2LabCards", table.concat(ids, ","))
end
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("LabPreviews", 120)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(redoCard, folder, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(redoCard, folder, c) end
end)
