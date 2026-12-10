-- BotDownHold v1.0 (Mecha Dino Arena) — practice / filler bots lie on their side while stunned or pinned (Script, ServerScriptService).
-- MDA-620; Kepu 2026-12-09 15:18 "shock canon and the shock mines should be dropping a Dino stunned but I've been still getting hit
--   even after stunning a Dino. The stunned Dino should be on the ground unable to do anything and if i pounce it should pin them"
--   -> 15:27 picks "2 s both", "Stunned dinos of any size", "Bots and players". Studio 2026-12-09: a stunned match bot stopped but
--   stood upright (Humanoid "Running"), and nothing held a pinned one (players have StunClient 1.4; island bots BotServer's lieDown).
-- Which bots: every Model in Workspace.DinoIsland.Bots with PracticeBot = true (PracticeBots: match bots and island filler bots).
--   BotServer's own island bots (no PracticeBot) keep BotServer's handling.
-- Down while: StunnedUntil (server time) is after now (Shock Cannon, Shock Mine after its throw, rams, grabs, ...) or PinHeld == true
--   (PounceServer 1.21 sets it on a pinned bot). The pose is StunClient's: Humanoid.PlatformStand = true, HumanoidRootPart anchored,
--   rolled 90 degrees about its forward axis over ROLL_TIME onto its side on the ground found below (ray down, dinos / grass /
--   bushes ignored), set every Heartbeat so nothing moves it; when both end it rolls back up over GETUP_TIME, is un-anchored,
--   PlatformStand off and the server takes the physics again (SetNetworkOwner(nil)). The brain (PracticeBrain2 2.8) skips its
--   tick meanwhile, so no move, attack or part.
-- Left alone: a dead bot (DummyHealth <= 0 or BotState "dead") and a body that someone else anchored first (Shock Mine's toss in
--   flight, a grab): it is picked up once that body is free again and still stunned.
-- Switch: script attribute BotDownHoldEnabled (default true, read every Heartbeat; false = no pose: bots that are down get up).
-- Diagnostics: script BotDownHoldVersion, BotDownHolds (times a bot went down); bot attribute BotDownState ("down" / "getup" / nil).
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 the lying body rests on the ground (no sinking)
-- v1.1 (Kepu 2026-12-09 16:58 "The bot pachy constantly sinks to the ground"; Studio: a pinned Pachy bot lay with its root 1.2 studs
--   above the ground (StunClient's player height) and its body 7.7 studs below it, since a wide dino on its side reaches far below its
--   root): the lying frame is lifted so the lowest corner of the body's visible parts (Transparency < 1, not the Hitboxes folder, not the
--   root) sits on the ground found below. Switch: script attribute BotDownGroundFitEnabled (default true, read when a bot goes down;
--   false = 1.0 height). Diagnostic: bot attribute BotDownLift (studs added).
if script:GetAttribute("BotDownGroundFitEnabled") == nil then script:SetAttribute("BotDownGroundFitEnabled", true) end
script:SetAttribute("BotDownHoldVersion", VERSION)
if script:GetAttribute("BotDownHoldEnabled") == nil then script:SetAttribute("BotDownHoldEnabled", true) end
script:SetAttribute("BotDownHolds", 0)

local ROLL_TIME = 0.35
local GETUP_TIME = 0.4

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local held = {} -- [model] = {state = "down" / "getup", t0, standCF, lyingCF}

local function now() return workspace:GetServerTimeNow() end

local function dead(m)
	local hp = m:GetAttribute("DummyHealth")
	return (typeof(hp) == "number" and hp <= 0) or m:GetAttribute("BotState") == "dead" or m:GetAttribute("DummyState") == "ko"
end

local function wantsDown(m, t)
	return (tonumber(m:GetAttribute("StunnedUntil")) or 0) > t or m:GetAttribute("PinHeld") == true
end

local function frames(m, hrp, hum)
	local ignore = {m}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ignore, pl.Character) end end
	local island = workspace:FindFirstChild("DinoIsland")
	if island then
		for _, n in ipairs({"Bots", "TallGrass", "Bushes"}) do
			local f = island:FindFirstChild(n)
			if f then table.insert(ignore, f) end
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -60, 0), params)
	local hip = hum and hum.HipHeight or 0
	local ground = hit and hit.Position.Y or (hrp.Position.Y - hrp.Size.Y / 2 - hip)
	local look = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	if look.Magnitude < 1e-3 then look = Vector3.new(0, 0, -1) end
	local pos = Vector3.new(hrp.Position.X, ground, hrp.Position.Z)
	local rot = CFrame.lookAt(Vector3.zero, look.Unit)
	local halfWidth = m:GetExtentsSize().X / 2
	local standCF = CFrame.new(pos + Vector3.new(0, hrp.Size.Y / 2 + hip, 0)) * rot
	local lyingCF = CFrame.new(pos + Vector3.new(0, math.min(halfWidth, 1.2), 0)) * rot * CFrame.Angles(0, 0, math.pi / 2)
	if script:GetAttribute("BotDownGroundFitEnabled") ~= false then -- v1.1: rest the lowest visible part on the ground
		local minY
		local hb = m:FindFirstChild("Hitboxes")
		for _, part in ipairs(m:GetDescendants()) do
			if part:IsA("BasePart") and part ~= hrp and part.Transparency < 1 and not (hb and part:IsDescendantOf(hb)) then
				local rel = hrp.CFrame:ToObjectSpace(part.CFrame)
				local h = part.Size / 2
				for _, c in ipairs({Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1),
					Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1)}) do
					local y = (lyingCF * rel * (h * c)).Y
					if not minY or y < minY then minY = y end
				end
			end
		end
		if minY then
			local lift = ground - minY
			lyingCF = lyingCF + Vector3.new(0, lift, 0)
			m:SetAttribute("BotDownLift", math.floor(lift * 10 + 0.5) / 10)
		end
	end
	return standCF, lyingCF
