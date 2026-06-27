item_sange_and_yasha_and_kaya_x2 = class({})

function item_sange_and_yasha_and_kaya_x2:GetIntrinsicModifierName()
    return "modifier_item_sange_and_yasha_and_kaya_x2"
end

function item_sange_and_yasha_and_kaya_x2:OnSpellStart()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_sange_and_yasha_and_kaya_x2_active", {duration = self:GetSpecialValueFor("active_duration")})
end

function item_sange_and_yasha_and_kaya_x2:IsRefreshable()
	return false
end

function item_sange_and_yasha_and_kaya_x2:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_sange_and_yasha_and_kaya_x2 = class({})

LinkLuaModifier("modifier_item_sange_and_yasha_and_kaya_x2", "items/item_sange_and_yasha_and_kaya_x2.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_sange_and_yasha_and_kaya_x2_active", "items/item_sange_and_yasha_and_kaya_x2.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_sange_and_yasha_and_kaya_x2:IsHidden()
    return true
end

function modifier_item_sange_and_yasha_and_kaya_x2:IsDebuff()
    return false
end

function modifier_item_sange_and_yasha_and_kaya_x2:IsPurgable()
    return false
end

function modifier_item_sange_and_yasha_and_kaya_x2:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_sange_and_yasha_and_kaya_x2:IsStunDebuff()
    return false
end

function modifier_item_sange_and_yasha_and_kaya_x2:RemoveOnDeath()
    return false
end

function modifier_item_sange_and_yasha_and_kaya_x2:DestroyOnExpire()
    return false
end

function modifier_item_sange_and_yasha_and_kaya_x2:OnCreated()
	self.resist = self:GetAbility():GetSpecialValueFor("status_resistance")
	self.hp_regen_amp = self:GetAbility():GetSpecialValueFor("hp_regen_amp")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bonus_agility = self:GetAbility():GetSpecialValueFor("bonus_agility")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.movement_speed_percent_bonus = self:GetAbility():GetSpecialValueFor("movement_speed_percent_bonus")

	self.bonus_intellect = self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.spell_amp = self:GetAbility():GetSpecialValueFor("spell_amp")
	self.mana_regen_multiplier = self:GetAbility():GetSpecialValueFor("mana_regen_multiplier")
	self.spell_lifesteal_amp = self:GetAbility():GetSpecialValueFor("spell_lifesteal_amp")
	self.cast_speed_pct = self:GetAbility():GetSpecialValueFor("cast_speed_pct")
	self.manacost_reduction = self:GetAbility():GetSpecialValueFor("manacost_reduction")

    if not IsServer() then
		return
	end
    self.lock = true
    if self:GetParent():GetStatusResistance() > 0.7 then
        self:SetStackCount(0)
    else
        self:SetStackCount(self.resist)
    end
    self.lock = false
    self:StartIntervalThink(1)
	--add slow res due to unworking property
    self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_vindicators_axe", {})
end

function modifier_item_sange_and_yasha_and_kaya_x2:OnIntervalThink()
    if not IsServer() then
        return
    end
    self.lock = true
    if self:GetParent():GetStatusResistance() > 0.7 then
        self:SetStackCount(0)
    else
        self:SetStackCount(self.resist)
    end
    self.lock = false
end

function modifier_item_sange_and_yasha_and_kaya_x2:OnDestroy()
	if not IsServer() then
		return
	end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_item_sange_and_yasha_and_kaya_x2:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,

		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
		MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING,
    }
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierPercentageManacostStacking()
	return self.manacost_reduction
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierPercentageCasttime()
	return self.cast_speed_pct 
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierSpellLifestealRegenAmplify_Percentage()
	return self.spell_lifesteal_amp
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierMPRegenAmplify_Percentage()
	return self.mana_regen_multiplier
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierSpellAmplify_Percentage()
	return self.spell_amp
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierHPRegenAmplify_Percentage()
    return self.hp_regen_amp
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierBonusStats_Strength()
    return self.bonus_strength
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierBonusStats_Agility()
	return self.bonus_agility
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierMoveSpeedBonus_Percentage()
	return self.movement_speed_percent_bonus
end

function modifier_item_sange_and_yasha_and_kaya_x2:GetModifierStatusResistanceStacking()
    if self.lock then return 0 end
    return self:GetStackCount()
end

modifier_item_sange_and_yasha_and_kaya_x2_active = class({})
function modifier_item_sange_and_yasha_and_kaya_x2_active:IsHidden() return false end
function modifier_item_sange_and_yasha_and_kaya_x2_active:IsDebuff() return false end
function modifier_item_sange_and_yasha_and_kaya_x2_active:IsPurgable() return false end
function modifier_item_sange_and_yasha_and_kaya_x2_active:IsPurgeException() return false end
function modifier_item_sange_and_yasha_and_kaya_x2_active:IsStunDebuff() return false end
function modifier_item_sange_and_yasha_and_kaya_x2_active:RemoveOnDeath() return true end
function modifier_item_sange_and_yasha_and_kaya_x2_active:DestroyOnExpire() return true end

function modifier_item_sange_and_yasha_and_kaya_x2_active:OnCreated()
    self.active_spell_amp = self:GetAbility():GetSpecialValueFor("active_spell_amp")
end

function modifier_item_sange_and_yasha_and_kaya_x2_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
    }
end

function modifier_item_sange_and_yasha_and_kaya_x2_active:GetModifierSpellAmplify_Percentage()
    return self.active_spell_amp * min(self:GetElapsedTime() / (self:GetDuration() - 1), 1)
end

function modifier_item_sange_and_yasha_and_kaya_x2_active:GetEffectName()
    return "particles/greather_items/item_sange_and_yasha_and_kaya_x2.vpcf"
end

function modifier_item_sange_and_yasha_and_kaya_x2_active:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end