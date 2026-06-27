LinkLuaModifier( "modifier_spirit_breaker_charge_of_darkness_lua", "heroes/spirit_breaker/spirit_breaker_charge_of_darkness_lua/modifier_spirit_breaker_charge_of_darkness_lua", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier( "modifier_spirit_breaker_charge_of_darkness_lua_passive", "heroes/spirit_breaker/spirit_breaker_charge_of_darkness_lua/modifier_spirit_breaker_charge_of_darkness_lua_passive", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_spirit_breaker_greater_bash_lua_knockback", "heroes/spirit_breaker/spirit_breaker_charge_of_darkness_lua/modifier_spirit_breaker_greater_bash_lua_knockback", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier( "modifier_spirit_breaker_charge_of_darkness_lua_bonus", "heroes/spirit_breaker/spirit_breaker_charge_of_darkness_lua/modifier_spirit_breaker_charge_of_darkness_lua_bonus", LUA_MODIFIER_MOTION_BOTH )

spirit_breaker_charge_of_darkness_lua = class({})

function spirit_breaker_charge_of_darkness_lua:OnUpgrade()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("spirit_breaker_charge_of_darkness")
    ability:SetLevel(self:GetLevel())
end

function spirit_breaker_charge_of_darkness_lua:GetAbilityTextureName()
    return self:bIsUpgraded() and "spirit_breaker_charge_of_darkness_30lvl" or "spirit_breaker_charge_of_darkness"
end

function spirit_breaker_charge_of_darkness_lua:Precache( context )
	PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_spirit_breaker.vsndevts", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge_target.vpcf", context )
end

function spirit_breaker_charge_of_darkness_lua:GetCastPoint()
	return self.BaseClass.GetCastPoint( self )
end

function spirit_breaker_charge_of_darkness_lua:GetBehavior()
    -- if not self:bIsUpgraded() then
    --     return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_DONT_ALERT_TARGET + DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES + DOTA_ABILITY_BEHAVIOR_AUTOCAST
    -- end
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_DONT_ALERT_TARGET + DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES
end

function spirit_breaker_charge_of_darkness_lua:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	caster:AddNewModifier( caster, self, "modifier_spirit_breaker_charge_of_darkness_lua", {})
end