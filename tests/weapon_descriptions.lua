-- Verify fallback descriptions for all original U2 weapon localization IDs.
local keys={"m4","glock_17","mp9","r870","glock_18c","amcar","m16","olympic","ak74","akm","akmsu","saiga","ak5","aug","g36","p90","m14","deagle","mp5","colt_1911","mac10","serbu","huntsman","b92fs","raging_bull","saw"}
local hooks={}
Hooks={Add=function(self,event,id,fn) hooks[#hooks+1]=fn end}
local lang="english"
Idstring=function(s) return {key=function() return s end} end
SystemInfo={language=function() return Idstring(lang) end}
assert(loadfile("hooks/visibility/localization.lua"))()
local count=0
local function run_language(language)
	lang=language
	local strings={}
	local native_key="bm_w_glock_17_desc"
	strings[native_key]="Native localized description"
	local locale={text=function(self,key) return strings[key] or "ERROR: "..key end, add_localized_strings=function(self,rows) for k,v in pairs(rows) do strings[k]=v end end}
	for _,h in ipairs(hooks) do h(locale) end
	for _,id in ipairs(keys) do
		local key="bm_w_"..id.."_desc"
		local text=locale:text(key)
		assert(#text>10 and not text:match("^ERROR:"),key)
		if key==native_key then assert(text=="Native localized description") end
		if language=="russian" and key~=native_key then assert(text:match("[\208-\209]"),key.." did not use Russian fallback") end
		count=count+1
	end
	assert(strings.bm_menu_concealment== (language=="russian" and "Заметность" or "Visibility"))
end
run_language("english");run_language("russian");run_language("unknown")
print(count.." localized weapon-description checks passed")
