huskar_berserkers_blood_lua = class({})

function huskar_berserkers_blood_lua:GetBehavior()
	if self:GetSpecialValueFor("activatable") > 0 then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET
	end
	return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function huskar_berserkers_blood_lua:GetAbilityTextureName()
	return "huskar_berserkers_blood"
end

function huskar_berserkers_blood_lua:GetHealthCost(iLevel)
	if self:GetSpecialValueFor("activatable") == 1 then
		return self:GetCaster():GetHealth() * self:GetSpecialValueFor("activation_healthcost_pct") / 100 * (1 - self:GetCaster():GetBaseMagicalResistanceValue() / 100)
	end
end

function huskar_berserkers_blood_lua:GetCooldown(iLevel)
	if self:GetSpecialValueFor("activatable") == 1 then
		return self:GetSpecialValueFor("activation_cooldown")
	end
end

function huskar_berserkers_blood_lua:OnUpgrade()
	if not self.huskar_berserkers_blood_lua_second_30lvl and self:bIsUpgraded() then
		self.huskar_berserkers_blood_lua_second_30lvl = true
		local abi = self:GetCaster():AddAbility("huskar_berserkers_blood_lua_second")
		abi:SetLevel(self:GetLevel())
		self:GetCaster():SwapAbilities("generic_hidden", "huskar_berserkers_blood_lua_second", false, true)
	end
end

function huskar_berserkers_blood_lua:OnSpellStart()
	local before = #self:GetCaster():FindAllModifiers()
	self:GetCaster():Purge(false, true, false, false, false)
	local count = before - #self:GetCaster():FindAllModifiers()
	local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_huskar_cauterize_delay_lua", {duration = self:GetSpecialValueFor("activation_delay"), count = count})
	mod:SetStackCount(self:GetHealthCost(self:GetLevel()))
end

function huskar_berserkers_blood_lua:GetIntrinsicModifierName()
	return "modifier_huskar_berserkers_blood_lua"
end

LinkLuaModifier( "modifier_huskar_berserkers_blood_lua", "heroes/huskar/huskar_berserkers_blood_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_huskar_cauterize_delay_lua", "heroes/huskar/huskar_berserkers_blood_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_huskar_berserkers_blood_lua_active", "heroes/huskar/huskar_berserkers_blood_lua", LUA_MODIFIER_MOTION_NONE )

modifier_huskar_berserkers_blood_lua = class({})
--Classifications template
function modifier_huskar_berserkers_blood_lua:IsHidden()
	return true
end

function modifier_huskar_berserkers_blood_lua:IsDebuff()
	return false
end

function modifier_huskar_berserkers_blood_lua:IsPurgable()
	return false
end

function modifier_huskar_berserkers_blood_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_huskar_berserkers_blood_lua:IsStunDebuff()
	return false
end

function modifier_huskar_berserkers_blood_lua:RemoveOnDeath()
	return false
end

function modifier_huskar_berserkers_blood_lua:DestroyOnExpire()
	return false
end

function modifier_huskar_berserkers_blood_lua:OnCreated()
	self.ability	= self:GetAbility()
	self.caster		= self:GetCaster()
	self.parent		= self:GetParent()
	
	-- AbilitySpecials
	self.maximum_attack_speed		= self.ability:GetSpecialValueFor("maximum_attack_speed")
	self.maximum_health_regen		= self.ability:GetSpecialValueFor("maximum_health_regen")
	self.hp_threshold_max 			= self.ability:GetSpecialValueFor("hp_threshold_max")
	self.maximum_resistance 		= self.ability:GetSpecialValueFor("maximum_magic_resist")
	self.crimson_priest_duration	= self.ability:GetSpecialValueFor("crimson_priest_duration")

	self.range 					= 100 - self.hp_threshold_max
	
	self.max_size = 35
	
	if not IsServer() then return end

	self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_huskar/huskar_berserkers_blood.vpcf", PATTACH_POINT_FOLLOW, self.parent )
	self:AddParticle(self.particle, false, false, -1, false, false)
	self:SetStackCount(0)

	self:StartIntervalThink(FrameTime())
end

function modifier_huskar_berserkers_blood_lua:OnIntervalThink()
	local pct = (1 - math.max((self:GetParent():GetHealthPercent() - self.hp_threshold_max) / self.range, 0)) * 100
	ParticleManager:SetParticleControl(self.particle, 1, Vector(pct,0,0))
end

function modifier_huskar_berserkers_blood_lua:OnRefresh()
	self.maximum_attack_speed		= self.ability:GetSpecialValueFor("maximum_attack_speed")
	self.maximum_health_regen		= self.ability:GetSpecialValueFor("maximum_health_regen")
	self.hp_threshold_max 			= self.ability:GetSpecialValueFor("hp_threshold_max")
	self.maximum_resistance 		= self.ability:GetSpecialValueFor("maximum_magic_resist")

	self.range 						= 100 - self.hp_threshold_max
end

