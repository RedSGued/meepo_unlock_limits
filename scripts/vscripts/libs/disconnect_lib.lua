if DisconnectLib == nil then
    DisconnectLib = class({})
end

function DisconnectLib:RegListeners()
    ListenToGameEvent( "player_disconnect", Dynamic_Wrap( self, 'OnDisconnect' ), self )
end

function DisconnectLib:OnDisconnect(params)
    local player_id = params.PlayerID
    local hero_player = PlayerResource:GetSelectedHeroEntity(player_id)
    if (math.floor(GameRules:GetDOTATime(false, false)) / 60) >= 10 then return end
    local leave_timer_player = 120
    Timers:CreateTimer(0, function()
        if PlayerResource:GetConnectionState(player_id) ~= nil and PlayerResource:GetConnectionState(player_id) == DOTA_CONNECTION_STATE_CONNECTED then
            return
        end
        if leave_timer_player <= 0 or PlayerResource:GetConnectionState(player_id) == nil then
            return 
        end
        if PlayerResource:GetConnectionState(player_id) ~= nil and (PlayerResource:GetConnectionState(player_id) == DOTA_CONNECTION_STATE_NOT_YET_CONNECTED or PlayerResource:GetConnectionState(player_id) == DOTA_CONNECTION_STATE_ABANDONED or PlayerResource:GetConnectionState(player_id) == DOTA_CONNECTION_STATE_UNKNOWN ) then
            return
        end
        leave_timer_player = leave_timer_player - 1
        return 1
    end)
end