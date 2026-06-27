LinkLuaModifier("modifier_storm_spirit_overload_lua_thinker", "heroes/storm_spirit/storm_spirit_overload_lua/modifier_storm_spirit_overload_lua_thinker", 0)

storm_spirit_overload_lua = storm_spirit_overload_lua or class({})

function storm_spirit_overload_lua:OnUpgrade()
    local level = self:GetLevel()
    self:GetCaster():FindAbilityByName("storm_spirit_overload"):SetLevel(level)
end

function storm_spirit_overload_lua:GetBehavior()
    return self:GetCaster():HasShard() and DOTA_ABILITY_BEHAVIOR_NO_TARGET or DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function storm_spirit_overload_lua:GetIntrinsicModifierName()
    return "modifier_storm_spirit_overload_lua_thinker"
end

function storm_spirit_overload_lua:OnSpellStart()
    local caster = self:GetCaster()
    caster:RemoveModifierByName("modifier_storm_spirit_overload")
    local ability = caster:FindAbilityByName("storm_spirit_overload")
    ability:OnSpellStart()
end