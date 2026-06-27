pudge_rot_lua = class({})

function pudge_rot_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "pudge_rot_30lvl"
    end
    return "pudge_rot"
end

function pudge_rot_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return self:GetSpecialValueFor( "rot_radius" ) + 100 * self:GetCaster():GetModifierStackCount("modifier_pudge_innate_graft_flesh", self:GetCaster())
	end
	return self:GetSpecialValueFor( "rot_radius" )
end

function pudge_rot_lua:ResetToggleOnRespawn() 
	return true 
end

function pudge_rot_lua:ProcsMagicStick() 
	return false
end

function pudge_rot_lua:OnToggle()
	if not IsServer() then return end
   	if self:GetToggleState() then
		self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_pudge_rot_lua", {} )
		self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_pudge_rotten_core_lua", {destroy = false} )
   	else
		self:GetCaster():RemoveModifierByName("modifier_pudge_rot_lua")
		self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_pudge_rotten_core_lua", {destroy = true} )
	end
end

LinkLuaModifier( "modifier_pudge_rot_lua", "heroes/pudge/pudge_rot_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pudge_rotten_core_lua", "heroes/pudge/pudge_rot_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pudge_rot_lua_aura_effect", "heroes/pudge/pudge_rot_lua", LUA_MODIFIER_MOTION_NONE )

modifier_pudge_rot_lua = class({})
--Classifications template
function modifier_pudge_rot_lua:IsHidden()
	return false
end

function modifier_pudge_rot_lua:IsDebuff()
	return true
end

function modifier_pudge_rot_lua:IsPurgable()
	return false
end

function modifier_pudge_rot_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_pudge_rot_lua:IsStunDebuff()
	return false
end

function modifier_pudge_rot_lua:RemoveOnDeath()
	return true
end

function modifier_pudge_rot_lua:DestroyOnExpire()
	return true
end

function modifier_pudge_rot_lua:OnCreated()
	if not IsServer() then
		return
	end
	EmitSoundOn("Hero_Pudge.Rot", self:GetCaster())
	self:GetParent():StartGesture(ACT_DOTA_CAST_ABILITY_ROT)
	self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_pudge/pudge_rot.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(self:GetAuraRadius(), 1, self:GetAuraRadius()))
    self:AddParticle(self.pfx, false, false, -1, false, false)  
	self.rot_tick = self:GetAbility():GetSpecialValueFor( "rot_tick" )
	self:StartIntervalThink(self.rot_tick)
end

function modifier_pudge_rot_lua:OnIntervalThink()
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(self:GetAuraRadius(), 1, self:GetAuraRadius()))
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self:GetAbility():GetSpecialValueFor( "rot_damage" ) * self.rot_tick,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NON_LETHAL,
		ability = self:GetAbility()
	})
end

function modifier_pudge_rot_lua:OnDestroy()
	if not IsServer() then
		return
	end
	StopSoundOn("Hero_Pudge.Rot", self:GetCaster())
end
--------------------------------------------------------------------------------
-- Aura Effects
function modifier_pudge_rot_lua:IsAura()
	return true
end

function modifier_pudge_rot_lua:GetModifierAura()
	return "modifier_pudge_rot_lua_aura_effect"
end

function modifier_pudge_rot_lua:GetAuraRadius()
	if self:GetAbility():bIsUpgraded() then
		return self:GetAbility():GetSpecialValueFor( "rot_radius" ) + 100 * self:GetParent():GetModifierStackCount("modifier_pudge_innate_graft_flesh", self:GetParent())
	end
	return self:GetAbility():GetSpecialValueFor( "rot_radius" )
end

function modifier_pudge_rot_lua:GetAuraDuration()
	return 0.5
end

function modifier_pudge_rot_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_pudge_rot_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_pudge_rot_lua:GetAuraSearchFlags()
	return 0
end

modifier_pudge_rot_lua_aura_effect = class({})
--Classifications template
function modifier_pudge_rot_lua_aura_effect:IsHidden()
	return false
end

function modifier_pudge_rot_lua_aura_effect:IsDebuff()
	return true
end

function modifier_pudge_rot_lua_aura_effect:IsPurgable()
	return false
end

function modifier_pudge_rot_lua_aura_effect:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_pudge_rot_lua_aura_effect:IsStunDebuff()
	return false
end

function modifier_pudge_rot_lua_aura_effect:RemoveOnDeath()
	return true
end

function modifier_pudge_rot_lua_aura_effect:DestroyOnExpire()
	return true
end

function modifier_pudge_rot_lua_aura_effect:OnCreated()
	if not IsServer() then
		return
	end
	self.rot_tick = self:GetAbility():GetSpecialValueFor( "rot_tick" )
	self:StartIntervalThink(self.rot_tick)
