faceless_void_time_lock_lua = class({})
LinkLuaModifier( "modifier_faceless_void_time_lock_lua_handle", "heroes/faceless_void/faceless_void_time_lock_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_faceless_void_time_dilation_30lvl", "heroes/faceless_void/faceless_void_time_lock_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_faceless_void_time_dilation_30lvl_buff", "heroes/faceless_void/faceless_void_time_lock_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_chronosphere_checker", "heroes/faceless_void/modifier_chronosphere_checker", LUA_MODIFIER_MOTION_NONE )

function faceless_void_time_lock_lua:Spawn()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), nil, "modifier_chronosphere_checker", {})
end

function faceless_void_time_lock_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return 800
	end
	return 0
end

function faceless_void_time_lock_lua:GetCooldown(iLevel)
	if self:bIsUpgraded() then
		return 90
	end
	return 0
end

function faceless_void_time_lock_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET
	end
	return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function faceless_void_time_lock_lua:OnSpellStart()
	EmitSoundOn("Hero_FacelessVoid.TimeLockImpact", self:GetCaster())
	local pos = self:GetCaster():GetAbsOrigin()
	for i=0,RandomInt(5, 10) do
		Timers:CreateTimer(0.03 * i,function()
			self:TimeLock_visual(pos + RandomVector(RandomInt(300, 800)))
		end)
	end
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_ANY_ORDER, false)
	for _,unit in pairs(units) do
		self:TimeLock(unit, true, false, true)
	end
end

function faceless_void_time_lock_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "faceless_void_time_lock_30lvl"
	end
	return "faceless_void_time_lock"
end

