-- AdminMenu v1.0 (Mecha Dino Arena) — the owner-only ADMIN button on the main menu (LocalScript, StarterPlayerScripts).
-- Kepu 2026-12-04 23:02 (admin button: everything unlocked / reset to fresh) -> mockup docs/mockups/admin_button_v0.1, 23:08
-- pick "A" (bottom-left corner). AdminServer 1.0 does the work and checks the account again.
-- Shown only while the player attribute IsAdmin is true (AdminServer) and the MainMenu ScreenGui is open. Additive: MainMenu is
--   not changed; the pill is added to its Root and placed every frame from MainMenu's own pieces:
--   * "AdminPill": the CREDITS pill's style and size (font, text size, corner, padding; at least 44 x 44 px), red text and outline,
--     left edge = the LAB tile's left edge, bottom = PLAY's bottom; while the Arena record panel ("HeroRecordPanel") shows,
--     it sits just above that panel instead.
--   * a tap opens "AdminPanel" (a veil over the menu like CREDITS; a tap outside the card or X closes): "ADMIN" title + X, a
--     red line, "Only on your account · <name>" and "Now: <state>", two cards side by side:
--       UNLOCK EVERYTHING (green) -> AdminRequest:InvokeServer("unlock"), the server's message shows under the cards.
--       RESET TO FRESH (red): the first tap arms it ("TAP AGAIN TO RESET", 3 s), the second sends "reset". While the reset is
--         set (AdminResetPending) it reads CANCEL RESET and sends "cancel".
--   Tap targets at least 44 px. Sizes follow the viewport (u = viewport height / 100).
-- Switch: script attribute AdminMenuEnabled (default true, read each frame; false = no pill).
-- Diagnostics: script AdminMenuVersion; player AdminMenuShown (bool), AdminMenuLastPress.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local VERSION = "1.0"
script:SetAttribute("AdminMenuVersion", VERSION)
if script:GetAttribute("AdminMenuEnabled") == nil then script:SetAttribute("AdminMenuEnabled", true) end

local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
local PANEL = Color3.fromRGB(20, 20, 26)
local CARD = Color3.fromRGB(28, 30, 40)
local RED = Color3.fromRGB(255, 77, 94)
local GREEN = Color3.fromRGB(70, 224, 138)
local WHITE = Color3.new(1, 1, 1)
local MUTED = Color3.fromRGB(143, 153, 170)
local YELLOW = Color3.fromRGB(255, 200, 50)
local INK = Color3.fromRGB(16, 18, 24)

local function corner(p, r) local c = Instance.new("UICorner") c.CornerRadius = r or UDim.new(0, 8) c.Parent = p return c end
local function stroke(p, color, t, th)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color, s.Transparency, s.Thickness = color, t, th
	s.Parent = p
	return s
end
local function text(cls, parent, name, font, color)
	local l = Instance.new(cls)
	l.Name = name
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Font = font
	l.TextColor3 = color
	l.TextScaled = false
	l.Parent = parent
	if cls == "TextButton" then l.AutoButtonColor = false end
	return l
end

