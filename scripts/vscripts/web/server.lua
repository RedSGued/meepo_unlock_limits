require("web/requests")

if web_server == nil then
    web_server = class({})
    web_server.players_list = {}
    web_server.players_rating = nil
    web_server.public_server_data_enabled = false
    web_server.url = 'https://data.strangerdev.ru'
end

function web_server:Init()
    CustomGameEventManager:RegisterListener("server_data_request", Dynamic_Wrap(web_server, "server_data_request"))
end

function web_server:server_data_request(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    web_server:SendPlayerData(player_id)
end

function web_server:SendPlayerData(player_id)
    local player = PlayerResource:GetPlayer(player_id)
    local player_data = web_server.players_list[player_id]
    if player == nil or player_data == nil then return end
    CustomGameEventManager:Send_ServerToPlayer(player, "server_data_update", {player_data = player_data})
end

function web_server:UpdatePublicPlayerRating(player_id)
    if not web_server.public_server_data_enabled then return end
    local player_data = web_server.players_list[player_id]
    if player_data == nil then return end
    CustomNetTables:SetTableValue("server_data", tostring(player_id), {player_place_rating = player_data.player_place_rating or 0})
end

function web_server:PublishPublicServerData()
    if not web_server.public_server_data_enabled then return end
    for id, _ in pairs(web_server.players_list) do
        web_server:UpdatePublicPlayerRating(id)
    end
end

function web_server:EnablePublicServerData()
    if web_server.public_server_data_enabled then return end
    web_server.public_server_data_enabled = true
    web_server:PublishPublicServerData()
end

function web_server:DisablePublicServerData()
    if not web_server.public_server_data_enabled then return end
    web_server.public_server_data_enabled = false

    for id, _ in pairs(web_server.players_list) do
        CustomNetTables:SetTableValue("server_data", tostring(id), {})
    end
end

function web_server:RegisterPlayer(PlayerID)
    if IsNoLimitWebServerAvailable() and not IsInToolsMode() then 
		if not PlayerResource:IsValidPlayerID(PlayerID) then return end
   		if tostring( PlayerResource:GetSteamAccountID( PlayerID ) ) == nil then return end
    	if PlayerResource:GetSteamAccountID( PlayerID ) == 0 then return end
    	if PlayerResource:GetSteamAccountID( PlayerID ) == "0" then return end
    end
    if web_server.players_list[PlayerID] then return end
    local playerinfo = web_server.players_list[PlayerID] or 
    {
        steamid = PlayerResource:GetSteamAccountID(PlayerID),
    	player_rating = 0,
        player_place_rating = 0,

        -- Stats
        tips_counter = 0,
        wins_counter = 0,
        games_count = 0,
        win_streak = 0,
        gold_per_minute = 0,
        exp_per_minute = 0,
        kills_counter = 0,
        death_counter = 0,
        assists_counter = 0,
        matches_list = {},
        best_heroes = {},

        -- Graphs
        last_matches_stast = {},

        -- Store
        items_data = {},
        high_five_item = 0,
        selected_pet_item = 0,
        attack_effect_item = 0,
        emblem_item = 0,
        fountain_effect_item = 0,
        player_coins = 0,
        activate_items = {},

        -- Subscribe
        sub_time = 0,
        coins_max = 0,
        coins_games = 0,

        -- Change In Games
        tip_for_game = 0,
        player_doubled = false,
    }
    if GameRules:IsCheatMode() then
        --playerinfo.sub_time = 10
    end
    if not IsNoLimitWebServerAvailable() then
        playerinfo.player_coins = 99999
        playerinfo.sub_time = 1
    end
    web_server.players_list[PlayerID] = playerinfo
    web_server:SendPlayerData(PlayerID)
    CustomNetTables:SetTableValue("tip_table", tostring(PlayerID), {enable = 1})
    if not IsNoLimitWebServerAvailable() then
        if MeepoBossMode and MeepoBossMode.UpdateHeroesForPlayer then
            MeepoBossMode:UpdateHeroesForPlayer(PlayerID)
        end
        return
    end
    RequestData(web_server.url .. '/dota_no_limit/get_player_data.php?steamid=' .. PlayerResource:GetSteamAccountID(PlayerID), function(data) web_server:RegisterPlayerWeb(PlayerID, data) end)
end

function web_server:GetPlayersCount()
    local count = 0
    for _, player_id in pairs(web_server.players_list) do
        count = count + 1
    end
    return count
end

function web_server:RegisterPlayerWeb(PlayerID, data)
    if not data then return end
    if web_server.players_list[PlayerID] then
        web_server.players_list[PlayerID].player_rating = tonumber(data.player_rating) or 0
        web_server.players_list[PlayerID].player_place_rating = tonumber(data.player_place_rating) or 0
        web_server.players_list[PlayerID].tips_counter = tonumber(data.tips_counter) or 0
        web_server.players_list[PlayerID].wins_counter = tonumber(data.wins_counter) or 0
        web_server.players_list[PlayerID].games_count = tonumber(data.games_count) or 0
        web_server.players_list[PlayerID].win_streak = tonumber(data.win_streak) or 0
        web_server.players_list[PlayerID].gold_per_minute = tonumber(data.gold_per_minute) or 0
        web_server.players_list[PlayerID].exp_per_minute = tonumber(data.exp_per_minute) or 0
        web_server.players_list[PlayerID].kills_counter = tonumber(data.kills_counter) or 0
        web_server.players_list[PlayerID].death_counter = tonumber(data.death_counter) or 0
        web_server.players_list[PlayerID].assists_counter = tonumber(data.assists_counter) or 0
        web_server.players_list[PlayerID].player_coins = tonumber(data.player_coins) or 0
        web_server.players_list[PlayerID].matches_list = data.matches_list or {}
        web_server.players_list[PlayerID].best_heroes = data.best_heroes or {}
        web_server.players_list[PlayerID].last_matches_stast = data.last_matches_stast or {}
        web_server.players_list[PlayerID].items_data = data.items_data or {}
        web_server.players_list[PlayerID].high_five_item = tonumber(data.high_five_item) or 0
        web_server.players_list[PlayerID].selected_pet_item = tonumber(data.selected_pet_item) or 0
        web_server.players_list[PlayerID].attack_effect_item = tonumber(data.attack_effect_item) or 0
        web_server.players_list[PlayerID].emblem_item = tonumber(data.emblem_item) or 0
        web_server.players_list[PlayerID].fountain_effect_item = tonumber(data.fountain_effect_item) or 0
        web_server.players_list[PlayerID].sub_time = tonumber(data.sub_time) or 0
        web_server.players_list[PlayerID].coins_max = tonumber(data.coins_max) or 0
        web_server.players_list[PlayerID].coins_games = tonumber(data.coins_games) or 0
    end
    if GameRules:IsCheatMode() then
        --web_server.players_list[PlayerID].sub_time = 10
        --web_server.players_list[PlayerID].player_coins = 99999
    end
    if not IsNoLimitWebServerAvailable() then
        web_server.players_list[PlayerID].player_coins = 99999
        web_server.players_list[PlayerID].sub_time = 1
    end
    web_server:SendPlayerData(PlayerID)
    web_server:UpdatePublicPlayerRating(PlayerID)
    MeepoBossMode:UpdateHeroesForPlayer(PlayerID)
    if data.banned == 1 or data.banned == true or data.banned == "1" then
        ban_lib:ApplyBan(PlayerID, data.ban_reason)
    end
end

function web_server:RegisterRatingPlayers()
    if not IsNoLimitWebServerAvailable() then return end
    local RegisterTableInfo = function(data)
        web_server.players_rating = data
        if web_server.players_rating then
            CustomNetTables:SetTableValue("server_data", "players_rating", data)
        end
    end
    RequestData(web_server.url .. '/dota_no_limit/get_leaderboard.php', RegisterTableInfo)
end

function web_server:EndGame(team_winner)
    if not IsNoLimitWebServerAvailable() then return end
    if not IsInToolsMode() then
        if GameRules:IsCheatMode() then return end -- Никаких читов
        if web_server:GetPlayersCount() < 5 then return end -- Нужно фулл 5 игроков
    end
    local post_data = {players = {}}
    local post_game = {players = {}, game_id = tostring(IsInToolsMode() and RandomInt( 1, 999999 ) or GameRules:Script_GetMatchID())}
    for id, player_info in pairs(web_server.players_list) do
        local player_table = 
        {
            steamid = player_info.steamid,
            rating = web_server:GetRatingPergame(team_winner, id, player_info),
            kills = PlayerResource:GetKills(id) or 0,
            deaths = PlayerResource:GetDeaths(id) or 0,
            assists = PlayerResource:GetAssists(id) or 0,
            gold_per_minute = PlayerResource:GetGoldPerMin(id) or 0,
            exp_per_minute = PlayerResource:GetXPPerMin(id) or 0,
            tip_for_game = player_info.tip_for_game or 0,
            high_five_item = player_info.high_five_item or 0,
            selected_pet_item = player_info.selected_pet_item or 0,
            attack_effect_item = player_info.attack_effect_item or 0,
            emblem_item = player_info.emblem_item or 0,
            fountain_effect_item = player_info.fountain_effect_item or 0,
        }
        local hero_original = PlayerResource:GetSelectedHeroEntity(id)
        if hero_original then
            local post_game_data =
            {
                steamid = player_info.steamid,
                hero_name = hero_original:GetUnitName(),
                rating = web_server:GetRatingPergame(team_winner, id, player_info),
                level = hero_original:GetLevel(),
                ability_upgrade = web_server:GetUpgradeAbilityName(hero_original),
                kda = math.min(((PlayerResource:GetKills(id) or 0) + (PlayerResource:GetAssists(id) or 0)) / (PlayerResource:GetTeamKills(hero_original:GetTeamNumber()) / 2), 1),
                gpm = math.min(((PlayerResource:GetXPPerMin(id) or 0) / 10000), 1),
                tower_damage = 0,
                support = math.min(((PlayerResource:GetHealing(id) or 0) / 100000), 1),
            }
            table.insert(post_game.players, post_game_data)
        end
        table.insert(post_data.players, player_table)
    end

    SendData(web_server.url .. '/dota_no_limit/send_data_game_new.php', post_game, nil)
    SendData(web_server.url .. '/dota_no_limit/send_data_new.php', post_data, nil)
end

function web_server:GetRatingPergame(team_winner, id, player_info)
    local player_team = PlayerResource:GetTeam(id)
    local rating_multiple = 1
    if web_server.players_list[id] and web_server.players_list[id].player_doubled then
        rating_multiple = 2
    end
    if player_team == team_winner then
        return 30 * rating_multiple
    else
        return -30 * rating_multiple
    end
end

function web_server:GetUpgradeAbilityName(hero_original)
    local upgrade_ability = hero_original:GetAbilityByIndex(0)
    for i=0, 8 do
        local ability = hero_original:GetAbilityByIndex(i)
        if ability and ability:GetLevel() > 0 then
            if ability:GetLevel() > upgrade_ability:GetLevel() and ability:GetMaxLevel() > 1 then
                upgrade_ability = ability
            end
        end
    end
    local ability_name = upgrade_ability:GetAbilityName()
    if upgrade_ability:bIsUpgraded() then
        ability_name = ability_name:gsub('_lua','')
        ability_name = ability_name:gsub('_30lvl','')
        ability_name = ability_name:gsub('_custom','')
        ability_name = ability_name.."_30lvl"
        return ability_name
    end
    return ability_name
end

function web_server:win_condition_predict(data)
    if data.PlayerID == nil then return end
    local player_id = data.PlayerID
    if web_server.players_list[player_id] == nil then return end
    if web_server.players_list[player_id].sub_time <= 0 then return end
    web_server.players_list[player_id].player_doubled = true
end

function web_server:OpenDoubleTokenPanel()
    Timers:CreateTimer(3, function()
        for i=0,24 do
            if PlayerResource:IsValidPlayerID(i) and web_server.players_list[i] then
                if web_server.players_list[i].sub_time > 0 then
                    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(i), "open_win_predict", {})
                end
            end
        end
    end)
end
