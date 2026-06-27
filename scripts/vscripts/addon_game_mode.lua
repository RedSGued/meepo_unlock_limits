if MeepoBossMode == nil then
	_G.MeepoBossMode = class({})
    MeepoBossMode.OnUnitSpawnCustomFunctions = {}
    MeepoBossMode.CustomHeroesCount = 206
    MeepoBossMode.dire_table = {}
    MeepoBossMode.radiant_table = {}
end

-- Encryption bootstrap
require("tools/aeslua/aeslua")
require("utils/encryption")

if IsServer() then
    require("libs/events_protect")
end

-- Configs
require("configs/abilities_info")
require("configs/constants")

-- Utils Libs
require("utils/class_extend")
require("utils/timers")
require("utils/vector_target")
require("utils/dummy_spawn")
require("utils/better_cooldown")
require("utils/ability_updater")

-- Libs
require("libs/events")
require("libs/panorama_events")
require("libs/filters")
require("libs/disconnect_lib")
require("libs/backpack_lib")
require("libs/orb_controller")
require("libs/greater_recipe")
require("libs/map_edge")
require("libs/custom_twin_gate")
require("libs/auto_win")
require("libs/ban_lib")

-- Server / Store
require("web/server")
require("web/store/store")

Precache = require "utils/precache"

function Activate()
	MeepoBossMode:InitGameMode()
    if GameRules:IsCheatMode() then
	    SendToServerConsole("dota_easybuy 1")
    end
end

function MeepoBossMode:InitGameMode()
    events_protect:Init()
	GameRules:GetGameModeEntity():SetUseDefaultDOTARuneSpawnLogic(true)
	GameRules:GetGameModeEntity():SetTowerBackdoorProtectionEnabled(true)
	GameRules:GetGameModeEntity():SetFreeCourierModeEnabled(true)
	GameRules:GetGameModeEntity():SetXPRuneSpawnInterval(420)
	GameRules:SetTimeOfDay(0.25)
    GameRules:SetEnableAlternateHeroGrids(false)
    GameRules:SetCustomGameSetupAutoLaunchDelay(10)
    GameRules:SetPostGameTime(10)
	GameRules:SetCustomGameTeamMaxPlayers(1, 3)
    GameRules:SetFilterMoreGold( true )
	GameRules:SetUseUniversalShopMode(true)
    GameRules:SetCustomGameBansPerTeam(5)
    GameRules:SetSafeToLeave(true)
    math.randomseed(math.floor(GetSystemTimeMS()))
    SendToServerConsole("dota_max_physical_items_purchase_limit 1000")
    GameRules:GetGameModeEntity():SetPlayerHeroAvailabilityFiltered(true)
    GameRules:GetGameModeEntity():SetCustomBuybackCooldownEnabled(true)
    GameRules:GetGameModeEntity():SetCanSellAnywhere(true)
    GameRules:GetGameModeEntity():SetForcedHUDSkin("reborn")
    GameRules:SetPostGameLayout( DOTA_POST_GAME_LAYOUT_SINGLE_COLUMN )
	GameRules:SetPostGameColumns( { DOTA_POST_GAME_COLUMN_LEVEL, DOTA_POST_GAME_COLUMN_KILLS, DOTA_POST_GAME_COLUMN_DEATHS, DOTA_POST_GAME_COLUMN_ASSISTS, DOTA_POST_GAME_COLUMN_NET_WORTH, DOTA_POST_GAME_COLUMN_LAST_HITS, DOTA_POST_GAME_COLUMN_DENIES, DOTA_POST_GAME_COLUMN_DAMAGE, DOTA_POST_GAME_COLUMN_HEALING})
    if not IsInToolsMode() then
        GameRules:GetGameModeEntity():SetCustomHeroMaxLevel( 5000 )
	    GameRules:GetGameModeEntity():SetCustomXPRequiredToReachNextLevel( XP_PER_LEVEL_TABLE )
	    GameRules:GetGameModeEntity():SetUseCustomHeroLevels( true )
    end
    if IsInToolsMode() then
        GameRules:GetGameModeEntity():SetPlayerHeroAvailabilityFiltered(false)
        GameRules:GetGameModeEntity():SetDraftingBanningTimeOverride(0)
		GameRules:SetStartingGold(99999)
		GameRules:SetCreepSpawningEnabled(false)
		GameRules:SetUseUniversalShopMode(true)
		GameRules:SetCustomGameSetupAutoLaunchDelay(0)
		GameRules:SetHeroSelectionTime(999)
        GameRules:GetGameModeEntity():SetDraftingHeroPickSelectTimeOverride(999)
		GameRules:SetCustomGameSetupTimeout(-1)
		GameRules:SetPreGameTime( 8 )
		GameRules:SetStrategyTime( 30 )
		GameRules:SetShowcaseTime( 0 )
	end

    MeepoBossMode:InitFilters()
    MeepoBossMode:InitGameEvents()
    MeepoBossMode:InitPanoramaListeners()
    MeepoBossMode:InitNetTables()
    MeepoBossMode:InitItemCleaner()

    DisconnectLib:RegListeners()
    web_server:Init()
    web_server:RegisterRatingPlayers()
    no_limit_store:InitStore()
    MeepoAbilityUpdater:Init()
    map_edge:Init()
    auto_win:Init()
    ban_lib:Init()
