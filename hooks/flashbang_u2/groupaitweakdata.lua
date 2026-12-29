-- U2 shared grenade cooldown and police flash lifetime.
Hooks:PostHook(GroupAITweakData, "init", "OriginalPack_U2_FlashbangTiming", function(self)
    self.smoke_and_flash_grenade_timeout = {10, 40}
    self.flash_grenade_lifetime = 7.5
    if self.flash_grenade then
        self.flash_grenade.range = 1000
        self.flash_grenade.timer = 0
    end
end)