function faceless_void_time_lock_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.faceless_void_time_dilation_30lvl and hUpgradeAbility:GetAbilityName() == "faceless_void_time_dilation" and hUpgradeAbility:bIsUpgraded() then
		self.faceless_void_time_dilation_30lvl = true
		local abi = self:GetCaster():AddAbility("faceless_void_time_dilation_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("faceless_void_time_dilation", "faceless_void_time_dilation_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_faceless_void_time_dilation_30lvl", {})
	end
	if not self.faceless_void_time_zone_30lvl and hUpgradeAbility:GetAbilityName() == "faceless_void_time_zone" and hUpgradeAbility:bIsUpgraded() then
		self.faceless_void_time_zone_30lvl = true
		local abi = self:GetCaster():AddAbility("faceless_void_time_zone_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		if not hUpgradeAbility:IsActivated() then 
			abi:StartCooldown(abi:GetCooldown(abi:GetLevel()))
		else
			abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		end
		self:GetCaster():SwapAbilities("faceless_void_time_zone", "faceless_void_time_zone_30lvl", false, true)
	end
    if not self.faceless_void_chronosphere_30lvl and hUpgradeAbility:GetAbilityName() == "faceless_void_chronosphere" and hUpgradeAbility:bIsUpgraded() then
		self.faceless_void_chronosphere_30lvl = true
		local abi = self:GetCaster():AddAbility("faceless_void_chronosphere_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		if not hUpgradeAbility:IsActivated() then 
			abi:StartCooldown(abi:GetCooldown(abi:GetLevel()))
		else
			abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		end
		self:GetCaster():SwapAbilities("faceless_void_chronosphere", "faceless_void_chronosphere_30lvl", false, true)
	end
end

function faceless_void_time_lock_lua:GetIntrinsicModifierName()
	return "modifier_faceless_void_time_lock_lua_handle"
end

function faceless_void_time_lock_lua:TimeLock(target, forse, IgnoteStatus, loc_reverse)
	if target.set_in_bash then
		return
	end
	if not target:IsAlive() then
		return
	end
	if target:IsInvulnerable() then
		return
	end
	if forse or RollPercentage(self:GetSpecialValueFor("chance_pct")) then
		target.set_in_bash = true
		local caster = self:GetCaster()
		EmitSoundOn("Hero_FacelessVoid.TimeLockImpact", target)
		
		local nFX = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_time_lock_bash.vpcf", PATTACH_ABSORIGIN, caster)
		ParticleManager:SetParticleControl(nFX, 0, target:GetAbsOrigin() )
		ParticleManager:SetParticleControl(nFX, 1, target:GetAbsOrigin() )
		ParticleManager:SetParticleControlEnt(nFX, 2, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
		ParticleManager:SetParticleControl(nFX, 4, target:GetAbsOrigin() )
		ParticleManager:SetParticleControl(nFX, 5, Vector(1,1,1) )
		ParticleManager:ReleaseParticleIndex(nFX)
		
		local duration = self:GetSpecialValueFor("duration")
		if not IgnoteStatus then
			duration = duration * (1 - target:GetStatusResistance())
		end

		local damage = self:GetSpecialValueFor("damage")
		
		local delay = self:GetSpecialValueFor("delay")

		Timers:CreateTimer(delay, function()
			target.set_in_bash = false
			self:GetCaster().proc_bush = true
			self:GetCaster().loc_reverse = loc_reverse
			if IgnoteStatus then
				self:GetCaster().IgnoteStatus = true
			end
			self:GetCaster():PerformAttack(target, true, true, true, true, false, false, true)
			self:GetCaster().proc_bush = false
			self:GetCaster().IgnoteStatus = false
			self:GetCaster().loc_reverse = false
			target:AddNewModifier(caster, self, "modifier_faceless_void_time_lock_lua_stun", {duration = duration})
		end)
	end
end

function faceless_void_time_lock_lua:TimeLock_visual(position)		
	local nFX = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_time_lock_bash.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	ParticleManager:SetParticleControl(nFX, 0, position )
	ParticleManager:SetParticleControl(nFX, 1, position )
	ParticleManager:SetParticleControlEnt(nFX, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(nFX, 4, position )
	ParticleManager:SetParticleControl(nFX, 5, Vector(1,1,1) )
	ParticleManager:ReleaseParticleIndex(nFX)
end

modifier_faceless_void_time_lock_lua_handle = class({}) 
function modifier_faceless_void_time_lock_lua_handle:IsPurgable()  return false end
function modifier_faceless_void_time_lock_lua_handle:IsDebuff()    return false end
function modifier_faceless_void_time_lock_lua_handle:IsHidden()    return true end


function modifier_faceless_void_time_lock_lua_handle:DeclareFunctions()
    return { 
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL
	}
end

function modifier_faceless_void_time_lock_lua_handle:CustomOnAttackLanded(params)
	if params.attacker == self:GetParent() then
		if self:GetParent():PassivesDisabled() then return end
		if params.target:IsBuilding() then return end
		if self:GetParent():GetTeamNumber() == params.target:GetTeamNumber() then return end
		self:GetAbility():TimeLock(params.target, false, false)
	end
end

function modifier_faceless_void_time_lock_lua_handle:GetModifierProcAttack_BonusDamage_Magical()
	if self:GetCaster().proc_bush then
		return self:GetAbility():GetSpecialValueFor("bonus_damage")
	end
end

LinkLuaModifier( "modifier_faceless_void_time_lock_lua_stun", "heroes/faceless_void/faceless_void_time_lock_lua",LUA_MODIFIER_MOTION_NONE )

modifier_faceless_void_time_lock_lua_stun = class({})
--Classifications template
function modifier_faceless_void_time_lock_lua_stun:IsHidden()
	return false
end

function modifier_faceless_void_time_lock_lua_stun:IsDebuff()
	return true
end

function modifier_faceless_void_time_lock_lua_stun:IsPurgable()
	return false
end

function modifier_faceless_void_time_lock_lua_stun:IsPurgeException()
	return true
end

-- Optional Classifications
function modifier_faceless_void_time_lock_lua_stun:IsStunDebuff()
	return true
end

function modifier_faceless_void_time_lock_lua_stun:RemoveOnDeath()
	return true
end

function modifier_faceless_void_time_lock_lua_stun:DestroyOnExpire()
	return true
end

function modifier_faceless_void_time_lock_lua_stun:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_FROZEN] = true,
	}
end

function modifier_faceless_void_time_lock_lua_stun:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
	}
end

function modifier_faceless_void_time_lock_lua_stun:GetOverrideAnimation( params )
	return ACT_DOTA_DISABLED
end

function modifier_faceless_void_time_lock_lua_stun:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_faceless_void_time_lock_lua_stun:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

modifier_faceless_void_time_dilation_30lvl = class({})
--Classifications template
function modifier_faceless_void_time_dilation_30lvl:IsHidden()
    return true
end

function modifier_faceless_void_time_dilation_30lvl:IsDebuff()
    return false
end

function modifier_faceless_void_time_dilation_30lvl:IsPurgable()
    return false
end

function modifier_faceless_void_time_dilation_30lvl:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_faceless_void_time_dilation_30lvl:IsStunDebuff()
    return false
end

function modifier_faceless_void_time_dilation_30lvl:RemoveOnDeath()
    return false
end

function modifier_faceless_void_time_dilation_30lvl:DestroyOnExpire()
    return false
end

function modifier_faceless_void_time_dilation_30lvl:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    }
end

function modifier_faceless_void_time_dilation_30lvl:CustomOnAbilityFullyCast(data)
    if data.ability == self:GetAbility() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_faceless_void_time_dilation_30lvl_buff", {duration = 3})
    end
end

modifier_faceless_void_time_dilation_30lvl_buff = class({})
--Classifications template
function modifier_faceless_void_time_dilation_30lvl_buff:IsHidden()
    return false
end

function modifier_faceless_void_time_dilation_30lvl_buff:IsDebuff()
    return false
end

function modifier_faceless_void_time_dilation_30lvl_buff:IsPurgable()
    return false
end

function modifier_faceless_void_time_dilation_30lvl_buff:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_faceless_void_time_dilation_30lvl_buff:IsStunDebuff()
    return false
end

function modifier_faceless_void_time_dilation_30lvl_buff:RemoveOnDeath()
    return true
end

function modifier_faceless_void_time_dilation_30lvl_buff:DestroyOnExpire()
    return true
end

function modifier_faceless_void_time_dilation_30lvl_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_faceless_void_time_dilation_30lvl_buff:GetModifierIncomingDamage_Percentage()
    local backtrack_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(backtrack_fx, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(backtrack_fx)
    return -200
end