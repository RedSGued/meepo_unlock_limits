if treant_towers_lib ~= nil then return end

if treant_towers_lib == nil then
    _G.treant_towers_lib = class({})
end

NEW_TOWERS_NAME = 
{
    ["npc_dota_goodguys_tower1_top"] = "npc_dota_goodguys_tower1_top_treant",
    ["npc_dota_goodguys_tower1_mid"] = "npc_dota_goodguys_tower1_mid_treant",
    ["npc_dota_goodguys_tower1_bot"] = "npc_dota_goodguys_tower1_bot_treant",
    ["npc_dota_goodguys_tower2_top"] = "npc_dota_goodguys_tower2_top_treant",
    ["npc_dota_goodguys_tower2_mid"] = "npc_dota_goodguys_tower2_mid_treant",
    ["npc_dota_goodguys_tower2_bot"] = "npc_dota_goodguys_tower2_bot_treant",
    ["npc_dota_goodguys_tower3_top"] = "npc_dota_goodguys_tower3_top_treant",
    ["npc_dota_goodguys_tower3_mid"] = "npc_dota_goodguys_tower3_mid_treant",
    ["npc_dota_goodguys_tower3_bot"] = "npc_dota_goodguys_tower3_bot_treant",
    ["npc_dota_goodguys_tower4"] = "npc_dota_goodguys_tower4_treant",
}

TOWER_MAX_RADIUS_RANGE = 
{
    ["npc_dota_goodguys_tower1_top"] = 700,
    ["npc_dota_goodguys_tower1_mid"] = 700,
    ["npc_dota_goodguys_tower1_bot"] = 700,
    ["npc_dota_goodguys_tower2_top"] = 700,
    ["npc_dota_goodguys_tower2_mid"] = 700,
    ["npc_dota_goodguys_tower2_bot"] = 700,
    ["npc_dota_goodguys_tower3_top"] = 700,
    ["npc_dota_goodguys_tower3_mid"] = 700,
    ["npc_dota_goodguys_tower3_bot"] = 700,
    ["npc_dota_goodguys_tower4"] = 700,
}

TOWER_DAMAGE = 
{
    ["npc_dota_goodguys_tower1_top"] = 200,
    ["npc_dota_goodguys_tower1_mid"] = 200,
    ["npc_dota_goodguys_tower1_bot"] = 200,
    ["npc_dota_goodguys_tower2_top"] = 400,
    ["npc_dota_goodguys_tower2_mid"] = 400,
    ["npc_dota_goodguys_tower2_bot"] = 400,
    ["npc_dota_goodguys_tower3_top"] = 400,
    ["npc_dota_goodguys_tower3_mid"] = 400,
    ["npc_dota_goodguys_tower3_bot"] = 400,
    ["npc_dota_goodguys_tower4"] = 400,
}

TOWER_MOVESPEED =
{
    ["npc_dota_goodguys_tower1_top"] = 375,
    ["npc_dota_goodguys_tower1_mid"] = 375,
    ["npc_dota_goodguys_tower1_bot"] = 375,
    ["npc_dota_goodguys_tower2_top"] = 375,
    ["npc_dota_goodguys_tower2_mid"] = 375,
    ["npc_dota_goodguys_tower2_bot"] = 375,
    ["npc_dota_goodguys_tower3_top"] = 375,
    ["npc_dota_goodguys_tower3_mid"] = 375,
    ["npc_dota_goodguys_tower3_bot"] = 375,
    ["npc_dota_goodguys_tower4"] = 375,
}

TOWERS_PLAYERS =
{
    ["top"] = "npc_dota_hero_morphling", --  Аккаунт нейросетки 1
    ["mid"] = "npc_dota_hero_rubick", --  Аккаунт нейросетки 2 
    ["bot"] = "npc_dota_hero_sniper", -- Аккаунт нейросетки 3
}

TOWERS_DOTA_ID_PLAYERS = {}
HIDDEN_HEROES_NAME = {}
TARGETS_TOWERS_LIST = {}
FORT_ALIVE_BOSS = nil

TOWERS_LIST = 
{
    ["npc_dota_goodguys_tower1_top_treant"] = "npc_dota_goodguys_tower2_top_treant",
    ["npc_dota_goodguys_tower1_mid_treant"] = "npc_dota_goodguys_tower2_mid_treant",
    ["npc_dota_goodguys_tower1_bot_treant"] = "npc_dota_goodguys_tower2_bot_treant",
    ["npc_dota_goodguys_tower2_top_treant"] = "npc_dota_goodguys_tower3_top_treant",
    ["npc_dota_goodguys_tower2_mid_treant"] = "npc_dota_goodguys_tower3_mid_treant",
    ["npc_dota_goodguys_tower2_bot_treant"] = "npc_dota_goodguys_tower3_bot_treant",
    ["npc_dota_goodguys_tower3_mid_treant"] = "npc_dota_goodguys_tower4_treant",
}

