LinkLuaModifier( "modifier_pangolier_swashbuckle_lua", "heroes/pangolier/pangolier_swashbuckle_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pangolier_swashbuckle_lua_agh", "heroes/pangolier/pangolier_swashbuckle_lua.lua", LUA_MODIFIER_MOTION_NONE )

pangolier_swashbuckle_lua = class({})

function pangolier_swashbuckle_lua:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("dash_range")
end

function pangolier_swashbuckle_lua:GetVectorTargetRange()
	return self:GetSpecialValueFor("range")
end

function pangolier_swashbuckle_lua:OnVectorCastStart(vStartLocation, vDirection)
	self:GetCaster():RemoveModifierByName("modifier_pangolier_gyroshell_lua")
	self:GetCaster():RemoveModifierByName("modifier_pangolier_rollup_lua")
	local dash_speed = self:GetSpecialValueFor("dash_speed")
	local distance = (self:GetCaster():GetAbsOrigin() - vStartLocation):Length2D()
	local direction = (vStartLocation - self:GetCaster():GetAbsOrigin()):Normalized()
	local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_generic_arc_lua", {
		dir_x = direction.x,
		dir_y = direction.y,
		distance = distance,
		duration = distance / dash_speed,
	})
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_swashbuckler_dash.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
	mod:AddParticle(pcf, false, false, -1, false, false)
	mod:SetEndCallback(function( interrupted )
		if interrupted then return end
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pangolier_swashbuckle_lua", {dir_x = vDirection.x, dir_y = vDirection.y})
	end)
end

function pangolier_swashbuckle_lua:Strike(start_point, end_point, with)
    local units = FindUnitsInLine(self:GetCaster():GetTeamNumber(), start_point, end_point, nil, with, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE)
	for _,unit in pairs(units) do
		self:GetCaster():PerformAttack(unit, true, true, true, true, false, false, true)
	end
end

modifier_pangolier_swashbuckle_lua = class({})
function modifier_pangolier_swashbuckle_lua:IsHidden() return true end
function modifier_pangolier_swashbuckle_lua:IsDebuff() return false end
function modifier_pangolier_swashbuckle_lua:IsPurgable() return false end
function modifier_pangolier_swashbuckle_lua:IsPurgeException() return false end
function modifier_pangolier_swashbuckle_lua:IsStunDebuff() return false end
function modifier_pangolier_swashbuckle_lua:RemoveOnDeath() return true end
function modifier_pangolier_swashbuckle_lua:DestroyOnExpire() return true end

function modifier_pangolier_swashbuckle_lua:OnCreated(data)
	if not IsServer() then return end
	self.direction = Vector(data.dir_x, data.dir_y, 0)
	self.damage = self:GetAbility():GetSpecialValueFor("damage") + self:GetCaster():GetAverageTrueAttackDamage(nil) * self:GetAbility():GetSpecialValueFor("attack_damage") / 100
	self.range = self:GetAbility():GetSpecialValueFor("range")
	self.strikes = self:GetAbility():GetSpecialValueFor("strikes")
	self.with = self:GetAbility():GetSpecialValueFor("start_radius")
	self.start_point = self:GetParent():GetAbsOrigin()
	self.end_point = self.start_point + self.direction * self.range
	self:GetCaster():SetForwardVector(self.direction)
	local attack_interval = self:GetAbility():GetSpecialValueFor("attack_interval")
	self:StartIntervalThink(attack_interval)
end

function modifier_pangolier_swashbuckle_lua:OnIntervalThink()
	local nfx = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_swashbuckler.vpcf", PATTACH_POINT, self:GetCaster())
	ParticleManager:SetParticleControl(nfx, 0, self.start_point)
	ParticleManager:SetParticleControl(nfx, 1, self.direction * self.range)
	self:AddParticle(nfx, false, false, -1, false, false)
	self:GetAbility():Strike(self.start_point, self.end_point, self.with)
	self.strikes = self.strikes - 1
	if self.strikes <= 0 then
		self:Destroy()
	end
end

function modifier_pangolier_swashbuckle_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_PROPERTY_OVERRIDE_ATTACK_DAMAGE
	}
end

function modifier_pangolier_swashbuckle_lua:GetOverrideAnimation()
	return ACT_DOTA_CAST_ABILITY_1_END
end

function modifier_pangolier_swashbuckle_lua:GetModifierOverrideAttackDamage()
	return self.damage
end

function modifier_pangolier_swashbuckle_lua:CheckState()
	if not IsServer() then return end
	return {
		[MODIFIER_STATE_STUNNED] = true
	}
end

modifier_pangolier_swashbuckle_lua_agh = class({})
function modifier_pangolier_swashbuckle_lua_agh:IsHidden() return true end
function modifier_pangolier_swashbuckle_lua_agh:IsDebuff() return false end
function modifier_pangolier_swashbuckle_lua_agh:IsPurgable() return false end
function modifier_pangolier_swashbuckle_lua_agh:IsPurgeException() return false end
function modifier_pangolier_swashbuckle_lua_agh:IsStunDebuff() return false end
function modifier_pangolier_swashbuckle_lua_agh:RemoveOnDeath() return true end
function modifier_pangolier_swashbuckle_lua_agh:DestroyOnExpire() return true end
function modifier_pangolier_swashbuckle_lua_agh:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_pangolier_swashbuckle_lua_agh:OnCreated(data)
	if not IsServer() then return end
	if data.start_x and data.start_y then
		self.start_point = Vector(data.start_x, data.start_y, 0)
	else
		self.start_point = self:GetParent():GetAbsOrigin()
	end
	self.direction = Vector(data.dir_x, data.dir_y, 0)
	self.damage = self:GetAbility():GetSpecialValueFor("damage") + self:GetCaster():GetAverageTrueAttackDamage(nil) * self:GetAbility():GetSpecialValueFor("attack_damage") / 100
	self.range = self:GetAbility():GetSpecialValueFor("range")
	self.strikes = data.strikes or self:GetAbility():GetSpecialValueFor("strikes")
	self.with = self:GetAbility():GetSpecialValueFor("start_radius")
	self.start_point = self:GetParent():GetAbsOrigin()
	self.end_point = self.start_point + self.direction * self.range
	self:GetCaster():SetForwardVector(self.direction)
	local attack_interval = self:GetAbility():GetSpecialValueFor("attack_interval")
	self:StartIntervalThink(attack_interval)
end

function modifier_pangolier_swashbuckle_lua_agh:OnIntervalThink()
	local nfx = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_swashbuckler.vpcf", PATTACH_POINT, self:GetCaster())
	ParticleManager:SetParticleControl(nfx, 0, self.start_point)
	ParticleManager:SetParticleControl(nfx, 1, self.direction * self.range)
	self:AddParticle(nfx, false, false, -1, false, false)
	self:GetAbility():Strike(self.start_point, self.end_point, self.with)
	self.strikes = self.strikes - 1
	if self.strikes <= 0 then
		self:Destroy()
	end
end

function modifier_pangolier_swashbuckle_lua_agh:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ATTACK_DAMAGE
	}
end

function modifier_pangolier_swashbuckle_lua_agh:GetModifierOverrideAttackDamage()
	return self.damage
end