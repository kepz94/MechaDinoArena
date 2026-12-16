-- GrassLOD v1.0 (Mecha Dino Arena) — phone draw distance for the AI tall-grass clumps (Kepu 2026-12-16 "Phone grass
-- distance (Recommended)": "On phones, grass clumps more than ~150 studs away aren't drawn. Close grass and hiding stay the
-- same. PC unchanged.").
-- Why: Studio measurement 2026-12-16 (Edit, EditQualityLevel Level04, jungle view, 120-frame average): taking the
-- DinoIsland.GrassLooks folder out cut render GPU time 3.9 -> 2.8 ms (-28 %), the largest single item (TreeLooks -10 %,
-- other folders within noise).
-- What: client only, looks only. On a phone / tablet (UserInputService.TouchEnabled and not MouseEnabled), every
-- UPDATE_S (0.5) s each MeshPart in Workspace.DinoIsland.GrassLooks (island_v4_meshes "GrassLook_*" clumps: no collide /
-- query / touch, read by no script) gets LocalTransparencyModifier 1 when its flat distance to the camera is over
-- DRAW_DIST (150) studs, else 0. The TallGrass Blade parts (what hiding, bots and GrassCover use) are never touched.
-- Switches (script attributes, read each update): GrassLODEnabled (default true; false = every clump drawn again),
-- GrassLODPhoneOnly (default true; false = the distance applies on PC too, for testing), GrassLODDistance (default 150).
-- Diagnostics: GrassLODVersion, GrassLODDevice ("phone" / "pc"), GrassLODShown / GrassLODHidden (last update).
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local VERSION = "1.0"
local DRAW_DIST = 150
local UPDATE_S = 0.5

script:SetAttribute("GrassLODVersion", VERSION)
if script:GetAttribute("GrassLODEnabled") == nil then script:SetAttribute("GrassLODEnabled", true) end
if script:GetAttribute("GrassLODPhoneOnly") == nil then script:SetAttribute("GrassLODPhoneOnly", true) end
if script:GetAttribute("GrassLODDistance") == nil then script:SetAttribute("GrassLODDistance", DRAW_DIST) end

local applied = false -- true while some clump may carry a modifier from this script

local function clumps()
	local island = workspace:FindFirstChild("DinoIsland")
	local f = island and island:FindFirstChild("GrassLooks")
	return f and f:GetChildren() or {}
end

local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < UPDATE_S then return end
	acc = 0
	local phone = UIS.TouchEnabled and not UIS.MouseEnabled
	script:SetAttribute("GrassLODDevice", phone and "phone" or "pc")
	local on = script:GetAttribute("GrassLODEnabled") ~= false
		and (phone or script:GetAttribute("GrassLODPhoneOnly") == false)
	if not on then
		if applied then
			for _, p in ipairs(clumps()) do
				if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end
			end
			applied = false
			script:SetAttribute("GrassLODHidden", 0)
		end
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local c = cam.CFrame.Position
	local dist = tonumber(script:GetAttribute("GrassLODDistance")) or DRAW_DIST
	local d2 = dist * dist
	local shown, hidden = 0, 0
	for _, p in ipairs(clumps()) do
		if p:IsA("BasePart") then
			local dx, dz = p.Position.X - c.X, p.Position.Z - c.Z
			if dx * dx + dz * dz > d2 then
				p.LocalTransparencyModifier = 1
				hidden += 1
			else
				p.LocalTransparencyModifier = 0
				shown += 1
			end
		end
	end
	applied = true
	script:SetAttribute("GrassLODShown", shown)
	script:SetAttribute("GrassLODHidden", hidden)
end)
