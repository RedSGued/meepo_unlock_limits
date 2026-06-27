item_greater_crit_gungir_kaya = class({})

function item_greater_crit_gungir_kaya:OnSpellStart()
    local radius = self:GetSpecialValueFor("radius")
    local pos = self:GetCursorPosition()
    local info = {
        Target = target,
        Source = self:GetCaster(),
        Ability = self,
        EffectName = "particles/items3_fx/gleipnir_projectile.vpcf",
        iMoveSpeed = 1900,
        vSourceLoc= self:GetCaster():GetAbsOrigin(),
        bDodgeable = true
    }
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), pos, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, 0, FIND_ANY_ORDER, false)
	for _,enemy in pairs(enemies) do
        info.Target = enemy
        ProjectileManager:CreateTrackingProjectile(info)
	end	
    self:GetCaster():EmitSound("Item.Gleipnir.Cast")
end

function item_greater_crit_gungir_kaya:OnProjectileHit(target, vLocation)
    if target == nil then return end
    local duration = self:GetSpecialValueFor("duration")
    target:EmitSound("Item.Gleipnir.Target")
	target:AddNewModifier(self:GetCaster(), self, "modifier_item_aluneth_debuff", {duration = duration})
end

function item_greater_crit_gungir_kaya:GetIntrinsicModifierName()
	return "modifier_item_greater_crit_gungir_kaya"
end

function item_greater_crit_gungir_kaya:IsRefreshable()
	return false
end

function item_greater_crit_gungir_kaya:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_greater_crit_gungir_kaya = class({})

LinkLuaModifier("modifier_item_greater_crit_gungir_kaya", "items/item_greater_crit_gungir_kaya.lua", LUA_MODIFIER_MOTION_NONE)

function modifier_item_greater_crit_gungir_kaya:IsHidden()
	return true
end

function modifier_item_greater_crit_gungir_kaya:IsPurgable()
	return false
end

function modifier_item_greater_crit_gungir_kaya:RemoveOnDeath()	
	return false 
end

function modifier_item_greater_crit_gungir_kaya:OnCreated()
	self.can_proc = true
	self.parent = self:GetParent()
	self.bonus_aoe = self:GetAbility():GetSpecialValueFor("bonus_aoe")
	self.bonus_damage		 = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.crit_multiplier		= self:GetAbility():GetSpecialValueFor("crit_multiplier")
	self.spell_amp		= self:GetAbility():GetSpecialValueFor("spell_amp")
	self.mana_regen_multiplier		= self:GetAbility():GetSpecialValueFor("mana_regen_multiplier")
	self.spell_lifesteal_amp		= self:GetAbility():GetSpecialValueFor("spell_lifesteal_amp")
	self.bonus_intellect		= self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.magic_crit_pct = self:GetAbility():GetSpecialValueFor("magic_crit_pct")
    self.magic_crit_damage = self:GetAbility():GetSpecialValueFor("magic_crit_damage") + 100
end

function modifier_item_greater_crit_gungir_kaya:OnRefresh()
	self.bonus_aoe = self:GetAbility():GetSpecialValueFor("bonus_aoe")
	self.bonus_damage		 = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.crit_multiplier		= self:GetAbility():GetSpecialValueFor("crit_multiplier")
	self.spell_amp		= self:GetAbility():GetSpecialValueFor("spell_amp")
	self.mana_regen_multiplier		= self:GetAbility():GetSpecialValueFor("mana_regen_multiplier")
	self.spell_lifesteal_amp		= self:GetAbility():GetSpecialValueFor("spell_lifesteal_amp")
	self.bonus_intellect		= self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.magic_crit_pct = self:GetAbility():GetSpecialValueFor("magic_crit_pct")
    self.magic_crit_damage = self:GetAbility():GetSpecialValueFor("magic_crit_damage") + 100
end

function modifier_item_greater_crit_gungir_kaya:OnIntervalThink()
	self.can_proc = true
	self:StartIntervalThink(-1)
end

function modifier_item_greater_crit_gungir_kaya:DeclareFunctions()
	return{
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED,

		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,

		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE,

		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_item_greater_crit_gungir_kaya:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_greater_crit_gungir_kaya:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_greater_crit_gungir_kaya:GetModifierPreAttack_CriticalStrike(keys)
	if (keys.target and not keys.target:IsOther() and not keys.target:IsBuilding() and keys.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber()) and RollPseudoRandomPercentage(self:GetAbility():GetSpecialValueFor("crit_chance"), DOTA_PSEUDO_RANDOM_ITEM_LESSERCRIT, self:GetParent()) then
		return self.crit_multiplier
	end
end

function modifier_item_greater_crit_gungir_kaya:GetModifierSpellAmplify_Percentage()
	return self.spell_amp
end

function modifier_item_greater_crit_gungir_kaya:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_greater_crit_gungir_kaya:GetModifierMPRegenAmplify_Percentage()
	return self.mana_regen_multiplier
end

function modifier_item_greater_crit_gungir_kaya:GetModifierSpellLifestealRegenAmplify_Percentage()
	return self.spell_lifesteal_amp
end

function modifier_item_greater_crit_gungir_kaya:GetModifierTotalDamageOutgoing_Percentage(data)
    if data.damage_type == DAMAGE_TYPE_MAGICAL and self.can_proc and RollPercentage(self.magic_crit_pct) then 
        if data.target == nil then return end
        if data.inflictor == nil then return end
        if data.target:IsBuilding() or data.target:IsOther() then return end
        if FlagExist( data.damage_flags, DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS ) then return end
        if FlagExist( data.damage_flags, DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION ) then return end
        if FlagExist( data.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION ) then return end

        local damage = data.original_damage * self.magic_crit_damage / 100
        local particle = ParticleManager:CreateParticle("particles/msg_fx/msg_crit.vpcf", PATTACH_OVERHEAD_FOLLOW, data.target)
		ParticleManager:SetParticleControl(particle, 1, Vector(9, damage, 4))
		ParticleManager:SetParticleControl(particle, 2, Vector(1, 4, 0))
		ParticleManager:SetParticleControl(particle, 3, Vector(3, 177, 252))
        ParticleManager:ReleaseParticleIndex(particle)
        
		self.can_proc = false
		self:StartIntervalThink(5)

        return self.magic_crit_damage
    end
end
