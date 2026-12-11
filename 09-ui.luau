-- Part 9/11 · the interface.
--==========================================================================
-- Layout rules, in order of importance:
--   1. One stage, centred, sized from the viewport. Never a fixed 550 px box.
--   2. Navigation is HORIZONTAL at every size. On a phone the strip scrolls
--      sideways; there is no drawer and no left rail.
--   3. No AutomaticSize anywhere in the page body. Every card's height is
--      computed from its row count, so the scrolling canvas is exact and the
--      layout cannot collapse or overlap in a client with partial support.
--   4. Pages are built on first open and destroyed on leave (Settings.UnloadPages),
--      so an unopened category costs zero frames.
--   5. Strictly monochrome. State is shown by inversion, weight and position,
--      never by hue.
--
-- Touch: every hit target is at least 44 px tall, which is why the mobile row
-- is 56 px and desktop is 50 px.

local UserInputService = service("UserInputService")

local ui = {
	theme = THEMES[Settings.Theme] or THEMES.Ink,
	-- Mobile only: one column at every width, and the whole layout is driven by
	-- finger-sized targets. There is no desktop mode to fall back to.
	touchOnly = true,
	-- A slider registers here while a finger is on it. One global touch
	-- listener reads this, instead of one listener per slider (which made every
	-- slider react to the joystick).
	drag = { apply = nil },
	pages = {},
	tabs = {},
	order = {},
	active = nil,
	painters = {},
	conns = {},
	root = nil,
	built = false,
}

local CARD_GAP = 12
local COL_GAP = 12
local ROW_GAP = 8

