LinkLuaModifier( "modifier_bristleback_quill_spray_lua", "heroes/bristleback/bristleback_quill_spray_lua.lua", LUA_MODIFIER_MOTION_NONE )

bristleback_quill_spray_lua = class({})

function bristleback_quill_spray_lua:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("radius")
end

function bristleback_quill_spray_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then return "bristleback_quill_spray_30lvl" end
	return "bristleback_quill_spray"
end

function bristleback_quill_spray_lua:OnSpellStart(ignore_warpath, reflected)
	local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_quill_spray.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	ParticleManager:ReleaseParticleIndex(particle)
	self:GetCaster():EmitSound("Hero_Bristleback.QuillSpray.Cast")
	local radius = self:GetSpecialValueFor("radius")
	local quill_stack_duration = self:GetSpecialValueFor("quill_stack_duration")
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _,unit in pairs(units) do
		unit:AddNewModifier(self:GetCaster(), self, "modifier_bristleback_quill_spray_lua", {duration = quill_stack_duration * (1 - unit:GetStatusResistance()), reflected = reflected})
	end
	self.bristleback_warpath_lua = self:GetCaster():FindAbilityByName("bristleback_warpath_lua")
	if not ignore_warpath and self.bristleback_warpath_lua:GetLevel() > 0 then
		self.bristleback_warpath_lua:AddStack()
	end
end

function bristleback_quill_spray_lua:ApplyMod(target)
	local quill_stack_duration = self:GetSpecialValueFor("quill_stack_duration")
	target:AddNewModifier(self:GetCaster(), self, "modifier_bristleback_quill_spray_lua", {duration = quill_stack_duration * (1 - target:GetStatusResistance())})
end

modifier_bristleback_quill_spray_lua = class({})
--Classifications template
function modifier_bristleback_quill_spray_lua:IsHidden()
	return false
end

function modifier_bristleback_quill_spray_lua:IsDebuff()
	return true
end

function modifier_bristleback_quill_spray_lua:IsPurgable()
	return false
end

function modifier_bristleback_quill_spray_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bristleback_quill_spray_lua:IsStunDebuff()
	return false
end

function modifier_bristleback_quill_spray_lua:RemoveOnDeath()
	return true
end

function modifier_bristleback_quill_spray_lua:DestroyOnExpire()
	return true
end

function modifier_bristleback_quill_spray_lua:OnCreated(data)
	self.quill_stack_duration = self:GetAbility():GetSpecialValueFor("quill_stack_duration")
	self.quill_base_damage = self:GetAbility():GetSpecialValueFor("quill_base_damage")
	self.quill_stack_damage = self:GetAbility():GetSpecialValueFor("quill_stack_damage")
	self.max_damage = self:GetAbility():GetSpecialValueFor("max_damage")
	if not IsServer() then
		return
	end
	self:SetStackCount(1)
	if self:GetParent():IsAttackImmune() then return end
	local damage = min(self.quill_base_damage + self.quill_stack_damage * self:GetStackCount(), self.max_damage) 

	local damage_flags = DOTA_DAMAGE_FLAG_NONE
	if data.reflected then
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL
	end
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = damage,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		damage_flags = damage_flags,
		ability = self:GetAbility()
	})
	local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_quill_spray_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(particle)
    self:GetParent():EmitSound("Hero_Bristleback.QuillSpray.Target")
	self.tbl = {}
	table.insert(self.tbl, GameRules:GetGameTime())
	self:StartIntervalThink(FrameTime())
	if self:GetAbility():bIsUpgraded() then
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = 0.1})
	end
end

function modifier_bristleback_quill_spray_lua:OnRefresh(data)
	if not IsServer() then
		return
	end
	self:IncrementStackCount()
	table.insert(self.tbl, GameRules:GetGameTime())
	if self:GetParent():IsAttackImmune() then return end
	local damage = min(self.quill_base_damage + self.quill_stack_damage * self:GetStackCount(), self.max_damage) 
	local damage_flags = DOTA_DAMAGE_FLAG_NONE
	if data.reflected then
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL
	end
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = damage,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		damage_flags = damage_flags,
		ability = self:GetAbility()
	})
	local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_quill_spray_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(particle)
    self:GetParent():EmitSound("Hero_Bristleback.QuillSpray.Target")
	if self:GetAbility():bIsUpgraded() then
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = 0.1 * (1 - self:GetParent():GetStatusResistance())})
	end
end

function modifier_bristleback_quill_spray_lua:OnIntervalThink()
	while true do
		local tbl = self.tbl[1]
		if tbl and tbl + self.quill_stack_duration < GameRules:GetGameTime() then
			self:DecrementStackCount()
			table.remove(self.tbl, 1)
			if #self.tbl <= 0 then
				self:Destroy()
			end
		else
			break
		end
	end
end