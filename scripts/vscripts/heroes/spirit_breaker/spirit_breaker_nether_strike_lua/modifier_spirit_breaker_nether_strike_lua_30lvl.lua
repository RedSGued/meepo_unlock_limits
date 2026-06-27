modifier_spirit_breaker_nether_strike_lua_30lvl = modifier_spirit_breaker_nether_strike_lua_30lvl or class({})
function modifier_spirit_breaker_nether_strike_lua_30lvl:IsPurgable() return false end
function modifier_spirit_breaker_nether_strike_lua_30lvl:IsPurgeException() return false end
function modifier_spirit_breaker_nether_strike_lua_30lvl:RemoveOnDeath() return true end
function modifier_spirit_breaker_nether_strike_lua_30lvl:IsHidden() return false end

function modifier_spirit_breaker_nether_strike_lua_30lvl:OnCreated(data)
    if not IsServer() then return end
    self.enemies = {}
end

function modifier_spirit_breaker_nether_strike_lua_30lvl:OnDestroy()
    if not IsServer() then return end
    local ability = self:GetAbility()
    ability:StartCooldown(ability:GetCooldown(ability:GetLevel()) * self:GetParent():GetCooldownReduction())
end