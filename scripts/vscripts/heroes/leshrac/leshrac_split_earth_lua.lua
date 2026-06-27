LinkLuaModifier( "modifier_leshrac_split_earth_lua", "heroes/leshrac/leshrac_split_earth_lua.lua", LUA_MODIFIER_MOTION_NONE )

leshrac_split_earth_lua = class({})

function leshrac_split_earth_lua:OnSpellStart()
	CreateModifierThinker(self:GetCaster(), self, "modifier_leshrac_split_earth_lua", {duration = 17}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_leshrac_split_earth_lua = class({})
--Classifications template
function modifier_leshrac_split_earth_lua:IsHidden()
	return true
end

function modifier_leshrac_split_earth_lua:IsDebuff()
	return false
end

function modifier_leshrac_split_earth_lua:IsPurgable()
	return false
end

function modifier_leshrac_split_earth_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_leshrac_split_earth_lua:IsStunDebuff()
	return false
end

function modifier_leshrac_split_earth_lua:RemoveOnDeath()
	return true
end

function modifier_leshrac_split_earth_lua:DestroyOnExpire()
	return true
end

function modifier_leshrac_split_earth_lua:OnCreated()
	self.parent = self:GetParent()
	self.pos = self.parent:GetAbsOrigin()
	if not IsServer() then
		return
	end
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
	self.damage = self:GetAbility():GetSpecialValueFor("damage")
	self.shard_radius_increase = self:GetAbility():GetSpecialValueFor("shard_radius_increase")
	self.shard_secondary_delay = self:GetAbility():GetSpecialValueFor("shard_secondary_delay")
	local delay = self:GetAbility():GetSpecialValueFor("delay")
	self:StartIntervalThink(delay)
end

function modifier_leshrac_split_earth_lua:OnIntervalThink()
	local units = FindUnitsInRadius(self.parent:GetTeam(), self.pos, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _,u in pairs(units) do
		ApplyDamage({
			victim = u,
			attacker = self.parent,
			damage = self.damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = 0,
			ability = self:GetAbility()
		})
		u:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self.duration * (1 - u:GetStatusResistance())})
	end
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_leshrac/leshrac_split_earth.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 0, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Leshrac.Split_Earth", self:GetCaster() )
	if not self:GetCaster():HasShard() then
		self:Destroy()
		return
	end
	self.radius = self.radius + self.shard_radius_increase
	if self.shard_secondary_delay > 0 then
		self:StartIntervalThink(self.shard_secondary_delay)
	end
	if self:GetRemainingTime() > 5 then
		local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_leshrac/leshrac_split_earth_aoe.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
		ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
		ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 0, 0 ) )
		ParticleManager:ReleaseParticleIndex( effect_cast )
	end
end

function modifier_leshrac_split_earth_lua:OnDestroy()
	if not IsServer() then
		return
	end
	UTIL_Remove(self.parent)
end