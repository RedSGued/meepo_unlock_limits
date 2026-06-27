modifier_fissure_block = modifier_fissure_block or class({})
function modifier_fissure_block:IsPurgable() return false end
function modifier_fissure_block:IsPurgeException() return false end
function modifier_fissure_block:RemoveOnDeath() return true end
function modifier_fissure_block:IsHidden() return true end

function modifier_fissure_block:OnCreated(data)
	if not IsServer() then return end
	local thinkers = self:GetCaster().fissure_thinkers
	self.attack_blocker = data.attack_blocker
	if thinkers and not data.not_shard then
		thinkers[self:GetParent()] = true
	end
	if self.attack_blocker then
		_G.blocker_thinkers[self:GetParent()] = true
	end
end

function modifier_fissure_block:IsAura()
	local ability = self:GetAbility()
	if not ability or ability:GetSpecialValueFor("free_pathing_linger_duration") == 0 then
		return false
	end
	return true
end

function modifier_fissure_block:GetAuraDuration()
	return self:GetAbility():GetSpecialValueFor("free_pathing_linger_duration")
end

function modifier_fissure_block:GetAuraEntityReject(entity)
	if self:GetCaster() == entity then
		return false
	end
	return true
end

function modifier_fissure_block:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("free_pathing_application_radius")
end

function modifier_fissure_block:GetAuraSearchFlags()
	return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_fissure_block:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_fissure_block:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO
end

function modifier_fissure_block:GetModifierAura()
	return "modifier_earthshaker_fissure_shard_pathing"
end

function modifier_fissure_block:OnDestroy()
	if IsServer() then
		local thinkers = self:GetCaster().fissure_thinkers
		if self.attack_blocker then
			_G.blocker_thinkers[self:GetParent()] = nil
		end
		if thinkers then
			thinkers[self:GetParent()] = nil
		end
		self:GetParent():SetHullRadius(24)
		local sound_cast = "Hero_EarthShaker.FissureDestroy"
		EmitSoundOnLocationWithCaster(self:GetParent():GetOrigin(), sound_cast, self:GetCaster() )
		UTIL_Remove(self:GetParent())
	end
end