-- Регистрация игрока
function treant_towers_lib:SetPlayerTowerGenerate(unit)
    -- if not IsInToolsMode() then
    --     if unit:GetTeamNumber() ~= DOTA_TEAM_CUSTOM_1 then return end
    -- end
    if unit and unit:IsRealHero() then
        local steam_id = PlayerResource:GetSteamAccountID( unit:GetPlayerOwnerID() )
        local line_position = nil
        for line, steamid in pairs(TOWERS_PLAYERS) do
            if tostring(steamid) == unit:GetUnitName() then
                line_position = line
            end
        end
        if line_position ~= nil then
            TOWERS_DOTA_ID_PLAYERS[line_position] = unit:GetPlayerOwnerID()
            table.insert(HIDDEN_HEROES_NAME, unit:GetUnitName())
            CustomNetTables:SetTableValue("hidden_heroes", "hidden_heroes", HIDDEN_HEROES_NAME)
            unit:AddNewModifier(unit, nil, "modifier_treant_tower_hero_disabled", {})
            unit:SetAbsOrigin(Vector(-99999, -99999, -99999))
            unit:SetDayTimeVisionRange(0)
            unit:SetNightTimeVisionRange(0)
            Timers:CreateTimer(1, function()
                GameRules:SetCustomGameTeamMaxPlayers(2, GameRules:GetCustomGameTeamMaxPlayers(2) + 1)
                PlayerResource:SetCustomTeamAssignment(unit:GetPlayerOwnerID(), 2)
                print(PlayerResource:GetTeam(unit:GetPlayerOwnerID()))
            end)
            for i=0, 9 do
                local item = unit:GetItemInSlot(i)
                if item then
                    item:Destroy()
                end
            end
            Timers:CreateTimer(0.1, function()
                unit:SpendGold(unit:GetGold(), 0)
                return 0.1
            end)
        end
    end
end

-- =================================
--          Настройки
-- =================================

treant_towers_lib.FAST_TEST_ACTIVATE_THRONE = false and IsInToolsMode() -- Активация трона со старта
treant_towers_lib.FAST_TEST_ACTIVATE_FILLERS = false and IsInToolsMode() -- Активация Пауков
treant_towers_lib.FAST_TEST_ACTIVATE_BARRACKS = false and IsInToolsMode() -- Активация бараков
treant_towers_lib.THE_BATTLE_BEGINS = false

-- ============================================
-- Живые башни
-- ============================================

-- Начальный спавн и активация башен
function treant_towers_lib:PreInitTower(tower)
    -- Установка кастомного тавера
    local new_tower = CreateUnitByName(NEW_TOWERS_NAME[tower:GetUnitName()], tower:GetAbsOrigin(), false, nil, nil, tower:GetTeamNumber())
    new_tower:SetOwner(meepo_stages.hero_find)
    new_tower:SetBaseDamageMax(TOWER_DAMAGE[tower:GetUnitName()])
    new_tower:SetBaseDamageMin(TOWER_DAMAGE[tower:GetUnitName()])
    new_tower:SetBaseMoveSpeed(TOWER_MOVESPEED[tower:GetUnitName()])
    new_tower:SetForwardVector(tower:GetForwardVector())
    new_tower:SetAbsOrigin(tower:GetAbsOrigin())
    new_tower.original_tower = tower
    
    -- Апгрейд абилок
    for i=0,6 do
        local ability = new_tower:GetAbilityByIndex(i)
        if ability then
            ability:SetLevel(1)
        end
    end

    -- Отключение тавера
    new_tower:AddNewModifier(new_tower, nil, "modifier_treant_tower_full_disabled", {})

    new_tower:AddNewModifier(new_tower, nil, "modifier_attack_true_strike_custom", {})

    -- Добавление в список таверов кастомных
    table.insert(TARGETS_TOWERS_LIST, new_tower)

    -- Стартовая активация таверов
    if NEW_TOWERS_NAME[tower:GetUnitName()] == "npc_dota_goodguys_tower1_top_treant" then
        self:ActivateFullTower(new_tower, TOWERS_DOTA_ID_PLAYERS["top"], true)
    end
    if NEW_TOWERS_NAME[tower:GetUnitName()] == "npc_dota_goodguys_tower1_mid_treant" then
        self:ActivateFullTower(new_tower, TOWERS_DOTA_ID_PLAYERS["mid"], true)
    end
    if NEW_TOWERS_NAME[tower:GetUnitName()] == "npc_dota_goodguys_tower1_bot_treant" then
        self:ActivateFullTower(new_tower, TOWERS_DOTA_ID_PLAYERS["bot"], true)
    end
end

-- Активация живой башни
function treant_towers_lib:ActivateFullTower(tower, id, is_start)
    local original_tower = tower.original_tower

    -- Скрытие тавера и добавление эффекта радиуса хождения
    local modifier_treant_tower_thinker = CreateModifierThinker(original_tower, nil, "modifier_treant_tower_thinker", {radius = TOWER_MAX_RADIUS_RANGE[original_tower:GetUnitName()]}, original_tower:GetAbsOrigin(), original_tower:GetTeamNumber(), false)
    local modifier_treant_tower_disabled = original_tower:AddNewModifier(original_tower, nil, "modifier_treant_tower_disabled", {})

    -- Удаление невидимости у живого тавера
    local modifier_treant_tower_full_disabled = tower:FindModifierByName("modifier_treant_tower_full_disabled")
    if modifier_treant_tower_full_disabled then
        modifier_treant_tower_full_disabled:Destroy()
    end

    -- Добавление управления тавером
    local modifier_treant_tower_custom_logic = tower:AddNewModifier(tower, nil, "modifier_treant_tower_custom_logic", {original_tower = original_tower:entindex(), radius = TOWER_MAX_RADIUS_RANGE[original_tower:GetUnitName()]})
    if modifier_treant_tower_custom_logic then
        modifier_treant_tower_custom_logic.original_thinker = modifier_treant_tower_thinker
        if id then
            modifier_treant_tower_custom_logic.is_control_id = id
        end
    end

    local npc_dota_building_tower_teleport = CreateUnitByName("npc_dota_building_tower_teleport", tower:GetAbsOrigin(), false, nil, nil, tower:GetTeamNumber())
    if npc_dota_building_tower_teleport then
        npc_dota_building_tower_teleport:AddNewModifier(npc_dota_building_tower_teleport, nil, "modifier_treant_tower_disabled", {})
        Timers:CreateTimer(FrameTime(), function()
            if tower and not tower:IsNull() then
                npc_dota_building_tower_teleport:SetAbsOrigin(tower:GetAbsOrigin())
                npc_dota_building_tower_teleport:RemoveNoDraw()
                return FrameTime()
            end
            npc_dota_building_tower_teleport:Destroy()
        end)
    end

    tower:AddNewModifier(tower, nil, "modifier_tower_animation_spawn", {duration = 2})
    tower:StartGesture(ACT_DOTA_SPAWN)

    if id then
        tower:SetControllableByPlayer(id, true)
    end

    if is_start and id then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(id), "meepo_boss_hint_player", { text = "hint_to_tower_player", duration = 15})
    end

    if not IsInToolsMode() and id then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(id), "event_set_camera_target", {x = tower:GetAbsOrigin().x, y = tower:GetAbsOrigin().y})
    end
