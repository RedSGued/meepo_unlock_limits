local oCustomGameEventManagerSend_ServerToPlayer = CustomGameEventManager.Send_ServerToPlayer
local oCustomGameEventManagerSend_ServerToAllClients = CustomGameEventManager.Send_ServerToAllClients
local oCustomGameEventManagerSend_ServerToTeam = CustomGameEventManager.Send_ServerToTeam

if events_protect == nil then
    events_protect = class({})
end

local function clone_event_payload(event)
    local payload = {}

    if type(event) ~= "table" then
        return payload
    end

    for k, v in pairs(event) do
        payload[k] = v
    end

    return payload
end

local function generate_server_key()
    local chunks = {}

    for i = 1, 4 do
        chunks[i] = string.format("%08x", RandomInt(0, 2147483647))
    end

    return table.concat(chunks)
end

function events_protect:Init()
    self.server_keys = self.server_keys or {}

    CustomGameEventManager:RegisterListener("events_protect_begin", function(_, event)
        self:BeginHandshake(event)
    end)
end

function events_protect:BeginHandshake(event)
    local player_id = event.PlayerID
    local client_key = event.client_key
    local player = PlayerResource:GetPlayer(player_id)

    if player == nil then
        return
    end
    
    local server_key = self.server_keys[player_id]
    if not server_key then
        server_key = generate_server_key()
        self.server_keys[player_id] = server_key
    end

    oCustomGameEventManagerSend_ServerToPlayer(
        CustomGameEventManager,
        player,
        "events_protect_confirm",
        {
            client_key = client_key,
            server_key = server_key,
        }
    )
end

function events_protect:TryGetServerKey(playerId)
    if self.server_keys == nil then
        return nil
    end

    return self.server_keys[playerId]
end

local function secure_Send_ServerToPlayer(self, player, eventName, event)
    if player == nil then
        return
    end

    local playerId = player:GetPlayerID()
    if playerId == nil or playerId < 0 then
        return
    end

    local payload_to_send = clone_event_payload(event)

    local key = events_protect:TryGetServerKey(playerId)
    if key ~= nil then
        payload_to_send.__key = key
    end

    return oCustomGameEventManagerSend_ServerToPlayer(self, player, eventName, payload_to_send)
end

CustomGameEventManager.Send_ServerToPlayer = function(self, player, eventName, event)
    return secure_Send_ServerToPlayer(self, player, eventName, event)
end

CustomGameEventManager.Send_ServerToAllClients = function(self, eventName, event)
    for playerId = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerId) then
            local player = PlayerResource:GetPlayer(playerId)
            if player ~= nil then
                secure_Send_ServerToPlayer(self, player, eventName, event)
            end
        end
    end

    -- allow spectators to see global events
    return oCustomGameEventManagerSend_ServerToAllClients(self, eventName, clone_event_payload(event))
end

CustomGameEventManager.Send_ServerToTeam = function(self, team, eventName, event)
    for playerId = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
        if PlayerResource:IsValidPlayerID(playerId) and PlayerResource:GetTeam(playerId) == team then
            local player = PlayerResource:GetPlayer(playerId)
            if player ~= nil then
                secure_Send_ServerToPlayer(self, player, eventName, event)
            end
        end
    end
end
