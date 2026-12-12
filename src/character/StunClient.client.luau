-- StunClient v1.4 (Dino Arcade) — the player's own dino while stunned (LocalScript).
-- Stunned = the character attribute StunnedUntil (server time, set by ShakeOffServer 1.0 when a T-Rex rams a tree with
-- this raptor latched on) is in the future. While stunned: Humanoid.PlatformStand = true and the HumanoidRootPart is
-- anchored lying on its side on the ground below (ground ray, dinos and grass ignored; rolled 90 degrees about its
-- forward axis over ROLL_TIME s), set every frame after TurnLimit / PounceTest (RenderStep Input + 3) and before
-- physics, so the dino cannot move, turn or leap. PounceTest 1.3 / PounceServer 1.2 refuse pounces meanwhile. When the
-- stun ends it rolls back up over GETUP_TIME s, is un-anchored and stands (PlatformStand off).
-- v1.1: toss (user: "they shouldnt just fall straight to the floor make them get tossed off a reasonable distance with
--   the stun animation"). When the stun comes with a toss (ShakeOffServer 1.1 sets StunTossAt = the ram time,
--   StunTossFrom = the tree's point, StunTossDistance = studs; taken when StunTossAt is within TOSS_FRESH s of the
--   stun's start), the body is flung instead of rolling where it is: TOSS_TIME s along an arc (TOSS_HEIGHT studs high
--   at the middle) from where it was to StunTossDistance studs farther from StunTossFrom (flat; away from the tree; the
--   point is kept inside ISLAND_LIMIT), facing back toward the tree, turning one full backward flip and rolling onto its
--   side as it lands on the ground found there (same ground ray). Then it lies there as in v1.0 (IdleAnimation 1.19
--   kicks the legs, StunFX 1.0 shows the stars) and gets up when the stun ends. Without a toss, v1.0 behaviour.
--   Diagnostics: StunState adds "tossed" (in the air); StunTossDist (studs flown, 0.1 steps).
-- v1.2 (user: "when i ram into a tree when latched the raptors fly so far. lets keep it nearby relevant to the
--   player"): the landing point was clamped to |X|, |Z| <= ISLAND_LIMIT (230, the v1.0 island); on the current island
--   (IslandHalfSize 940) a raptor tossed farther out was dragged up to hundreds of studs toward the middle. The clamp
--   now uses Workspace.DinoIsland's IslandWanderLimit (ISLAND_LIMIT only when it is missing), so it lands
--   StunTossDistance (15) studs from where it was, away from the tree. Diagnostics: StunClientVersion,
--   StunTossLimit (the limit used).
-- v1.3 (PvP pin, Kepu 2026-10-30: "When I pounce it makes you hang on the other raptor" -> "Pinned down, no escape"):
--   while the character attribute PinHeld == true (PounceServer 1.8: another player's raptor pins you) the dino is held
--   exactly like a stun (PlatformStand, anchored, rolled onto its side where it is; no toss), and gets up the same way
--   when PinHeld clears. Shield / Adrenaline buttons still work (their servers do not check it). Script attribute
--   StunPinHoldEnabled (default true; false = 1.2: a pin does nothing here). StunState reads "pinned" while held;
--   StunLeft is 0 then.
-- v1.4 (Kepu 2026-11-09 Tail Grab "Player jitters"; Studio: a grabbed player was never thrown, it rolled over where it
--   stood): TenoMovesServer 1.7+ stuns a grabbed player at the catch and stamps the toss (StunTossAt / StunTossFrom /
--   StunTossDistance) at the throw, 0.6 s later; 1.1-1.3 only look for a toss when the stun starts. Late toss: while
--   "stunned" (not "tossed", not "pinned"), a StunTossAt newer than this stun's start (server time) and within TOSS_FRESH of
--   now, not used yet, starts the toss from where the body is now (the flight / landing / get-up as 1.1); its landing ray
--   also leaves out Workspace.DinoIsland.Trees. Tosses that come with the stun (ShakeOffServer) are unchanged. Switch:
--   script attribute StunLateTossEnabled (default true, read each frame; false = 1.3). Diagnostic: StunLateTosses (count).
-- v1.5 (MDA-649, Kepu 2026-12-11 "Stand up for Blast": the film Dilo_rw_blast_A stays standing, swaying, while stunned and the
--   Bloom Vent blooms; in game the stunned Dilo lay on its side through the whole Antidote Blast). While "stunned" (not tossed,
--   not pinned), a DiloBlastAt (DiloMovesServer 1.21, the press, server time) that is not older than this stun's start and is
--   within BLAST_FRESH (1.5) s of now rolls the body back up to standing over BLAST_UP (0.2) s; it stays anchored and
--   PlatformStand (still stunned, cannot move) so DiloPose's blast pose plays standing. When the stun ends (the jolt clears
--   StunnedUntil) a dino already standing this way skips the get-up roll and is let go at once. Switch: script attribute
--   StunBlastStandEnabled (default true, read each frame; false = 1.4). Diagnostics: StunState "blaststand", StunBlastStands
--   (count).
-- Diagnostics (character attributes, this client): StunState ("none" / "stunned" / "getup"), StunLeft (seconds, 0.1
-- steps).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local char = script.Parent
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")
local BIND = "DinoStun"
local ROLL_TIME = 0.35
local GETUP_TIME = 0.4
local TOSS_TIME = 0.6      -- v1.1
local TOSS_HEIGHT = 6      -- v1.1: studs above the straight line at the middle of the flight
local TOSS_FRESH = 1       -- v1.1: s between the stun start and StunTossAt for the stun to be a toss
local ISLAND_LIMIT = 230   -- v1.1: |X| / |Z| the landing point is kept within (edge walls at 237)
local VERSION = "1.3"      -- v1.3
VERSION = "1.4"            -- v1.4 late toss
VERSION = "1.5"            -- v1.5 stands up for Antidote Blast
VERSION = "1.6"            -- v1.6 no stun / toss / pin behind Shield Armor
-- v1.6 (Kepu 2026-12-11 18:39 "i can get tail slammed by other tenos still or latched by raptors", Shield Armor answer "Everything"):
--   while this dino's TenoShieldUntil (server time, TenoMovesServer 1.27, which also sets the stun tags back to now) is ahead, a stun
--   or pin is not played here (no lying down, no toss, not anchored). Switch: script attribute StunTenoShieldEnabled (default true,
--   read every frame; false = 1.5).
local BLAST_FRESH, BLAST_UP = 1.5, 0.2 -- v1.5
if script:GetAttribute("StunBlastStandEnabled") == nil then script:SetAttribute("StunBlastStandEnabled", true) end -- v1.5
local blastStandAt, blastFromCF, blastStands = nil, nil, 0 -- v1.5
if script:GetAttribute("StunLateTossEnabled") == nil then script:SetAttribute("StunLateTossEnabled", true) end -- v1.4
local stunStartAt, usedTossAt, lateTosses = 0, nil, 0 -- v1.4
char:SetAttribute("StunClientVersion", VERSION)
if script:GetAttribute("StunPinHoldEnabled") == nil then script:SetAttribute("StunPinHoldEnabled", true) end -- v1.3

pcall(function() RunService:UnbindFromRenderStep(BIND) end) -- a binding left by a previous character

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local shown = {}
local function show(k, v)
	if shown[k] ~= v then
		shown[k] = v
		char:SetAttribute(k, v)
	end
end

local state = "none"
local t0, standCF, lyingCF
local toss -- v1.1: {fromCF, rot, startPos, endPos}

local function frames()
	local ignore = {char}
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
	local ground = hit and hit.Position.Y or (hrp.Position.Y - hrp.Size.Y / 2 - hum.HipHeight)
	local look = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	if look.Magnitude < 1e-3 then look = Vector3.new(0, 0, -1) end
	local pos = Vector3.new(hrp.Position.X, ground, hrp.Position.Z)
	local rot = CFrame.lookAt(Vector3.zero, look.Unit)
	local halfWidth = char:GetExtentsSize().X / 2
	standCF = CFrame.new(pos + Vector3.new(0, hrp.Size.Y / 2 + hum.HipHeight, 0)) * rot
	lyingCF = CFrame.new(pos + Vector3.new(0, math.min(halfWidth, 1.2), 0)) * rot * CFrame.Angles(0, 0, math.pi / 2)
end

-- v1.1: toss setup; returns true when this stun is a toss
local function tossFrames(now)
	local at, from, dist = char:GetAttribute("StunTossAt"), char:GetAttribute("StunTossFrom"), char:GetAttribute("StunTossDistance")
	if typeof(at) ~= "number" or typeof(from) ~= "Vector3" or typeof(dist) ~= "number" or math.abs(now - at) > TOSS_FRESH then
		return false
	end
	local start = hrp.Position
	local away = Vector3.new(start.X - from.X, 0, start.Z - from.Z)
	if away.Magnitude < 0.5 then
		away = -Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
		if away.Magnitude < 1e-3 then away = Vector3.new(0, 0, 1) end
	end
	away = away.Unit
	local land = Vector3.new(start.X, 0, start.Z) + away * dist
	local isl = workspace:FindFirstChild("DinoIsland") -- v1.2: the current island's limit, not 230
	local limit = (isl and isl:GetAttribute("IslandWanderLimit")) or ISLAND_LIMIT
	show("StunTossLimit", limit)
	land = Vector3.new(math.clamp(land.X, -limit, limit), 0, math.clamp(land.Z, -limit, limit))
	local hit = workspace:Raycast(Vector3.new(land.X, start.Y + 40, land.Z), Vector3.new(0, -140, 0), params)
	local ground = hit and hit.Position.Y or (start.Y - hrp.Size.Y / 2 - hum.HipHeight)
	local rot = CFrame.lookAt(Vector3.zero, -away) -- faces back toward the tree, flies backward
	local halfWidth = char:GetExtentsSize().X / 2
	local lyingPos = Vector3.new(land.X, ground + math.min(halfWidth, 1.2), land.Z)
	toss = {rot = rot, startPos = start, endPos = lyingPos}
	standCF = CFrame.new(Vector3.new(land.X, ground + hrp.Size.Y / 2 + hum.HipHeight, land.Z)) * rot
	lyingCF = CFrame.new(lyingPos) * rot * CFrame.Angles(0, 0, math.pi / 2)
	show("StunTossDist", math.floor((Vector3.new(lyingPos.X, 0, lyingPos.Z) - Vector3.new(start.X, 0, start.Z)).Magnitude * 10 + 0.5) / 10)
	return true
end

local function step()
	if hum.Health <= 0 then return end
	local now = workspace:GetServerTimeNow()
	local untilT = char:GetAttribute("StunnedUntil")
	local stunned = typeof(untilT) == "number" and untilT > now
	local pinned = not stunned and char:GetAttribute("PinHeld") == true and script:GetAttribute("StunPinHoldEnabled") ~= false -- v1.3
	if script:GetAttribute("StunTenoShieldEnabled") ~= false and (tonumber(char:GetAttribute("TenoShieldUntil")) or 0) > now then -- v1.6
		stunned, pinned = false, false
	end
	if pinned then
		if state ~= "pinned" then
			if state ~= "stunned" and state ~= "tossed" then
				t0 = os.clock()
				frames()
			end
			toss = nil
			state = "pinned"
		end
		hum.PlatformStand = true
		hrp.Anchored = true
		local u = math.min(1, (os.clock() - t0) / ROLL_TIME)
		hrp.CFrame = standCF:Lerp(lyingCF, u * u * (3 - 2 * u))
		show("StunLeft", 0)
	elseif stunned then
		if state ~= "stunned" and state ~= "tossed" then
			t0 = os.clock()
			frames()
			toss = nil -- v1.1
			state = tossFrames(now) and "tossed" or "stunned"
			stunStartAt = now -- v1.4
			blastStandAt = nil -- v1.5
			usedTossAt = state == "tossed" and char:GetAttribute("StunTossAt") or nil -- v1.4
			hum.PlatformStand = true
			hrp.Anchored = true
		end
		if state == "stunned" and script:GetAttribute("StunLateTossEnabled") ~= false then -- v1.4: late toss
			local at = char:GetAttribute("StunTossAt")
			if typeof(at) == "number" and at > stunStartAt and at ~= usedTossAt and math.abs(now - at) <= TOSS_FRESH then
				usedTossAt = at
				local ignore = table.clone(params.FilterDescendantsInstances)
				local island = workspace:FindFirstChild("DinoIsland")
				local trees = island and island:FindFirstChild("Trees")
				if trees then table.insert(ignore, trees) end
				params.FilterDescendantsInstances = ignore
				if tossFrames(now) then
					state = "tossed"
					t0 = os.clock()
					lateTosses += 1
					show("StunLateTosses", lateTosses)
				end
			end
		end
		hum.PlatformStand = true -- every frame: a latch release in the same moment may switch it off
		hrp.Anchored = true
		if state == "tossed" then -- v1.1: flying backward, one flip, rolling onto its side to land
			local u = math.min(1, (os.clock() - t0) / TOSS_TIME)
			local pos = toss.startPos:Lerp(toss.endPos, u) + Vector3.new(0, 4 * TOSS_HEIGHT * u * (1 - u), 0)
			local e = u * u * (3 - 2 * u)
			hrp.CFrame = CFrame.new(pos) * toss.rot * CFrame.Angles(0, 0, math.pi / 2 * e) * CFrame.Angles(2 * math.pi * e, 0, 0)
			if u >= 1 then
				state = "stunned"
				t0 = os.clock() - ROLL_TIME -- already lying
			end
		else
			local u = math.min(1, (os.clock() - t0) / ROLL_TIME)
			local cf = standCF:Lerp(lyingCF, u * u * (3 - 2 * u))
			if script:GetAttribute("StunBlastStandEnabled") ~= false then -- v1.5: stand up for Antidote Blast
				local b = char:GetAttribute("DiloBlastAt")
				if not blastStandAt and typeof(b) == "number" and b >= stunStartAt - 0.05 and now >= b and now - b <= BLAST_FRESH then
					blastStandAt, blastFromCF = os.clock(), cf
					blastStands += 1
					show("StunBlastStands", blastStands)
				end
				if blastStandAt then
					local v = math.min(1, (os.clock() - blastStandAt) / BLAST_UP)
					cf = blastFromCF:Lerp(standCF, v * v * (3 - 2 * v))
				end
			else
				blastStandAt = nil
			end
			hrp.CFrame = cf
		end
		show("StunLeft", math.floor((untilT - now) * 10 + 0.5) / 10)
	elseif state == "stunned" and blastStandAt then -- v1.5: already standing for Antidote Blast, no get-up roll
		blastStandAt = nil
		state = "none"
		hrp.CFrame = standCF
		hrp.Anchored = false
		hum.PlatformStand = false
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		show("StunLeft", 0)
	elseif state == "stunned" or state == "tossed" or state == "pinned" then -- v1.1: + tossed; v1.3: + pinned
		state = "getup"
		t0 = os.clock()
	elseif state == "getup" then
		local u = math.min(1, (os.clock() - t0) / GETUP_TIME)
		hrp.CFrame = lyingCF:Lerp(standCF, u * u * (3 - 2 * u))
		if u >= 1 then
			state = "none"
			hrp.Anchored = false
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			show("StunLeft", 0)
		end
	end
	show("StunState", (state == "stunned" and blastStandAt) and "blaststand" or state) -- v1.5: "blaststand"
end

RunService:BindToRenderStep(BIND, Enum.RenderPriority.Input.Value + 3, step)
local conn = RunService.PreSimulation:Connect(step)

local function cleanup()
	pcall(function() RunService:UnbindFromRenderStep(BIND) end)
	conn:Disconnect()
end
hum.Died:Connect(cleanup)
char.AncestryChanged:Connect(function(_, parent)
	if not parent then cleanup() end
end)
