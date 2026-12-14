UnrealAnnouncer = LibStub("AceAddon-3.0"):GetAddon("UnrealAnnouncer")


local playerUID = UnitGUID("player")


function UnrealAnnouncer:PARTY_KILL(event, attackerGUID, targetGUID)
    if issecretvalue(attackerGUID) or issecretvalue(targetGUID) then
        return
    end

    if attackerGUID ~= playerUID then
        return
    end

    self:OnPlayerKill(event, attackerGUID, targetGUID)
end


function UnrealAnnouncer:PLAYER_DEAD(event, attackerGUID, targetGUID)
    self:ClearKillStreak()
end


function UnrealAnnouncer:PLAYER_LOGOUT()
    self:ClearKillStreak()
    self:ClearKillCombo()
end


function UnrealAnnouncer:InitializeEvents()
    self:RegisterEvent("PARTY_KILL")
    self:RegisterEvent("PLAYER_DEAD")
    self:RegisterEvent("PLAYER_LOGOUT")
end
