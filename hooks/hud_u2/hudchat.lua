-- Restore the actual Update 2 in-game chat typography and compact output.
-- Keep 250.1's native input, scrolling, chat channels, keyboard/IME and
-- network lifecycle. Menu ChatGui already uses the original 20px PD2 font.
if _G.IS_VR then return end
if HUDChat._u2_classic_chat_installed then return end
HUDChat._u2_classic_chat_installed = true

local function classic_font(text, shadow)
	local menu = tweak_data.menu
	local font = shadow and menu.small_font or menu.small_font_noshadow
	if font then text:set_font(Idstring(font)) end
	text:set_font_size(menu.small_font_size or 14)
end

local native_input = HUDChat._create_input_panel
function HUDChat:_create_input_panel(...)
	local result = native_input(self, ...)
	local say = self._input_panel:child("say")
	local input_text = self._input_panel:child("input_text")
	classic_font(say, true)
	classic_font(input_text, false)
	local _, _, width = say:text_rect()
	say:set_size(width, self._input_panel:h())
	return result
end

-- Actual U2 output: width 300, x=0, at most 10 rows of 21 safe units;
-- individual messages stack by their measured text height. Preserve the
-- native inner scroll panel so modern input can still scroll chat history.
HUDChat.line_height = 21
HUDChat.max_lines = 10
function HUDChat:_layout_output_panel()
	local output = self._panel:child("output_panel")
	local scroll = output:child("scroll_panel")
	local was_at_bottom = scroll:bottom() == output:h()
	output:set_x(0)
	output:set_w(self._output_width)
	scroll:set_w(self._output_width)
	local lines, height = 0, 0
	for i = #self._lines, 1, -1 do
		local line = self._lines[i][1]
		line:set_left(0)
		line:set_w(output:w())
		local _, _, _, h = line:text_rect()
		line:set_h(h)
		height = height + h
		lines = lines + line:number_of_lines()
	end
	output:set_h(HUDChat.line_height * math.min(HUDChat.max_lines, lines))
	scroll:set_h(math.max(height, output:h()))
	local y = 0
	for i = #self._lines, 1, -1 do
		local line = self._lines[i][1]
		line:set_bottom(scroll:h() - y)
		y = y + line:h()
	end
	output:set_bottom(self._input_panel:top())
	if lines <= HUDChat.max_lines or was_at_bottom then
		scroll:set_bottom(output:h())
	else
		scroll:set_top(math.max(output:h() - scroll:h(), math.min(0, scroll:top())))
	end
	self:set_scroll_indicators()
end

-- The old in-game chat did not draw scroll arrows, shadows or a frame.
-- Keep all objects so native fade and scroll functions can safely refer
-- to them; history remains scrollable without the later decoration.
function HUDChat:set_scroll_indicators()
	local output = self._panel:child("output_panel")
	for _, name in ipairs({"scroll_up_indicator_arrow", "scroll_down_indicator_arrow", "scroll_bar"}) do
		local item = self._panel:child(name)
		if alive(item) then item:set_visible(false) end
	end
	for _, name in ipairs({"scroll_up_indicator_shade", "scroll_down_indicator_shade"}) do
		local item = output:child(name)
		if alive(item) then item:set_visible(false) end
	end
	if not self._u2_no_scroll_outline and self._scroll_indicator_box_class then
		self._scroll_indicator_box_class:create_sides(output, {sides = {0, 0, 0, 0}})
		self._u2_no_scroll_outline = true
	end
	self:_layout_input_panel()
end

local native_receive = HUDChat.receive_message
function HUDChat:receive_message(name, message, color, icon, ...)
	local before = #self._lines
	-- U2 had plain peer-colored names and white message text, without
	-- later icon badges. Native receive still creates/fades the message.
	local result = native_receive(self, name, message, color, nil, ...)
	if #self._lines > before then
		local line = self._lines[#self._lines][1]
		classic_font(line, true)
		local len = utf8.len(name) + 1
		line:set_range_color(0, len, color)
		line:set_range_color(len, utf8.len(line:text()), Color.white)
		self:_layout_output_panel()
		if not self._focus then
			local output = self._panel:child("output_panel")
			output:child("scroll_panel"):set_bottom(output:h())
		end
	end
	return result
end