end

function modifier_pudge_rot_lua_aura_effect:OnIntervalThink()
	if self:GetParent():IsCreep() and (self:GetParent():GetTeamNumber() ~= DOTA_TEAM_NEUTRALS) then
		if (self:GetCaster():GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D() > 1200 then
			return
		end
	end
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self:GetAbility():GetSpecialValueFor( "rot_damage" ) * self.rot_tick,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	})
end

function modifier_pudge_rot_lua_aura_effect:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_pudge_rot_lua_aura_effect:GetModifierHealAmplify_PercentageTarget()
	return -self:GetAbility():GetSpecialValueFor( "scepter_rot_regen_reduction_pct" )
end

function modifier_pudge_rot_lua_aura_effect:GetModifierHPRegenAmplify_Percentage()
	return -self:GetAbility():GetSpecialValueFor( "scepter_rot_regen_reduction_pct" )
end

function modifier_pudge_rot_lua_aura_effect:GetModifierMoveSpeedBonus_Percentage()
	return self:GetAbility():GetSpecialValueFor( "rot_slow" )
end

modifier_pudge_rotten_core_lua = class({})
function modifier_pudge_rotten_core_lua:IsHidden() return false end
function modifier_pudge_rotten_core_lua:IsDebuff() return false end
function modifier_pudge_rotten_core_lua:IsPurgable() return false end
function modifier_pudge_rotten_core_lua:IsPurgeException() return false end
function modifier_pudge_rotten_core_lua:IsStunDebuff() return false end
function modifier_pudge_rotten_core_lua:RemoveOnDeath() return true end
function modifier_pudge_rotten_core_lua:DestroyOnExpire() return true end

function modifier_pudge_rotten_core_lua:OnCreated(data)
	self.attack_damage_per_stack = self:GetAbility():GetSpecialValueFor("attack_damage_per_stack")
	self.max_total_stacks = self:GetAbility():GetSpecialValueFor("max_total_stacks")
	self.stacks_decrement_per_rot_off_tick = self:GetAbility():GetSpecialValueFor("stacks_decrement_per_rot_off_tick")
	self.attack_damage_per_second_tooltip = self:GetAbility():GetSpecialValueFor("attack_damage_per_second_tooltip")
	self.max_bonus_damage_tooltip = self:GetAbility():GetSpecialValueFor("max_bonus_damage_tooltip")
	self.time_for_max_stacks_tooltip = self:GetAbility():GetSpecialValueFor("time_for_max_stacks_tooltip")
	self.time_for_decay_tooltip = self:GetAbility():GetSpecialValueFor("time_for_decay_tooltip")

	self.rot_tick = self:GetAbility():GetSpecialValueFor( "rot_tick" )
	if not IsServer() then return end

	self.destroy = data.destroy == 0
	self:StartIntervalThink(self.rot_tick)
end

function modifier_pudge_rotten_core_lua:OnRefresh(data)
	self.attack_damage_per_stack = self:GetAbility():GetSpecialValueFor("attack_damage_per_stack")
	self.max_total_stacks = self:GetAbility():GetSpecialValueFor("max_total_stacks")
	self.stacks_decrement_per_rot_off_tick = self:GetAbility():GetSpecialValueFor("stacks_decrement_per_rot_off_tick")
	self.attack_damage_per_second_tooltip = self:GetAbility():GetSpecialValueFor("attack_damage_per_second_tooltip")
	self.max_bonus_damage_tooltip = self:GetAbility():GetSpecialValueFor("max_bonus_damage_tooltip")
	self.time_for_max_stacks_tooltip = self:GetAbility():GetSpecialValueFor("time_for_max_stacks_tooltip")
	self.time_for_decay_tooltip = self:GetAbility():GetSpecialValueFor("time_for_decay_tooltip")

	self.rot_tick = self:GetAbility():GetSpecialValueFor( "rot_tick" )
	if not IsServer() then return end

	self.destroy = data.destroy == 0
end

function modifier_pudge_rotten_core_lua:OnIntervalThink()
	if not self.destroy then
		self:SetStackCount(self:GetStackCount() - self.time_for_max_stacks_tooltip)
		if self:GetStackCount() <= 0 then
			self:Destroy()
		end
	else
		self:SetStackCount(min(self:GetStackCount() + 1, self.max_total_stacks))
	end
end

function modifier_pudge_rotten_core_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_pudge_rotten_core_lua:GetModifierBaseDamageOutgoing_Percentage()
	return self:GetStackCount() * self.attack_damage_per_stack
end