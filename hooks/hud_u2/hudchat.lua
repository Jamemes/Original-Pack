-- Restore the actual Update 2 in-game chat typography and compact output.
-- Keep 250.1's native input, scrolling, chat channels, keyboard/IME and
-- network lifecycle. Menu ChatGui already uses the original 20px PD2 font.
if _G.IS_VR then return end
if HUDChat._u2_classic_chat_installed then return end
HUDChat._u2_classic_chat_installed = true

-- SuperBLT's global ModPath changes whenever another mod's hook runs.
-- Load our helper during our own hook, not when a player later types.
-- Checking existence also avoids a native BLT fatal for an incomplete install.
if not OriginalPackU2ChatFont then
    local path=(ModPath or "").."hooks/hud_u2/chat_font_entry.lua"
    local file=io.open(path,"rb")
    if file then
        file:close()
        dofile(path)
    elseif log then
        log("[Original Pack U2 Cyrillic] Helper missing; using native Cyrillic fallback")
    end
end

-- Native 250.1 multifont for every row containing Cyrillic, without
-- custom outline/shadow layers. Adjust its size from the actual engine
-- text metrics of equivalent Latin/Cyrillic capital glyphs.
local function cyrillic(s)
    return s and s:find("[\208-\211][\128-\191]") ~= nil
end

local metrics={}
local function measure(parent,font,size,sample)
    if not alive(parent) or not parent.text or not parent.remove then return end
    -- Independent probes: do not recalculate a cached text rectangle on
    -- an object whose font was just changed. Never leave an extra GUI row.
    local probe=parent:text({
        text=sample,font=font,font_size=size,visible=false,
        w=1000,h=100,wrap=false,word_wrap=false
    })
    local _,_,w,h=probe:text_rect()
    parent:remove(probe)
    if type(w)=="number" and type(h)=="number" and w>0 and w<1000 and h>0 and h<100 then return w,h end
end

local function cyrillic_size(parent,legacy_font,vanilla_font,legacy_size,vanilla_size)
    -- Vanilla starts at its own nominal size (20 vs classic 14), scaled
    -- with the current UI. Only adjust using plausible independent
    -- measurements; a missing/invalid probe must never shrink to 14.
    local base=vanilla_size*(legacy_size/14)
    local key=legacy_font.."|"..vanilla_font.."|"..tostring(legacy_size).."|"..tostring(vanilla_size)
    if metrics[key] then return metrics[key] end
    -- Same-shaped capitals in the two alphabets, not the byte count or
    -- a mixed-language sentence. Match height first and use width to
    -- reject inconsistent font/layout measurements.
    local lw,lh=measure(parent,legacy_font,legacy_size,"HHOOPPXXTTAA")
    local vw,vh=measure(parent,vanilla_font,base,"ННООРРХХТТАА")
    local size=base
    if lw and lh and vw and vh then
        local rh,rw=lh/vh,lw/vw
        if rh>=0.84 and rh<=1.20 and rw/rh>=0.80 and rw/rh<=1.25 then
            size=base*rh
        end
        if log then log(string.format("[Original Pack U2 chat] Latin %.2f, Cyrillic %.2f; cap boxes %.2f/%.2f, widths %.2f/%.2f",legacy_size,size,lh,vh,lw,vw)) end
    elseif log then
        log(string.format("[Original Pack U2 chat] metric probe unavailable; native Cyrillic %.2f",size))
    end
    metrics[key]=size
    return size
end

local function classic_font(parent,text,shadow,use_cyrillic)
    local menu=tweak_data.menu
    local font=shadow and menu.small_font or menu.small_font_noshadow
    font=font or (shadow and "fonts/font_small_shadow_mf" or "fonts/font_small_noshadow_mf")
    local size=menu.small_font_size or 14
    if use_cyrillic then
        -- Both alphabets now share the original 14px DIN atlas and
        -- original advances; do not run the vanilla-size workaround
        -- when the new Cyrillic resource is available.
        local custom=OriginalPackU2ChatFont and OriginalPackU2ChatFont.font(shadow)
        if custom then
            font=custom
        else
            local vanilla=menu.pd2_small_font or "fonts/font_small_mf"
            size=cyrillic_size(parent,font,vanilla,size,menu.pd2_small_font_size or 20)
            font=vanilla
        end
    end
    text:set_font(Idstring(font))
    text:set_font_size(size)
end

local native_input = HUDChat._create_input_panel
function HUDChat:_create_input_panel(...)
	local result = native_input(self, ...)
	local say = self._input_panel:child("say")
	local input_text = self._input_panel:child("input_text")
	self._u2_input_ru = false
	local say_ru = cyrillic(say:text())
	classic_font(self._input_panel,say,true,say_ru)
	classic_font(self._input_panel,input_text,false,false)
	local _, _, width = say:text_rect()
	say:set_size(width, self._input_panel:h())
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
	classic_font(self._input_panel,text,false,use_ru)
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
		classic_font(scroll,line,true,use_ru)
		-- Rebuild the glyphs from the original UTF-8 after the font changes.
		if use_ru then
			line:set_text(name .. ": " .. message)
			line:set_kern(line:kern())
		end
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