end

local function free(m, hrp, hum)
	held[m] = nil
	if hrp and hrp.Parent then
		hrp.Anchored = false
		pcall(function() hrp:SetNetworkOwner(nil) end)
	end
	if hum and hum.Parent then hum.PlatformStand = false end
	if m.Parent then m:SetAttribute("BotDownState", nil) end
end

local function ease(u) return u * u * (3 - 2 * u) end

RunService.Heartbeat:Connect(function()
	local on = script:GetAttribute("BotDownHoldEnabled") ~= false
	local t = now()
	local island = workspace:FindFirstChild("DinoIsland")
	local bots = island and island:FindFirstChild("Bots")
	-- forget bodies that are gone or dead (their own systems clean them up)
	for m, h in pairs(held) do
		if not m.Parent or dead(m) then held[m] = nil end
	end
	if not bots then return end
	for _, m in ipairs(bots:GetChildren()) do
		if m:IsA("Model") and m:GetAttribute("PracticeBot") == true and not dead(m) then
			local hrp = m:FindFirstChild("HumanoidRootPart")
			local hum = m:FindFirstChildOfClass("Humanoid")
			local h = held[m]
			if hrp then
				local down = on and wantsDown(m, t)
				if down then
					if not h or h.state == "getup" then
						if not h and hrp.Anchored then
							-- someone else holds this body (mine toss in flight, grab): wait until it is free
						else
							local standCF, lyingCF = frames(m, hrp, hum)
							h = {state = "down", t0 = os.clock(), standCF = standCF, lyingCF = lyingCF}
							held[m] = h
							m:SetAttribute("BotDownState", "down")
							script:SetAttribute("BotDownHolds", (script:GetAttribute("BotDownHolds") or 0) + 1)
						end
					end
					if h and h.state == "down" then
						if hum then hum.PlatformStand = true; hum:Move(Vector3.zero) end
						hrp.Anchored = true
						hrp.AssemblyLinearVelocity = Vector3.zero
						hrp.CFrame = h.standCF:Lerp(h.lyingCF, ease(math.min(1, (os.clock() - h.t0) / ROLL_TIME)))
					end
				elseif h then
					if not on then
						free(m, hrp, hum)
					else
						if h.state == "down" then
							h.state = "getup"
							h.t0 = os.clock()
							m:SetAttribute("BotDownState", "getup")
						end
						local u = math.min(1, (os.clock() - h.t0) / GETUP_TIME)
						hrp.CFrame = h.lyingCF:Lerp(h.standCF, ease(u))
						if u >= 1 then free(m, hrp, hum) end
					end
				end
			end
		end
	end
end)