function modifier_huskar_berserkers_blood_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_huskar_berserkers_blood_lua:GetModifierConstantHealthRegen()
	if self:GetParent():PassivesDisabled() then return end
	if self:GetStackCount() == 1 then
		return self:GetParent():GetStrength() * self.maximum_health_regen * 0.01
	end
	local pct = math.max((self:GetParent():GetHealthPercent() - self.hp_threshold_max) / self.range, 0)
	return self:GetParent():GetStrength() * self.maximum_health_regen * 0.01 * (1 - pct)
end

function modifier_huskar_berserkers_blood_lua:GetModifierMagicalResistanceBonus()
	if self:GetParent():PassivesDisabled() then return end
	if self:GetStackCount() == 1 then
		return self.maximum_resistance
	end
	local pct = math.max((self:GetParent():GetHealthPercent() - self.hp_threshold_max) / self.range, 0)
	return self.maximum_resistance * (1 - pct)
end

function modifier_huskar_berserkers_blood_lua:GetModifierAttackSpeedBonus_Constant()
	if self:GetParent():PassivesDisabled() then return end
	if self:GetStackCount() == 1 then
		return self.maximum_attack_speed
	end
	local pct = math.max((self:GetParent():GetHealthPercent() - self.hp_threshold_max) / self.range, 0)
	return self.maximum_attack_speed * (1 - pct)
end

modifier_huskar_berserkers_blood_lua_active = class({})
--Classifications template
function modifier_huskar_berserkers_blood_lua_active:IsHidden()
	return true
end

function modifier_huskar_berserkers_blood_lua_active:IsDebuff()
	return false
end

function modifier_huskar_berserkers_blood_lua_active:IsPurgable()
	return false
end

function modifier_huskar_berserkers_blood_lua_active:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_huskar_berserkers_blood_lua_active:IsStunDebuff()
	return false
end

function modifier_huskar_berserkers_blood_lua_active:RemoveOnDeath()
	return true
end

function modifier_huskar_berserkers_blood_lua_active:DestroyOnExpire()
	return true
end

function modifier_huskar_berserkers_blood_lua_active:OnCreated()
	if not IsServer() then
		return
	end
	self:OnIntervalThink()
	self:StartIntervalThink(FrameTime())
end

function modifier_huskar_berserkers_blood_lua_active:OnIntervalThink()
	local damage = self:GetParent():GetHealthRegen() * FrameTime() + self:GetCaster():GetMaxHealth() * 0.005
	self:GetParent():SetHealth(max(self:GetParent():GetHealth() - damage, 1))
end

modifier_huskar_cauterize_delay_lua = class({})
function modifier_huskar_cauterize_delay_lua:IsHidden() return false end
function modifier_huskar_cauterize_delay_lua:IsDebuff() return false end
function modifier_huskar_cauterize_delay_lua:IsPurgable() return false end
function modifier_huskar_cauterize_delay_lua:IsPurgeException() return false end
function modifier_huskar_cauterize_delay_lua:IsStunDebuff() return false end
function modifier_huskar_cauterize_delay_lua:RemoveOnDeath() return true end
function modifier_huskar_cauterize_delay_lua:DestroyOnExpire() return true end
function modifier_huskar_cauterize_delay_lua:OnCreated(data)
	if not IsServer() then return end
	self.count = data.count
end

function modifier_huskar_cauterize_delay_lua:OnDestroy()
	if not IsServer() then return end
	print(self.count * self:GetCaster():GetMaxHealth() * self:GetAbility():GetSpecialValueFor("activation_heal_pct_per_debuff") / 100)
	local heal = self:GetStackCount() + self.count * self:GetCaster():GetMaxHealth() * self:GetAbility():GetSpecialValueFor("activation_heal_pct_per_debuff") / 100
	self:GetParent():Heal(heal, self:GetAbility())
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self:GetParent(), heal, nil)
	self:GetParent():EmitSound("Hero_Omniknight.Purification")
	local particle_2 = ParticleManager:CreateParticle("particles/items2_fx/mekanism_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(particle_2, 0, self:GetCaster():GetAbsOrigin())
	ParticleManager:SetParticleControl(particle_2, 1, self:GetParent():GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(particle_2)
end

function modifier_huskar_cauterize_delay_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DISABLE_HEALING
	}
end

function modifier_huskar_cauterize_delay_lua:GetDisableHealing()
	return 1
end

huskar_berserkers_blood_lua_second = class({})

function huskar_berserkers_blood_lua_second:ResetToggleOnRespawn()
	return true
end

function huskar_berserkers_blood_lua_second:OnToggle()
	if self:GetToggleState() then
		local mod = self:GetCaster():FindModifierByName("modifier_huskar_berserkers_blood_lua")
		if mod then
			mod:SetStackCount(1)
		end
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_huskar_berserkers_blood_lua_active", {})
	else
		local mod = self:GetCaster():FindModifierByName("modifier_huskar_berserkers_blood_lua")
		if mod then
			mod:SetStackCount(0)
		end
		self:GetCaster():RemoveModifierByName("modifier_huskar_berserkers_blood_lua_active")
	end
end