end

function MeepoBossMode:OnGameEnd(team, fort, attacker)
    if not IsInToolsMode() and self.is_game_already_end then return end
    self.is_game_already_end = true
    web_server:EndGame(team == DOTA_TEAM_GOODGUYS and DOTA_TEAM_BADGUYS or DOTA_TEAM_GOODGUYS)
    local time = 0
    Timers:CreateTimer(FrameTime(),function()
        if time >= 1 then
            return
        end
        time = time + FrameTime()
        Convars:SetFloat("host_timescale", EaseInCubic(1, 0.01, time / 1))
        return FrameTime()
    end)
    Timers:CreateTimer({
        useGameTime = false,
        endTime = 1.05,
        callback = function()
            Convars:SetFloat("host_timescale", 1)
            GameRules:MakeTeamLose(team)
        end
    })
end

function MeepoBossMode:InitTowers()
    local units = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Vector(0,0,0), nil, 99999, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
	for _, unit in pairs(units) do
        unit:SetBaseMagicalResistanceValue(0)
        if not string.find("filler", unit:GetUnitName()) then
            unit:AddNewModifier(unit, unit:GetEmptyAbilityHandler(), "modifier_tower_resist_all", {})
        end
    end
end

function MeepoBossMode:BlockHeroPick()
    for player_id=0, PlayerResource:GetPlayerCount() - 1 do
        for i=1, MeepoBossMode.CustomHeroesCount do
            local available = true
            if i >= 200 then
                available = false
                if PlayerResource:IsValidPlayerID(player_id) and web_server.players_list[player_id] then
                    if web_server.players_list[player_id].sub_time > 0 then
                        available = true
                    end
                end
            end
            if available then
                GameRules:AddHeroToPlayerAvailability(player_id, i )
            end
        end
    end
end

function MeepoBossMode:UpdateHeroesForPlayer(player_id)
    for i=1, MeepoBossMode.CustomHeroesCount do
        local available = true
        if i >= 200 then
            available = false
            if PlayerResource:IsValidPlayerID(player_id) and web_server.players_list[player_id] then
                if web_server.players_list[player_id].sub_time > 0 then
                    available = true
                end
            end
        end
        if available then
            GameRules:AddHeroToPlayerAvailability(player_id, i )
        end
    end
end

