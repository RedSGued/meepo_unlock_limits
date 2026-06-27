LinkLuaModifier( "modifier_bristleback_viscous_nasal_goo_lua", "heroes/bristleback/bristleback_viscous_nasal_goo_lua.lua", LUA_MODIFIER_MOTION_NONE )

bristleback_viscous_nasal_goo_lua = class({})

function bristleback_viscous_nasal_goo_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then return "bristleback_viscous_nasal_goo_30lvl" end
	return "bristleback_viscous_nasal_goo"
end

function bristleback_viscous_nasal_goo_lua:OnSpellStart(target, ignore_warpath, vLocation)
	local count = 1
	if not target then
		target = self:GetCursorTarget()
		if self:bIsUpgraded() then
			count = 3
		end
	end
	local info = {
		Target = target,
		Ability = self,
		EffectName = "particles/units/heroes/hero_bristleback/bristleback_viscous_nasal_goo.vpcf",
		iMoveSpeed = self:GetSpecialValueFor("goo_speed"),
	}
	if vLocation then
		info.vSourceLoc = vLocation
	else
		info.Source = self:GetCaster()
	end

	EmitSoundOn( "Hero_Bristleback.ViscousGoo.Cast", self:GetCaster() )
    self.bristleback_warpath_lua = self:GetCaster():FindAbilityByName("bristleback_warpath_lua")
	for i=1,count do
		ProjectileManager:CreateTrackingProjectile(info)
		if not ignore_warpath and self.bristleback_warpath_lua:GetLevel() > 0 then
			self.bristleback_warpath_lua:AddStack()
		end
	end
end

function bristleback_viscous_nasal_goo_lua:OnProjectileHit( hTarget, vLocation )
	if not hTarget then
		return
	end
	hTarget:AddNewModifier(self:GetCaster(), self, "modifier_bristleback_viscous_nasal_goo_lua", { duration = self:GetSpecialValueFor("goo_duration") * (1 - hTarget:GetStatusResistance()) })
	EmitSoundOn( "Hero_Bristleback.ViscousGoo.Target", hTarget )
end

modifier_bristleback_viscous_nasal_goo_lua = class({})
--Classifications template
function modifier_bristleback_viscous_nasal_goo_lua:IsHidden()
	return false
end

function modifier_bristleback_viscous_nasal_goo_lua:IsDebuff()
	return true
end

function modifier_bristleback_viscous_nasal_goo_lua:IsPurgable()
	return true
end

function modifier_bristleback_viscous_nasal_goo_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bristleback_viscous_nasal_goo_lua:IsStunDebuff()
	return false
end

function modifier_bristleback_viscous_nasal_goo_lua:RemoveOnDeath()
	return true
end

function modifier_bristleback_viscous_nasal_goo_lua:DestroyOnExpire()
	return true
end

function modifier_bristleback_viscous_nasal_goo_lua:OnCreated()
	self.base_armor = self:GetAbility():GetSpecialValueFor("base_armor") * -1
	self.armor_per_stack = self:GetAbility():GetSpecialValueFor("armor_per_stack") * -1
	self.base_move_slow = self:GetAbility():GetSpecialValueFor("base_move_slow") * -1
	self.move_slow_per_stack = self:GetAbility():GetSpecialValueFor("move_slow_per_stack") * -1
	self.stack_limit = self:GetAbility():GetSpecialValueFor("stack_limit")
	self.goo_duration = self:GetAbility():GetSpecialValueFor("goo_duration")
	if not IsServer() then
		return
	end
	self:SetStackCount(1)
	self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_viscous_nasal_stack.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
  	ParticleManager:SetParticleControl(self.particle, 1, Vector(0, self:GetStackCount(), 0))
  	self:AddParticle(self.particle, false, false, -1, false, false)
end

function modifier_bristleback_viscous_nasal_goo_lua:OnRefresh()
	self.base_armor = self:GetAbility():GetSpecialValueFor("base_armor") * -1
	self.armor_per_stack = self:GetAbility():GetSpecialValueFor("armor_per_stack") * -1
	self.base_move_slow = self:GetAbility():GetSpecialValueFor("base_move_slow") * -1
	self.move_slow_per_stack = self:GetAbility():GetSpecialValueFor("move_slow_per_stack") * -1
	self.stack_limit = self:GetAbility():GetSpecialValueFor("stack_limit")
	if not IsServer() then
		return
	end
	self:SetStackCount(min(self.stack_limit, self:GetStackCount() + 1))
	ParticleManager:SetParticleControl(self.particle, 1, Vector(0, self:GetStackCount(), 0))
end

function modifier_bristleback_viscous_nasal_goo_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}
end

function modifier_bristleback_viscous_nasal_goo_lua:GetModifierPhysicalArmorBonus()
	return self.base_armor + self:GetStackCount() * self.armor_per_stack
end

function modifier_bristleback_viscous_nasal_goo_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.base_move_slow + self:GetStackCount() * self.move_slow_per_stack
end

function modifier_bristleback_viscous_nasal_goo_lua:GetEffectName()
	return "particles/units/heroes/hero_bristleback/bristleback_viscous_nasal_goo_debuff.vpcf"
end

function modifier_bristleback_viscous_nasal_goo_lua:GetStatusEffectName()
	return "particles/status_fx/status_effect_goo.vpcf"
end

function modifier_bristleback_viscous_nasal_goo_lua:StatusEffectPriority()
  return 10
end
