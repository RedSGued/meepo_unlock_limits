-- Автопобеда: если ВСЯ команда покинула игру (ABANDONED / DISCONNECTED дольше
-- LEAVER_THRESHOLD секунд непрерывно), победа засчитывается противоположной команде.
if auto_win == nil then
    auto_win = class({})
end

local LEAVER_THRESHOLD = 180   -- сколько секунд подряд игрок должен быть в "ливнувшем" состоянии, чтобы считаться покинувшим
local CHECK_INTERVAL   = 5     -- период проверки, сек

local function IsLeaverState(state)
    return state == DOTA_CONNECTION_STATE_DISCONNECTED
        or state == DOTA_CONNECTION_STATE_ABANDONED
end

function auto_win:Init()
    self.leaver_since = {}   -- [player_id] = игровое время, когда игрок стал "ливнувшим"
    self.triggered = false
    Timers:CreateTimer(CHECK_INTERVAL, function()
        self:Check()
        return CHECK_INTERVAL
    end)
end

-- true, если игрок непрерывно в ливнувшем состоянии дольше порога
function auto_win:IsCountedAsLeft(player_id, now)
    local since = self.leaver_since[player_id]
    return since ~= nil and (now - since) >= LEAVER_THRESHOLD
end

function auto_win:Check()
    if self.triggered then return end
    if MeepoBossMode.is_game_already_end then
        self.triggered = true
        return
    end
    if GameRules:State_Get() ~= DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then return end

    local now = GameRules:GetGameTime()

    -- Обновляем таймеры ливнувшего состояния и группируем реальных игроков по командам
    local teams = {}   -- [team] = { player_id, ... }
    for player_id, _ in pairs(web_server.players_list) do
        if PlayerResource:IsValidPlayerID(player_id) and not PlayerResource:IsFakeClient(player_id) then
            local state = PlayerResource:GetConnectionState(player_id)
            if IsLeaverState(state) then
                if self.leaver_since[player_id] == nil then
                    self.leaver_since[player_id] = now
                end
            else
                -- переподключился / снова в игре — сбрасываем отсчёт
                self.leaver_since[player_id] = nil
            end

            local team = PlayerResource:GetTeam(player_id)
            teams[team] = teams[team] or {}
            table.insert(teams[team], player_id)
        end
    end

    -- Ищем команду, где ВСЕ игроки засчитаны как покинувшие
    local fully_left_team = nil
    for team, ids in pairs(teams) do
        if #ids > 0 then
            local all_left = true
            for _, player_id in ipairs(ids) do
                if not self:IsCountedAsLeft(player_id, now) then
                    all_left = false
                    break
                end
            end
            if all_left then
                fully_left_team = team
                break
            end
        end
    end

    if fully_left_team == nil then return end

    -- Должна остаться хотя бы одна противоположная команда с непокинувшим игроком,
    -- иначе присуждать победу некому.
    local opponent_present = false
    for team, ids in pairs(teams) do
        if team ~= fully_left_team then
            for _, player_id in ipairs(ids) do
                if not self:IsCountedAsLeft(player_id, now) then
                    opponent_present = true
                    break
                end
            end
        end
        if opponent_present then break end
    end
    if not opponent_present then return end

    self.triggered = true
    print(string.format("[auto_win] team %d fully abandoned, awarding win to opponents", fully_left_team))
    MeepoBossMode:OnGameEnd(fully_left_team)
end
