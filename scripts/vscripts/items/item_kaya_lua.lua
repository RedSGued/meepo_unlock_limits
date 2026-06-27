item_kaya_lua = class({})

function item_kaya_lua:GetIntrinsicModifierName()
	return "modifier_item_kaya_lua"
end

modifier_item_kaya_lua = class({})

LinkLuaModifier("modifier_item_kaya_lua", "items/item_kaya_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_kaya_lua:IsHidden()
	return true
end

function modifier_item_kaya_lua:IsDebuff()
	return false
end

function modifier_item_kaya_lua:IsPurgable()
	return false
end

function modifier_item_kaya_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_kaya_lua:IsStunDebuff()
	return false
end

function modifier_item_kaya_lua:RemoveOnDeath()
	return false
end

function modifier_item_kaya_lua:DestroyOnExpire()
	return false
end

function modifier_item_kaya_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_kaya_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_kaya_lua:GetModifierSpellAmplify_Percentage()
	return self:GetAbility():GetSpecialValueFor("spell_amp")
end

function modifier_item_kaya_lua:GetModifierBonusStats_Intellect()
	return self:GetAbility():GetSpecialValueFor("bonus_intellect")
end

function modifier_item_kaya_lua:GetModifierMPRegenAmplify_Percentage()
	return self:GetAbility():GetSpecialValueFor("mana_regen_multiplier")
end

function modifier_item_kaya_lua:GetModifierSpellLifestealRegenAmplify_Percentage()
	return self:GetAbility():GetSpecialValueFor("spell_lifesteal_amp")
end

