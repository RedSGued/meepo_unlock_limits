item_sange_and_yasha_lua = class({})

function item_sange_and_yasha_lua:GetIntrinsicModifierName()
    return "modifier_item_sange_and_yasha_lua"
end

modifier_item_sange_and_yasha_lua = class({})

LinkLuaModifier("modifier_item_sange_and_yasha_lua", "items/item_sange_and_yasha_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_sange_and_yasha_lua:IsHidden()
    return true
end

function modifier_item_sange_and_yasha_lua:IsDebuff()
    return false
end

function modifier_item_sange_and_yasha_lua:IsPurgable()
    return false
end

function modifier_item_sange_and_yasha_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_sange_and_yasha_lua:IsStunDebuff()
    return false
end

function modifier_item_sange_and_yasha_lua:RemoveOnDeath()
    return false
end

function modifier_item_sange_and_yasha_lua:DestroyOnExpire()
    return false
end

function modifier_item_sange_and_yasha_lua:OnCreated()
    self.parent = self:GetParent()
	self.resist = self:GetAbility():GetSpecialValueFor("status_resistance")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.movement_speed_percent_bonus = self:GetAbility():GetSpecialValueFor("movement_speed_percent_bonus")
	self.bonus_agility = self:GetAbility():GetSpecialValueFor("bonus_agility")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.hp_regen_amp = self:GetAbility():GetSpecialValueFor("hp_regen_amp")
    self.resist_multiplier = 1 - self.resist / 100
    if not IsServer() then
		return
	end
    self:StartIntervalThink(1)
	--add slow res due to unworking property
    self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_vindicators_axe", {})
end

function modifier_item_sange_and_yasha_lua:OnIntervalThink()
    if not IsServer() then
        return
    end
    if self.parent:GetCountItemsInInventoryAndBackpack(_, "item_sange_and_yasha_and_kaya_x2") > 0 then 
        self:SetStackCount(0) 
        return
    end
    local count = self.parent:GetCountItemsInInventoryAndBackpack(self:GetAbility())
    local now = self:GetStackCount()
    self:SetStackCount(count)
    if now ~= count then
        self:GetParent():CalculateStatBonus(true)
    end
end

function modifier_item_sange_and_yasha_lua:OnDestroy()
	if not IsServer() then
		return
	end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_item_sange_and_yasha_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING
    }
end

function modifier_item_sange_and_yasha_lua:GetModifierHPRegenAmplify_Percentage()
    return self.hp_regen_amp * self:GetStackCount()
end

function modifier_item_sange_and_yasha_lua:GetModifierBonusStats_Strength()
    return self.bonus_strength * self:GetStackCount()
end

function modifier_item_sange_and_yasha_lua:GetModifierBonusStats_Agility()
	return self.bonus_agility * self:GetStackCount()
end

function modifier_item_sange_and_yasha_lua:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed * self:GetStackCount()
end

function modifier_item_sange_and_yasha_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.movement_speed_percent_bonus * self:GetStackCount()
end

function modifier_item_sange_and_yasha_lua:GetModifierStatusResistanceStacking()
    local real_reduction = max(self.resist_multiplier ^ self:GetStackCount(), 0.25)
    return (1 - real_reduction) * 100
end
