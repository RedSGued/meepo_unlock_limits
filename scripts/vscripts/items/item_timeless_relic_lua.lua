item_timeless_relic_lua = class({})

function item_timeless_relic_lua:GetIntrinsicModifierName()
	return "modifier_item_timeless_relic_lua"
end

modifier_item_timeless_relic_lua = class({})

LinkLuaModifier("modifier_item_timeless_relic_lua", "items/item_timeless_relic_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_timeless_relic_lua:IsHidden()
	return true
end

function modifier_item_timeless_relic_lua:IsDebuff()
	return false
end

function modifier_item_timeless_relic_lua:IsPurgable()
	return false
end

function modifier_item_timeless_relic_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_timeless_relic_lua:IsStunDebuff()
	return false
end

function modifier_item_timeless_relic_lua:RemoveOnDeath()
	return false
end

function modifier_item_timeless_relic_lua:DestroyOnExpire()
	return false
end

function modifier_item_timeless_relic_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_CASTER 
	}
end

function modifier_item_timeless_relic_lua:GetModifierLifestealRegenAmplify_Percentage()
	return self:GetAbility():GetSpecialValueFor("spell_amp")
end

function modifier_item_timeless_relic_lua:GetModifierStatusResistanceCaster()
	return self:GetAbility():GetSpecialValueFor("debuff_amp")
end

