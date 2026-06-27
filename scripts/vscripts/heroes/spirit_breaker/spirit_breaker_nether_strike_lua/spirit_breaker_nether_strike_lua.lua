LinkLuaModifier("modifier_spirit_breaker_nether_strike_lua_30lvl", "heroes/spirit_breaker/spirit_breaker_nether_strike_lua/modifier_spirit_breaker_nether_strike_lua_30lvl", 0)

spirit_breaker_nether_strike_lua = spirit_breaker_nether_strike_lua or class({})

function spirit_breaker_nether_strike_lua:OnUpgrade()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("spirit_breaker_nether_strike")
    ability:SetLevel(self:GetLevel())
end

function spirit_breaker_nether_strike_lua:GetBehavior()
    local behavior = DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING + DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES
    if self:GetCaster():HasModifier("modifier_spirit_breaker_nether_strike_lua_30lvl") then
        behavior = behavior + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
    end
    return behavior
end

function spirit_breaker_nether_strike_lua:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("spirit_breaker_nether_strike")
    local mod = caster:FindModifierByName("modifier_spirit_breaker_nether_strike_lua_30lvl")
    local enemy = self:GetCursorTarget()
    local enemy_index = enemy:GetEntityIndex()
    if not mod then
        mod = caster:AddNewModifier(caster, self, "modifier_spirit_breaker_nether_strike_lua_30lvl", {duration = self:GetSpecialValueFor("recharge_duration")})
    end
    if not mod.enemies[enemy_index] then
        mod.enemies[enemy_index] = true
        ability:OnSpellStart()
    else
        CustomGameEventManager:Send_ServerToPlayer(caster:GetPlayerOwner(), "SendCustomError", {msg="spirit_breaker_nether_strike_lua_error"})
        self:RefundManaCost()
    end
    self:EndCooldown()
end