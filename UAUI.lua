UnrealAnnouncer = LibStub("AceAddon-3.0"):GetAddon("UnrealAnnouncer")


local options = {
    type = "group",
    name = "UnrealAnnouncer",
    args = {
        emotesConfig = {
            type = "group",
            name = "Announce kills for:",
            inline = true,
            order = 1,
            args = {
                playerKillStreak = {
                    type = "toggle",
                    name = "PvP",
                    desc = "Open world PvP announcements",
                    order = 1,

                    get = function()
                        return UnrealAnnouncer:IsPvPKillStreakEnabled()
                    end,

                    set = function(_, value)
                        UnrealAnnouncer:SetPvPKillStreak(value)
                    end,
                },
                creatureKillStreak = {
                    type = "toggle",
                    name = "PvE",
                    desc = "Open world PvE announcements",
                    order = 2,

                    get = function()
                        return UnrealAnnouncer:IsPvEKillStreakEnabled()
                    end,

                    set = function(_, value)
                        UnrealAnnouncer:SetPvEKillStreak(value)
                    end,
                },
            },
        },
    },
}


function UnrealAnnouncer:IsPvPKillStreakEnabled()
    return self.db.profile.playerKillStreak
end


function UnrealAnnouncer:SetPvPKillStreak(_value)
    self.db.profile.playerKillStreak = _value
end


function UnrealAnnouncer:IsPvEKillStreakEnabled()
    return self.db.profile.creatureKillStreak
end


function UnrealAnnouncer:SetPvEKillStreak(_value)
    self.db.profile.creatureKillStreak = _value
end


function UnrealAnnouncer:InitializeUI()
    local AceConfig = LibStub("AceConfig-3.0")
    local AceConfigDialog = LibStub("AceConfigDialog-3.0")

    AceConfig:RegisterOptionsTable(
        "UnrealAnnouncer",
        options
    )

    self.optionsFrame = AceConfigDialog:AddToBlizOptions(
        "UnrealAnnouncer",
        "UnrealAnnouncer"
    )
end
