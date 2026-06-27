item_basher_bloodthorn_monkey_king_bar = class({})

function item_basher_bloodthorn_monkey_king_bar:GetIntrinsicModifierName()
	return "modifier_item_basher_bloodthorn_monkey_king_bar"
end

function item_basher_bloodthorn_monkey_king_bar:OnSpellStart()
	if self:GetCursorTarget():TriggerSpellAbsorb(self) then
		return
	end
	EmitSoundOn("DOTA_Item.Bloodthorn.Activate", self:GetCursorTarget())
	self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_bloodthorn_debuff", {duration = self:GetSpecialValueFor("duration") * (1 - self:GetCursorTarget():GetStatusResistance())})
end

function item_basher_bloodthorn_monkey_king_bar:IsRefreshable()
	return false
end

function item_basher_bloodthorn_monkey_king_bar:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_basher_bloodthorn_monkey_king_bar = class({})

LinkLuaModifier("modifier_item_basher_bloodthorn_monkey_king_bar", "items/item_basher_bloodthorn_monkey_king_bar.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_basher_bloodthorn_monkey_king_bar:IsHidden()
	return true
end

function modifier_item_basher_bloodthorn_monkey_king_bar:IsDebuff()
	return false
end

function modifier_item_basher_bloodthorn_monkey_king_bar:IsPurgable()
	return false
end

function modifier_item_basher_bloodthorn_monkey_king_bar:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_basher_bloodthorn_monkey_king_bar:IsStunDebuff()
	return false
end

function modifier_item_basher_bloodthorn_monkey_king_bar:RemoveOnDeath()
	return false
end

function modifier_item_basher_bloodthorn_monkey_king_bar:DestroyOnExpire()
	return false
end

function modifier_item_basher_bloodthorn_monkey_king_bar:OnCreated()
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bash_duration = self:GetAbility():GetSpecialValueFor("bash_duration")
	self.bonus_chance_damage = self:GetAbility():GetSpecialValueFor("bonus_chance_damage")
	self.bonus_chance = self:GetAbility():GetSpecialValueFor("bonus_chance")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.bonus_intellect = self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.bonus_mana_regen = self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
	self.bonus_health_regen = self:GetAbility():GetSpecialValueFor("bonus_health_regen")
	self.bash_cooldown = self:GetAbility():GetSpecialValueFor("bash_cooldown")
	self.can_bash = true

	if self:GetParent():IsRangedAttacker() then
		self.chance = self:GetAbility():GetSpecialValueFor("bash_chance_ranged")
	else
		self.chance = self:GetAbility():GetSpecialValueFor("bash_chance_melee")
	end
end

function modifier_item_basher_bloodthorn_monkey_king_bar:OnIntervalThink()
	self.can_bash = true
	self:StartIntervalThink(-1)
end


function modifier_item_basher_bloodthorn_monkey_king_bar:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
	}
end

function modifier_item_basher_bloodthorn_monkey_king_bar:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_basher_bloodthorn_monkey_king_bar:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

function modifier_item_basher_bloodthorn_monkey_king_bar:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_basher_bloodthorn_monkey_king_bar:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_basher_bloodthorn_monkey_king_bar:GetModifierConstantManaRegen()
	return self.bonus_mana_regen
end

function modifier_item_basher_bloodthorn_monkey_king_bar:GetModifierConstantHealthRegen()
	return self.bonus_health_regen
end

function modifier_item_basher_bloodthorn_monkey_king_bar:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if self.can_bash then
			local chance = self.chance
			local mod = data.target:FindModifierByName("modifier_bloodthorn_debuff")
			if mod and mod:GetAbility() == self:GetAbility() then
				chance = 50
			end
			if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_ITEM_BASHER, self:GetCaster()) then
				data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self.bash_duration})
				ApplyDamage({
					victim = data.target,
					attacker = data.attacker,
					damage = self.bonus_chance_damage,
					damage_type = DAMAGE_TYPE_MAGICAL,
					damage_flags = 0,
					ability = self:GetAbility()
				})
				self.can_bash = false
				self:StartIntervalThink(self.bash_cooldown)
				EmitSoundOn("DOTA_Item.SkullBasher", data.target)
				SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, data.target, self.bonus_chance_damage, nil)
			end
		end
	end
end

function modifier_item_basher_bloodthorn_monkey_king_bar:GetModifierProcAttack_BonusDamage_Magical(keys)
	if not self:GetParent():IsIllusion() and not keys.target:IsBuilding() and RollPercentage(self.bonus_chance) then
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, keys.target, self.bonus_chance_damage, nil)
		self:GetParent():EmitSound("DOTA_Item.MKB.proc")
		return self.bonus_chance_damage
	end
end