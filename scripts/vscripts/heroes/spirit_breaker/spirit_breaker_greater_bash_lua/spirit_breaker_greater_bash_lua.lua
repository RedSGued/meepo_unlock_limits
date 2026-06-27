LinkLuaModifier("modifier_spirit_breaker_greater_bash_lua_phantom", "heroes/spirit_breaker/spirit_breaker_greater_bash_lua/modifier_spirit_breaker_greater_bash_lua_phantom", 0)

spirit_breaker_greater_bash_lua = spirit_breaker_greater_bash_lua or class({})

function spirit_breaker_greater_bash_lua:OnAbilityUpgrade(hAbility)
    local ability_name = hAbility:GetAbilityName()
    local level = hAbility:GetLevel()
    local level_needed = hAbility:GetUpgradeLevel()
    local caster = self:GetCaster()
    if ability_name == "spirit_breaker_greater_bash" and level == level_needed then
        local ability = caster:FindAbilityByName("spirit_breaker_greater_bash_lua")
        ability:SetLevel(level)
        caster:SwapAbilities("spirit_breaker_greater_bash", "spirit_breaker_greater_bash_lua", false, true)
    end
    if ability_name == "spirit_breaker_bulldoze" and level == level_needed then
        local ability = caster:AddAbility("spirit_breaker_bulldoze_lua")
        ability:SetLevel(level)
        caster:SwapAbilities("spirit_breaker_bulldoze", "spirit_breaker_bulldoze_lua", false, true)
    end
    if ability_name == "spirit_breaker_nether_strike" and level == level_needed then
        local ability = caster:AddAbility("spirit_breaker_nether_strike_lua")
        ability:SetLevel(level)
        caster:SwapAbilities("spirit_breaker_nether_strike", "spirit_breaker_nether_strike_lua", false, true)
        ability:StartCooldown(hAbility:GetCooldownTimeRemaining())
    end
    if ability_name == "spirit_breaker_charge_of_darkness" and level == level_needed then
        local ability = caster:AddAbility("spirit_breaker_charge_of_darkness_lua")
        ability:SetLevel(level)
        caster:SwapAbilities("spirit_breaker_charge_of_darkness", "spirit_breaker_charge_of_darkness_lua", false, true)
        ability:StartCooldown(hAbility:GetCooldownTimeRemaining())
    end
end

function spirit_breaker_greater_bash_lua:OnUpgrade()
    local parent = self:GetCaster()
    local ability = parent:FindAbilityByName("spirit_breaker_greater_bash")
    if not ability then return end
    ability:SetLevel(self:GetLevel())
end

function spirit_breaker_greater_bash_lua:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb(self) then
        return
    end
    CreateModifierThinker(caster, self, "modifier_spirit_breaker_greater_bash_lua_phantom", {}, caster:GetAbsOrigin(), caster:GetTeamNumber(), false)
end