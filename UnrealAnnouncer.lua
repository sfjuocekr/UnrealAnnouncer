local UnrealAnnouncer = LibStub("AceAddon-3.0"):NewAddon(
    "UnrealAnnouncer",
    "AceConsole-3.0",
    "AceEvent-3.0"
)


local defaults = {
    profile = {
        playerKillStreak = true,
        creatureKillStreak = true,
    },
}


function UnrealAnnouncer:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New(
        "UnrealAnnouncerDB",
        defaults,
        true
    )

    self:InitializeUI()
    self:InitializeEvents()
end


local UNREAL_SOUND_PATH = "Interface/AddOns/UnrealAnnouncer/Sounds/%s"


local STREAK_SOUNDS = {
    { kills = 5,  sound = "killingspree.ogg" },
    { kills = 10, sound = "dominating.ogg" },
    { kills = 15, sound = "rampage.ogg" },
    { kills = 20, sound = "unstoppable.ogg" },
    { kills = 25, sound = "godlike.ogg" },
    { kills = 30, sound = "massacre.ogg" },
}


local STREAK_COMBO_SOUNDS = {
    { kills = 2, sound = "doublekill.ogg" },
    { kills = 3, sound = "multikill.ogg" },
    { kills = 4, sound = "megakill.ogg" },
    { kills = 5, sound = "ultrakill.ogg" },
    { kills = 6, sound = "monsterkill.ogg" },
}


local STREAK_RESET_BASE_SECONDS = 60
local STREAK_COMBO_BASE_SECONDS = 15
local STREAK_RESET_DECAY_SECONDS_PER_TIER = 5
local STREAK_COMBO_DECAY_SECONDS_PER_TIER = 1

local killStreak = 0
local killStreakTimer = nil
local killStreakLastSound = nil

local killCombo = 0
local killComboTimer = nil
local killComboLastSound = nil

local killSoundQueue = {}
local killSoundTicker = nil
local killSoundHandle = nil
local KILL_SOUND_CHECK_SECONDS = 0.1


local function GetTier(_count, _table)
    local tier
    local index = 0

    for i = 1, #_table do
        if _count >= _table[i].kills then
            tier = _table[i]
            index = i
        else
            break
        end
    end

    return index, tier
end


function UnrealAnnouncer:OnPlayerKill(event, attackerGUID, targetGUID)
    local unitType = strsplit("-", targetGUID)

    if unitType:lower() == "player" and not self.db.profile.playerKillStreak then
        return
    end

    if unitType:lower() == "creature" and not self.db.profile.creatureKillStreak then
        return
    end

    killStreak = killStreak + 1
    killCombo = killCombo + 1

    local tierIndex, tier = GetTier(killStreak, STREAK_SOUNDS)
    local comboIndex, combo = GetTier(killCombo, STREAK_COMBO_SOUNDS)

    if combo and combo.sound ~= killComboLastSound then
        killComboLastSound = combo.sound
        self:EnqueueKillSound(combo.sound)
    end

    if tier and tier.sound ~= killStreakLastSound then
        killStreakLastSound = tier.sound
        self:EnqueueKillSound(tier.sound)
    end

    local streakReset = math.max(
        1,
        STREAK_RESET_BASE_SECONDS - tierIndex * STREAK_RESET_DECAY_SECONDS_PER_TIER
    )

    local comboReset = math.max(
        1,
        STREAK_COMBO_BASE_SECONDS - comboIndex * STREAK_COMBO_DECAY_SECONDS_PER_TIER
    )

    if killStreakTimer then
        killStreakTimer:Cancel()
    end

    killStreakTimer = C_Timer.NewTimer(
        streakReset,
        self.ClearKillStreak
    )

    if killComboTimer then
        killComboTimer:Cancel()
    end

    killComboTimer = C_Timer.NewTimer(
        comboReset,
        self.ClearKillCombo
    )
end


function UnrealAnnouncer:EnqueueKillSound(_sound)
    if not _sound then
        return
    end

    table.insert(killSoundQueue, _sound)

    if not killSoundTicker then
        killSoundTicker = C_Timer.NewTicker(
            KILL_SOUND_CHECK_SECONDS,
            self.TickKillSoundQueue
        )
    end
end


function UnrealAnnouncer:TickKillSoundQueue()
    if #killSoundQueue == 0 then
        killSoundHandle = nil
        if killSoundTicker then
            killSoundTicker:Cancel()
            killSoundTicker = nil
        end
        return
    end

    local handle = killSoundHandle
    if handle and C_Sound.IsPlaying(handle) then
        return
    end

    local sound = table.remove(killSoundQueue, 1)
    local path = format(UNREAL_SOUND_PATH, sound)

    _, killSoundHandle = PlaySoundFile(path)
end


function UnrealAnnouncer:ClearKillStreak()
    killStreak = 0
    killStreakTimer = nil
    killStreakLastSound = nil
end


function UnrealAnnouncer:ClearKillCombo()
    killCombo = 0
    killComboTimer = nil
    killComboLastSound = nil
end
