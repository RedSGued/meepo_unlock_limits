item_abyssal_blade_lua = class({})

function item_abyssal_blade_lua:GetIntrinsicModifierName()
	return "modifier_item_abyssal_blade_lua"
end

function item_abyssal_blade_lua:OnSpellStart()
	-- Ability properties
	local caster = self:GetCaster()
	local ability = self
	local target = self:GetCursorTarget()
	local sound_cast = "DOTA_Item.AbyssalBlade.Activate"    
	local particle_abyssal = "particles/items_fx/abyssal_blade.vpcf"
	local modifier_bash = "modifier_imba_abyssal_blade_bash"
	local modifier_break = "modifier_imba_abyssal_blade_skull_break"

	-- Ability specials
	local active_stun_duration = ability:GetSpecialValueFor("stun_duration")
	local actual_break_duration = ability:GetSpecialValueFor("actual_break_duration")

	-- Play cast sound
	EmitSoundOn(sound_cast, target)
	
	-- If the target possesses a ready Linken's Sphere, do nothing
	if target:GetTeamNumber() ~= caster:GetTeamNumber() then
		if target:TriggerSpellAbsorb(ability) then
			return nil
		end
	end

	-- Add particle effect
	local particle_abyssal_fx = ParticleManager:CreateParticle(particle_abyssal, PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:SetParticleControl(particle_abyssal_fx, 0, target:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(particle_abyssal_fx)

	-- Apply damage
	local damageTable = {
		victim = target,
		attacker = self:GetCaster(),
		damage = self:GetSpecialValueFor("bash_damage"),
		damage_type = DAMAGE_TYPE_PHYSICAL,
		ability = self
	}

	ApplyDamage(damageTable)

	if target:IsAlive() then
		-- Stun and break the target for the duration
		target:AddNewModifier(caster, ability, "modifier_stunned", {duration = active_stun_duration * (1 - target:GetStatusResistance())})
		-- target:AddNewModifier(caster, ability, modifier_break, {duration = actual_break_duration * (1 - target:GetStatusResistance())})
	end
end

modifier_item_abyssal_blade_lua = class({})

LinkLuaModifier("modifier_item_abyssal_blade_lua", "items/item_abyssal_blade_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_abyssal_blade_lua:IsHidden()
	return true
end

function modifier_item_abyssal_blade_lua:IsDebuff()
	return false
end

function modifier_item_abyssal_blade_lua:IsPurgable()
	return false
end

function modifier_item_abyssal_blade_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_abyssal_blade_lua:IsStunDebuff()
	return false
end

function modifier_item_abyssal_blade_lua:RemoveOnDeath()
	return false
end

function modifier_item_abyssal_blade_lua:DestroyOnExpire()
	return false
end

function modifier_item_abyssal_blade_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_abyssal_blade_lua:OnCreated()
	if not IsServer() then
		return
	end
	--add slow res due to unworking property
    self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_vindicators_axe", {})
	self.can_bash = true
end

function modifier_item_abyssal_blade_lua:OnDestroy()
	if not IsServer() then
		return
	end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_item_abyssal_blade_lua:OnIntervalThink()
	self.can_bash = true
	self:StartIntervalThink(-1)
end

function modifier_item_abyssal_blade_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_abyssal_blade_lua:GetModifierHPRegenAmplify_Percentage()
    return self:GetAbility():GetSpecialValueFor("hp_regen_amp")
end

function modifier_item_abyssal_blade_lua:GetModifierPreAttack_BonusDamage()
	return self:GetAbility():GetSpecialValueFor("bonus_damage")
end
 
function modifier_item_abyssal_blade_lua:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_strength")
end

function modifier_item_abyssal_blade_lua:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if self.can_bash then
			local chance = self:GetAbility():GetSpecialValueFor("bash_chance_melee")
			if data.attacker:IsRangedAttacker() then
				chance = self:GetAbility():GetSpecialValueFor("bash_chance_ranged")
			end
			if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_ITEM_BASHER, self:GetCaster()) then
				local modifiers = self:GetParent():FindAllModifiersByName("modifier_item_abyssal_blade_lua")
				for _, modifier in pairs(modifiers) do
					if modifier then
						modifier.can_bash = false
						modifier:StartIntervalThink(self:GetAbility():GetSpecialValueFor("bash_cooldown"))
					end
				end
				data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self:GetAbility():GetSpecialValueFor("bash_duration")})
				ApplyDamage({
					victim = data.target,
					attacker = data.attacker,
					damage = self:GetAbility():GetSpecialValueFor("bonus_chance_damage"),
					damage_type = DAMAGE_TYPE_MAGICAL,
					damage_flags = 0,
					ability = self:GetAbility()
				})
				self.can_bash = false
				self:StartIntervalThink(self:GetAbility():GetSpecialValueFor("bash_cooldown"))
				SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, data.target, self:GetAbility():GetSpecialValueFor("bonus_chance_damage"), nil)
			end
		end
	end
end