function MeepoBossMode:InitExperienceBonus()
    local bonus_thinker = CreateModifierThinker(nil, nil, "modifier_invulnerable", {}, Vector(0,0,0), DOTA_TEAM_NEUTRALS, false)
    bonus_thinker.dire_cooldown = 0
    bonus_thinker.radiant_cooldown = 0

    local sort_function = function(a, b)
        return a:GetLevel() > b:GetLevel()
    end

    local get_player_func = function(table)
        for i=#table, 1, -1 do
            if PlayerResource:GetConnectionState(table[i]:GetPlayerID()) ~= DOTA_CONNECTION_STATE_ABANDONED then
                return table[i]
            end
        end 
    end

    for i=0, PlayerResource:GetPlayerCount() - 1 do
        local hHero = PlayerResource:GetSelectedHeroEntity(i)
        if not hHero then goto continue end
        local team_number = hHero:GetTeamNumber()
        if (PlayerResource:GetConnectionState(i) == DOTA_CONNECTION_STATE_ABANDONED) then
            goto continue
        end
        if hHero and team_number == DOTA_TEAM_BADGUYS then
            table.insert( MeepoBossMode.dire_table, hHero )
        elseif hHero and team_number == DOTA_TEAM_GOODGUYS then
            table.insert( MeepoBossMode.radiant_table, hHero )
        end
        ::continue::
    end

    bonus_thinker:SetContextThink(DoUniqueString("ExpBonusThinker"), function(hEntity)
        if GameRules:GetDOTATime(false, false) / 60 < 15 then return 0.2 end
        
        hEntity.dire_cooldown = max(0, hEntity.dire_cooldown - 0.2)
        hEntity.radiant_cooldown = max(0, hEntity.radiant_cooldown - 0.2)

        local dire_table = MeepoBossMode.dire_table
        local radiant_table = MeepoBossMode.radiant_table

        table.sort( dire_table, sort_function )
        table.sort( radiant_table, sort_function )
        local dire_player = get_player_func(dire_table)
        local radiant_player = get_player_func(radiant_table)
        local dire_level = dire_player and dire_player:GetLevel() or nil
        local radiant_level = radiant_player and radiant_player:GetLevel() or nil
        
        if not hEntity.last_dire then
            hEntity.last_dire = dire_player
        end

        if not hEntity.last_radiant then
            hEntity.last_radiant = radiant_player
        end

        if hEntity.last_dire ~= dire_player then
            hEntity.dire_cooldown = 30
        end

        if hEntity.last_radiant ~= radiant_player then
            hEntity.radiant_cooldown = 30
        end

        hEntity.last_dire = dire_player
        hEntity.last_radiant = radiant_player

        for i=1, #dire_table - 1 do
            dire_table[i]:RemoveModifierByName("modifier_bonus_exp")
        end

        for i=1, #radiant_table - 1 do
            radiant_table[i]:RemoveModifierByName("modifier_bonus_exp")
        end

        if not dire_level or not radiant_level then
            if radiant_level then
                if hEntity.radiant_cooldown == 0 and radiant_player and not radiant_player:HasModifier("modifier_bonus_exp") then
                    radiant_player:AddNewModifier(radiant_player, radiant_player:GetEmptyAbilityHandler(), "modifier_bonus_exp", {})
                end
            end
            if dire_level then
                if hEntity.dire_cooldown == 0 and dire_player and not dire_player:HasModifier("modifier_bonus_exp") then
                    dire_player:AddNewModifier(dire_player, dire_player:GetEmptyAbilityHandler(), "modifier_bonus_exp", {})
                end
            end
            return 0.2
        end

        if (math.abs(dire_level - radiant_level) < 5) then
            if hEntity.dire_cooldown == 0 and dire_player and not dire_player:HasModifier("modifier_bonus_exp") then
                dire_player:AddNewModifier(dire_player, dire_player:GetEmptyAbilityHandler(), "modifier_bonus_exp", {})
            end
            if hEntity.radiant_cooldown == 0 and radiant_player and not radiant_player:HasModifier("modifier_bonus_exp") then
                radiant_player:AddNewModifier(radiant_player, radiant_player:GetEmptyAbilityHandler(), "modifier_bonus_exp", {})
            end
        else
            if dire_level < radiant_level then
                if hEntity.dire_cooldown == 0 and dire_player and not dire_player:HasModifier("modifier_bonus_exp") then
                    dire_player:AddNewModifier(dire_player, dire_player:GetEmptyAbilityHandler(), "modifier_bonus_exp", {})
                end
                radiant_player:RemoveModifierByName("modifier_bonus_exp")
            else
                if hEntity.radiant_cooldown == 0 and radiant_player and not radiant_player:HasModifier("modifier_bonus_exp") then
                    radiant_player:AddNewModifier(radiant_player, radiant_player:GetEmptyAbilityHandler(), "modifier_bonus_exp", {})
                end
                dire_player:RemoveModifierByName("modifier_bonus_exp")
            end
        end
        
        return 0.2
    end, 0.2)

    bonus_thinker:AddNewModifier(bonus_thinker, nil, "modifier_thinker", {})
end
