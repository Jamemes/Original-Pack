local path=arg and arg[0] or ""
ModPath=path:match("^(.*[/\\])tests[/\\]") or "./"
local std=dofile
dofile=function(file)std(file)end -- actual BLT convention
local saved={crimenet_filter_difficulty=5,crimenet_filter_distance=2}
local writes={}
local user_class={
    get_setting=function(_,name)return saved[name] end,
    set_setting=function(_,name,value)saved[name]=value; writes[#writes+1]=name end
}
local user=setmetatable({},{__index=user_class})
managers={user=user,network={},menu={post_event=function()end}}
local function matchmaking()
    return {
        add_lobby_filter=function(self,key,value,cmp)
            self._lobby_filters[key]={key=key,value=value,comparision_type=cmp}
        end,
        get_lobby_filter=function(self,key)return self._lobby_filters[key].value end,
        set_lobby_filters=function(self,filters)self._lobby_filters=filters end,
        lobby_filters=function(self)return self._lobby_filters end,
        set_difficulty_filter=function(self,val)self._difficulty_filter=val end,
        difficulty_filter=function(self)return self._difficulty_filter end,
        load_user_filters=function(self)
            self:add_lobby_filter("difficulty",user:get_setting("crimenet_filter_difficulty"),"equal")
            self:add_lobby_filter("distance",user:get_setting("crimenet_filter_distance"),"equal")
        end,
        reset_filters=function(self)
            user:set_setting("crimenet_filter_difficulty",-1)
            user:set_setting("crimenet_filter_distance",1)
            self:load_user_filters()
        end,
        _load_globals=function(self)
            self._lobby_filters={difficulty={key="difficulty",value=5},distance={value=2}}
            self._difficulty_filter=5
        end,
        search_lobby=function(self)
            assert(self._difficulty_filter==0,"native callback filter still enabled")
            local sent={}
            for key,entry in pairs(self._lobby_filters) do
                if entry.value and entry.value~=-1 then sent[key]=entry.value end
            end
            return sent
        end,
        is_server_ok=function()return true end
    }
end
NetworkMatchMaking,NetworkMatchMakingSTEAM,NetworkMatchMakingEPIC=matchmaking(),matchmaking(),matchmaking()
local function row(rank)return {difficulty_id=rank,difficulty=({"easy","normal","hard","overkill","overkill_145"})[rank]}end
tweak_data={index_to_difficulty=function(_,rank)return row(rank).difficulty end}
CrimeNetManager={
    _setup=function(self)
        local v=user:get_setting("crimenet_filter_difficulty")
        self._presets=v>0 and {row(v),row(v)} or {row(2),row(5)}
    end,
    update_difficulty_filter=function(self)
        if user:get_setting("crimenet_filter_difficulty")>0 then error("saved filter leaked") end
        self:_setup()
    end
}
local native_callbacks=0
MenuCallbackHandler={choice_difficulty_filter=function()native_callbacks=native_callbacks+1;user:set_setting("crimenet_filter_difficulty",2)end}
MenuCrimeNetFiltersInitiator={
    modify_node=function(self,node)node:item("difficulty_filter"):set_value(5);return node end,
    update_node=function(self,node)node:item("difficulty_filter"):set_enabled(true)end
}
for _,name in ipairs({"crimenet","matchmaking","matchmakingsteam","matchmakingepic","menu"}) do dofile(ModPath.."hooks/difficulties/"..name..".lua") end
local policy=assert(OriginalPackUpdate2DifficultyPolicy)
local count=0
local function test(name,fn)fn();count=count+1;print("PASS "..name)end
test("all saved difficulties 2-8 ignored in local preset generation, backing data retained",function()
    for _,value in ipairs({-1,2,3,4,5,6,7,8}) do
        saved.crimenet_filter_difficulty=value
        local c=setmetatable({},{__index=CrimeNetManager})
        c:_setup();assert(c._presets[1].difficulty_id==2 and c._presets[2].difficulty_id==5)
        c:update_difficulty_filter();assert(c._presets[1].difficulty_id==2 and c._presets[2].difficulty_id==5)
        assert(user:get_setting("crimenet_filter_difficulty")==value)
    end
    assert(#writes==0 and rawget(user,"get_setting")==nil and rawget(user,"set_setting")==nil)
end)
test("base Steam and Epic independently ignore both native filters and preserve other settings",function()
    for _,class in ipairs({NetworkMatchMaking,NetworkMatchMakingSTEAM,NetworkMatchMakingEPIC}) do
        local m=setmetatable({_lobby_filters={},_difficulty_filter=5},{__index=class})
        managers.network.matchmake=m
        saved.crimenet_filter_difficulty=5;saved.crimenet_filter_distance=2
        m:load_user_filters()
        assert(m:get_lobby_filter("difficulty")==-1 and m:difficulty_filter()==0)
        assert(m:search_lobby().difficulty==nil and m:search_lobby().distance==2)
        assert(m:is_server_ok(false,nil,{numbers={0,2}}) and m:is_server_ok(false,nil,{numbers={0,5}}))
        assert(not m:is_server_ok(false,nil,{numbers={0,7}}))
        m:add_lobby_filter("difficulty",4,"equal");m:set_difficulty_filter(4)
        assert(m:search_lobby().difficulty==nil)
        m:_load_globals();assert(m:search_lobby().difficulty==nil)
        local incoming={difficulty={value=3},distance={value=4}}
        m:set_lobby_filters(incoming);assert(incoming.difficulty.value==3)
        assert(m:search_lobby().difficulty==nil and m:search_lobby().distance==4)
        m:reset_filters()
        assert(saved.crimenet_filter_difficulty==5 and saved.crimenet_filter_distance==1)
        for _,key in ipairs(writes)do assert(key~="crimenet_filter_difficulty")end
    end
end)
test("menu shows Any and is disabled, callback cannot overwrite vanilla filter",function()
    local item={set_value=function(self,v)self.v=v end,set_enabled=function(self,v)self.enabled=v end}
    local node={item=function(_,key)assert(key=="difficulty_filter");return item end}
    local cb=MenuCallbackHandler
    MenuCrimeNetFiltersInitiator:modify_node(node);assert(item.v==-1 and item.enabled==false)
    MenuCrimeNetFiltersInitiator:update_node(node);assert(item.enabled==false)
    cb:choice_difficulty_filter(item);assert(item.v==-1 and native_callbacks==0)
    assert(saved.crimenet_filter_difficulty==5)
end)
test("scoped reads and writes restore exact original methods after errors; normal vanilla reads still work",function()
    local g,s=user.get_setting,user.set_setting
    local ok=pcall(policy.with_unfiltered_user,function()
        assert(user:get_setting("crimenet_filter_difficulty")==-1)
        user:set_setting("crimenet_filter_difficulty",2)
        assert(policy.with_unfiltered_user(function()return user:get_setting("crimenet_filter_difficulty")end)==-1)
        error("test")
    end)
    assert(not ok and user.get_setting==g and user.set_setting==s and saved.crimenet_filter_difficulty==5)
    assert(user:get_setting("crimenet_filter_difficulty")==5)
    assert(rawget(user,"get_setting")==nil and rawget(user,"set_setting")==nil)
end)
print(count.." difficulty filter isolation suites passed")