local pill, veil, card, refs
local function build(gui, root)
	pill = text("TextButton", root, "AdminPill", Enum.Font.GothamBlack, RED)
	pill.Text = "ADMIN"
	pill.BackgroundColor3 = Color3.fromRGB(40, 10, 16)
	pill.BackgroundTransparency = 0.1
	pill.AnchorPoint = Vector2.new(0, 1)
	pill.AutomaticSize = Enum.AutomaticSize.X
	pill.ZIndex = 5
	local pc = corner(pill)
	stroke(pill, RED, 0.1, 2)
	local pad = Instance.new("UIPadding")
	pad.Parent = pill
	local minSz = Instance.new("UISizeConstraint") -- a 44 x 44 px tap target at least (width too)
	minSz.MinSize = Vector2.new(44, 44)
	minSz.Parent = pill

	veil = text("TextButton", gui, "AdminPanel", Enum.Font.GothamBold, WHITE)
	veil.Text = ""
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundTransparency = 0.38
	veil.BackgroundColor3 = Color3.fromRGB(5, 6, 10)
	veil.ZIndex = 30
	veil.Visible = false
	card = text("TextButton", veil, "Card", Enum.Font.GothamBold, WHITE) -- no handler: a tap on the card stays on it
	card.Text = ""
	card.BackgroundTransparency = 0
	card.BackgroundColor3 = PANEL
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.ZIndex = 31
	local cc = corner(card)
	stroke(card, WHITE, 0.84, 2)
	local title = text("TextLabel", card, "Title", Enum.Font.FredokaOne, RED)
	title.Text = "ADMIN"
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 32
	local x = text("TextButton", card, "Close", Enum.Font.GothamBlack, WHITE)
	x.Text = "X"
	x.AnchorPoint = Vector2.new(1, 0)
	x.ZIndex = 32
	local xc = corner(x)
	stroke(x, WHITE, 0.78, 2)
	local rule = Instance.new("Frame")
	rule.Name = "Rule"
	rule.BackgroundColor3 = RED
	rule.BorderSizePixel = 0
	rule.ZIndex = 32
	rule.Parent = card
	local who = text("TextLabel", card, "Who", Enum.Font.GothamBold, MUTED)
	who.Text = "Only on your account · " .. me.Name
	who.TextXAlignment = Enum.TextXAlignment.Left
	who.ZIndex = 32
	local state = text("TextLabel", card, "State", Enum.Font.GothamBold, YELLOW)
	state.TextXAlignment = Enum.TextXAlignment.Right
	state.ZIndex = 32
	local cols = {}
	for i, spec in ipairs({
		{"Unlock", "Every dino, every mecha part, all skins, emotes and trails, and 100 points. Happens right away, no rejoin.", "UNLOCK EVERYTHING", GREEN},
		{"Reset", "Wipes your whole save. Next time you open the game you are a brand-new player: welcome, tutorial, first egg, no parts.", "RESET TO FRESH", RED},
	}) do
		local box = Instance.new("Frame")
		box.Name = spec[1] .. "Card"
		box.BackgroundColor3 = CARD
		box.BorderSizePixel = 0
		box.ZIndex = 32
		box.Parent = card
		local bc = corner(box)
		stroke(box, WHITE, 0.9, 1)
		local d = text("TextLabel", box, "Desc", Enum.Font.GothamBold, Color3.fromRGB(196, 205, 218))
		d.Text = spec[2]
		d.TextWrapped = true
		d.TextXAlignment = Enum.TextXAlignment.Left
		d.TextYAlignment = Enum.TextYAlignment.Top
		d.ZIndex = 33
		local b = text("TextButton", box, spec[1] .. "Button", Enum.Font.FredokaOne, INK)
		b.Text = spec[3]
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = spec[4]
		b.ZIndex = 33
		local btc = corner(b)
		cols[i] = {box = box, desc = d, btn = b, bc = bc, btc = btc, color = spec[4], label = spec[3]}
	end
	local msg = text("TextLabel", card, "Msg", Enum.Font.GothamBold, GREEN)
	msg.Text = ""
	msg.TextWrapped = true
	msg.TextXAlignment = Enum.TextXAlignment.Left
	msg.ZIndex = 32
	refs = {pc = pc, pad = pad, cc = cc, title = title, x = x, xc = xc, rule = rule, who = who, state = state, cols = cols, msg = msg}
end

