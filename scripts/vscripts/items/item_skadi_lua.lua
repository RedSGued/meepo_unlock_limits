item_skadi_lua = class({})

function item_skadi_lua:GetIntrinsicModifierName()
	return "modifier_item_skadi_lua"
end

modifier_item_skadi_lua = class({})

LinkLuaModifier("modifier_item_skadi_lua", "items/item_skadi_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_skadi_debuff_lua", "items/item_skadi_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_skadi_lua:IsHidden()
	return true
end

function modifier_item_skadi_lua:IsDebuff()
	return false
end

function modifier_item_skadi_lua:IsPurgable()
	return false
end

function modifier_item_skadi_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_skadi_lua:IsStunDebuff()
	return false
end

function modifier_item_skadi_lua:RemoveOnDeath()
	return false
end

function modifier_item_skadi_lua:DestroyOnExpire()
	return false
end

function modifier_item_skadi_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_skadi_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PROJECTILE_NAME 
	}
end

function modifier_item_skadi_lua:GetModifierProjectileName()
    return "particles/items2_fx/skadi_projectile.vpcf"
end

function modifier_item_skadi_lua:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_all_stats")
end

function modifier_item_skadi_lua:GetModifierBonusStats_Agility()
	return self:GetAbility():GetSpecialValueFor("bonus_all_stats")
end

function modifier_item_skadi_lua:GetModifierBonusStats_Intellect()
	return self:GetAbility():GetSpecialValueFor("bonus_all_stats")
end

function modifier_item_skadi_lua:GetModifierHealthBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_health")
end

function modifier_item_skadi_lua:GetModifierManaBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_mana")
end

function modifier_item_skadi_lua:CustomOnAttackLanded(data)
    if data.attacker == self:GetParent() then
        local mod
        local apply = true
        local mod_s = data.target:FindAllModifiersByName("modifier_item_skadi_debuff_lua")
        for _,v in pairs(mod_s) do
            if v:GetAbility() == self:GetAbility() then
                apply = false
                mod = v
                break
            end
        end
        if apply then
            data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_skadi_debuff_lua", {duration = self:GetAbility():GetSpecialValueFor("cold_duration")})
        else
            mod:SetDuration(self:GetAbility():GetSpecialValueFor("cold_duration"), true)
        end
    end
end

modifier_item_skadi_debuff_lua = class({})
--Classifications template
function modifier_item_skadi_debuff_lua:IsHidden()
	return false
end

function modifier_item_skadi_debuff_lua:IsDebuff()
	return true
end

function modifier_item_skadi_debuff_lua:IsPurgable()
	return true
end

function modifier_item_skadi_debuff_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_skadi_debuff_lua:IsStunDebuff()
	return false
end

function modifier_item_skadi_debuff_lua:RemoveOnDeath()
	return true
end

function modifier_item_skadi_debuff_lua:DestroyOnExpire()
	return true
end

function modifier_item_skadi_debuff_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_skadi_debuff_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,

		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_skadi_debuff_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("cold_slow_ranged")
end

function modifier_item_skadi_debuff_lua:GetModifierMoveSpeedBonus_Percentage()
	return self:GetAbility():GetSpecialValueFor("cold_attack_slow_ranged")
end

function modifier_item_skadi_debuff_lua:GetModifierHealAmplify_PercentageSource()
	return self:GetAbility():GetSpecialValueFor("heal_reduction") * -1
end

function modifier_item_skadi_debuff_lua:GetModifierHPRegenAmplify_Percentage()
	return self:GetAbility():GetSpecialValueFor("heal_reduction") * -1
end

function modifier_item_skadi_debuff_lua:GetModifierLifestealRegenAmplify_Percentage()
	return self:GetAbility():GetSpecialValueFor("heal_reduction") * -1
end

