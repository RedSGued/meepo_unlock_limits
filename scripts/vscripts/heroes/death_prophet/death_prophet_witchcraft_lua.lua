LinkLuaModifier( "modifier_death_prophet_witchcraft_lua", "heroes/death_prophet/death_prophet_witchcraft_lua.lua", LUA_MODIFIER_MOTION_NONE )

death_prophet_witchcraft_lua = class({})

function death_prophet_witchcraft_lua:GetIntrinsicModifierName()
	return "modifier_death_prophet_witchcraft_lua"
end

modifier_death_prophet_witchcraft_lua = class({})
function modifier_death_prophet_witchcraft_lua:IsHidden() return true end
function modifier_death_prophet_witchcraft_lua:IsDebuff() return false end
function modifier_death_prophet_witchcraft_lua:IsPurgable() return false end
function modifier_death_prophet_witchcraft_lua:IsPurgeException() return false end
function modifier_death_prophet_witchcraft_lua:IsStunDebuff() return false end
function modifier_death_prophet_witchcraft_lua:RemoveOnDeath() return false end
function modifier_death_prophet_witchcraft_lua:DestroyOnExpire() return false end

function modifier_death_prophet_witchcraft_lua:OnCreated()
	self.movement_speed_pct_base = self:GetAbility():GetSpecialValueFor("movement_speed_pct_base")
	self.movement_speed_pct_per_level = self:GetAbility():GetSpecialValueFor("movement_speed_pct_per_level")
	self.cooldown_reduction_pct_per_level = self:GetAbility():GetSpecialValueFor("cooldown_reduction_pct_per_level")
end

function modifier_death_prophet_witchcraft_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE ,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,

		MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
	}
end

function modifier_death_prophet_witchcraft_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.movement_speed_pct_base + (self.movement_speed_pct_per_level * (self:GetCaster():GetLevel() - 1))
end

function modifier_death_prophet_witchcraft_lua:GetModifierPercentageCooldown()
return math.min(self.cooldown_reduction_pct_per_level * self:GetCaster():GetLevel(), 99.99)
end

function modifier_death_prophet_witchcraft_lua:GetModifierOverrideAbilitySpecial(data)
	if data.ability and data.ability == self:GetAbility() then
		if data.ability_special_value == "movement_speed_tooltip" then
			return 1
		end
		if data.ability_special_value == "cooldown_reduction_tooltip" then
			return 1
		end
	end
	return 0
end

function modifier_death_prophet_witchcraft_lua:GetModifierOverrideAbilitySpecialValue(data)
	if data.ability and data.ability == self:GetAbility() then
		if data.ability_special_value == "movement_speed_tooltip" then
            return self.movement_speed_pct_base + (self.movement_speed_pct_per_level * (self:GetCaster():GetLevel() - 1))
		end
		if data.ability_special_value == "cooldown_reduction_tooltip" then
            return math.min(self.cooldown_reduction_pct_per_level * self:GetCaster():GetLevel(), 99.99)
		end
	end
	return 0
end
