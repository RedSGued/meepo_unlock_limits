LinkLuaModifier( "modifier_clinkz_wind_walk_lua", "heroes/hero_clinkz/clinkz_wind_walk_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_clinkz_wind_walk_lua_archer", "heroes/hero_clinkz/clinkz_wind_walk_lua.lua", LUA_MODIFIER_MOTION_NONE )

clinkz_wind_walk_lua = class({})
clinkz_wind_walk_lua.archers = clinkz_wind_walk_lua.archers or {}

function clinkz_wind_walk_lua:Spawn()
	if not IsServer() then return end
	local abi = self
	self:GetCaster().ApplyArchers = function(self, caster, ability, modifier_name, params_table)
		local radius = ability:GetSpecialValueFor("strafe_skeleton_radius")
		local pos = self:GetAbsOrigin()
		for _,archer in pairs(clinkz_wind_walk_lua.archers) do
			if (archer:GetAbsOrigin() - pos):Length2D() < radius then
				archer:AddNewModifier(caster, ability, modifier_name, params_table)
			end
		end
	end

	self:GetCaster().CreateArcher = function(self, position)
		local archer = CreateUnitByName("npc_dota_clinkz_skeleton_archer_custom", position, false, self, self, self:GetTeamNumber())
		archer:SetNeverMoveToClearSpace(true)
		archer:SetBaseDamageMin(self:GetBaseDamageMin() * 0.25)
		archer:SetBaseDamageMax(self:GetBaseDamageMax() * 0.25)
		archer:AddNewModifier(self, abi, "modifier_pips", {pips_count = 2})
		archer:AddNewModifier(self, abi, "modifier_clinkz_wind_walk_lua_archer", {
			duration = abi:GetSpecialValueFor("duration"),
			range = self:Script_GetAttackRange() - self:GetBaseAttackRange()
		})
		table.insert(abi.archers, archer)

		return archer
	end

	self:GetCaster().ArchersAttack = function(self, target)
		for _,archer in pairs(clinkz_wind_walk_lua.archers) do
			archer:SetForceAttackTarget(target)
		end
	end
end

function clinkz_wind_walk_lua:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_clinkz_wind_walk_lua", {duration = self:GetSpecialValueFor("duration")})
end

modifier_clinkz_wind_walk_lua = class({})
function modifier_clinkz_wind_walk_lua:IsHidden() return false end
function modifier_clinkz_wind_walk_lua:IsDebuff() return true end
function modifier_clinkz_wind_walk_lua:IsPurgable() return false end
function modifier_clinkz_wind_walk_lua:IsPurgeException() return false end
function modifier_clinkz_wind_walk_lua:IsStunDebuff() return false end
function modifier_clinkz_wind_walk_lua:RemoveOnDeath() return true end
function modifier_clinkz_wind_walk_lua:DestroyOnExpire() return true end

function modifier_clinkz_wind_walk_lua:OnCreated()
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_clinkz/clinkz_burning_army_start.vpcf", PATTACH_POINT, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_clinkz_wind_walk_lua:OnDestroy()
	if not IsServer() then return end
	local pos = self:GetCaster():GetAbsOrigin()
	local dir = self:GetCaster():GetLeftVector() * -1 * 50
	local skeleton_count = self:GetSpecialValueFor("skeleton_count")
	for i=1,skeleton_count do
		self:GetCaster():CreateArcher(pos + dir)
		dir = RotatePosition(Vector(0,0,0), QAngle(0, 360/skeleton_count, 0), dir)
	end
end

function modifier_clinkz_wind_walk_lua:CheckState()
	return {
		[MODIFIER_STATE_NOT_ON_MINIMAP_FOR_ENEMIES] = true,
		[MODIFIER_STATE_INVISIBLE] = (self:GetElapsedTime() > 0.6) or nil,
	}
end

function modifier_clinkz_wind_walk_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INVISIBILITY_LEVEL
	}
end

function modifier_clinkz_wind_walk_lua:GetModifierInvisibilityLevel()
	return min(self:GetElapsedTime(), 1)
end

function modifier_clinkz_wind_walk_lua:CustomOnAbilityFullyCast(data)
	if data.unit ~= self:GetParent() then return end
	if self:GetElapsedTime() < 0.1 then return end
	if data.ability:GetAbilityName() ~= "clinkz_strafe_lua" then
		self:Destroy()
	end
end

function modifier_clinkz_wind_walk_lua:CustomOnAttack(data)
	if data.attacker == self:GetParent() then
		self:Destroy()
	end
end

modifier_clinkz_wind_walk_lua_archer = class({})
function modifier_clinkz_wind_walk_lua_archer:IsHidden() return true end
function modifier_clinkz_wind_walk_lua_archer:IsDebuff() return false end
function modifier_clinkz_wind_walk_lua_archer:IsPurgable() return false end
function modifier_clinkz_wind_walk_lua_archer:IsPurgeException() return false end
function modifier_clinkz_wind_walk_lua_archer:IsStunDebuff() return false end
function modifier_clinkz_wind_walk_lua_archer:RemoveOnDeath() return true end
function modifier_clinkz_wind_walk_lua_archer:DestroyOnExpire() return true end
function modifier_clinkz_wind_walk_lua_archer:CanParentBeAutoAttacked() return true end

function modifier_clinkz_wind_walk_lua_archer:OnCreated(data)
	if not IsServer() then return end

	self.attack_range = data.range
	self:SetHasCustomTransmitterData( true )
	self:SendBuffRefreshToClients()

	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_clinkz/clinkz_burning_army.vpcf", PATTACH_ABSORIGIN, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_clinkz/clinkz_burning_army_start.vpcf", PATTACH_POINT, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_clinkz_wind_walk_lua_archer:OnDestroy()
	if not IsServer() then return end
	self:GetAbility().archers = table.remove_item(self:GetAbility().archers, self:GetParent())
	UTIL_Remove(self:GetParent())
end

function modifier_clinkz_wind_walk_lua_archer:AddCustomTransmitterData()
	return {
		attack_range = self.attack_range,
	}
end

function modifier_clinkz_wind_walk_lua_archer:HandleCustomTransmitterData( data )
	self.attack_range = data.attack_range
end

function modifier_clinkz_wind_walk_lua_archer:CheckState()
	return {
		[MODIFIER_STATE_LOW_ATTACK_PRIORITY] = true
	}
end

function modifier_clinkz_wind_walk_lua_archer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_LIFETIME_FRACTION,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
	}
end

function modifier_clinkz_wind_walk_lua_archer:GetUnitLifetimeFraction()
	return ( self:GetDuration() - self:GetElapsedTime()) / self:GetDuration() 
end

function modifier_clinkz_wind_walk_lua_archer:GetModifierAttackRangeBonus()
	return self.attack_range
end

function modifier_clinkz_wind_walk_lua_archer:GetEffectName()
	return "particles/units/heroes/hero_clinkz/clinkz_burning_army_ambient.vpcf"
end

function modifier_clinkz_wind_walk_lua_archer:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end