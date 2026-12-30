-- Do not hide ordinary achievement notifications or generic HUD messages.
if HUDManager then
    function HUDManager:challenge_popup() end
    function HUDManager:safe_house_challenge_popup() end
end
