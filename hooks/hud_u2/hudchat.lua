-- Restore the actual Update 2 in-game chat typography and compact output.
-- Keep 250.1's native input, scrolling, chat channels, keyboard/IME and
-- network lifecycle. Menu ChatGui already uses the original 20px PD2 font.
if _G.IS_VR then return end
if HUDChat._u2_classic_chat_installed then return end
HUDChat._u2_classic_chat_installed = true

-- The 250.1 medium multifont is known to contain Cyrillic. The old
-- small shadow atlas is smaller-resolution and doesn't cover it.
-- Match the legacy glyph metrics with an actual font measurement rather
-- than giving a different-sized font the same nominal 14 point size.
local function cyrillic(s)
	return s and s:find("[\208-\211][\128-\191]") ~= nil
end

local font_metrics = {}
local function fallback_size(parent, legacy_font, fallback_font, size)
	local key = legacy_font .. "|" .. fallback_font .. "|" .. tostring(size)
	if font_metrics[key] then return font_metrics[key] end
	local probe = parent:text({
		text = "AgHgj09MW", font = legacy_font, font_size = size,
		visible = false, w = 1000, h = 100, wrap = false, word_wrap = false
	})
	local _, _, w, h = probe:text_rect()
	probe:set_font(Idstring(fallback_font))
	local _, _, fw, fh = probe:text_rect()
	parent:remove(probe)
	-- Text rects include glyph advances/line metrics; compare both. The
	-- upper/lower bounds guard against an unavailable font or empty probe.
	local ratio = 1.2
	if w and h and fw and fh and w > 0 and h > 0 and fw > 0 and fh > 0 then
		ratio = math.sqrt((w / fw) * (h / fh))
		ratio = math.max(0.85, math.min(1.4, ratio))
	end
	font_metrics[key] = size * ratio
	return font_metrics[key]
end

local function classic_font(parent, text, shadow, use_cyrillic)
	local menu = tweak_data.menu
	local font = shadow and menu.small_font or menu.small_font_noshadow
	font = font or (shadow and "fonts/font_small_shadow_mf" or "fonts/font_small_noshadow_mf")
	local size = menu.small_font_size or 14
	if use_cyrillic then
		local fallback = menu.pd2_medium_font or "fonts/font_medium_mf"
		size = fallback_size(parent, font, fallback, size)
		font = fallback
	end
	text:set_font(Idstring(font))
	text:set_font_size(size)
	return font, size
end

-- The bitmap legacy Latin font contains a baked black border, whereas
-- the Cyrillic-capable font is unoutlined. Use four softly offset black
-- copies behind each fallback line (no custom DB/texture registration).
-- Their parent is the same scroll panel, so native fading/clipping applies.
local function make_outline(parent, text, font, size, wrap, layer)
	local edge = math.max(0.45, (tweak_data.menu.small_font_size or 14) * 0.045)
	local outline = {}
	for _, offset in ipairs({{-edge,-edge}, {edge,-edge}, {-edge,edge}, {edge,edge}}) do
		local copy = parent:text({
			text = text:text(), font = font, font_size = size,
			align = "left", halign = "left",
			vertical = wrap and "top" or "center",
			hvertical = wrap and "top" or "center",
			blend_mode = "normal", layer = layer,
			wrap = wrap, word_wrap = wrap,
			color = Color.black:with_alpha(0.75)
		})
		copy:set_kern(text:kern())
		outline[#outline + 1] = {copy, offset[1], offset[2]}
	end
	return outline
end

local function align_outline(text, outline)
	if not outline then return end
	for _, shadow in ipairs(outline) do
		local copy = shadow[1]
		copy:set_size(text:w(), text:h())
		copy:set_left(text:left() + shadow[2])
		copy:set_top(text:top() + shadow[3])
	end
end

local native_input = HUDChat._create_input_panel
function HUDChat:_create_input_panel(...)
	local result = native_input(self, ...)
	local say = self._input_panel:child("say")
	local input_text = self._input_panel:child("input_text")
	self._u2_input_ru = false
	local say_ru = cyrillic(say:text())
	local font, size = classic_font(self._input_panel, say, true, say_ru)
	classic_font(self._input_panel, input_text, false, false)
	local _, _, width = say:text_rect()
	say:set_size(width, self._input_panel:h())
	if say_ru then
		self._u2_say_outline = make_outline(self._input_panel, say, font, size, false, 0)
		align_outline(say, self._u2_say_outline)
	end
	return result
end

-- Switch before native wrapping checks, including pasted text. Restore
-- selection on changes so the native IME and caret retain their positions.
local function input_font(self, added)
	if not alive(self._input_panel) then return end
	local text = self._input_panel:child("input_text")
	if not alive(text) then return end
	local use_ru = cyrillic(added) or cyrillic(text:text()) or false
	if use_ru == self._u2_input_ru then return end
	local a, b = text:selection()
	classic_font(self._input_panel, text, false, use_ru)
	text:set_selection(a, b)
	self._u2_input_ru = use_ru
end

local native_enter, native_caret = HUDChat.enter_text, HUDChat.update_caret
function HUDChat:enter_text(o, s, ...)
	if not self._skip_first then input_font(self, s) end
	return native_enter(self, o, s, ...)
end

function HUDChat:update_caret(...)
	input_font(self)
	return native_caret(self, ...)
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
		align_outline(line, self._u2_line_outlines and self._u2_line_outlines[line])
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
		local scroll = self._panel:child("output_panel"):child("scroll_panel")
		local use_ru = cyrillic(name) or cyrillic(message)
		local font, size = classic_font(scroll, line, true, use_ru)
		-- Rebuild the glyphs from the original UTF-8 after the font changes.
		if use_ru then
			line:set_text(name .. ": " .. message)
			line:set_kern(line:kern())
		end
		local len = utf8.len(name) + 1
		line:set_range_color(0, len, color)
		line:set_range_color(len, utf8.len(line:text()), Color.white)
		if use_ru then
			self._u2_line_outlines = self._u2_line_outlines or {}
			self._u2_line_outlines[line] = make_outline(scroll, line, font, size, true, -1)
		end
		self:_layout_output_panel()
		if not self._focus then
			local output = self._panel:child("output_panel")
			output:child("scroll_panel"):set_bottom(output:h())
		end
	end
	return result
end
