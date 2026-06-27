item_mask_of_madness_lesser_crit_satanic = class({})

function item_mask_of_madness_lesser_crit_satanic:GetIntrinsicModifierName()
	return "modifier_item_mask_of_madness_lesser_crit_satanic"
end

function item_mask_of_madness_lesser_crit_satanic:OnSpellStart()
	EmitSoundOn("Hero_TrollWarlord.BattleTrance.Cast", self:GetCaster())
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_troll_warlord_battle_trance", {duration = self:GetSpecialValueFor("trance_duration")})
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_mask_of_madness_lesser_crit_satanic_active", {duration = self:GetSpecialValueFor("trance_duration")})
end

function item_mask_of_madness_lesser_crit_satanic:IsRefreshable()
	return false
end

function item_mask_of_madness_lesser_crit_satanic:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_mask_of_madness_lesser_crit_satanic = class({})

LinkLuaModifier("modifier_item_mask_of_madness_lesser_crit_satanic", "items/item_mask_of_madness_lesser_crit_satanic.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_mask_of_madness_lesser_crit_satanic_active", "items/item_mask_of_madness_lesser_crit_satanic.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_mask_of_madness_lesser_crit_satanic:IsHidden()
	return true
end

function modifier_item_mask_of_madness_lesser_crit_satanic:IsDebuff()
	return false
end

function modifier_item_mask_of_madness_lesser_crit_satanic:IsPurgable()
	return false
end

function modifier_item_mask_of_madness_lesser_crit_satanic:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_mask_of_madness_lesser_crit_satanic:IsStunDebuff()
	return false
end

function modifier_item_mask_of_madness_lesser_crit_satanic:RemoveOnDeath()
	return false
end

function modifier_item_mask_of_madness_lesser_crit_satanic:DestroyOnExpire()
	return false
end

function modifier_item_mask_of_madness_lesser_crit_satanic:OnCreated()
	self.crit_multiplier = self:GetAbility():GetSpecialValueFor("crit_multiplier")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.lifesteal_percent = self:GetAbility():GetSpecialValueFor("lifesteal_percent") / 100
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.creep_lifesteal_reduction_pct = self:GetAbility():GetSpecialValueFor("creep_lifesteal_reduction_pct")
end

function modifier_item_mask_of_madness_lesser_crit_satanic:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,

		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_item_mask_of_madness_lesser_crit_satanic:GetModifierPreAttack_CriticalStrike(keys)
	if (keys.target and not keys.target:IsOther() and not keys.target:IsBuilding() and keys.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber()) and RollPseudoRandomPercentage(self:GetAbility():GetSpecialValueFor("crit_chance"), DOTA_PSEUDO_RANDOM_ITEM_LESSERCRIT, self:GetParent()) then
		return self.crit_multiplier
	end
end

function modifier_item_mask_of_madness_lesser_crit_satanic:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_mask_of_madness_lesser_crit_satanic:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

function modifier_item_mask_of_madness_lesser_crit_satanic:CustomOnAttackLanded( data )
	if self:GetParent() ~= data.attacker then
		return
	end
	if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
	if data.target:IsOther() or data.target:IsBuilding() then return end
	
	local heal = data.damage * self.lifesteal_percent
	if data.target:IsCreep() then
		heal = heal * self.creep_lifesteal_reduction_pct
	end
	self:GetParent():HealWithParams(heal, self:GetAbility(), true, true, self:GetParent(), false)

	local effect_cast = ParticleManager:CreateParticle( "particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
	ParticleManager:SetParticleControl( effect_cast, 1, self:GetParent():GetOrigin() )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

modifier_item_mask_of_madness_lesser_crit_satanic_active = class({})
function modifier_item_mask_of_madness_lesser_crit_satanic_active:IsHidden() return true end
function modifier_item_mask_of_madness_lesser_crit_satanic_active:IsDebuff() return false end
function modifier_item_mask_of_madness_lesser_crit_satanic_active:IsPurgable() return false end
function modifier_item_mask_of_madness_lesser_crit_satanic_active:IsPurgeException() return false end
function modifier_item_mask_of_madness_lesser_crit_satanic_active:IsStunDebuff() return false end
function modifier_item_mask_of_madness_lesser_crit_satanic_active:RemoveOnDeath() return true end
function modifier_item_mask_of_madness_lesser_crit_satanic_active:DestroyOnExpire() return true end

function modifier_item_mask_of_madness_lesser_crit_satanic_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_item_mask_of_madness_lesser_crit_satanic_active:GetModifierDamageOutgoing_Percentage(data)
	if data and data.target and data.target:IsBuilding() then
		return -100
	end
end