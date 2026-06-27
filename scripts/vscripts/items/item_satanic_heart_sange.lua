LinkLuaModifier("modifier_item_satanic_heart_sange", "items/item_satanic_heart_sange", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_satanic_heart_sange_active", "items/item_satanic_heart_sange", LUA_MODIFIER_MOTION_NONE)

item_satanic_heart_sange = class({})

function item_satanic_heart_sange:GetIntrinsicModifierName()
	return "modifier_item_satanic_heart_sange"
end

function item_satanic_heart_sange:OnSpellStart()
	EmitSoundOn("DOTA_Item.Satanic.Activate", self:GetCaster())
	self:GetCaster():Purge(false, true, false, false, false)
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_satanic_heart_sange_active", {duration = self:GetSpecialValueFor("unholy_duration")})
end

function item_satanic_heart_sange:IsRefreshable()
	return false
end

function item_satanic_heart_sange:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------

modifier_item_satanic_heart_sange = class({})

function modifier_item_satanic_heart_sange:IsHidden() return true end
function modifier_item_satanic_heart_sange:IsPurgable() return false end
function modifier_item_satanic_heart_sange:RemoveOnDeath() return false end

function modifier_item_satanic_heart_sange:OnCreated()
	self.lifesteal_percent = self:GetAbility():GetSpecialValueFor("lifesteal_percent")/100
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.creep_lifesteal_reduction_pct = self:GetAbility():GetSpecialValueFor("creep_lifesteal_reduction_pct")/100

	self.health_regen_pct = self:GetAbility():GetSpecialValueFor("health_regen_pct")

	self.slow_resistance = self:GetAbility():GetSpecialValueFor("slow_resistance")
	self.hp_regen_amp = self:GetAbility():GetSpecialValueFor("hp_regen_amp")

	if not IsServer() then return end
	--add slow res due to unworking property
    self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_vindicators_axe", {})
end

function modifier_item_satanic_heart_sange:OnDestroy()
	if not IsServer() then return end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_item_satanic_heart_sange:OnRefresh()
	self.lifesteal_percent = self:GetAbility():GetSpecialValueFor("lifesteal_percent")/100
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.creep_lifesteal_reduction_pct = self:GetAbility():GetSpecialValueFor("creep_lifesteal_reduction_pct")/100

	self.bonus_strength_heart = self:GetAbility():GetSpecialValueFor("bonus_strength_heart")
	self.health_regen_pct = self:GetAbility():GetSpecialValueFor("health_regen_pct")

	self.bonus_strength_sange = self:GetAbility():GetSpecialValueFor("bonus_strength_sange")
	self.slow_resistance = self:GetAbility():GetSpecialValueFor("slow_resistance")
	self.hp_regen_amp = self:GetAbility():GetSpecialValueFor("hp_regen_amp")
end

function modifier_item_satanic_heart_sange:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED,

		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,

		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_satanic_heart_sange:CustomOnAttackLanded( data )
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

function modifier_item_satanic_heart_sange:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_satanic_heart_sange:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

function modifier_item_satanic_heart_sange:GetModifierHealthRegenPercentage()
	return self.health_regen_pct
end

function modifier_item_satanic_heart_sange:GetModifierHPRegenAmplify_Percentage()
    return self.hp_regen_amp
end

------------------------------------------------------------------------------------------------------

modifier_item_satanic_heart_sange_active = class({})
function modifier_item_satanic_heart_sange_active:IsHidden() return false end
function modifier_item_satanic_heart_sange_active:IsDebuff() return false end
function modifier_item_satanic_heart_sange_active:IsPurgable() return false end
function modifier_item_satanic_heart_sange_active:IsPurgeException() return false end
function modifier_item_satanic_heart_sange_active:IsStunDebuff() return false end
function modifier_item_satanic_heart_sange_active:RemoveOnDeath() return true end
function modifier_item_satanic_heart_sange_active:DestroyOnExpire() return true end

function modifier_item_satanic_heart_sange_active:OnCreated()
	self.unholy_lifesteal_percent = self:GetAbility():GetSpecialValueFor("unholy_lifesteal_percent")/100
	self.creep_lifesteal_reduction_pct = self:GetAbility():GetSpecialValueFor("creep_lifesteal_reduction_pct")/100
end

function modifier_item_satanic_heart_sange_active:OnRefresh()
	self.unholy_lifesteal_percent = self:GetAbility():GetSpecialValueFor("unholy_lifesteal_percent")/100
	self.creep_lifesteal_reduction_pct = self:GetAbility():GetSpecialValueFor("creep_lifesteal_reduction_pct")/100
end

function modifier_item_satanic_heart_sange_active:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

function modifier_item_satanic_heart_sange_active:CustomOnAttackLanded( data )	
	if self:GetParent() ~= data.attacker then
		return
	end
	if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
	if data.target:IsOther() or data.target:IsBuilding() then return end
	local heal = data.damage * self.unholy_lifesteal_percent
	if data.target:IsCreep() then
		heal = heal * self.creep_lifesteal_reduction_pct
	end
	self:GetParent():HealWithParams(heal, self:GetAbility(), true, true, self:GetParent(), false)
	local effect_cast = ParticleManager:CreateParticle( "particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
	ParticleManager:SetParticleControl( effect_cast, 1, self:GetParent():GetOrigin() )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

function modifier_item_satanic_heart_sange_active:GetModifierIncomingDamage_Percentage( data )	
	return -50
end

function modifier_item_satanic_heart_sange_active:GetEffectName()
	return "particles/items2_fx/satanic_buff.vpcf"
end

function modifier_item_satanic_heart_sange_active:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end