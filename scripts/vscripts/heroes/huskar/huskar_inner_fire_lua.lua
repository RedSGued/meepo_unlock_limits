huskar_inner_fire_lua = class({})

function huskar_inner_fire_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "huskar_inner_fire_30lvl"
	end
	return "huskar_inner_fire"
end

function huskar_inner_fire_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.huskar_burning_spear_30lvl and hUpgradeAbility:GetAbilityName() == "huskar_burning_spear" and hUpgradeAbility:bIsUpgraded() then
		self.huskar_burning_spear_30lvl = true
		local abi = self:GetCaster():AddAbility("huskar_burning_spear_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("huskar_burning_spear", "huskar_burning_spear_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_huskar_burning_spear_30lvl", {})
	end
	if not self.huskar_life_break_30lvl and hUpgradeAbility:GetAbilityName() == "huskar_life_break" and hUpgradeAbility:bIsUpgraded() then
		self.huskar_life_break_30lvl = true
		local abi = self:GetCaster():AddAbility("huskar_life_break_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("huskar_life_break", "huskar_life_break_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_huskar_life_break_30lvl", {})
	end
end

function huskar_inner_fire_lua:GetHealthCost(iLevel)
	return self:GetSpecialValueFor("health_cost")
end

function huskar_inner_fire_lua:OnSpellStart()
	local particle_cast = "particles/units/heroes/hero_huskar/huskar_inner_fire.vpcf"

    -- Create Particle
    local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_POINT_FOLLOW, self:GetCaster() )
    ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetOrigin() )
    ParticleManager:ReleaseParticleIndex( effect_cast )

	EmitSoundOn("Hero_Huskar.Inner_Fire.Cast", self:GetCaster())
	local knockback_distance = self:GetSpecialValueFor("knockback_distance")
	local _damage = self:GetSpecialValueFor("damage")
	if self:bIsUpgraded() then
		_damage = _damage + self:GetCaster():GetHealth() * 0.5
	end
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _,unit in pairs(units) do

		local damage = ApplyDamage({
			victim = unit,
			attacker = self:GetCaster(),
			damage = _damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = 0,
			ability = self
		})
		unit:AddNewModifier(self:GetCaster(), self, "modifier_huskar_inner_fire_lua", {duration = self:GetSpecialValueFor("disarm_duration") * (1 - unit:GetStatusResistance())})
		
		local direction = (unit:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized()
		local actul_dis = knockback_distance - (unit:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D()
		unit:AddNewModifier(self:GetCaster(), self, "modifier_generic_arc_lua", {
			dir_x = direction.x,
			dir_y = direction.y,
			distance = actul_dis,
			duration = 1,
			activity = ACT_DOTA_FLAIL
		})
		if self:GetCaster():HasModifier("modifier_item_aghanims_shard") then
			if unit:IsCreep() then
				self:GetCaster():Heal(damage * 0.1, self)
			else
				self:GetCaster():Heal(damage * 0.5, self)
			end
		end
	end
end

LinkLuaModifier("modifier_huskar_inner_fire_lua", "heroes/huskar/huskar_inner_fire_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_huskar_life_break_30lvl", "heroes/huskar/huskar_inner_fire_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_huskar_burning_spear_30lvl", "heroes/huskar/huskar_inner_fire_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_huskar_life_break_30lvl_tmp_invul", "heroes/huskar/huskar_inner_fire_lua.lua", LUA_MODIFIER_MOTION_NONE)

modifier_huskar_inner_fire_lua = class({})
--Classifications template
function modifier_huskar_inner_fire_lua:IsHidden()
	return true
end

function modifier_huskar_inner_fire_lua:IsDebuff()
	return true
end

function modifier_huskar_inner_fire_lua:IsPurgable()
	return true
end

function modifier_huskar_inner_fire_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_huskar_inner_fire_lua:IsStunDebuff()
	return false
end

function modifier_huskar_inner_fire_lua:RemoveOnDeath()
	return true
end

function modifier_huskar_inner_fire_lua:DestroyOnExpire()
	return true
end

function modifier_huskar_inner_fire_lua:OnCreated()
	if not IsServer() then
		return
	end
	self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_silence", {duration = self:GetDuration()})
end

function modifier_huskar_inner_fire_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_huskar_inner_fire_lua:GetModifierMoveSpeedBonus_Percentage()
	return -self:GetAbility():GetSpecialValueFor("movement_slow_pct")
end

modifier_huskar_burning_spear_30lvl = class({})
--Classifications template
function modifier_huskar_burning_spear_30lvl:IsHidden()
	return true
end

function modifier_huskar_burning_spear_30lvl:IsDebuff()
	return false
end

function modifier_huskar_burning_spear_30lvl:IsPurgable()
	return false
end

function modifier_huskar_burning_spear_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_huskar_burning_spear_30lvl:IsStunDebuff()
	return false
end

function modifier_huskar_burning_spear_30lvl:RemoveOnDeath()
	return false
end

function modifier_huskar_burning_spear_30lvl:DestroyOnExpire()
	return false
end

function modifier_huskar_burning_spear_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH
	}
end

function modifier_huskar_burning_spear_30lvl:CustomOnDeath(data)
	if data.attacker == self:GetParent() and data.inflictor:GetAbilityName() == "huskar_burning_spear_30lvl" then
		if data.unit:IsRealHero() then
			self:GetParent():Heal(self:GetParent():GetMaxHealth(), self:GetAbility())
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self:GetParent(), self:GetParent():GetMaxHealth(), nil)
		end
	end