end

-- Функция передачи управления на следующий тавер
function treant_towers_lib:SetControllNextTower(id, last_tower)
    local next_tower_name = TOWERS_LIST[last_tower]

    -- Если ломается любой т3 тавер то активируются пауки
    if string.find(last_tower, "tower3") then
        treant_towers_lib:ActivateFillers()
    end

    -- Передача управления и активация башни
    if next_tower_name == nil then return end

    if next_tower_name == "npc_dota_goodguys_tower2_mid_treant" then
        self:ActivateMiddleFiller()
    end

    for _, tower in pairs(TARGETS_TOWERS_LIST) do
        if tower and not tower:IsNull() and tower:IsAlive() and tower:GetUnitName() == next_tower_name then
            self:ActivateFullTower(tower, id, false)
            if id then
                CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(id), "meepo_boss_hint_player", { text = "hint_destroy_tower", duration = 10})
            end
        end
    end
end

-- ============================================
-- Бараки
-- ============================================

local barracs_name =
{
    ["npc_dota_goodguys_melee_rax_top"] = "npc_dota_goodguys_melee_rax_top_treant",
    ["npc_dota_goodguys_melee_rax_mid"] = "npc_dota_goodguys_melee_rax_mid_treant",
    ["npc_dota_goodguys_melee_rax_bot"] = "npc_dota_goodguys_melee_rax_bot_treant",
    ["npc_dota_goodguys_range_rax_top"] = "npc_dota_goodguys_range_rax_top_treant",
    ["npc_dota_goodguys_range_rax_mid"] = "npc_dota_goodguys_range_rax_mid_treant",
    ["npc_dota_goodguys_range_rax_bot"] = "npc_dota_goodguys_range_rax_bot_treant",
}

local barracks_active = 
{
    ["npc_dota_goodguys_tower3_top_treant"] =
    {
        "npc_dota_goodguys_melee_rax_top_treant",
        "npc_dota_goodguys_range_rax_top_treant",
    },
    ["npc_dota_goodguys_tower3_mid_treant"] =
    {
        "npc_dota_goodguys_melee_rax_mid_treant",
        "npc_dota_goodguys_range_rax_mid_treant",
    },
    ["npc_dota_goodguys_tower3_bot_treant"] =
    {
        "npc_dota_goodguys_melee_rax_bot_treant",
        "npc_dota_goodguys_range_rax_bot_treant",
    },
}

MELEE_BARACKS_LIST = {}
BARRACKS_LIST_IN_POSITION = 
{
    ["top"] = {},
    ["mid"] = {},
    ["bot"] = {},
}

BARRACKS_RESPAWN_POSITION =
{
    ["top"] = Vector(-6586.52, -3718.42, 0),
    ["mid"] = Vector(-4901.05, -4396.5, 0),
    ["bot"] = Vector(-4242.05, -6113.47, 0),
}

BARRACKS_GET_POSITION_NAME = 
{
    ["npc_dota_goodguys_melee_rax_top_treant"] = "top",
    ["npc_dota_goodguys_melee_rax_mid_treant"] = "mid",
    ["npc_dota_goodguys_melee_rax_bot_treant"] = "bot",
    ["npc_dota_goodguys_range_rax_top_treant"] = "top",
    ["npc_dota_goodguys_range_rax_mid_treant"] = "mid",
    ["npc_dota_goodguys_range_rax_bot_treant"] = "bot",
}

BARRACKS_RESPAWN_TIMERS = {}

function treant_towers_lib:PreCreateBarracksMelee(unit)
    local original_filler_name = unit:GetUnitName()
    local new_barrack_melee = CreateUnitByName(barracs_name[original_filler_name], unit:GetAbsOrigin(), false, nil, nil, unit:GetTeamNumber())
    new_barrack_melee:SetOwner(meepo_stages.hero_find)
    new_barrack_melee:SetAbsOrigin(unit:GetAbsOrigin())
    new_barrack_melee:SetForwardVector(unit:GetForwardVector())
    new_barrack_melee:AddNewModifier(new_barrack_melee, nil, "modifier_barrack_attack_animation", {})
    new_barrack_melee.original_barrack = unit
    new_barrack_melee.spawn_origin = unit:GetAbsOrigin()
    new_barrack_melee:SetNeverMoveToClearSpace(true)
    Timers:CreateTimer(FrameTime(), function()
        new_barrack_melee:SetForwardVector(unit:GetForwardVector())
        return FrameTime()
    end)

    -- Отключение барака
    new_barrack_melee:AddNewModifier(new_barrack_melee, nil, "modifier_treant_tower_full_disabled", {})

    -- Апгрейд абилок
    for i=0,6 do
        local ability = new_barrack_melee:GetAbilityByIndex(i)
        if ability then
            ability:SetLevel(1)
        end
    end

    -- Сохранение в список
    MELEE_BARACKS_LIST[unit:GetName()] = new_barrack_melee

    local get_position_line = BARRACKS_GET_POSITION_NAME[barracs_name[original_filler_name]]
    table.insert(BARRACKS_LIST_IN_POSITION[get_position_line], new_barrack_melee)

    if treant_towers_lib.FAST_TEST_ACTIVATE_BARRACKS then
        Timers:CreateTimer(3, function()
            self:ActivateBarracks("npc_dota_goodguys_tower3_top_treant")
            self:ActivateBarracks("npc_dota_goodguys_tower3_mid_treant")
            self:ActivateBarracks("npc_dota_goodguys_tower3_bot_treant")

            self:ActivateBarracks("npc_dota_goodguys_range_rax_top_treant")
            self:ActivateBarracks("npc_dota_goodguys_range_rax_mid_treant")
            self:ActivateBarracks("npc_dota_goodguys_range_rax_bot_treant")
        end)
    end