local function layoutPanel(vp)
	local u = vp.Y / 100
	local W = math.floor(math.min(vp.X * 0.9, math.max(340, 100 * u * 1.55)))
	local P = math.max(12, math.floor(3.4 * u))
	local titleH = math.max(26, math.floor(9 * u))
	local small = math.max(11, math.floor(3.1 * u))
	local btnH = math.max(44, math.floor(11 * u))
	local descH = math.max(48, math.floor(17 * u))
	local gap = math.max(8, math.floor(2.4 * u))
	local colW = math.floor((W - 2 * P - gap) / 2)
	local y = P
	refs.title.Position, refs.title.Size, refs.title.TextSize = UDim2.fromOffset(P, y), UDim2.fromOffset(W - 2 * P - btnH, titleH), titleH
	refs.x.Position, refs.x.Size, refs.x.TextSize = UDim2.new(1, -P, 0, y - 4), UDim2.fromOffset(btnH, btnH), math.max(14, math.floor(4.4 * u))
	refs.xc.CornerRadius = UDim.new(0, math.floor(btnH * 0.3))
	y += math.max(titleH, btnH - 4) + math.floor(gap * 0.4)
	refs.rule.Position, refs.rule.Size = UDim2.fromOffset(P, y), UDim2.fromOffset(W - 2 * P, 2)
	y += 2 + gap
	refs.who.Position, refs.who.Size, refs.who.TextSize = UDim2.fromOffset(P, y), UDim2.fromOffset((W - 2 * P) * 0.58, small + 4), small
	refs.state.Position, refs.state.Size, refs.state.TextSize = UDim2.fromOffset(P + (W - 2 * P) * 0.42, y), UDim2.fromOffset((W - 2 * P) * 0.58, small + 4), small
	y += small + 4 + gap
	local inner = math.max(8, math.floor(2.2 * u))
	for i, c in ipairs(refs.cols) do
		c.box.Position = UDim2.fromOffset(P + (i - 1) * (colW + gap), y)
		c.box.Size = UDim2.fromOffset(colW, inner * 3 + descH + btnH)
		c.bc.CornerRadius = UDim.new(0, math.floor(inner * 1.2))
		c.desc.Position, c.desc.Size, c.desc.TextSize = UDim2.fromOffset(inner, inner), UDim2.fromOffset(colW - 2 * inner, descH), small
		c.btn.Position, c.btn.Size = UDim2.fromOffset(inner, inner * 2 + descH), UDim2.fromOffset(colW - 2 * inner, btnH)
		c.btn.TextSize = math.max(13, math.floor(4.2 * u))
		c.btc.CornerRadius = UDim.new(0, math.floor(btnH * 0.2))
	end
	y += inner * 3 + descH + btnH + gap
	refs.msg.Position, refs.msg.Size, refs.msg.TextSize = UDim2.fromOffset(P, y), UDim2.fromOffset(W - 2 * P, small * 2 + 6), small
	y += small * 2 + 6 + P
	card.Size = UDim2.fromOffset(W, y)
	refs.cc.CornerRadius = UDim.new(0, math.floor(2.6 * u))
end

local armedUntil = 0
local unlockedThisVisit = false
local function refreshState()
	if not refs then return end
	local pending = me:GetAttribute("AdminResetPending") == true
	refs.state.Text = "Now: " .. (pending and "Reset when you leave" or (unlockedThisVisit and "Everything unlocked" or "Your normal save"))
	local r = refs.cols[2]
	if pending then
		r.btn.Text, r.btn.BackgroundColor3, r.btn.TextColor3 = "CANCEL RESET", Color3.fromRGB(90, 96, 112), WHITE
	elseif os.clock() < armedUntil then
		r.btn.Text, r.btn.BackgroundColor3, r.btn.TextColor3 = "TAP AGAIN TO RESET", WHITE, RED
	else
		r.btn.Text, r.btn.BackgroundColor3, r.btn.TextColor3 = r.label, r.color, INK
	end
end

