item_sange_lua = class({})

function item_sange_lua:GetIntrinsicModifierName()
    return "modifier_item_sange_lua"
end

modifier_item_sange_lua = class({})

LinkLuaModifier("modifier_item_sange_lua", "items/item_sange_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_sange_lua:IsHidden()
    return true
end

function modifier_item_sange_lua:IsDebuff()
    return false
end

function modifier_item_sange_lua:IsPurgable()
    return false
end

function modifier_item_sange_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_sange_lua:IsStunDebuff()
    return false
end

function modifier_item_sange_lua:RemoveOnDeath()
    return false
end

function modifier_item_sange_lua:DestroyOnExpire()
    return false
end

function modifier_item_sange_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_sange_lua:OnCreated()
	if not IsServer() then
		return
	end
	--add slow res due to unworking property
    self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_vindicators_axe", {})
end

function modifier_item_sange_lua:OnDestroy()
	if not IsServer() then
		return
	end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_item_sange_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS
    }
end

function modifier_item_sange_lua:GetModifierHPRegenAmplify_Percentage()
    return self:GetAbility():GetSpecialValueFor("hp_regen_amp")
end

function modifier_item_sange_lua:GetModifierBonusStats_Strength()
    return self:GetAbility():GetSpecialValueFor("bonus_strength")
end