end

function treant_towers_lib:ActivateBarracks(tower_name)
    local barracks_name = barracks_active[tower_name]
    for _, melee_barrack in pairs(MELEE_BARACKS_LIST) do
        for __, name_barrack in pairs(barracks_name) do
            if melee_barrack:GetUnitName() == name_barrack then
                local original_barrack = melee_barrack.original_barrack

                -- Удаление барака оригинального
                local modifier_treant_tower_disabled = original_barrack:AddNewModifier(original_barrack, nil, "modifier_treant_tower_disabled", {})

                -- Удаление невидимости у барака
                local modifier_treant_tower_full_disabled = melee_barrack:FindModifierByName("modifier_treant_tower_full_disabled")
                if modifier_treant_tower_full_disabled then
                    modifier_treant_tower_full_disabled:Destroy()
                end

                -- Логика глифа и бессмертия
                local modifier_treant_filler_custom_logic = melee_barrack:AddNewModifier(melee_barrack, nil, "modifier_treant_filler_custom_logic", {original_tower = original_barrack:entindex()})

                -- Логика перерождения
                local modifier_barrack_custom_logic = melee_barrack:AddNewModifier(melee_barrack, nil, "modifier_barrack_custom_logic", {})
            end
        end
    end
end

function treant_towers_lib:RespawnBarracks(barrack, attacker)
    local get_position_line = BARRACKS_GET_POSITION_NAME[barrack:GetUnitName()]
    local get_respawn_position = BARRACKS_RESPAWN_POSITION[get_position_line]

    -- Накладываем бессмертие на этот тавер
    barrack:AddNewModifier(barrack, nil, "modifier_barrack_respawn_time", {})

    -- Respawn Treant
    local treant = CreateUnitByName("npc_dota_barrack_unit_melee", barrack:GetAbsOrigin(), true, nil, nil, DOTA_TEAM_GOODGUYS)
    treant:AddNewModifier(treant, nil, "modifier_treant_movement_logic", {target = attacker:entindex()})
    
    local respawn_time = 120
    treant:AddNewModifier(treant, nil, "modifier_kill", {duration = respawn_time})
    
    if BARRACKS_RESPAWN_TIMERS[get_position_line] ~= nil then return end

    local modifier_barrack_respawn_thinker = CreateModifierThinker(barrack, nil, "modifier_barrack_respawn_thinker", {duration = respawn_time}, get_respawn_position, barrack:GetTeamNumber(), false)

    BARRACKS_RESPAWN_TIMERS[get_position_line] = Timers:CreateTimer(respawn_time, function()
        for _, barrack_unit in pairs(BARRACKS_LIST_IN_POSITION[get_position_line]) do
            barrack_unit:SetHealth(barrack_unit:GetMaxHealth())
            barrack_unit:RemoveModifierByName("modifier_barrack_respawn_time")
        end
        BARRACKS_RESPAWN_TIMERS[get_position_line] = nil
    end)
end

-- ============================================
-- Filler Туалеты
-- ============================================
FILLER_MAX_RADIUS_RANGE = 300
FILLER_DAMAGE = 100
FILLER_MOVESPEED = 500
FILLERS_LIST = {}
FILLERS_FOR_PLAYERS =
{
    ["top"] = 
    {
        "good_filler_1",
        "good_filler_2",
        "good_filler_6",
    },
    ["mid"] = 
    {
        "good_filler_3",
        "good_filler_custom",
    },
    ["bot"] = 
    {
        "good_filler_7",
        "good_filler_4",
        "good_filler_5",
    },
}

-- Создание туалетов
function treant_towers_lib:PreInitFiller(filler)
    local new_filler = CreateUnitByName("npc_dota_goodguys_fillers_treant", filler:GetAbsOrigin(), false, nil, nil, filler:GetTeamNumber())
    new_filler:SetOwner(meepo_stages.hero_find)
    new_filler:SetBaseDamageMax(FILLER_DAMAGE)
    new_filler:SetBaseDamageMin(FILLER_DAMAGE)
    new_filler:SetBaseMoveSpeed(FILLER_MOVESPEED)
    new_filler:SetForwardVector(filler:GetForwardVector())
    new_filler:SetAbsOrigin(filler:GetAbsOrigin())
    new_filler.original_filler = filler
    new_filler.spawn_origin = filler:GetAbsOrigin()
    if filler:GetName() == "good_filler_custom" then
        new_filler.is_middle_game = true
        new_filler:SetBaseDamageMax(FILLER_DAMAGE / 2)
        new_filler:SetBaseDamageMin(FILLER_DAMAGE / 2)
        local new_health = new_filler:GetBaseMaxHealth() / 2
        new_filler:SetBaseMaxHealth(new_health)
        new_filler:SetMaxHealth(new_health)
        new_filler:SetHealth(new_health)
    end

    -- Апгрейд абилок
    for i=0,6 do
        local ability = new_filler:GetAbilityByIndex(i)
        if ability then
            ability:SetLevel(1)
        end
    end
    
    -- Отключение живого туалета
    new_filler:AddNewModifier(new_filler, nil, "modifier_treant_tower_full_disabled", {})
    
    new_filler:AddNewModifier(new_filler, nil, "modifier_attack_true_strike_custom", {})


    -- Сохранение в список
    FILLERS_LIST[filler:GetName()] = new_filler

    if treant_towers_lib.FAST_TEST_ACTIVATE_FILLERS then
        Timers:CreateTimer(3, function()
            self:ActivateFillers()
        end)
    end
