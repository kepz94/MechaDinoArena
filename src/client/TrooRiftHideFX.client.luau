-- TrooRiftHideFX v1.0 (Mecha Dino Arena) — draws dinos hidden in a Troodon Portal Rift on this client (LocalScript,
-- StarterPlayerScripts). Troodon Parts Rework v1.0 Task 4 (MDA-656), plan docs/plans/TROODON_PARTS_REWORK_v1.0.md; Kepu
-- 2026-12-11 15:33 "invisible ... hidden", answers "Nothing at all", "Ghosted", red-team 16:11 "No bumping", "No cosmetic trail".
-- A dino is hidden while its TrooRiftHiddenUntil (server time, TrooMovesServer 1.17) is in the future and its Humanoid (if any) is
-- alive. Pattern: CloakFX 1.4 (not edited); bound to render after the camera and after CloakFX, so it has the last word.
--   another player's / bot's hidden dino: LocalTransparencyModifier 1 on every BasePart and Decal / Texture in the model,
--     CastShadow false, every BillboardGui / Highlight / Beam / Trail / ParticleEmitter / Light / Fire / Smoke / Sparkles in the
--     model Enabled false, the Humanoid DisplayDistanceType None, and every Highlight / BillboardGui anywhere whose Adornee is in
--     the model (tags and marks other scripts put on it: name tags, health bars, boost / sleep / stun marks) Enabled false.
--     All enforced every frame (a script that turns one back on is overridden while the window lasts).
--   your own hidden dino: LocalTransparencyModifier SELF_LTM (0.6) on its parts (CloakFX's own-view value), CastShadow false; its
--     parts (and its Hitboxes boxes) in collision group "TrooRiftHidden" (TrooMovesServer 1.17 registers it: passes through dinos,
--     not the world). Your client owns your dino's physics, so this is where the group has to be set.
-- Restore (window over, dino dead or gone, switch off): every value this script changed goes back to the value it read before
--   changing it (Enabled, CastShadow, CollisionGroup, DisplayDistanceType; LTM to 0). A removed model is just forgotten.
-- Toggle: script attribute TrooRiftHideFXEnabled (default true, read every frame; false = nothing hidden, everything restored).
--   TrooRiftHideFXCollideEnabled (default true; false = your hidden dino keeps its own collision groups).
-- Diagnostics (your character, this client): TrooRiftHideFXVersion, TrooRiftHideFXShown (hidden dinos drawn now),
--   TrooRiftHideFXSelf (true while your own dino is drawn hidden), TrooRiftHideFXSeen (hidden windows seen start).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local VERSION = "1.0"
local SELF_LTM = 0.6
local GROUP = "TrooRiftHidden"
local FX_CLASSES = {"BillboardGui", "Highlight", "Beam", "Trail", "ParticleEmitter", "PointLight", "SpotLight", "SurfaceLight",
	"Fire", "Smoke", "Sparkles"}

if script:GetAttribute("TrooRiftHideFXEnabled") == nil then script:SetAttribute("TrooRiftHideFXEnabled", true) end
if script:GetAttribute("TrooRiftHideFXCollideEnabled") == nil then script:SetAttribute("TrooRiftHideFXCollideEnabled", true) end
local me = Players.LocalPlayer

local function now() return workspace:GetServerTimeNow() end
local function diag(k, v)
	local c = me.Character
	if c and c:GetAttribute(k) ~= v then c:SetAttribute(k, v) end
end
local function isFx(d)
	for _, c in ipairs(FX_CLASSES) do if d:IsA(c) then return true end end
	return false
end

-- adorned guis / highlights anywhere (workspace + PlayerGui), kept in a weak set as they appear
local adorned = setmetatable({}, {__mode = "k"})
local function track(d)
	if d:IsA("Highlight") or d:IsA("BillboardGui") then adorned[d] = true end
end
for _, root in ipairs({workspace, me:WaitForChild("PlayerGui")}) do
	for _, d in ipairs(root:GetDescendants()) do track(d) end
	root.DescendantAdded:Connect(track)
end

local states = {} -- [model] = {own, parts = {[BasePart] = {shadow, group}}, decals = {[Decal] = true}, fx = {[inst] = enabled}, hum, display}
local seen = 0

local function hiddenNow(m, t)
	local u = m:GetAttribute("TrooRiftHiddenUntil")
	if typeof(u) ~= "number" or u <= t then return false end
	local hum = m:FindFirstChildOfClass("Humanoid")
	return hum == nil or hum.Health > 0
end

local function restore(m, st)
	for p, v in pairs(st.parts) do
		if p.Parent then
			p.LocalTransparencyModifier = 0
			p.CastShadow = v.shadow
			if v.group then p.CollisionGroup = v.group end
		end
	end
	for d in pairs(st.decals) do if d.Parent then d.LocalTransparencyModifier = 0 end end
	for f, was in pairs(st.fx) do if f.Parent then f.Enabled = was end end
	if st.hum and st.hum.Parent and st.display then st.hum.DisplayDistanceType = st.display end
	states[m] = nil
end

local function apply(m, st)
	local own = st.own
	local collide = own and script:GetAttribute("TrooRiftHideFXCollideEnabled") ~= false
	local ltm = own and SELF_LTM or 1
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			local v = st.parts[d]
			if not v then
				v = {shadow = d.CastShadow}
				st.parts[d] = v
			end
			if d.Name ~= "HumanoidRootPart" then d.LocalTransparencyModifier = ltm end
			if d.CastShadow then d.CastShadow = false end
			if collide then
				if not v.group then v.group = d.CollisionGroup end
				if d.CollisionGroup ~= GROUP then pcall(function() d.CollisionGroup = GROUP end) end
			end
		elseif d:IsA("Decal") then -- Texture is a Decal
			st.decals[d] = true
			d.LocalTransparencyModifier = ltm
		elseif not own and isFx(d) then
			if st.fx[d] == nil then st.fx[d] = d.Enabled end
			if d.Enabled then d.Enabled = false end
		end
	end
	if not own then
		for g in pairs(adorned) do
			local a = g.Parent and g.Adornee
			if a and (a == m or a:IsDescendantOf(m)) then
				if st.fx[g] == nil then st.fx[g] = g.Enabled end
				if g.Enabled then g.Enabled = false end
			end
		end
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then
			if not st.hum then st.hum, st.display = hum, hum.DisplayDistanceType end
			if hum.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
	end
end

local function models()
	local list = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl.Character then table.insert(list, pl.Character) end
	end
	local isl = workspace:FindFirstChild("DinoIsland")
	local bots = isl and isl:FindFirstChild("Bots")
	if bots then
		for _, b in ipairs(bots:GetChildren()) do if b:IsA("Model") then table.insert(list, b) end end
	end
	return list
end

local function step()
	local on = script:GetAttribute("TrooRiftHideFXEnabled") ~= false
	local t = now()
	local shown, selfShown = 0, false
	local live = {}
	if on then
		for _, m in ipairs(models()) do
			if hiddenNow(m, t) then
				live[m] = true
				local st = states[m]
				if not st then
					st = {own = (m == me.Character), parts = {}, decals = {}, fx = {}}
					states[m] = st
					seen += 1
				end
				apply(m, st)
				shown += 1
				if st.own then selfShown = true end
			end
		end
	end
	for m, st in pairs(states) do
		if not live[m] then
			if m.Parent then restore(m, st) else states[m] = nil end
		end
	end
	diag("TrooRiftHideFXVersion", VERSION)
	diag("TrooRiftHideFXShown", shown)
	diag("TrooRiftHideFXSelf", selfShown)
	diag("TrooRiftHideFXSeen", seen)
end

RunService:BindToRenderStep("TrooRiftHideFX", Enum.RenderPriority.Camera.Value + 3, step)