local busy = false
local function request(action)
	if busy then return end
	local rf = ReplicatedStorage:FindFirstChild("AdminRequest")
	if not rf then refs.msg.TextColor3 = RED refs.msg.Text = "Admin tools are not running on this server." return end
	busy = true
	me:SetAttribute("AdminMenuLastPress", action)
	refs.msg.TextColor3 = MUTED
	refs.msg.Text = "Working..."
	local ok, res, m = pcall(function() return rf:InvokeServer(action) end)
	busy = false
	if ok and res == "ok" then
		if action == "unlock" then unlockedThisVisit = true end
		refs.msg.TextColor3 = action == "reset" and RED or GREEN
		refs.msg.Text = m or "Done."
	else
		refs.msg.TextColor3 = RED
		refs.msg.Text = "Didn't work (" .. tostring(ok and res or "error") .. ")."
	end
	refreshState()
end

local function wire(gui)
	pill.MouseButton1Click:Connect(function()
		me:SetAttribute("AdminMenuLastPress", "open")
		refs.msg.Text = ""
		armedUntil = 0
		refreshState()
		veil.Visible = true
	end)
	local function close() veil.Visible = false armedUntil = 0 end
	veil.MouseButton1Click:Connect(close)
	refs.x.MouseButton1Click:Connect(close)
	refs.cols[1].btn.MouseButton1Click:Connect(function() armedUntil = 0 request("unlock") end)
	refs.cols[2].btn.MouseButton1Click:Connect(function()
		if me:GetAttribute("AdminResetPending") == true then request("cancel") return end
		if os.clock() < armedUntil then armedUntil = 0 request("reset") return end
		armedUntil = os.clock() + 3
		refreshState()
		task.delay(3.05, refreshState)
	end)
	me:GetAttributeChangedSignal("AdminResetPending"):Connect(refreshState)
end

local function findIn(root, name)
	local d = root:FindFirstChild(name, true)
	return (d and d:IsA("GuiObject")) and d or nil
end
local lastVp
local function place(gui, root)
	local credits, lab, play = findIn(root, "Credits"), findIn(root, "LabGo"), findIn(root, "Play")
	if credits then
		pill.Font = credits.Font
		pill.TextSize = credits.TextSize
		pill.Size = UDim2.fromOffset(0, math.max(44, credits.AbsoluteSize.Y)) -- a 44 px tap target at least
		local cc = credits:FindFirstChildOfClass("UICorner")
		if cc then refs.pc.CornerRadius = cc.CornerRadius end
		local cp = credits:FindFirstChildOfClass("UIPadding")
		if cp then refs.pad.PaddingLeft, refs.pad.PaddingRight = cp.PaddingLeft, cp.PaddingRight end
	end
	local rx, ry = root.AbsolutePosition.X, root.AbsolutePosition.Y
	local left = lab and (lab.AbsolutePosition.X - rx) or 22
	local bottom = play and (play.AbsolutePosition.Y + play.AbsoluteSize.Y - ry) or (root.AbsoluteSize.Y - 16)
	local rec = findIn(root, "HeroRecordPanel")
	if rec and rec.Visible and rec.AbsoluteSize.Y > 0 then
		bottom = rec.AbsolutePosition.Y - ry - math.max(6, pill.AbsoluteSize.Y * 0.25)
	end
	pill.Position = UDim2.fromOffset(left, bottom)
	local vp = gui.AbsoluteSize
	if vp ~= lastVp then lastVp = vp layoutPanel(vp) end
end

task.spawn(function()
	while me:GetAttribute("IsAdmin") ~= true do me:GetAttributeChangedSignal("IsAdmin"):Wait() end
	local gui = pg:WaitForChild("MainMenu")
	local root = gui:WaitForChild("Root")
	build(gui, root)
	wire(gui)
	refreshState()
	me:SetAttribute("AdminMenuShown", pill.Visible and gui.Enabled)
	RunService.RenderStepped:Connect(function()
		local on = script:GetAttribute("AdminMenuEnabled") ~= false and gui.Enabled and gui.Parent ~= nil
		if pill.Visible ~= on then
			pill.Visible = on
			me:SetAttribute("AdminMenuShown", on)
			if not on then veil.Visible = false end
		end
		if on then place(gui, root) end
	end)
end)