end

function treant_towers_lib:ActivateMiddleFiller()
    for line, info in pairs(FILLERS_FOR_PLAYERS) do
        for _, filler_name in pairs(info) do
            local filler = FILLERS_LIST[filler_name]
            local player_id = TOWERS_DOTA_ID_PLAYERS[line]
            if filler and filler_name == "good_filler_custom" then
                local original_filler = filler.original_filler

                -- Удаление туалета оригинального
                local modifier_treant_tower_disabled = original_filler:AddNewModifier(original_filler, nil, "modifier_treant_tower_disabled", {})


                -- Удаление невидимости у живого туалета
                local modifier_treant_tower_full_disabled = filler:FindModifierByName("modifier_treant_tower_full_disabled")
                if modifier_treant_tower_full_disabled then
                    modifier_treant_tower_full_disabled:Destroy()
                end

                -- Выдача логики и контроля над туалетом
                local modifier_treant_filler_custom_logic = filler:AddNewModifier(filler, nil, "modifier_treant_filler_custom_logic", {original_tower = original_filler:entindex()})
                if player_id then
                    filler:SetControllableByPlayer(player_id, true)
                end
            end
        end
    end
end

-- Активация туалетов
function treant_towers_lib:ActivateFillers()
    if treant_towers_lib.activated_fillers then return end
    treant_towers_lib.activated_fillers = true

    for line, info in pairs(FILLERS_FOR_PLAYERS) do
        for _, filler_name in pairs(info) do
            local filler = FILLERS_LIST[filler_name]
            local player_id = TOWERS_DOTA_ID_PLAYERS[line]
            if player_id then
                CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(player_id), "meepo_boss_hint_player", { text = "hint_control_fillers", duration = 10})
            end
            if filler then
                local original_filler = filler.original_filler

                -- Удаление туалета оригинального
                local modifier_treant_tower_disabled = original_filler:AddNewModifier(original_filler, nil, "modifier_treant_tower_disabled", {})

                -- Удаление невидимости у живого туалета
                local modifier_treant_tower_full_disabled = filler:FindModifierByName("modifier_treant_tower_full_disabled")
                if modifier_treant_tower_full_disabled then
                    modifier_treant_tower_full_disabled:Destroy()
                end

                -- Выдача логики и контроля над туалетом
                local modifier_treant_filler_custom_logic = filler:AddNewModifier(filler, nil, "modifier_treant_filler_custom_logic", {original_tower = original_filler:entindex()})
                if player_id then
                    filler:SetControllableByPlayer(player_id, true)
                end
            end
        end
    end
end

function treant_towers_lib:PreCreateFort(unit)
    local hands = {}

    local fort = CreateUnitByName("npc_dota_goodguys_fort_treant", unit:GetAbsOrigin(), false, nil, nil, unit:GetTeamNumber())
    fort:SetAbsOrigin(unit:GetAbsOrigin())
    fort:SetForwardVector(unit:GetForwardVector())
    fort:AddNewModifier(fort, nil, "modifier_map_edge_boss_custom_logic", {original_tower = unit:entindex()})
    fort:AddNewModifier(fort, nil, "modifier_fort_treant_disabled", {})
    fort.original_fort = unit
    fort.spawn_origin = unit:GetAbsOrigin()
    FORT_ALIVE_BOSS = fort
    FORT_ALIVE_BOSS:SetAbsOrigin(fort:GetAbsOrigin())
    FORT_ALIVE_BOSS:SetNeverMoveToClearSpace(true)
    fort:SetOwner(meepo_stages.hero_find)

    Timers:CreateTimer(FrameTime(), function()
        if FORT_ALIVE_BOSS and not FORT_ALIVE_BOSS:IsNull() then
            local length = (FORT_ALIVE_BOSS:GetAbsOrigin() - FORT_ALIVE_BOSS.spawn_origin):Length2D()
            if length > 10 then
                FORT_ALIVE_BOSS:SetAbsOrigin(FORT_ALIVE_BOSS.spawn_origin)
            end
            FORT_ALIVE_BOSS:SetForwardVector(unit:GetForwardVector())
        end
        return FrameTime()
    end)

    local hand_r = CreateUnitByName("npc_dota_goodguys_treant_hand_r", unit:GetAbsOrigin(), false, nil, nil, unit:GetTeamNumber())
    local hand_r_pos = unit:GetAbsOrigin() + unit:GetRightVector() * 435
    hand_r_pos = hand_r_pos - unit:GetForwardVector() * 200
    hand_r:SetAbsOrigin(GetGroundPosition(hand_r_pos, nil))
    hand_r:SetForwardVector(unit:GetForwardVector() * -1)
    hand_r.original_forward = unit:GetForwardVector() * -1
    hand_r:AddNewModifier(hand_r, nil, "modifier_fort_treant_disabled", {})
    hand_r:AddNewModifier(hand_r, nil, "modifier_no_health_bar_hand", {})
    table.insert(hands, hand_r)
    hand_r:SetNeverMoveToClearSpace(true)
    hand_r:SetOwner(meepo_stages.hero_find)

    local hand_l = CreateUnitByName("npc_dota_goodguys_treant_hand_l", unit:GetAbsOrigin(), false, nil, nil, unit:GetTeamNumber())
    local hand_l_pos = unit:GetAbsOrigin() + unit:GetLeftVector() * 435
    hand_l_pos = hand_l_pos - unit:GetForwardVector() * 200
    hand_l:SetAbsOrigin(GetGroundPosition(hand_l_pos, nil))
    hand_l:SetForwardVector(unit:GetForwardVector() * -1)
    hand_l.original_forward = unit:GetForwardVector() * -1
    hand_l:AddNewModifier(hand_l, nil, "modifier_fort_treant_disabled", {})
    hand_l:AddNewModifier(hand_l, nil, "modifier_no_health_bar_hand", {})
    table.insert(hands, hand_l)
    hand_l:SetNeverMoveToClearSpace(true)
    hand_l:SetOwner(meepo_stages.hero_find)

    CreateModifierThinker(fort, nil, "modifier_barrack_damage_thinker", {}, fort:GetAbsOrigin(), DOTA_TEAM_GOODGUYS, false)

    -- Апгрейд абилок
    for i=0,6 do
        local ability_fort = fort:GetAbilityByIndex(i)
        if ability_fort then
            ability_fort:SetLevel(1)
        end
        local ability_handr = hand_r:GetAbilityByIndex(i)
        if ability_handr then
            ability_handr:SetLevel(1)
            if ability_handr:GetAbilityName() == "treant_hand_shake_enemy" or ability_handr:GetAbilityName() == "treant_hand_toss_enemy" then
                ability_handr:SetActivated(false)
            end
        end
        local ability_handl = hand_l:GetAbilityByIndex(i)
        if ability_handl then
            ability_handl:SetLevel(1)
            if ability_handl:GetAbilityName() == "treant_hand_shake_enemy" or ability_handl:GetAbilityName() == "treant_hand_toss_enemy" then
                ability_handl:SetActivated(false)
            end
        end
    end

    fort.hands_list = hands

    local modifier_fort_health_checker = unit:AddNewModifier(unit, nil, "modifier_fort_health_checker", {})
    if modifier_fort_health_checker then
        modifier_fort_health_checker.map_edge_boss = fort
        modifier_fort_health_checker.treant_hands = hands
    end

    if treant_towers_lib.FAST_TEST_ACTIVATE_THRONE then
        Timers:CreateTimer(5, function()
            self:StartActivatedBoss()
        end)
    end