-- Widest the hub ever gets. Past this it is a tablet/desktop window, and a
-- single 430 px column is still the correct shape for a thumb.
local MAX_WIDTH = 430
local MIN_TOUCH = 44

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function inst(className, props, parent)
	local object = Instance.new(className)
	for key, value in pairs(props or {}) do
		object[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local function corner(object, radius)
	inst("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
	return object
end

local function stroke(object, color, transparency)
	inst("UIStroke", {
		Color = rgb(color or ui.theme.line),
		Thickness = 1,
		Transparency = transparency == nil and 0.35 or transparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object
end

local function pad(object, top, bottom, left, right)
	inst("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
		PaddingRight = UDim.new(0, right or 0),
	}, object)
end

local function text(parent, value, size, color, bold)
	return inst("TextLabel", {
		BackgroundTransparency = 1,
		Size = size,
		Text = value,
		TextColor3 = rgb(color or ui.theme.text),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end

-- Activated fires for a mouse click AND a finger tap. MouseButton1Click does
-- not fire on touch, which is how desktop-only hubs end up dead on phones.
local function tap(object, fn)
	local conn = object.Activated:Connect(function()
		local ok, err = pcall(fn)
		if not ok then
			log("ui", "input:", err)
		end
	end)
	ui.conns[#ui.conns + 1] = conn
	return conn
end

--==================================================
-- METRICS
--==================================================

local function viewport()
	local w, h = 1280, 720
	local ok, cam = pcall(function()
		return workspace and workspace.CurrentCamera
	end)
	if ok and cam then
		local okSize, size = pcall(function()
			return cam.ViewportSize
		end)
		if okSize and size and type(size.X) == "number" and size.X > 0 then
			w, h = size.X, size.Y
		end
	end
	return w, h
end

-- Height of the phone's own status bar / notch. IgnoreGuiInset is on, so the
-- stage has to keep clear of it itself.
local function safeTop()
	local ok, guiService = pcall(function()
		return service("GuiService")
	end)
	if ok and guiService then
		local okInset, inset = pcall(function()
			return guiService.TopbarInset
		end)
		if okInset and inset and type(inset.Height) == "number" and inset.Height > 0 then
			return math.floor(inset.Height)
		end
	end
	return 36
end

local function metrics()
	local vw, vh = viewport()
	local inset = safeTop()
	-- Roblox locks games to landscape by default, so a phone is usually wider
	-- than it is tall. Capping at 430 px there would throw away most of the
	-- screen; the cap only makes sense in portrait.
	local landscape = vw > vh
	local width, height
	if landscape then
		width = math.floor(math.min(vw - 24, 820))
		height = math.floor(math.min(vh - inset - 12, 560))
	else
		width = math.floor(math.min(vw - 16, 430))
		height = math.floor(vh - inset - 16)
	end
	height = math.max(math.min(height, 780), 300)

	-- Three navigation widths, from the measurements of real sidebar hubs:
	-- 200 px labelled sidebar, a 132 px narrow one, and a 60 px icon rail when
	-- the content would otherwise be unusable.
	local sidebar, iconOnly
	if width >= 620 then
		sidebar, iconOnly = 200, false
	elseif width >= 430 then
		sidebar, iconOnly = 132, false
	else
		sidebar, iconOnly = 60, true
	end

	local header = 44
	local status = 16
	local sidebarRow = 46
	return {
		mobile = true,
		landscape = landscape,
		vw = vw,
		vh = vh,
		inset = inset,
		width = width,
		height = height,
		header = header,
		tabs = sidebarRow,
		status = status,
		sidebar = sidebar,
		iconOnly = iconOnly,
		gap = 0,
		-- One pixel is the divider itself; the pane must not overrun the stage.
		content = width - sidebar - 1,
		body = height - header - status - 4,
		pad = 10,
		row = 52,
		cols = 1,
		tabWidth = sidebar,
	}
end

ui.metrics = metrics

--==================================================
-- WIDGETS
--==================================================
-- Rows write into a `card` descriptor first (height accounting), then the card
-- is turned into instances by materialise(). Building the descriptor is pure
-- table work: cheap, and it is what lets heights be exact.

local rows = {
	toggle = 1,
	button = 1,
	slider = 1,
	picker = 1,
	text = 1,
	chips = 1,
	paragraph = 1,
}

local function newCard(title, subtitle, note)
	return { title = title, subtitle = subtitle, note = note, items = {}, height = 0 }
end

local function addRow(card, kind, height)
	card.items[#card.items + 1] = { kind = kind, height = height }
	return card.items[#card.items]
end

--==================================================
-- MATERIALISE
--==================================================

local function cardHeight(card, m)
	local head = card.subtitle and 46 or 30
	local total = head + m.pad * 2
	for index, item in ipairs(card.items) do
		total = total + item.height
		if index < #card.items then
			total = total + ROW_GAP
		end
	end
	if card.note then
		total = total + 20
	end
	return total
end

local function pill(parent, on, height)
	local track = inst("Frame", {
		Size = UDim2.fromOffset(46, 24),
		Position = UDim2.new(1, -46, 0.5, -12),
		BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost),
		BorderSizePixel = 0,
	}, parent)
	corner(track, 12)
	stroke(track, on and ui.theme.accent or ui.theme.line, on and 0.1 or 0.6)
	inst("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(0, on and 25 or 3, 0.5, -9),
		BackgroundColor3 = rgb(on and ui.theme.onAccent or ui.theme.dim),
		BorderSizePixel = 0,
	}, track)
	_ = height
	return track
end

local function buttonLook(button, primary)
	button.BackgroundColor3 = rgb(primary and ui.theme.accent or ui.theme.ghost)
	button.TextColor3 = rgb(primary and ui.theme.onAccent or ui.theme.text)
end

-- Turn one row descriptor into instances inside `cardFrame`.
local function drawRow(cardFrame, item, index, m, rowH)
	local y = 0
	for i = 1, index - 1 do
		y = y + cardFrame.__items[i].height + ROW_GAP
	end
	local spec = item.spec

	local holder = inst("Frame", {
		Size = UDim2.new(1, 0, 0, rowH),
		Position = UDim2.new(0, 0, 0, y),
		BackgroundTransparency = 1,
	}, cardFrame)

	if item.kind == "toggle" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.panel),
			BackgroundTransparency = 0.25,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		corner(btn, 8)
		local label = text(btn, spec.label, UDim2.new(1, -72, 1, 0), nil, false)
		label.Position = UDim2.new(0, 12, 0, 0)
		local track = pill(btn, Features.isOn(spec.id), rowH)
		tap(btn, function()
			Features.toggle(spec.id)
			local on = Features.isOn(spec.id)
			track.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost)
			track.UIStroke.Color = rgb(on and ui.theme.accent or ui.theme.line)
			track:FindFirstChildOfClass("Frame").Position = UDim2.new(0, on and 25 or 3, 0.5, -9)
			track:FindFirstChildOfClass("Frame").BackgroundColor3 =
				rgb(on and ui.theme.onAccent or ui.theme.dim)
			label.TextColor3 = rgb(on and ui.theme.text or ui.theme.dim)
		end)
		return

	elseif item.kind == "skill" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(Features.isOn(spec.id) and ui.theme.accent or ui.theme.ghost),
			Text = spec.label,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextColor3 = rgb(Features.isOn(spec.id) and ui.theme.onAccent or ui.theme.text),
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		corner(btn, 8)
		stroke(btn, ui.theme.line, 0.5)
		tap(btn, function()
			Features.toggle(spec.id)
			local on = Features.isOn(spec.id)
			btn.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost)
			btn.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.text)
		end)
		return

	elseif item.kind == "chips" then
		local list = item.chips
		local count = #list
		local width = 1 / math.max(count, 1)
		for index2, chipSpec in ipairs(list) do
			local btn = inst("TextButton", {
				Size = UDim2.new(width, -5, 1, 0),
				Position = UDim2.new(width * (index2 - 1), 2.5, 0, 0),
				BackgroundColor3 = rgb(Features.isOn(chipSpec.id) and ui.theme.accent or ui.theme.ghost),
				Text = chipSpec.label,
				TextSize = 13,
				Font = Enum.Font.GothamBold,
				TextColor3 = rgb(Features.isOn(chipSpec.id) and ui.theme.onAccent or ui.theme.text),
				AutoButtonColor = false,
				BorderSizePixel = 0,
			}, holder)
			corner(btn, 8)
			stroke(btn, ui.theme.line, 0.5)
			tap(btn, function()
				Features.toggle(chipSpec.id)
				local on = Features.isOn(chipSpec.id)
				btn.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost)
				btn.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.text)
			end)
		end
		return

	elseif item.kind == "button" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(spec.ghost and ui.theme.ghost or ui.theme.accent),
			Text = spec.label,
			TextSize = 14,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		buttonLook(btn, not spec.ghost)
		corner(btn, 8)
		stroke(btn, ui.theme.line, 0.45)
		tap(btn, function()
			Features.run(spec.id)
			if spec.ghost then
				btn.BackgroundColor3 = rgb(ui.theme.panel)
				task.delay(0.12, function()
					if btn.Parent then
						btn.BackgroundColor3 = rgb(ui.theme.ghost)
					end
				end)
			end
		end)
		return

	elseif item.kind == "slider" then
		local label = text(holder, spec.label, UDim2.new(0.62, -12, 0, 20), nil, false)
		label.Position = UDim2.new(0, 10, 0, 4)
		local valueLabel = text(holder, tostring(Features.value(spec.id, spec.default)),
			UDim2.new(0.38, -12, 0, 20), ui.theme.dim, true)
		valueLabel.Position = UDim2.new(0.62, 0, 0, 4)
		valueLabel.TextXAlignment = Enum.TextXAlignment.Right

		local track = inst("Frame", {
			Size = UDim2.new(1, -20, 0, 4),
			Position = UDim2.new(0, 10, 0, 34),
			BackgroundColor3 = rgb(ui.theme.line),
			BorderSizePixel = 0,
		}, holder)
		corner(track, 2)
		local fill = inst("Frame", {
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.accent),
			BorderSizePixel = 0,
		}, track)
		corner(fill, 2)
		-- Generous hit area: the 4 px track is untappable, and a thumb needs
		-- roughly 44 px of travel before a drag feels deliberate.
		local hit = inst("TextButton", {
			Size = UDim2.new(1, 0, 0, MIN_TOUCH),
			Position = UDim2.new(0, 0, 0, 12),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
		}, holder)

		local function ratio(value)
			return clamp((value - spec.min) / math.max(spec.max - spec.min, 1), 0, 1)
		end
		local function paint()
			local value = tonumber(Features.value(spec.id, spec.default)) or spec.min
			fill.Size = UDim2.new(ratio(value), 0, 1, 0)
			valueLabel.Text = tostring(value)
		end
		local function apply(x)
			local abs, size = track.AbsolutePosition, track.AbsoluteSize
			if not abs or not size or size.X <= 0 then
				return
			end
			local t = clamp((x - abs.X) / size.X, 0, 1)
			local raw = spec.min + (spec.max - spec.min) * t
			if spec.step then
				raw = spec.min + math.floor((raw - spec.min) / spec.step + 0.5) * spec.step
			end
			Features.setValue(spec.id, math.floor(raw + 0.5))
			if spec.onChange then
				pcall(spec.onChange, Features.value(spec.id))
			end
			paint()
		end
		paint()
		ui.painters["slider:" .. spec.id] = paint

		-- Drag claims the shared slot only while this slider is held, so a thumb
		-- on the joystick can never move a slider somewhere else on the page.
		local function isTouch(input)
			local kind = input and input.UserInputType
			return kind == Enum.UserInputType.Touch
				or kind == Enum.UserInputType.MouseButton1
				or kind == Enum.UserInputType.MouseMovement
		end
		local function release(input)
			if not isTouch(input) then
				return
			end
			if ui.drag.apply == apply then
				ui.drag.apply = nil
			end
		end
		pcall(function()
			hit.InputBegan:Connect(function(input)
				if not isTouch(input) then
					return
				end
				ui.drag.apply = apply
				apply(input.Position.X)
			end)
			hit.InputEnded:Connect(release)
		end)
		return

	elseif item.kind == "picker" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.ghost),
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		corner(btn, 8)
		stroke(btn, ui.theme.line, 0.5)
		local label = text(btn, spec.label, UDim2.new(1, -110, 1, 0), ui.theme.dim, false)
		label.Position = UDim2.new(0, 12, 0, 0)
		local value = text(btn, tostring(Features.value(spec.id, spec.default)),
			UDim2.new(0, 96, 1, 0), ui.theme.text, true)
		value.Position = UDim2.new(1, -102, 0, 0)
		value.TextXAlignment = Enum.TextXAlignment.Right
		tap(btn, function()
			ui.pickerModal(spec, function(choice)
				value.Text = tostring(choice)
			end)
		end)
		return

	elseif item.kind == "text" then
		local box = inst("TextBox", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.ghost),
			Text = tostring(Features.value(spec.id, "") or ""),
			PlaceholderText = spec.placeholder or spec.label,
			PlaceholderColor3 = rgb(ui.theme.dim),
			TextSize = 13,
			TextColor3 = rgb(ui.theme.text),
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Font = Enum.Font.Gotham,
			BorderSizePixel = 0,
		}, holder)
		corner(box, 8)
		stroke(box, ui.theme.line, 0.5)
		pad(box, 0, 0, 12, 12)
		box.FocusLost:Connect(function()
			Features.setValue(spec.id, box.Text)
		end)
		return

	elseif item.kind == "paragraph" then
		-- A paragraph can carry its text as a plain string (the log tail) or as a
		-- spec table (the guide). Both must render, top-aligned: centred wrapped
		-- text in a fixed box hides the first line as the box shrinks.
		local body = type(spec) == "table" and tostring(spec.text or "") or tostring(spec)
		local label = inst("TextLabel", {
			Size = UDim2.new(1, -4, 1, -2),
			Position = UDim2.new(0, 2, 0, 1),
			BackgroundTransparency = 1,
			Text = body,
			TextSize = 12,
			TextColor3 = rgb(ui.theme.dim),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			Font = Enum.Font.Gotham,
		}, holder)
		return
	end
