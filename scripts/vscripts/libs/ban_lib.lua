-- Бан-система (игровая сторона).
-- Источник банов: основной бэкенд data.strangerdev.ru (web_server.url), эндпоинт
-- /dota_no_limit/check_ban.php?steamid=<id>. Запрос идёт штатным RequestData, который уже
-- защищён dedicated-ключом X-Dota-Key (как и весь остальной обмен данными). Ответ:
--   { "banned": 1, "reason": "..." }   или   { "banned": 0 }
-- Дополнительно honor-им флаг data.banned, если он придёт прямо из get_player_data.
--
-- ВАЖНО: принудительный сетевой дисконнект другого игрока в опубликованной кастомке
-- через Lua недоступен, поэтому "бан" = вечная нейтрализация героя (modifier_ban_permanent).
if ban_lib == nil then
    ban_lib = class({})
    ban_lib.banned_players = {}   -- [player_id] = true
end

function ban_lib:Init()
    ban_lib.banned_players = ban_lib.banned_players or {}
end

-- Проверка игрока на бан при заходе.
function ban_lib:CheckPlayer(player_id)
    if not PlayerResource:IsValidPlayerID(player_id) then return end
    if IsInToolsMode() then return end
    local steamid = PlayerResource:GetSteamAccountID(player_id)
    if steamid == nil or steamid == 0 or tostring(steamid) == "0" then return end

    RequestData(web_server.url .. '/dota_no_limit/check_ban.php?steamid=' .. tostring(steamid), function(data)
        if data and (data.banned == 1 or data.banned == true or data.banned == "1") then
            ban_lib:ApplyBan(player_id, data.ban_reason or data.reason)
        end
    end)
end

-- Применить бан к игроку (и из CheckPlayer, и из RegisterPlayerWeb при data.banned).
function ban_lib:ApplyBan(player_id, reason)
    if player_id == nil then return end
    ban_lib.banned_players[player_id] = true

    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    ban_lib:StunHero(hero)

    local player = PlayerResource:GetPlayer(player_id)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage",
            { message = reason or "#ban_message_default" })
    end
    print("[ban_lib] player " .. tostring(player_id) .. " banned. reason: " .. tostring(reason))
end

function ban_lib:IsBanned(player_id)
    return ban_lib.banned_players[player_id] == true
end

function ban_lib:StunHero(hero)
    if not hero or hero:IsNull() then return end
    if not hero:HasModifier("modifier_ban_permanent") then
        hero:AddNewModifier(hero, nil, "modifier_ban_permanent", {})
    end
end

-- Переустановка при спавне/ресавне героя (бан мог прийти до появления героя).
function ban_lib:OnHeroSpawned(hero)
    if not hero or hero:IsNull() then return end
    local owner = hero:GetPlayerOwnerID()
    if owner ~= nil and ban_lib.banned_players[owner] then
        ban_lib:StunHero(hero)
    end
end
