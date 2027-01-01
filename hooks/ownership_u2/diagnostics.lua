-- Read-only diagnostics. Do not record peer names, accounts, or outfit strings.
local function reason_name(reason)
    for name,id in pairs(VoteManager and VoteManager.REASON or {}) do
        if id == reason then return tostring(name) end
    end
    return tostring(reason)
end
Hooks:PreHook(NetworkPeer, "mark_cheater", "OriginalPackU2ReportReason", function(_,reason)
    if log then log("[Original Pack U2] Anticheat reason="..reason_name(reason)) end
end)
Hooks:PreHook(NetworkPeer, "_verify_cheated_outfit", "OriginalPackU2ReportOutfit", function(_,cat,id,reason)
    if log then log("[Original Pack U2] Outfit "..reason_name(reason).." "..tostring(cat).." "..tostring(id)) end
end)
