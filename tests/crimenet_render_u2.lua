-- End-to-end source-derived Crime.NET marker regression.
-- Executes the native 250.1 generator/update functions (source f5715bdb)
-- and the actual recreation add_preset_job/_create_job_gui methods.
-- Renderer/engine services are mocked; cash values really are opaque strings.
ModPath="./"
math.round=function(x)return math.floor(x+0.5)end
math.clamp=function(x,a,b)return math.min(math.max(x,a),b)end
math.lerp=function(a,b,f)return a+(b-a)*f end
math.pow=math.pow or function(a,b)return a^b end
math.mod=math.mod or math.fmod
math.rand=function(a,b)if b then return a end return 0.01 end
table.size=function(t)local n=0 for _ in pairs(t)do n=n+1 end return n end
table.contains=function(t,v)for _,x in pairs(t)do if x==v then return true end end return false end
math.randomseed(20)
-- Simulate the engine's opaque scalar digest, preserving exact numbers.
local digest_values, digest_count = {}, 0
Application = Application or {}
function Application:digest_value(value, encode)
 if encode then
  digest_count = digest_count + 1
  local token = "encoded:" .. digest_count
  digest_values[token] = value
  return token
 end
 return assert(digest_values[value], "invalid digest token: " .. tostring(value))
end
local function digest_copy(t)
 if type(t) == "number" then return Application:digest_value(t, true) end
 if type(t) ~= "table" then return t end
 local out = {}
 for k,v in pairs(t) do out[k] = digest_copy(v) end
 return setmetatable(out, getmetatable(t))
end
local function read_number(v)
 return type(v) == "string" and Application:digest_value(v, false) or v
end

Application.production_build=function()return true end
Application.time=function()return 0 end
local native_dofile=dofile
dofile=function(p) native_dofile(p) end
MoneyTweakData={init=function()end}
Hooks={PostHook=function(_,c,k,id,fn)local orig=c[k];c[k]=function(self,...)orig(self,...);fn(self,...)end end}
dofile("hooks/economy/moneytweakdata.lua")
local t={difficulty_multiplier={4,9,12,20,35,40,45},difficulty_multiplier_payout={1,2,5,10,11,13,14},bag_values={money=1500},small_loot={}}
MoneyTweakData.init(t)
MoneyManager={}
dofile("hooks/economy/moneymanager.lua")
local money=setmetatable({},{__index=MoneyManager})
local level,filter=0,-1
local diff={"easy","normal","hard","overkill","overkill_145","easy_wish","overkill_290","sm_wish"}
local jobs={early={jc=10,contact="bain",name_id="EARLY",threshold=0},pro={jc=20,contact="bain",name_id="PRO",threshold=10,professional=true},middle={jc=40,contact="bain",name_id="MIDDLE",threshold=30},late={jc=70,contact="bain",name_id="LATE",threshold=80}}
local narrative={jobs=jobs,contacts={bain={name_id="BAIN"}},STARS_CURVES={},JC_CHANCE=1}
for i=1,10 do narrative.STARS_CURVES[i]=1 end
function narrative:get_jobs_index()return {"early","pro","middle","late"}end
function narrative:job_data(id)return jobs[id]end
function narrative:is_job_locked(id)return level<jobs[id].threshold end
function narrative:get_jcs_from_stars(stars)return {0,10,20,30,40,50,60,70,80,90,100}end
function narrative:u2_display_job_chain(id)return {{level_id="day1"},{level_id="day2"}}end
local white={with_alpha=function(self)return self end}
Color={white=white,black=white}
tweak_data={money_manager=digest_copy(t),levels={},narrative=narrative,difficulties=diff,difficulty_name_ids={},difficulty_level_locks={0,0,0,0,0,0,0,0},menu={pd2_small_font="test",pd2_small_font_size=12},screen_colors={friend_color=white,regular_color=white,pro_color=white,risk=white},gui={crime_net={job_vars={total_active_jobs=10},debug_options={}}}}
for _,d in ipairs(diff)do tweak_data.difficulty_name_ids[d]=d end
function tweak_data:index_to_difficulty(i)return diff[i]end
function tweak_data:get_value(...)local v=self for _,k in ipairs({...})do v=v and v[k] end return read_number(v)end
Global={game_settings={}}
local seen=0
managers={money=money,experience={current_level=function()return level end,current_rank=function()return 0 end,level_to_stars=function()return math.max(1,math.ceil(level/10))end,cash_string=function(_,v)assert(type(v)=="number" and v>0);seen=seen+1;return "$"..v end},user={get_setting=function()return filter end,set_setting=function(_,_,v)filter=v end},job={check_ok_with_cooldown=function()return true end},dlc={is_dlc_unlocked=function()return true end},menu={post_event=function()end},localization={to_upper_text=function(_,id,macro)return macro and id..":"..macro.money or string.upper(id)end},custom_safehouse={tick_safehouse_spawn=function()end}}
-- The native manager methods below are exact relevant 250.1 source functions.
CrimeNetManager={}
local disabled_contacts={}
function CrimeNetManager:get_jobs_by_player_stars(span)
	local t = {}
	local pstars = managers.experience:level_to_stars() * 10

	span = span or 20

	for _, job_id in ipairs(tweak_data.narrative:get_jobs_index()) do
		local pass_all_tests = true

		pass_all_tests = pass_all_tests and not tweak_data.narrative:is_job_locked(job_id)

		if pass_all_tests then
			local job_data = tweak_data.narrative:job_data(job_id)
			local start_difficulty = job_data.professional and 1 or 0
			local num_difficulties = Global.SKIP_OVERKILL_290 and 5 or job_data.professional and 6 or 6

			for i = start_difficulty, num_difficulties do
				local job_jc = math.clamp(job_data.jc + i * 10, 0, 100)
				local difficulty_id = 2 + i
				local difficulty = tweak_data:index_to_difficulty(difficulty_id)

				if job_jc <= pstars + span and job_jc >= pstars - span then
					table.insert(t, {
						job_jc = job_jc,
						job_id = job_id,
						difficulty_id = difficulty_id,
						difficulty = difficulty,
						marker_dot_color = job_data.marker_dot_color or nil,
						color_lerp = job_data.color_lerp or nil
					})
				end
			end
		else
			print("SKIP DUE TO COOLDOWN OR THE JOB IS WRAPPED INSIDE AN OTHER JOB", job_id)
		end
	end

	return t