end

function treant_towers_lib:StartActivatedBoss()
    local original_fort = FORT_ALIVE_BOSS.original_fort
    local hands_list = FORT_ALIVE_BOSS.hands_list
    FORT_ALIVE_BOSS:StartGesture(ACT_DOTA_CAST_TORNADO)
    --FORT_ALIVE_BOSS:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_filler_base_active", {})
    FORT_ALIVE_BOSS:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_invulnerable", {duration = 8})

    Timers:CreateTimer(FrameTime(), function()
        FORT_ALIVE_BOSS:RemoveModifierByName("modifier_fort_treant_disabled")
        Timers:CreateTimer(FrameTime(), function()
            original_fort:AddNoDraw()
            original_fort:AddNewModifier(original_fort, nil, "modifier_invulnerable", {})
        end)
    end)

    -- Выдача управления трона
    if TOWERS_DOTA_ID_PLAYERS["mid"] then
        FORT_ALIVE_BOSS:SetControllableByPlayer(TOWERS_DOTA_ID_PLAYERS["mid"], true)
    end
    
    -- Активация рук и выдача управления
    for _, hand in pairs(hands_list) do
        Timers:CreateTimer(6, function()
            if hand:GetUnitName() == "npc_dota_goodguys_treant_hand_l" then
                if TOWERS_DOTA_ID_PLAYERS["bot"] then
                    hand:SetControllableByPlayer(TOWERS_DOTA_ID_PLAYERS["bot"], true)
                end
                hand:RemoveModifierByName("modifier_fort_treant_disabled")
                hand:AddNewModifier(hand, nil, "modifier_fow_visible_custom", {})
                hand:StartGesture(ACT_DOTA_SPAWN)
                hand:StopSound("hand_die")
                hand:EmitSound("hand_up")
                hand.particle = ParticleManager:CreateParticle("particles/hand_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, hand)
            end
        end)
        Timers:CreateTimer(7, function()
            if hand:GetUnitName() == "npc_dota_goodguys_treant_hand_r" then
                if TOWERS_DOTA_ID_PLAYERS["top"] then
                    hand:SetControllableByPlayer(TOWERS_DOTA_ID_PLAYERS["top"], true)
                end
                hand:RemoveModifierByName("modifier_fort_treant_disabled")
                hand:AddNewModifier(hand, nil, "modifier_fow_visible_custom", {})
                hand:StartGesture(ACT_DOTA_SPAWN)
                hand:StopSound("hand_die")
                hand:EmitSound("hand_up")
                hand.particle = ParticleManager:CreateParticle("particles/hand_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, hand)
            end
        end)
    end

    -- Отталкивание героев
    local units = FindUnitsInRadius(FORT_ALIVE_BOSS:GetTeamNumber(), FORT_ALIVE_BOSS:GetAbsOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        local direction = unit:GetAbsOrigin() - FORT_ALIVE_BOSS:GetAbsOrigin()
        direction.z = 0
        local distance = direction:Length2D()
        direction = direction:Normalized()
        unit:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_generic_knockback_lua",
        {
            direction_x = direction.x,
            direction_y = direction.y,
            distance = 800,
            height = 200,
            duration = 1.5,
        })
        unit:AddNewModifier(unit, nil, "modifier_stunned", {duration = 8})
    end

    ScreenShake(FORT_ALIVE_BOSS:GetAbsOrigin(), 10000, 100, 8, 10000, 0, true)

    -- Заканчивается катц сцена
    Timers:CreateTimer(8, function()
        FORT_ALIVE_BOSS:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_fort_boss_aura_game", {})
    end)

    -- Уменьшение
    Timers:CreateTimer(4, function()
        FORT_ALIVE_BOSS:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_throne_size_model", {})
        --FORT_ALIVE_BOSS:EmitSound("Roshan.RevengeRoar")
    end)

    --FORT_ALIVE_BOSS:EmitSound("Radiant.ancient.Destruction")
    FORT_ALIVE_BOSS:EmitSound("boss_spawn")
    
    -- Запуск старта баталий
    treant_towers_lib:ResumeBattle()
end

function treant_towers_lib:DeactivateBattle()
    if not treant_towers_lib.FORT_IS_ALIVE then return end
    FORT_ALIVE_BOSS:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_fort_fast_regen", {})
    FORT_ALIVE_BOSS:RemoveModifierByName("modifier_fort_fight_anim_active")
    FORT_ALIVE_BOSS:FadeGesture(ACT_DOTA_IDLE)
    treant_towers_lib.FORT_IS_ALIVE = false
    GameRules:SetCreepSpawningEnabled(true)
    --------------------------------------------------------------------------------------------
    for i=0,24 do
        if PlayerResource:IsValidPlayerID(i) and PlayerResource:GetSteamAccountID(i) ~= 0 then
            local hero = PlayerResource:GetSelectedHeroEntity(i)
            if hero and hero:IsRealHero() and hero:GetTeamNumber() == DOTA_TEAM_BADGUYS then
                hero:SetRespawnsDisabled(false)
                hero:SetBuyBackDisabledByReapersScythe(false)
                Timers:CreateTimer(3, function()
                    hero:RespawnHero(false, false)
                end)
            end
        end
    end

    Timers:CreateTimer(3, function()
        if GameRules:IsDaytime() then
            GameRules:SetTimeOfDay(0.75)
        else
            GameRules:SetTimeOfDay(0.25)
        end
    end)

    if treant_towers_lib.DAMAGE_TIMER then
        Timers:RemoveTimer(treant_towers_lib.DAMAGE_TIMER)
    end

    print("Баттл окончен")

    Timers:CreateTimer(1, function()
        treant_towers_lib:UpdateParticlesBase(false)
        if treant_towers_lib.GROUND_PARTICLE then
            ParticleManager:DestroyParticle(treant_towers_lib.GROUND_PARTICLE, false)
            treant_towers_lib.GROUND_PARTICLE = nil
        end
    end)

    CustomGameEventManager:Send_ServerToTeam(DOTA_TEAM_BADGUYS, "meepo_boss_hint_player", { text = "hint_battle_defeat_boss", duration = 10})
end

function treant_towers_lib:ResumeBattle()
    if treant_towers_lib.FORT_IS_ALIVE then return end
    FORT_ALIVE_BOSS:RemoveModifierByName("modifier_fort_fast_regen")
    FORT_ALIVE_BOSS:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_fort_fight_anim_active", {})
    FORT_ALIVE_BOSS:FadeGesture(ACT_DOTA_IDLE)
    treant_towers_lib.FORT_IS_ALIVE = true
    GameRules:SetCreepSpawningEnabled(false)
    treant_towers_lib:RemoveCreeps()

    treant_towers_lib.DAMAGE_TIMER = Timers:CreateTimer(FrameTime(), function()
        if FORT_ALIVE_BOSS:HasModifier("modifier_fort_boss_aura_game") then
            local heroes = FindUnitsInRadius(FORT_ALIVE_BOSS:GetTeamNumber(), Vector(0,0,0), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
            for _, hero in pairs(heroes) do
                if hero and not hero:HasModifier("modifier_fort_boss_aura_game_debuff") then
                    local damage = (hero:GetMaxHealth() / 100 * 10) * FrameTime()
                    ApplyDamage({attacker = FORT_ALIVE_BOSS, victim = hero, damage = damage, damage_type = DAMAGE_TYPE_PURE, ability = FORT_ALIVE_BOSS:FindAbilityByName("map_edge_boss_passive_damage")})
                    hero:AddNewModifier(hero, nil, "modifier_visual_debuff_base", {})
                end
            end
        end
        return FrameTime()
    end)

    print("Баттл начался")

    treant_towers_lib:UpdateParticlesBase(true)


    treant_towers_lib.GROUND_PARTICLE = ParticleManager:CreateParticle("particles/treant_protector_boss/poision_zone/poision_zone.vpcf", PATTACH_WORLDORIGIN, nil)

    --------------------------------------------------------------------------------------------

    for i=0,24 do
        if PlayerResource:IsValidPlayerID(i) and PlayerResource:GetSteamAccountID(i) ~= 0 then
            local hero = PlayerResource:GetSelectedHeroEntity(i)
            if hero and hero:IsRealHero() and hero:GetTeamNumber() == DOTA_TEAM_BADGUYS then
                hero:SetRespawnsDisabled(true)
                hero:SetBuyBackDisabledByReapersScythe(true)
            end
        end
    end

    CustomGameEventManager:Send_ServerToTeam(DOTA_TEAM_BADGUYS, "meepo_boss_hint_player", { text = "hint_battle_begin_boss", duration = 10})
end

function treant_towers_lib:RemoveCreeps()
    local creep_list = 
    {
        ["npc_dota_creep_goodguys_ranged"] = true,
        ["npc_dota_creep_goodguys_ranged_upgraded"] = true,
        ["npc_dota_creep_goodguys_ranged_upgraded_mega"] = true,
        ["npc_dota_creep_goodguys_melee"] = true,
        ["npc_dota_creep_goodguys_flagbearer"] = true,
        ["npc_dota_creep_goodguys_melee_upgraded"] = true,
        ["npc_dota_creep_goodguys_flagbearer_upgraded"] = true,
        ["npc_dota_creep_goodguys_melee_upgraded_mega"] = true,
        ["npc_dota_creep_goodguys_flagbearer_upgraded_mega"] = true,
        ["npc_dota_goodguys_siege"] = true,
        ["npc_dota_goodguys_siege_upgraded"] = true,
        ["npc_dota_goodguys_siege_upgraded_mega"] = true,
        ["npc_dota_creep_badguys_ranged"] = true,
        ["npc_dota_creep_badguys_ranged_upgraded"] = true,
        ["npc_dota_creep_badguys_ranged_upgraded_mega"] = true,
        ["npc_dota_creep_badguys_melee"] = true,
        ["npc_dota_creep_badguys_flagbearer"] = true,
        ["npc_dota_creep_badguys_melee_upgraded"] = true,
        ["npc_dota_creep_badguys_flagbearer_upgraded"] = true,
        ["npc_dota_creep_badguys_melee_upgraded_mega"] = true,
        ["npc_dota_creep_badguys_flagbearer_upgraded_mega"] = true,
        ["npc_dota_badguys_siege"] = true,
        ["npc_dota_badguys_siege_upgraded"] = true,
        ["npc_dota_badguys_siege_upgraded_mega"] = true,
    }
	local nInclusiveTypeFlags = DOTA_UNIT_TARGET_FLAG_DEAD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD
	local units = FindUnitsInRadius( DOTA_TEAM_GOODGUYS, Vector(0,0,0), nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_ALL, nInclusiveTypeFlags, FIND_ANY_ORDER, false )
	for _,hUnit in pairs( units ) do
		if hUnit:IsCreep() and not hUnit:IsControllableByAnyPlayer() and creep_list[hUnit:GetUnitName()] then
            hUnit:AddNoDraw()
			hUnit:Destroy()
		end
	end
end

function treant_towers_lib:HandsWillBeDie()
    local full_die_all = true
    for _, hand in pairs(FORT_ALIVE_BOSS.hands_list) do
        if hand and hand:IsAlive() and not hand:HasModifier("modifier_fort_treant_hand_dead") then
            full_die_all = false
        end
    end
    if full_die_all then
        local boss_is_respawn = false
        local modifier_fort_treant_sleep_animation = FORT_ALIVE_BOSS:AddNewModifier(FORT_ALIVE_BOSS, nil, "modifier_fort_treant_sleep_animation", {duration = 10})
        Timers:CreateTimer(0.1, function()
            if FORT_ALIVE_BOSS == nil then return end
            if FORT_ALIVE_BOSS:IsNull() then return end
            if not FORT_ALIVE_BOSS:IsAlive() then return end
            if not boss_is_respawn then
                if modifier_fort_treant_sleep_animation == nil or modifier_fort_treant_sleep_animation:IsNull() then
                    boss_is_respawn = true
                    return 1
                end
                return 0.1
            end
            for _, hand in pairs(FORT_ALIVE_BOSS.hands_list) do
                if hand and hand:IsAlive() then
                    hand:SetHealth(hand:GetMaxHealth())
                    hand:RemoveModifierByName("modifier_fort_treant_hand_dead")
                end
            end
        end)
    end
end

POSITION_FOR_PARTICLES_BASE =
{
    {
        Vector(-6167.62, -2941.11, 0), Vector(-7028.25, -2941.11, 0)
    },
    {
        Vector(-3985.88, -4074.81, 0), Vector(-4569.56, -3494.64, 0)
    },
    {
        Vector(-3461.55, -6506.17, 0), Vector(-3461.55, -5674.01, 0)
    },
}

BASE_PARTICLES_LIST = {}

function treant_towers_lib:UpdateParticlesBase(turn)
    if turn then
        treant_towers_lib:CreateBaseParticleLine(1)
        treant_towers_lib:CreateBaseParticleLine(2)
        treant_towers_lib:CreateBaseParticleLine(3)
        local particle = ParticleManager:CreateParticle("particles/treant_protector_boss/thickets_of_vines/thickets_of_vines_main.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleShouldCheckFoW(particle, false)
        ParticleManager:SetParticleFoWProperties(particle, 0, 7, 3000)
        ParticleManager:SetParticleControl(particle, 0, Vector(-3456, -6080, 256))
        ParticleManager:SetParticleControl(particle, 1, Vector(-64, -384, 0))
        treant_towers_lib.PARTICLE_KYNOMI_CUSTOM = particle
    else
        for _, modifier in pairs(BASE_PARTICLES_LIST) do
            if modifier and not modifier:IsNull() then
                modifier:Destroy()
            end
        end
        BASE_PARTICLES_LIST = {}
        if treant_towers_lib.PARTICLE_KYNOMI_CUSTOM then
            ParticleManager:DestroyParticle(treant_towers_lib.PARTICLE_KYNOMI_CUSTOM, false)
            treant_towers_lib.PARTICLE_KYNOMI_CUSTOM = nil
        end
    end
end

function treant_towers_lib:CreateBaseParticleLine(num)
    local start_position = POSITION_FOR_PARTICLES_BASE[num][1]
    local end_position = POSITION_FOR_PARTICLES_BASE[num][2]
    local length = (end_position - start_position):Length2D()
    local direction = (end_position - start_position):Normalized()
    local thinker_count = length / 100
    for i=0, thinker_count do
        local position = start_position + direction * i * 100
        local thinker = CreateModifierThinker(FORT_ALIVE_BOSS, nil, "modifier_base_blocker_particle", {}, GetGroundPosition(position, nil), DOTA_TEAM_GOODGUYS, false)
        thinker:EmitSound("Hero_Treant.NaturesGrasp.Spawn")
        table.insert(BASE_PARTICLES_LIST, thinker)
    end
end

function treant_towers_lib:StartCooldownAllAbilities()
    local units = {}
    table.insert(units, FORT_ALIVE_BOSS)
    for _, hand in pairs(FORT_ALIVE_BOSS.hands_list) do
        table.insert(units, hand)
    end
    for _, unit in pairs(units) do
        for i=0, unit:GetAbilityCount()-1 do
            local ability = unit:GetAbilityByIndex(i)
            if ability then
                ability:StartCooldown(1)
            end
        end
    end
end