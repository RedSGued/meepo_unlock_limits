LinkLuaModifier("modifier_shopkeeper_ability_shard", "heroes/shopkeeper/shopkeeper_ability_shard", LUA_MODIFIER_MOTION_NONE)

shopkeeper_ability_shard = class({})

function shopkeeper_ability_shard:GetIntrinsicModifierName()
    return "modifier_shopkeeper_ability_shard"
end

function shopkeeper_ability_shard:NewBuySession()
    self.buy_session_id = (self.buy_session_id or 0) + 1
    self.active_buy_session_id = self.buy_session_id

    return self.active_buy_session_id
end

function shopkeeper_ability_shard:HasActiveBuySession()
    return self.active_buy_session_id ~= nil
end

function shopkeeper_ability_shard:ConsumeBuySession()
    if not self:HasActiveBuySession() then
        return false
    end

    self.active_buy_session_id = nil

    return true
end

function shopkeeper_ability_shard:OnSpellStart()
    if not IsServer() then return end
    local buy_session_id = self:NewBuySession()

    Timers:CreateTimer(0.1, function()
        if not self or self:IsNull() then
            return
        end

        if self.active_buy_session_id ~= buy_session_id then
            return
        end

        self:EndCooldown()
    end)
    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "shopkeeper_shard_panel", {})
end

modifier_shopkeeper_ability_shard = class({})
function modifier_shopkeeper_ability_shard:IsHidden() return true end
function modifier_shopkeeper_ability_shard:IsPurgable() return false end
function modifier_shopkeeper_ability_shard:IsPurgeException() return false end
function modifier_shopkeeper_ability_shard:RemoveOnDeath() return false end