end

function CrimeNetManager:_get_jobs_by_jc()
	local t = {}
	local plvl = managers.experience:current_level()
	local prank = managers.experience:current_rank()

	for _, job_id in ipairs(tweak_data.narrative:get_jobs_index()) do
		local is_cooldown_ok = managers.job:check_ok_with_cooldown(job_id)
		local is_not_wrapped = not tweak_data.narrative.jobs[job_id].wrapped_to_job
		local dlc = tweak_data.narrative:job_data(job_id).dlc
		local is_not_dlc_or_got = not dlc or managers.dlc:is_dlc_unlocked(dlc)
		local is_not_variation_wrapper = tweak_data.narrative.jobs[job_id].job_wrapper or not tweak_data.narrative.jobs[job_id].variation_wrapper
		local pass_all_tests = is_cooldown_ok and is_not_wrapped and is_not_dlc_or_got and is_not_variation_wrapper

		pass_all_tests = pass_all_tests and not tweak_data.narrative:is_job_locked(job_id)

		if pass_all_tests then
			local job_data = tweak_data.narrative:job_data(job_id)
			local start_difficulty = job_data.professional and 1 or 0
			local num_difficulties = Global.SKIP_OVERKILL_290 and 5 or job_data.professional and 6 or 6

			for i = start_difficulty, num_difficulties do
				local job_jc = math.clamp(job_data.jc + i * 10, 0, 100)
				local difficulty_id = 2 + i
				local difficulty = tweak_data:index_to_difficulty(difficulty_id)
				local level_lock = tweak_data.difficulty_level_locks[difficulty_id] or 0
				local is_not_level_locked = prank >= 1 or level_lock <= plvl

				if is_not_level_locked then
					t[job_jc] = t[job_jc] or {}

					table.insert(t[job_jc], {
						job_id = job_id,
						difficulty_id = difficulty_id,
						difficulty = difficulty,
						marker_dot_color = job_data.marker_dot_color or nil,
						color_lerp = job_data.color_lerp or nil
					})
				end
			end
		else
			print("SKIP DUE TO COOLDOWN OR THE JOB IS WRAPPED INSIDE AN OTHER JOB", job_id)
		end
	end

	return t