end

--==================================================
-- MODALS
--==================================================

function ui.pickerModal(spec, done)
	local stage = ui.stage
	if not stage then
		return
	end
	local m = metrics()
	local count = #spec.options
	local overlay = inst("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 50,
	}, stage)

	-- Full-height sheet on a phone: a centred popup with 52 px rows wastes the
	-- screen it needs for a 20-item boss or island list.
	local rowH = 52
	local searchH = count > 8 and 46 or 0
	local boxHeight = math.min(44 + searchH + count * rowH + 16, m.height - 24)
	local box = inst("Frame", {
		Size = UDim2.fromOffset(math.min(m.width - 16, 406), boxHeight),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = rgb(ui.theme.panel),
		BorderSizePixel = 0,
		ZIndex = 51,
	}, overlay)
	corner(box, 12)
	stroke(box, ui.theme.line, 0.1)

	local title = text(box, spec.label, UDim2.new(1, -64, 0, 44), nil, true)
	title.Position = UDim2.new(0, 14, 0, 0)
	title.TextSize = 15

	local close = inst("TextButton", {
		Size = UDim2.fromOffset(48, 48),
		Position = UDim2.new(1, -50, 0, 0),
		BackgroundTransparency = 1,
		Text = "\u{00D7}",
		TextSize = 24,
		TextColor3 = rgb(ui.theme.dim),
		AutoButtonColor = false,
		ZIndex = 52,
	}, box)
	tap(close, function()
		overlay:Destroy()
	end)

	local top = 44
	local query = ""
	if searchH > 0 then
		local search = inst("TextBox", {
			Size = UDim2.new(1, -20, 0, 38),
			Position = UDim2.new(0, 10, 0, 44),
			BackgroundColor3 = rgb(ui.theme.ghost),
			Text = "",
			PlaceholderText = "Search " .. tostring(#spec.options) .. " options",
			PlaceholderColor3 = rgb(ui.theme.dim),
			TextSize = 14,
			TextColor3 = rgb(ui.theme.text),
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Font = Enum.Font.Gotham,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, box)
		corner(search, 9)
		stroke(search, ui.theme.line, 0.5)
		pad(search, 0, 0, 12, 12)
		top = 44 + searchH
	end

	local scroll = inst("ScrollingFrame", {
		Size = UDim2.new(1, -12, 1, -(top + 8)),
		Position = UDim2.new(0, 6, 0, top),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = rgb(ui.theme.line),
		CanvasSize = UDim2.new(0, 0, 0, count * rowH),
		ZIndex = 52,
	}, box)

	local current = tostring(Features.value(spec.id, spec.default))
	local buttons = {}
	for index, option in ipairs(spec.options) do
		local optionText = tostring(option)
		local active = optionText == current
		local item = inst("TextButton", {
			Size = UDim2.new(1, -8, 0, rowH - 4),
			Position = UDim2.new(0, 0, 0, (index - 1) * rowH),
			BackgroundColor3 = rgb(active and ui.theme.accent or ui.theme.ghost),
			Text = optionText,
			TextSize = 14,
			TextColor3 = rgb(active and ui.theme.onAccent or ui.theme.text),
			Font = active and Enum.Font.GothamBold or Enum.Font.Gotham,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, scroll)
		corner(item, 8)
		buttons[index] = { button = item, text = optionText, value = option }
		tap(item, function()
			Features.setValue(spec.id, option)
			if spec.onChange then
				pcall(spec.onChange, option)
			end
			if done then
				done(option)
			end
			overlay:Destroy()
		end)
	end

	-- Filtering re-lays out only the matches; the canvas shrinks with them so
	-- there is never a scrollbar over empty space.
	local function filter()
		local shown = 0
		for _, entry in ipairs(buttons) do
			local hit = query == "" or entry.text:lower():find(query, 1, true)
			entry.button.Visible = hit
			if hit then
				entry.button.Position = UDim2.new(0, 0, 0, shown * rowH)
				shown = shown + 1
			end
		end
		scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(shown, 1) * rowH)
		scroll.CanvasPosition = Vector2.new(0, 0)
	end

	if searchH > 0 then
		local box2 = box:FindFirstChildOfClass("TextBox")
		if box2 then
			-- GetPropertyChangedSignal is guarded: some executors ship a stripped
			-- signal implementation, and a picker must never break the page.
			pcall(function()
				box2:GetPropertyChangedSignal("Text"):Connect(function()
					query = tostring(box2.Text or ""):lower()
					filter()
				end)
			end)
			pcall(function()
				-- A phone keyboard covers the list; keep the first match in view.
				box2.Focused:Connect(function()
					scroll.CanvasPosition = Vector2.new(0, 0)
				end)
			end)
		end
	end

	tap(overlay, function()
		overlay:Destroy()
	end)
end

--==================================================
-- TOAST
--==================================================

local toast = { frame = nil, queue = {} }

function ui.notify(title, body)
	if not ui.stage then
		log("notify", title, body)
		return
	end
	if toast.frame and toast.frame.Parent then
		toast.frame:Destroy()
	end
	local m = metrics()
	local height = m.mobile and 54 or 48
	local frame = inst("Frame", {
		Size = UDim2.fromOffset(math.min(m.width - 32, m.mobile and 342 or 360), height),
		-- Clear of the status line, which now lives at the bottom edge.
		Position = UDim2.new(0.5, 0, 1, -(m.status + 10)),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = rgb(ui.theme.panel),
		BorderSizePixel = 0,
		ZIndex = 60,
	}, ui.stage)
	corner(frame, 8)
	stroke(frame, ui.theme.text, 0.35)
	local t = text(frame, tostring(title), UDim2.new(1, -32, 0, 20), nil, true)
	t.Position = UDim2.new(0, 14, 0, 7)
	t.TextSize = 13
	local b = text(frame, tostring(body or ""), UDim2.new(1, -32, 0, 18), ui.theme.dim, false)
	b.Position = UDim2.new(0, 14, 0, 27)
	b.TextSize = 11
	toast.frame = frame
	task.delay(2.6, function()
		if frame.Parent then
			frame:Destroy()
		end
	end)
end

--==================================================
-- PAGE RENDERING
--==================================================

local function buildCardFrame(parent, card, m, x, y, width)
	local height = cardHeight(card, m)
	local frame = inst("Frame", {
		Size = UDim2.fromOffset(width, height),
		Position = UDim2.fromOffset(x, y),
		BackgroundColor3 = rgb(ui.theme.card),
		BackgroundTransparency = (tonumber(Settings.raw.Transparency) or 0) / 100,
		BorderSizePixel = 0,
	}, parent)
	corner(frame, 10)
	stroke(frame, ui.theme.line, 0.45)

	local head = card.subtitle and 46 or 30
	local title = text(frame, card.title, UDim2.new(1, -24, 0, 22), nil, true)
	title.Position = UDim2.new(0, m.pad, 0, card.subtitle and 10 or 12)
	title.TextSize = 14
	if card.subtitle then
		local sub = text(frame, card.subtitle, UDim2.new(1, -24, 0, 16), ui.theme.dim, false)
		sub.Position = UDim2.new(0, m.pad, 0, 28)
		sub.TextSize = 11
	end

	local body = inst("Frame", {
		Size = UDim2.new(1, -m.pad * 2, 0, height - head - m.pad),
		Position = UDim2.new(0, m.pad, 0, head),
		BackgroundTransparency = 1,
	}, frame)
	body.__items = {}
	for index, item in ipairs(card.items) do
		body.__items[index] = item
	end
	for index, item in ipairs(card.items) do
		drawRow(body, item, index, m, item.height)
	end
	if card.note then
		local note = text(frame, card.note, UDim2.new(1, -m.pad * 2, 0, 16), ui.theme.dim, false)
		note.Position = UDim2.new(0, m.pad, 1, -m.pad - 16)
		note.TextSize = 11
	end
	return frame, height
end

-- Greedy shortest-column packing: cards keep their order within a column and
-- the columns end up within one card height of each other.
local function packColumns(cards, m)
	local cols = {}
	local heights = {}
	for index = 1, m.cols do
		cols[index] = {}
		heights[index] = 0
	end
	for _, card in ipairs(cards) do
		local best, bestHeight = 1, math.huge
		for index = 1, m.cols do
			if heights[index] < bestHeight then
				best, bestHeight = index, heights[index]
			end
		end
		cols[best][#cols[best] + 1] = card
		heights[best] = heights[best] + cardHeight(card, m) + CARD_GAP
	end
	return cols, heights
end

local function renderPage(pageId)
	local page = Features.pages[pageId]
	if not page or not ui.canvas then
		return
	end
	local m = metrics()
	local cards = {}

	-- Dashboard gets a live status card before its switches.
	if pageId == "dashboard" then
		local status = newCard("Live status", "Refreshes four times a second")
		addRow(status, "paragraph", 22).spec =
			"Level, kills and task state are read from the running game."
		status.note = "Ping and player counts come from the server."
		cards[#cards + 1] = status
	end

	for _, group in ipairs(page.groups) do
		local card = newCard(group.title, group.subtitle)
		local chips = {}
		for _, spec in ipairs(group.items) do
			if spec.kind == "skill" then
				chips[#chips + 1] = spec
			else
				if #chips > 0 then
					local item = addRow(card, "chips", m.row * 0.82)
					item.chips = chips
					chips = {}
				end
				local item = addRow(card, spec.kind, m.row)
				item.spec = spec
				if spec.kind == "slider" then
					item.height = m.row * 0.92
				elseif spec.kind == "paragraph" then
					-- ~6.4 px per character at text size 12, so the wrap width follows
					-- the content pane. A too-small box clips; a too-large one wastes
					-- scroll on a phone, and this page has 60 paragraphs.
					local body = type(spec.text) == "string" and spec.text or ""
					local perLine = math.max(22, math.floor((m.content - m.pad * 2) / 6.4))
					local lines = math.max(1, math.ceil(#body / perLine))
					item.height = spec.height or math.max(34, lines * 15 + 10)
				end
			end
		end
		if #chips > 0 then
			local item = addRow(card, "chips", m.row * 0.82)
			item.chips = chips
		end
		if #card.items > 0 then
			cards[#cards + 1] = card
		end
	end

	-- Info gets the log tail.
	if pageId == "info" then
		local logCard = newCard("Recent log", "Newest at the bottom")
		local tail = table.concat(Log.lines, "\n", math.max(1, #Log.lines - 10))
		addRow(logCard, "paragraph", 150).spec = tail ~= "" and tail or "Nothing logged yet."
		cards[#cards + 1] = logCard
	end

	local cols, heights = packColumns(cards, m)
	local total = 0
	for _, height in ipairs(heights) do
		total = math.max(total, height)
	end
	local colWidth = math.floor((m.content - m.pad * 2 - COL_GAP * (m.cols - 1)) / m.cols)

	for index, column in ipairs(cols) do
		local x = (index - 1) * (colWidth + COL_GAP)
		local y = 0
		for _, card in ipairs(column) do
			local _, height = buildCardFrame(ui.canvas, card, m, x, y, colWidth)
			y = y + height + CARD_GAP
		end
	end

	ui.canvas.Size = UDim2.fromOffset(m.content - m.pad * 2, total)
	ui.host.CanvasSize = UDim2.fromOffset(0, total + 8)

	if pageId == "dashboard" then
		ui.painters.__dashboard = function()
			local stats = Tasks.stats()
			local info = Net.info()
			local counts = Cache.counts()
			local body = ui.canvas:FindFirstChild("Frame")
			_ = counts
			_ = body
			ui.statusLine.Text = ("%s · Lv %d · %d kills · %d ms"):format(
				stats.state or "idle", stats.level or 0, stats.kills or 0, info.ping or 0)
		end
	end
end

function ui.show(pageId)
	if not ui.hostFrame then
		return false
	end
	if ui.active == pageId and ui.pages[pageId] then
		return true
	end
	ui.active = pageId

	for id, entry in pairs(ui.pages) do
		if id ~= pageId then
			entry.frame.Visible = false
		end
	end

	local entry = ui.pages[pageId]
	if not entry then
		local frame = inst("ScrollingFrame", {
			Name = pageId,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = rgb(ui.theme.line),
			CanvasSize = UDim2.new(0, 0, 0, 0),
		}, ui.hostFrame)
		local m = metrics()
		local canvas = inst("Frame", {
			Size = UDim2.fromOffset(m.content - m.pad * 2, 0),
			Position = UDim2.fromOffset(m.pad, m.pad),
			BackgroundTransparency = 1,
		}, frame)
		entry = { frame = frame, canvas = canvas, built = false }
		ui.pages[pageId] = entry
	end
	entry.frame.Visible = true
	ui.canvas = entry.canvas

	if not entry.built then
		entry.built = true
		local ok, err = pcall(renderPage, pageId)
		if not ok then
			log("ui", "render", pageId, err)
			local warn = text(entry.frame, "This page failed to render: " .. tostring(err),
				UDim2.new(1, -20, 0, 24), THEMES[Settings.Theme] and THEMES[Settings.Theme].danger)
			warn.Position = UDim2.new(0, 12, 0, 12)
			warn.TextWrapped = true
		end
	end

	for id, button in pairs(ui.tabs) do
		local on = id == pageId
		button.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.panel)
		button.BackgroundTransparency = on and 0 or 0.45
		local bar = button:FindFirstChild("Mark")
		if bar then
			bar.BackgroundColor3 = rgb(on and ui.theme.onAccent or ui.theme.line)
			bar.Size = UDim2.new(0, on and 4 or 3, 1, on and -8 or -12)
		end
		if button.__label then
			button.__label.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.dim)
			button.__label.Font = on and Enum.Font.GothamBold or Enum.Font.Gotham
		end
		if button.__icon then
			button.__icon.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.dim)
		end
	end
	local page = Features.pages[pageId]
	if ui.title then
		ui.title.Text = (page and page.title or pageId) .. " · v" .. HUB.Version
	end
	ui.revealTab(pageId)
	return true
end

-- Free a page's frames without losing the fact that it exists.
function ui.unload(pageId)
	local entry = ui.pages[pageId]
	-- Called just before switching, so the page being left is still "active".
	-- Refusing to unload it would mean nothing is ever released.
	if not entry or not entry.built then
		return false
	end
	entry.frame:Destroy()
	ui.pages[pageId] = nil
	return true
end

--==================================================
-- SHELL
--==================================================

-- Vertical category list on the left. The screenshot-driven layout the hub is
-- modelled on puts functions in a column and the switches to their right.
local function buildTabs(parent, m)
	local rail = inst("ScrollingFrame", {
		Name = "Tabs",
		Size = UDim2.new(0, m.sidebar, 1, -(m.header + m.status + 4)),
		Position = UDim2.new(0, 0, 0, m.header),
		BackgroundColor3 = rgb(ui.theme.bg),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.fromOffset(0, #Features.order * m.tabs + 6),
	}, parent)
	ui.tabs = {}
	ui.tabStrip = rail
	local y = 3
	for _, pageId in ipairs(Features.order) do
		local page = Features.pages[pageId]
		local button = inst("TextButton", {
			Name = pageId,
			Size = UDim2.new(1, -6, 0, m.tabs - 2),
			Position = UDim2.fromOffset(3, y),
			BackgroundColor3 = rgb(ui.theme.panel),
			BackgroundTransparency = 0.45,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, rail)
		corner(button, 7)

		-- A 3 px bar on the left edge is the "this is the open page" marker. It
		-- reads at a glance and costs no colour, since the palette is grey only.
		local mark = inst("Frame", {
			Name = "Mark",
			Size = UDim2.new(0, 3, 1, -12),
			Position = UDim2.new(0, 4, 0, 6),
			BackgroundColor3 = rgb(ui.theme.line),
			BorderSizePixel = 0,
		}, button)
		corner(mark, 2)

		local icon = text(button, tostring(page.icon or ""), UDim2.new(0, 20, 1, 0), ui.theme.dim, true)
		icon.Position = UDim2.new(0, 10, 0, 0)
		icon.TextSize = 13
		icon.TextXAlignment = Enum.TextXAlignment.Center

		local label = text(button, page.title, UDim2.new(1, -40, 1, 0), ui.theme.dim, false)
		label.Position = UDim2.new(0, 32, 0, 0)
		label.TextSize = 12
		label.TextTruncate = Enum.TextTruncate.AtEnd
		-- Icon rail: no room for words, so the glyph is centred instead.
		if m.iconOnly then
			label.Visible = false
			icon.Size = UDim2.new(1, 0, 1, 0)
			icon.Position = UDim2.new(0, 0, 0, 0)
			icon.TextSize = 17
		end

		button.__label = label
		button.__icon = icon
		ui.tabs[pageId] = button
		tap(button, function()
			if ui.active == pageId then
				return
			end
			if Settings.raw.UnloadPages ~= false then
				ui.unload(ui.active)
			end
			ui.show(pageId)
		end)
		y = y + m.tabs
	end
	rail.CanvasSize = UDim2.fromOffset(0, y + 3)
	return rail
end

function ui.build()
	local player = Players and Players.LocalPlayer
	local playerGui = player and player:FindFirstChild("PlayerGui")
	if not playerGui then
		return nil
	end
	local m = metrics()

	local gui = inst("ScreenGui", {
		Name = "OPINTHECHATGUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 60,
	}, playerGui)
	ui.root = gui

	-- The stage is the only top-level frame. It is centred in the safe area:
	-- IgnoreGuiInset is on, so the notch/status bar is shifted for explicitly.
	local stage = inst("Frame", {
		Name = "Stage",
		Size = UDim2.fromOffset(m.width, m.height),
		Position = UDim2.new(0.5, 0, 0.5, math.floor(m.inset / 2)),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = rgb(ui.theme.bg),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
	}, gui)
	corner(stage, 12)
	stroke(stage, ui.theme.line, 0.2)
	ui.stage = stage

	local header = inst("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, m.header),
		BackgroundTransparency = 1,
	}, stage)

	-- Header is two lines on the left and a full 44 px close target on the
	-- right. No centred title: on a phone it would collide with both.
	local brand = inst("TextLabel", {
		Size = UDim2.new(1, -m.pad * 2 - 52, 0, 20),
		Position = UDim2.new(0, m.pad, 0, 6),
		BackgroundTransparency = 1,
		Text = HUB.Short,
		TextSize = 15,
		Font = Enum.Font.GothamBold,
		TextColor3 = rgb(ui.theme.text),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, header)

	ui.title = inst("TextLabel", {
		Size = UDim2.new(1, -m.pad * 2 - 52, 0, 16),
		Position = UDim2.new(0, m.pad, 0, 25),
		BackgroundTransparency = 1,
		Text = "Dashboard · v" .. HUB.Version,
		TextSize = 11,
		Font = Enum.Font.Gotham,
		TextColor3 = rgb(ui.theme.dim),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, header)

	-- Status lives at the bottom of the stage: a single line the thumb never
	-- covers and the eye can find without hunting the header.
	ui.statusLine = inst("TextLabel", {
		Name = "Status",
		Size = UDim2.new(1, -m.pad * 2, 0, m.status),
		Position = UDim2.new(0, m.pad, 1, -m.status - 3),
		BackgroundTransparency = 1,
		Text = "idle",
		TextSize = 10,
		Font = Enum.Font.Gotham,
		TextColor3 = rgb(ui.theme.dim),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, stage)

	local close = inst("TextButton", {
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(1, -m.pad - 44, 0, 1),
		BackgroundTransparency = 1,
		Text = "\u{00D7}",
		TextSize = 22,
		Font = Enum.Font.Gotham,
		TextColor3 = rgb(ui.theme.dim),
		AutoButtonColor = false,
	}, header)
	tap(close, function()
		if ui.root then
			ui.root.Enabled = false
		end
	end)

	buildTabs(stage, m)

	-- Hairline between the category rail and the page. It makes the two-column
	-- split read as two panes rather than one cramped page.
	local divider = inst("Frame", {
		Name = "Divider",
		Visible = not m.iconOnly,
		Size = UDim2.new(0, 1, 1, -(m.header + m.status + 4)),
		Position = UDim2.new(0, m.sidebar, 0, m.header),
		BackgroundColor3 = rgb(ui.theme.line),
		BorderSizePixel = 0,
	}, stage)

	local host = inst("Frame", {
		Name = "Host",
		Size = UDim2.new(0, m.content, 1, -(m.header + m.status + 4)),
		Position = UDim2.new(0, m.sidebar + (m.iconOnly and 1 or m.gap), 0, m.header),
		BackgroundTransparency = 1,
	}, stage)
	ui.hostFrame = host
	ui.host = host
	ui.layout = m

	-- One global drag listener, shared by every slider. InputEnded clears it,
	-- which is what stops a slider sticking to the finger after a lift.
	if UserInputService then
		pcall(function()
			ui.dragConn = UserInputService.InputChanged:Connect(function(input)
				if not ui.drag.apply then
					return
				end
				if input.UserInputType == Enum.UserInputType.Touch
					or input.UserInputType == Enum.UserInputType.MouseMovement then
					ui.drag.apply(input.Position.X)
				end
			end)
		end)
		pcall(function()
			ui.dragEnd = UserInputService.InputEnded:Connect(function()
				ui.drag.apply = nil
			end)
		end)
	end

	ui.built = true
	local first = Features.order[1] or "dashboard"
	ui.active = nil
	ui.show(first)
	return ui
end

function ui.rebuild()
	if ui.root then
		for _, conn in ipairs(ui.conns) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		ui.conns = {}
		ui.root:Destroy()
		ui.root = nil
	end
	ui.pages = {}
	ui.tabs = {}
	ui.painters = {}
	ui.active = nil
	Settings.active = nil
	ui.theme = THEMES[Settings.Theme] or THEMES.Ink
	return ui.build()
end

-- Phones rotate and the on-screen keyboard shrinks the viewport. Rebuild once
-- the size stops changing, or the stage ends up half off-screen.
function ui.watchViewport()
	local cam = workspace and workspace.CurrentCamera
	if not cam then
		return false
	end
	local ok, signal = pcall(function()
		return cam:GetPropertyChangedSignal("ViewportSize")
	end)
	if not ok or not signal then
		return false
	end
	local pending = false
	local conn = signal:Connect(function()
		if pending then
			return
		end
		pending = true
		task.delay(0.4, function()
			pending = false
			ui.rebuild()
		end)
	end)
	ui.viewConn = conn
	return true
end

-- Scroll the chosen category into view. The rail is longer than the stage on a
-- phone (22 rows), so this is the only way the active one stays findable.
function ui.revealTab(pageId)
	local rail = ui.tabStrip
	local button = ui.tabs[pageId]
	if not rail or not button then
		return false
	end
	local ok = pcall(function()
		local height = rail.AbsoluteSize.Y
		local canvas = rail.CanvasSize.Y.Offset
		if height <= 0 or canvas <= height then
			rail.CanvasPosition = Vector2.new(0, 0)
			return
		end
		local top = button.Position.Y.Offset
		local target = top - (height - button.AbsoluteSize.Y) / 2
		rail.CanvasPosition = Vector2.new(0, clamp(target, 0, canvas - height))
	end)
	return ok
end

function ui.destroy()
	for _, conn in ipairs(ui.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	ui.conns = {}
	for _, key in ipairs({ "dragConn", "dragEnd", "viewConn" }) do
		local conn = ui[key]
		if conn then
			pcall(function()
				conn:Disconnect()
			end)
			ui[key] = nil
		end
	end
	ui.drag.apply = nil
	if ui.root then
		ui.root:Destroy()
		ui.root = nil
	end
	ui.pages = {}
	ui.tabs = {}
	ui.painters = {}
	ui.active = nil
	ui.canvas = nil
	ui.hostFrame = nil
	ui.built = false
end
