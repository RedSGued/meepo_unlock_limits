item_radiance_vessel_shivas = class({})

function item_radiance_vessel_shivas:GetIntrinsicModifierName()
	return "modifier_item_radiance_vessel_shivas"
end

function item_radiance_vessel_shivas:GetCastRange()
	return self:GetSpecialValueFor("blast_radius")
end

function item_radiance_vessel_shivas:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_radiance_vessel_shivas_active", {})
end

function item_radiance_vessel_shivas:IsRefreshable()
	return false
end

function item_radiance_vessel_shivas:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_radiance_vessel_shivas = class({})

LinkLuaModifier("modifier_item_radiance_vessel_shivas", "items/item_radiance_vessel_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_vessel_shivas_aura", "items/item_radiance_vessel_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_vessel_shivas_damage", "items/item_radiance_vessel_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_vessel_shivas_active", "items/item_radiance_vessel_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_vessel_shivas_slow", "items/item_radiance_vessel_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_vessel_shivas_vessel", "items/item_radiance_vessel_shivas.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_vessel_shivas_veil", "items/item_radiance_vessel_shivas.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_radiance_vessel_shivas:IsHidden()
	return true
end

function modifier_item_radiance_vessel_shivas:IsDebuff()
	return false
end

function modifier_item_radiance_vessel_shivas:IsPurgable()
	return false
end

function modifier_item_radiance_vessel_shivas:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_radiance_vessel_shivas:IsStunDebuff()
	return false
end

function modifier_item_radiance_vessel_shivas:RemoveOnDeath()
	return true
end

function modifier_item_radiance_vessel_shivas:DestroyOnExpire()
	return false
end

function modifier_item_radiance_vessel_shivas:OnCreated()
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.evasion = self:GetAbility():GetSpecialValueFor("evasion")

	self.bonus_intellect = self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bonus_agility = self:GetAbility():GetSpecialValueFor("bonus_agility")
	self.bonus_hp_regen = self:GetAbility():GetSpecialValueFor("bonus_hp_regen")
	self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")

	self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.bonus_mana_regen = self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
	if not IsServer() then
		return
	end
	self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_radiance_vessel_shivas_aura", {})
	local pcf = ParticleManager:CreateParticle("particles/items2_fx/radiance_owner.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_item_radiance_vessel_shivas:OnDestroy()
	if not IsServer() then
		return
	end
	for _, mod in pairs(self:GetCaster():FindAllModifiersByName("modifier_item_radiance_vessel_shivas_aura")) do
		if mod:GetAbility() == self:GetAbility() then
			mod:Destroy()
		end
	end
end

function modifier_item_radiance_vessel_shivas:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT,

		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,

		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

function modifier_item_radiance_vessel_shivas:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_radiance_vessel_shivas:GetModifierEvasion_Constant()
	return self.evasion
end

function modifier_item_radiance_vessel_shivas:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

function modifier_item_radiance_vessel_shivas:GetModifierBonusStats_Agility()
	return self.bonus_agility
end

function modifier_item_radiance_vessel_shivas:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_radiance_vessel_shivas:GetModifierConstantHealthRegen()
	return self.bonus_hp_regen
end

function modifier_item_radiance_vessel_shivas:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

function modifier_item_radiance_vessel_shivas:GetModifierHealthBonus()
	return self.bonus_health
end

function modifier_item_radiance_vessel_shivas:GetModifierConstantManaRegen()
	return self.bonus_mana_regen
end

modifier_item_radiance_vessel_shivas_aura = class({})
--Classifications template
function modifier_item_radiance_vessel_shivas_aura:IsHidden()
	return true
end

function modifier_item_radiance_vessel_shivas_aura:IsDebuff()
	return false
end

function modifier_item_radiance_vessel_shivas_aura:IsPurgable()
	return false
end

function modifier_item_radiance_vessel_shivas_aura:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_radiance_vessel_shivas_aura:IsStunDebuff()
	return false
end

function modifier_item_radiance_vessel_shivas_aura:RemoveOnDeath()
	return false
end

function modifier_item_radiance_vessel_shivas_aura:DestroyOnExpire()
	return false
end

function modifier_item_radiance_vessel_shivas_aura:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_radiance_vessel_shivas_aura:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_radiance_vessel_shivas_aura:GetModifierAura()
	return "modifier_item_radiance_vessel_shivas_damage"
end

function modifier_item_radiance_vessel_shivas_aura:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_radiance_vessel_shivas_aura:GetAuraDuration()
	return 0.5
end

function modifier_item_radiance_vessel_shivas_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_radiance_vessel_shivas_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_radiance_vessel_shivas_aura:GetAuraSearchFlags()
	return 0
end

modifier_item_radiance_vessel_shivas_damage = class({})
--Classifications template
function modifier_item_radiance_vessel_shivas_damage:IsHidden()
	return false
end

function modifier_item_radiance_vessel_shivas_damage:IsDebuff()
	return true
end

function modifier_item_radiance_vessel_shivas_damage:IsPurgable()
	return false
end

function modifier_item_radiance_vessel_shivas_damage:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_radiance_vessel_shivas_damage:IsStunDebuff()
	return false
end

function modifier_item_radiance_vessel_shivas_damage:RemoveOnDeath()
	return true
end

function modifier_item_radiance_vessel_shivas_damage:DestroyOnExpire()
	return true
end

function modifier_item_radiance_vessel_shivas_damage:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_radiance_vessel_shivas_damage:OnCreated()
	self.aura_attack_speed = self:GetAbility():GetSpecialValueFor("aura_attack_speed")
	self.hp_regen_degen_aura = self:GetAbility():GetSpecialValueFor("hp_regen_degen_aura") * -1
	self.damage = self:GetAbility():GetSpecialValueFor("aura_damage_illusions")
	self.damage = self:GetAbility():GetSpecialValueFor("aura_damage_illusions")
	if not IsServer() then
		return
	end
	if self:GetAuraOwner():IsIllusion() then
		self.damage = self:GetAbility():GetSpecialValueFor("aura_damage_illusions")
	else
		self.damage = self:GetAbility():GetSpecialValueFor("aura_damage")
	end
	if self:GetParent():IsIllusion() then
		self.damage = self.damage * 1.5
	end
	self.damage_table = {
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	}
	self:StartIntervalThink(1)
	Timers:CreateTimer(0.03,function()
		if self:IsNull() then
			return
		end
		local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
		if c > 1 then
			self:SetStackCount(c)
		else
			self:SetStackCount(0)
		end
		return FrameTime()
	end)
	self.pcf = ParticleManager:CreateParticle("particles/items2_fx/radiance.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetCaster():GetAbsOrigin())
	self:AddParticle(self.pcf, false, false, -1, false, false)
end

function modifier_item_radiance_vessel_shivas_damage:OnIntervalThink()
	self.damage_table.damage = self.damage * math.max(self:GetStackCount(), 1)
	ApplyDamage(self.damage_table)
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetCaster():GetAbsOrigin())
end

function modifier_item_radiance_vessel_shivas_damage:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,

		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_radiance_vessel_shivas_damage:OnTooltip()
	return self.damage * math.max(self:GetStackCount(), 1)
end

function modifier_item_radiance_vessel_shivas_damage:GetModifierMiss_Percentage()
	return self:GetAbility():GetSpecialValueFor("blind_pct") * math.max(self:GetStackCount(), 1)
end

function modifier_item_radiance_vessel_shivas_damage:GetModifierAttackSpeedBonus_Constant()
	return self.aura_attack_speed
end

function modifier_item_radiance_vessel_shivas_damage:GetModifierHealAmplify_PercentageSource()
	return self.hp_regen_degen_aura
end

function modifier_item_radiance_vessel_shivas_damage:GetModifierHPRegenAmplify_Percentage()
	return self.hp_regen_degen_aura
end

function modifier_item_radiance_vessel_shivas_damage:GetModifierLifestealRegenAmplify_Percentage()
	return self.hp_regen_degen_aura
end


modifier_item_radiance_vessel_shivas_active = class({})
--Classifications template
function modifier_item_radiance_vessel_shivas_active:IsHidden()
	return true
end

function modifier_item_radiance_vessel_shivas_active:IsDebuff()
	return false
end

function modifier_item_radiance_vessel_shivas_active:IsPurgable()
	return false
end

function modifier_item_radiance_vessel_shivas_active:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_radiance_vessel_shivas_active:IsStunDebuff()
	return false
end

function modifier_item_radiance_vessel_shivas_active:RemoveOnDeath()
	return false
end

function modifier_item_radiance_vessel_shivas_active:DestroyOnExpire()
	return false
end

function modifier_item_radiance_vessel_shivas_active:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_radiance_vessel_shivas_active:OnCreated()
	if not IsServer() then
		return
	end
	self.caster	= self:GetCaster()
	self.ability	= self:GetAbility()
	self.blast_radius = self.ability:GetSpecialValueFor("blast_radius")
	self.illusion_multiplier_pct = self.ability:GetSpecialValueFor("illusion_multiplier_pct") / 100
	self.blast_speed = self.ability:GetSpecialValueFor("blast_speed")
	self.damage = self.ability:GetSpecialValueFor("blast_damage")
	self.resist_debuff_duration = self.ability:GetSpecialValueFor("resist_debuff_duration")
    self.blast_duration = self.blast_radius / self.blast_speed
	self.current_loc = self:GetCaster():GetAbsOrigin()
	self.vessel_duration = self.ability:GetSpecialValueFor("duration")
	self.slow_duration_tooltip	= self.ability:GetSpecialValueFor("slow_duration_tooltip")
    self.blast_debuff_duration = self.ability:GetSpecialValueFor("blast_debuff_duration")

	self:GetCaster():EmitSound("DOTA_Item.ShivasGuard.Activate")

	local blast_pfx = ParticleManager:CreateParticle("particles/econ/events/fall_2022/shivas/shivas_guard_fall2022_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
	ParticleManager:SetParticleControl(blast_pfx, 0, self:GetCaster():GetAbsOrigin())
	ParticleManager:SetParticleControl(blast_pfx, 1, Vector(self.blast_radius, self.blast_duration * 1.33, self.blast_speed))
	ParticleManager:ReleaseParticleIndex(blast_pfx)

	self.targets_hit = {}

	self.current_radius = 0
	self.tick_interval = 0.1
	self:StartIntervalThink(0.1)
end

function modifier_item_radiance_vessel_shivas_active:OnIntervalThink()
    if not self.ability then
        self:Destroy()
        return
    end

	AddFOWViewer(self:GetCaster():GetTeamNumber(), self.current_loc, self.current_radius, 0.1, false)

	self.current_radius = self.current_radius + self.blast_speed * self.tick_interval
	self.current_loc = self:GetCaster():GetAbsOrigin()

	local nearby_enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self.current_loc, nil, self.current_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _,enemy in pairs(nearby_enemies) do
		local enemy_has_been_hit = false
		for _,enemy_hit in pairs(self.targets_hit) do
			if enemy == enemy_hit then enemy_has_been_hit = true end
		end

		if not enemy_has_been_hit then
			local hit_pfx = ParticleManager:CreateParticle("particles/econ/events/fall_2022/shivas/shivas_guard_fall2022_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy)
			ParticleManager:SetParticleControl(hit_pfx, 0, enemy:GetAbsOrigin())
			ParticleManager:SetParticleControl(hit_pfx, 1, enemy:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(hit_pfx)
			
			enemy:AddNewModifier(self.caster, self.ability, "modifier_item_radiance_vessel_shivas_veil", {duration = self.resist_debuff_duration})
			local damage = self.damage
			if enemy:IsIllusion() then
				damage = damage * self.illusion_multiplier_pct
			end
			ApplyDamage({attacker = self.caster, victim = enemy, ability = self.ability, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})

			enemy:AddNewModifier(self.caster, self.ability, "modifier_item_radiance_vessel_shivas_slow", {duration = self.blast_debuff_duration * (1 - enemy:GetStatusResistance())})
			enemy:AddNewModifier(self.caster, self.ability, "modifier_item_radiance_vessel_shivas_vessel", {duration = self.vessel_duration * (1 - enemy:GetStatusResistance())})
			
			self.targets_hit[#self.targets_hit + 1] = enemy
		end
	end
    
	if self.current_radius > self.blast_radius then
		self:Destroy()
	end
end

modifier_item_radiance_vessel_shivas_slow = class({})
function modifier_item_radiance_vessel_shivas_slow:IsHidden() return false end
function modifier_item_radiance_vessel_shivas_slow:IsDebuff() return true end
function modifier_item_radiance_vessel_shivas_slow:IsPurgable() return true end
function modifier_item_radiance_vessel_shivas_slow:IsPurgeException() return false end
function modifier_item_radiance_vessel_shivas_slow:IsStunDebuff() return false end
function modifier_item_radiance_vessel_shivas_slow:RemoveOnDeath() return true end
function modifier_item_radiance_vessel_shivas_slow:DestroyOnExpire() return true end

function modifier_item_radiance_vessel_shivas_slow:OnCreated()
	self.blast_movement_speed = self:GetAbility():GetSpecialValueFor("blast_movement_speed")
end

function modifier_item_radiance_vessel_shivas_slow:DeclareFunctions()
	return{
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}
end

function modifier_item_radiance_vessel_shivas_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.blast_movement_speed
end

modifier_item_radiance_vessel_shivas_veil = class({})
function modifier_item_radiance_vessel_shivas_veil:IsHidden() return false end
function modifier_item_radiance_vessel_shivas_veil:IsDebuff() return true end
function modifier_item_radiance_vessel_shivas_veil:IsPurgable() return false end
function modifier_item_radiance_vessel_shivas_veil:IsPurgeException() return false end
function modifier_item_radiance_vessel_shivas_veil:IsStunDebuff() return false end
function modifier_item_radiance_vessel_shivas_veil:RemoveOnDeath() return true end
function modifier_item_radiance_vessel_shivas_veil:DestroyOnExpire() return true end

function modifier_item_radiance_vessel_shivas_veil:OnCreated()
	self.spell_amp = self:GetAbility():GetSpecialValueFor("spell_amp")
	if not IsServer() then return end
	local particle = ParticleManager:CreateParticle("particles/items2_fx/veil_of_discord_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
	self:AddParticle(particle, false, false, -1, false, false)   
end

function modifier_item_radiance_vessel_shivas_veil:DeclareFunctions()
	return{
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
	}
end

function modifier_item_radiance_vessel_shivas_veil:GetModifierIncomingDamage_Percentage(params)
	if IsClient() then
		return self.spell_amp
	end
	if params.inflictor == nil then return end
	if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then return end
	
	return self.spell_amp
end
	
modifier_item_radiance_vessel_shivas_vessel = class({})
function modifier_item_radiance_vessel_shivas_vessel:IsHidden() return false end
function modifier_item_radiance_vessel_shivas_vessel:IsDebuff() return true end
function modifier_item_radiance_vessel_shivas_vessel:IsPurgable() return false end
function modifier_item_radiance_vessel_shivas_vessel:IsPurgeException() return false end
function modifier_item_radiance_vessel_shivas_vessel:IsStunDebuff() return false end
function modifier_item_radiance_vessel_shivas_vessel:RemoveOnDeath() return true end
function modifier_item_radiance_vessel_shivas_vessel:DestroyOnExpire() return true end

function modifier_item_radiance_vessel_shivas_vessel:OnCreated()
	self.damage_per_second = self:GetAbility():GetSpecialValueFor("soul_damage_amount")
	self.enemy_hp_drain = self:GetAbility():GetSpecialValueFor("enemy_hp_drain") / 100
	self.hp_reduction_heal = self:GetAbility():GetSpecialValueFor("hp_regen_reduction_enemy") * -1
	if not IsServer() then return end
	self.damage = false
	self:StartIntervalThink(0.5)
end

function modifier_item_radiance_vessel_shivas_vessel:OnIntervalThink()
	if self.damage then
		ApplyDamage({
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.damage_per_second + self:GetParent():GetHealth() * self.enemy_hp_drain,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NONE,
			ability = self:GetAbility()
		})
	end
	self.damage = not self.damage
	if self:GetParent():HasModifier("modifier_item_radiance_vessel_shivas_damage") then
		self:SetDuration(self:GetRemainingTime() + 0.5, true)
	end
end

function modifier_item_radiance_vessel_shivas_vessel:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

function modifier_item_radiance_vessel_shivas_vessel:OnTooltip2()
	return self.damage_per_second
end

function modifier_item_radiance_vessel_shivas_vessel:OnTooltip()
	return self.enemy_hp_drain * 100
end

function modifier_item_radiance_vessel_shivas_vessel:GetModifierHealAmplify_PercentageSource()
	return self.hp_reduction_heal
end

function modifier_item_radiance_vessel_shivas_vessel:GetModifierHPRegenAmplify_Percentage()
	return self.hp_reduction_heal
end

function modifier_item_radiance_vessel_shivas_vessel:GetModifierLifestealRegenAmplify_Percentage()
	return self.hp_reduction_heal
end

function modifier_item_radiance_vessel_shivas_vessel:GetEffectName()
	return "particles/items4_fx/spirit_vessel_damage.vpcf"
end

function modifier_item_radiance_vessel_shivas_vessel:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end