end

function CrimeNetManager:_number_of_jobs(jcs, jobs_by_jc)
	local amount = 0

	for _, jc in ipairs(jcs) do
		if jobs_by_jc[jc] then
			amount = amount + #jobs_by_jc[jc]
		end
	end

	return amount
end

function CrimeNetManager:_setup()
	if self._presets then
		return
	end

	self._presets = {}

	local plvl = managers.experience:current_level()
	local player_stars = math.clamp(math.ceil((plvl + 1) / 10), 1, 10)
	local stars = player_stars
	local jc = math.lerp(0, 100, stars / 10)
	local prank = managers.experience:current_rank()
	local jcs = tweak_data.narrative:get_jcs_from_stars(stars, prank > 0)
	local no_jcs = #jcs
	local chance_curve = tweak_data.narrative.STARS_CURVES[player_stars]
	local start_chance = tweak_data.narrative.JC_CHANCE
	local jobs_by_jc = self:_get_jobs_by_jc()
	local no_picks = self:_number_of_jobs(jcs, jobs_by_jc)
	local j = 0
	local tests = 0

	while j < no_picks do
		for i = 1, no_jcs do
			local chance

			chance = no_jcs - 1 == 0 and 1 or math.lerp(start_chance, 1, math.pow((i - 1) / (no_jcs - 1), chance_curve))

			if not jobs_by_jc[jcs[i]] then
				-- Nothing
			elseif #jobs_by_jc[jcs[i]] == 0 then
				-- Nothing
			else
				local job_data

				if self._debug_mass_spawning then
					job_data = jobs_by_jc[jcs[i]][math.random(#jobs_by_jc[jcs[i]])]
				else
					job_data = table.remove(jobs_by_jc[jcs[i]], math.random(#jobs_by_jc[jcs[i]]))
				end

				local job_tweak = tweak_data.narrative:job_data(job_data.job_id)
				local chance_multiplier = job_tweak and job_tweak.spawn_chance_multiplier or 1

				job_data.chance = chance * chance_multiplier

				local difficulty_filter_index = managers.user:get_setting("crimenet_filter_difficulty")

				if difficulty_filter_index > 0 then
					job_data.difficulty = tweak_data:index_to_difficulty(difficulty_filter_index)
					job_data.difficulty_id = difficulty_filter_index
				end

				table.insert(self._presets, job_data)

				j = j + 1

				break
			end
		end

		tests = tests + 1

		if self._debug_mass_spawning then
			if tests >= tweak_data.gui.crime_net.debug_options.mass_spawn_limit then
				break
			end
		elseif no_picks <= tests then
			break
		end
	end

	local old_presets = self._presets

	self._presets = {}

	while #old_presets > 0 do
		table.insert(self._presets, table.remove(old_presets, math.random(#old_presets)))
	end
end

function CrimeNetManager:update_difficulty_filter()
	if self._presets then
		local difficulty_filter_index = managers.user:get_setting("crimenet_filter_difficulty")

		if difficulty_filter_index > 0 then
			local difficulty_name = tweak_data:index_to_difficulty(difficulty_filter_index)

			for _, job_data in ipairs(self._presets) do
				job_data.difficulty = difficulty_name
				job_data.difficulty_id = difficulty_filter_index
			end
		else
			self._presets = nil

			self:_setup()
		end
	end
end

function CrimeNetManager:activate_job()
	local presets = self._presets
	local i = math.random(#presets)

	while i ~= i - 1 do
		local chance = presets[i].chance
		local roll = math.rand(1)

		if roll <= chance then
			local contact = tweak_data.narrative.jobs[presets[i].job_id].contact

			if not self._active_jobs[i] and i ~= 0 and not table.contains(disabled_contacts, contact) then
				self._active_jobs[i] = {
					added = false,
					active_timer = self._active_job_time + math.random(5)
				}

				return
			end
		end

		i = 1 + math.mod(i, #presets)
	end
end

function CrimeNetManager:preset(id)
	local presets = self._presets

	return presets[id]
end

function CrimeNetManager:update(t, dt)
	if not self._active then
		return
	end

	if self._getting_hacked then
		managers.menu_component:update_crimenet_gui(t, dt)

		return
	end

	local presets = self._presets

	for id, job in pairs(self._active_jobs) do
		if not job.added then
			job.added = true

			managers.menu_component:add_crimenet_gui_preset_job(id)
		end

		managers.menu_component:update_crimenet_job(id, t, dt)

		if job.active_timer then
			job.active_timer = job.active_timer - dt

			managers.menu_component:feed_crimenet_job_timer(id, job.active_timer, self._active_job_time)

			if job.active_timer < 0 then
				managers.menu_component:remove_crimenet_gui_job(id)

				self._active_jobs[id] = nil
			end
		end
	end

	local max_active_jobs = math.min(self._MAX_ACTIVE_JOBS, #presets)

	if self._debug_mass_spawning then
		max_active_jobs = math.min(tweak_data.gui.crime_net.debug_options.mass_spawn_limit, #presets)
	end

	if max_active_jobs > table.size(self._active_jobs) and table.size(self._active_jobs) + table.size(self._active_server_jobs) < tweak_data.gui.crime_net.job_vars.total_active_jobs then
		self._next_job_timer = self._next_job_timer - dt

		if self._next_job_timer < 0 then
			self._next_job_timer = math.rand(self._NEW_JOB_MIN_TIME, self._NEW_JOB_MAX_TIME)

			self:activate_job()

			if self._debug_mass_spawning then
				self._next_job_timer = tweak_data.gui.crime_net.debug_options.mass_spawn_timer
			end
		end
	end

	for id, job in pairs(self._active_server_jobs) do
		job.alive_time = job.alive_time + dt

		managers.menu_component:update_crimenet_job(id, t, dt)
		managers.menu_component:feed_crimenet_server_timer(id, job.alive_time)
	end

	managers.menu_component:update_crimenet_gui(t, dt)

	if not self._skip_servers then
		if self._refresh_server_t < Application:time() then
			self._refresh_server_t = Application:time() + self._REFRESH_SERVERS_TIME

			self:find_online_games(Global.game_settings.search_friends_only)
		end
	elseif self._refresh_server_t < Application:time() then
		self._refresh_server_t = Application:time() + self._REFRESH_SERVERS_TIME
	end

	managers.custom_safehouse:tick_safehouse_spawn()
end

function CrimeNetManager:spawn_job(name, difficulty, time_limit)
	local presets = self._presets
	local count = #presets

	for i = 1, count do
		if presets[i].job_id == name then
			if difficulty then
				if presets[i].difficulty == difficulty then
					self._active_jobs[i] = {
						added = false,
						active_timer = time_limit and self._active_job_time + math.random(5) or nil
					}

					return true
				end
			else
				self._active_jobs[i] = {
					added = false,
					active_timer = time_limit and self._active_job_time + math.random(5) or nil
				}

				return true
			end
		end
	end

	return false
end
-- Minimal mock of render objects: actual marker creation and text callbacks execute.
local function widget(p)
 p=p or {}
 local w={_x=p.x or 0,_y=p.y or 0,_w=p.w or 100,_h=p.h or 20,_txt=p.text or "",_children={},_name=p.name}
 function w:panel(p)local c=widget(p);self._children[#self._children+1]=c;return c end
 w.bitmap=w.panel;w.text=w.panel
 -- text widgets use text() both for reading and creation, so overload by arg.
 function w:text(p)if p then return self:panel(p) end return self._txt end
 function w:children()return self._children end
 function w:child(name)for _,c in ipairs(self._children)do if c._name==name then return c end end end
 function w:text_rect()return 0,0,#self._txt*8,14 end
 function w:set_text(v)self._txt=v end
 function w:set_size(a,b)self._w=a;self._h=b end
 function w:set_position(a,b)self._x=a;self._y=b end
 function w:set_w(a)self._w=a end
 function w:set_h(a)self._h=a end
 function w:set_top(a)self._y=a end
 function w:set_left(a)self._x=a end
 function w:set_right(a)self._x=a-self._w end
 function w:set_center(a,b)self._x=a-self._w/2;self._y=b-self._h/2 end
 w.set_world_center=w.set_center
 function w:set_center_x(a)self._x=a-self._w/2 end
 function w:set_center_y(a)self._y=a-self._h/2 end
 function w:x()return self._x end
 function w:y()return self._y end
 function w:w()return self._w end
 function w:h()return self._h end
 function w:top()return self._y end
 function w:bottom()return self._y+self._h end
 function w:left()return self._x end
 function w:right()return self._x+self._w end
 function w:center_x()return self._x+self._w/2 end
 function w:center_y()return self._y+self._h/2 end
 function w:center()return self:center_x(),self:center_y() end
 w.world_center=w.center
 function w:set_color()end
 function w:set_texture_rect()end
 return w
end
CrimeNetGui={remove_job=function(self,id)self._jobs[id]=nil end,_get_job_location=function()return 100,100,{}end,update_job_gui=function()end}
local src=assert(io.open("lib/managers/crimenetmanager.lua","rb")):read("*a")
local a=assert(src:find("function CrimeNetGui:add_preset_job(",1,true))
local b=assert(src:find("function CrimeNetGui:remove_job(",a,true))
assert((loadstring or load)(src:sub(a,b-1)))()
dofile("hooks/difficulties/crimenet.lua")
-- The exact reported display path: a normal contract with no level penalty.
level=100
local single=setmetatable({_jobs={},_pan_panel=widget(),_num_layer_jobs=0,_zoom=1,_map_size_w=1000},{__index=CrimeNetGui})
local marker=single:_create_job_gui({job_id="early",difficulty_id=2,difficulty="normal"},"preset",100,100)
assert(marker.side_panel:child("info_name"):text():find("$",1,true))
local rendered=0
for _,lv in ipairs({0,10,30,80,100})do
 level=lv
 local unfiltered_signature
 for _,f in ipairs({-1,2,5,7})do
  filter=f
  math.randomseed(420+lv)
  local gui=setmetatable({_jobs={},_pan_panel=widget(),_num_layer_jobs=0,_zoom=1,_map_size_w=1000},{__index=CrimeNetGui})
  local c=setmetatable({_active_jobs={},_active_server_jobs={},_active=true,_skip_servers=true,_active_job_time=30,_MAX_ACTIVE_JOBS=6,_NEW_JOB_MIN_TIME=1,_NEW_JOB_MAX_TIME=2,_next_job_timer=-1,_refresh_server_t=10},{__index=CrimeNetManager})
  managers.crimenet=c
  managers.menu_component={add_crimenet_gui_preset_job=function(_,i)gui:add_preset_job(i)end,update_crimenet_job=function()end,feed_crimenet_job_timer=function()end,update_crimenet_gui=function()end,remove_crimenet_gui_job=function(_,i)gui:remove_job(i)end}
  c:_setup()
  assert(#c._presets>0,"no generated contracts at level "..lv)
  assert(filter==f,"vanilla difficulty filter was overwritten")
  local signature={}
  for _,r in ipairs(c._presets)do signature[#signature+1]=r.job_id..":"..r.difficulty_id end
  signature=table.concat(signature,";")
  if not unfiltered_signature then unfiltered_signature=signature else
   assert(signature==unfiltered_signature,"saved difficulty altered generated presets")
  end
  for _,row in ipairs(c._presets)do assert(row.difficulty_id>=2 and row.difficulty_id<=5 and not narrative:is_job_locked(row.job_id))end
  -- First update activates a job; second update routes to actual add_preset_job.
  c:update(0,0);c:update(0,0)
  assert(next(gui._jobs),"no rendered contract at level "..lv)
  for id,job in pairs(gui._jobs)do
   assert(job.difficulty_id>=2 and job.difficulty_id<=5)
   assert(job.side_panel:child("info_name"):text():find("$",1,true))
   rendered=rendered+1
  end
 end
end
assert(rendered>=20 and seen>=rendered)
print("PASS native Crime.NET generation and update -> actual marker layout and money rendering; "..rendered.." contracts across five levels and four filters")
