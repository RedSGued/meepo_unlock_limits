item_skadi_nullifier_moon = class({})

function item_skadi_nullifier_moon:GetIntrinsicModifierName()
	return "modifier_item_skadi_nullifier_moon"
end

function item_skadi_nullifier_moon:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_skadi_nullifier_moon_active", {duration = self:GetSpecialValueFor("mute_duration")})
end

function item_skadi_nullifier_moon:IsRefreshable()
	return false
end

function item_skadi_nullifier_moon:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_skadi_nullifier_moon = class({})

LinkLuaModifier("modifier_item_skadi_nullifier_moon", "items/item_skadi_nullifier_moon.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_skadi_nullifier_moon_heal_reduction", "items/item_skadi_nullifier_moon.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_skadi_nullifier_moon_active", "items/item_skadi_nullifier_moon.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_skadi_nullifier_moon_debuff_lua", "items/item_skadi_nullifier_moon.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_skadi_nullifier_moon:IsHidden()
	return true
end

function modifier_item_skadi_nullifier_moon:IsDebuff()
	return false
end

function modifier_item_skadi_nullifier_moon:IsPurgable()
	return false
end

function modifier_item_skadi_nullifier_moon:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_skadi_nullifier_moon:IsStunDebuff()
	return false
end

function modifier_item_skadi_nullifier_moon:RemoveOnDeath()
	return false
end

function modifier_item_skadi_nullifier_moon:DestroyOnExpire()
	return false
end

function modifier_item_skadi_nullifier_moon:OnCreated()
	self.bonus_all_stats = self:GetAbility():GetSpecialValueFor("bonus_all_stats")
	self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
	self.cold_duration = self:GetAbility():GetSpecialValueFor("cold_duration")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
	self.bonus_regen = self:GetAbility():GetSpecialValueFor("bonus_regen")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.bonus_night_vision = self:GetAbility():GetSpecialValueFor("bonus_night_vision")
end

function modifier_item_skadi_nullifier_moon:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PROJECTILE_NAME,

		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,

		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BONUS_NIGHT_VISION
	}
end

function modifier_item_skadi_nullifier_moon:GetModifierProjectileName()
    return "particles/items2_fx/skadi_projectile.vpcf"
end

function modifier_item_skadi_nullifier_moon:GetModifierBonusStats_Strength()
	return self.bonus_all_stats
end

function modifier_item_skadi_nullifier_moon:GetModifierBonusStats_Agility()
	return self.bonus_all_stats
end

function modifier_item_skadi_nullifier_moon:GetModifierBonusStats_Intellect()
	return self.bonus_all_stats
end

function modifier_item_skadi_nullifier_moon:GetModifierHealthBonus()
	return self.bonus_health
end

function modifier_item_skadi_nullifier_moon:GetModifierManaBonus()
	return self.bonus_mana
end

function modifier_item_skadi_nullifier_moon:CustomOnAttackLanded(data)
    if data.attacker == self:GetParent() then
        local mod
        local apply = true
        local mod_s = data.target:FindAllModifiersByName("modifier_item_skadi_nullifier_moon_debuff_lua")
        for _,v in pairs(mod_s) do
            if v:GetAbility() == self:GetAbility() then
                apply = false
                mod = v
                break
            end
        end
        if apply then
            data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_skadi_nullifier_moon_debuff_lua", {duration = self.cold_duration * (1 - data.target:GetStatusResistance()) })
        else
            mod:SetDuration(self.cold_duration, true)
        end
    end
end

function modifier_item_skadi_nullifier_moon:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_skadi_nullifier_moon:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

function modifier_item_skadi_nullifier_moon:GetModifierConstantHealthRegen()
	return self.bonus_regen
end

function modifier_item_skadi_nullifier_moon:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_skadi_nullifier_moon:GetBonusNightVision()
	return self.bonus_night_vision
end

modifier_item_skadi_nullifier_moon_debuff_lua = class({})
--Classifications template
function modifier_item_skadi_nullifier_moon_debuff_lua:IsHidden()
	return false
end

function modifier_item_skadi_nullifier_moon_debuff_lua:IsDebuff()
	return true
end

function modifier_item_skadi_nullifier_moon_debuff_lua:IsPurgable()
	return true
end

function modifier_item_skadi_nullifier_moon_debuff_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_skadi_nullifier_moon_debuff_lua:IsStunDebuff()
	return false
end

function modifier_item_skadi_nullifier_moon_debuff_lua:RemoveOnDeath()
	return true
end

function modifier_item_skadi_nullifier_moon_debuff_lua:DestroyOnExpire()
	return true
end