end

modifier_huskar_life_break_30lvl = class({})
--Classifications template
function modifier_huskar_life_break_30lvl:IsHidden()
	return true
end

function modifier_huskar_life_break_30lvl:IsDebuff()
	return false
end

function modifier_huskar_life_break_30lvl:IsPurgable()
	return false
end

function modifier_huskar_life_break_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_huskar_life_break_30lvl:IsStunDebuff()
	return false
end

function modifier_huskar_life_break_30lvl:RemoveOnDeath()
	return false
end

function modifier_huskar_life_break_30lvl:DestroyOnExpire()
	return false
end

function modifier_huskar_life_break_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_START
	}
end

function modifier_huskar_life_break_30lvl:CustomOnAbilityStart(data)
	if data.unit == self:GetParent() and data.ability:GetAbilityName() == "huskar_life_break_30lvl" then
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_huskar_life_break_30lvl_tmp_invul", {})
	end
end

modifier_huskar_life_break_30lvl_tmp_invul = class({})
--Classifications template
function modifier_huskar_life_break_30lvl_tmp_invul:IsHidden()
	return true
end

function modifier_huskar_life_break_30lvl_tmp_invul:IsDebuff()
	return false
end

function modifier_huskar_life_break_30lvl_tmp_invul:IsPurgable()
	return false
end

function modifier_huskar_life_break_30lvl_tmp_invul:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_huskar_life_break_30lvl_tmp_invul:IsStunDebuff()
	return false
end

function modifier_huskar_life_break_30lvl_tmp_invul:RemoveOnDeath()
	return true
end

function modifier_huskar_life_break_30lvl_tmp_invul:DestroyOnExpire()
	return true
end

function modifier_huskar_life_break_30lvl_tmp_invul:OnCreated()
	if not IsServer() then
		return
	end
	EmitSoundOn("Hero_Dazzle.Shallow_Grave", self:GetCaster())
	self:StartIntervalThink(FrameTime())
end

function modifier_huskar_life_break_30lvl_tmp_invul:OnIntervalThink()
	if self:GetAbility():IsInAbilityPhase() then
		return
	end
	if self:GetParent():HasModifier("modifier_huskar_life_break_charge") then
		self.abi_casted = true
		return
	end
	if self.abi_casted then
		self:SetDuration(1, true)
		self:StartIntervalThink(-1)
		return
	end
	self:Destroy()
end

function modifier_huskar_life_break_30lvl_tmp_invul:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MIN_HEALTH
	}
end

function modifier_huskar_life_break_30lvl_tmp_invul:GetMinHealth()
	return 1
end

function modifier_huskar_life_break_30lvl_tmp_invul:GetEffectName()
	return "particles/units/heroes/hero_dazzle/dazzle_shallow_grave.vpcf"
end

function modifier_huskar_life_break_30lvl_tmp_invul:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end