function modifier_item_skadi_nullifier_moon_debuff_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_skadi_nullifier_moon_debuff_lua:OnCreated()
	self.cold_slow_ranged = self:GetAbility():GetSpecialValueFor("cold_slow_ranged")
	self.cold_attack_slow_ranged = self:GetAbility():GetSpecialValueFor("cold_attack_slow_ranged")
	self.heal_reduction = self:GetAbility():GetSpecialValueFor("heal_reduction") * -1
end

function modifier_item_skadi_nullifier_moon_debuff_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,

		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_skadi_nullifier_moon_debuff_lua:GetModifierAttackSpeedBonus_Constant()
	return self.cold_slow_ranged
end

function modifier_item_skadi_nullifier_moon_debuff_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.cold_attack_slow_ranged
end

function modifier_item_skadi_nullifier_moon_debuff_lua:GetModifierHealAmplify_PercentageSource()
	return self.heal_reduction
end

function modifier_item_skadi_nullifier_moon_debuff_lua:GetModifierHPRegenAmplify_Percentage()
	return self.heal_reduction
end

function modifier_item_skadi_nullifier_moon_debuff_lua:GetModifierLifestealRegenAmplify_Percentage()
	return self.heal_reduction
end

modifier_item_skadi_nullifier_moon_active = class({})
function modifier_item_skadi_nullifier_moon_active:IsHidden() return false end
function modifier_item_skadi_nullifier_moon_active:IsDebuff() return false end
function modifier_item_skadi_nullifier_moon_active:IsPurgable() return false end
function modifier_item_skadi_nullifier_moon_active:IsPurgeException() return false end
function modifier_item_skadi_nullifier_moon_active:IsStunDebuff() return false end
function modifier_item_skadi_nullifier_moon_active:RemoveOnDeath() return true end
function modifier_item_skadi_nullifier_moon_active:DestroyOnExpire() return true end

function modifier_item_skadi_nullifier_moon_active:OnCreated()
	if not IsServer() then return end

	EmitSoundOn("item_skadi_nullifier_moon.Chilling_Touch", self:GetParent())
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_chilling_touch_buff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack", Vector(0,0,0), true)
	
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_item_skadi_nullifier_moon_active:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_item_skadi_nullifier_moon_active:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		EmitSoundOn("DOTA_Item.Nullifier.Slow", self:GetParent())
		data.target:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_skadi_nullifier_moon_heal_reduction", {duration = 3 * (1 - data.target:GetStatusResistance())})
	end
end

modifier_item_skadi_nullifier_moon_heal_reduction = class({})
function modifier_item_skadi_nullifier_moon_heal_reduction:IsHidden() return false end
function modifier_item_skadi_nullifier_moon_heal_reduction:IsDebuff() return true end
function modifier_item_skadi_nullifier_moon_heal_reduction:IsPurgable() return false end
function modifier_item_skadi_nullifier_moon_heal_reduction:IsPurgeException() return false end
function modifier_item_skadi_nullifier_moon_heal_reduction:IsStunDebuff() return false end
function modifier_item_skadi_nullifier_moon_heal_reduction:RemoveOnDeath() return true end
function modifier_item_skadi_nullifier_moon_heal_reduction:DestroyOnExpire() return true end

function modifier_item_skadi_nullifier_moon_heal_reduction:OnCreated()
	self.heal_reduction_active = self:GetAbility():GetSpecialValueFor("heal_reduction_active") * -1
	if not IsServer() then return end
	self:GetParent():Purge(true, false, false, false, false)
	self:StartIntervalThink(0.2)
end

function modifier_item_skadi_nullifier_moon_heal_reduction:OnIntervalThink()
	self:GetParent():Purge(true, false, false, false, false)
end

function modifier_item_skadi_nullifier_moon_heal_reduction:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_skadi_nullifier_moon_heal_reduction:GetModifierHealAmplify_PercentageSource()
	return self.heal_reduction_active
end

function modifier_item_skadi_nullifier_moon_heal_reduction:GetModifierHPRegenAmplify_Percentage()
	return self.heal_reduction_active
end

function modifier_item_skadi_nullifier_moon_heal_reduction:GetModifierLifestealRegenAmplify_Percentage()
	return self.heal_reduction_active
end

function modifier_item_skadi_nullifier_moon_heal_reduction:GetStatusEffectName()
	return "particles/status_fx/status_effect_nullifier.vpcf"
end

function modifier_item_skadi_nullifier_moon_heal_reduction:GetEffectName()
	return "particles/items4_fx/nullifier_mute_debuff.vpcf"
end

function modifier_item_skadi_nullifier_moon_heal_reduction:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end