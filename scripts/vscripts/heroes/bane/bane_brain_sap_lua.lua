LinkLuaModifier( "modifier_bane_brain_sap_lua", "heroes/bane/bane_brain_sap_lua.lua", LUA_MODIFIER_MOTION_NONE )

bane_brain_sap_lua = class({})

function bane_brain_sap_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "bane_brain_sap_30lvl"
    end
    return "bane_brain_sap"
end

function bane_brain_sap_lua:OnSpellStart()
	if self:GetCaster():HasShard() then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), nil, self:GetSpecialValueFor("shard_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			if unit ~= self:GetCursorTarget() then
				self:Sap(unit)
			end
		end
	end
	self:Sap(self:GetCursorTarget(), true)
end

function bane_brain_sap_lua:Sap(target, main)
	if target:TriggerSpellAbsorb(self) then return end

	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_bane/bane_sap.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
	ParticleManager:SetParticleControl(pcf, 0, self:GetCaster():GetAbsOrigin())
	ParticleManager:SetParticleControl(pcf, 1, target:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(pcf)

	EmitSoundOn("Hero_Bane.BrainSap", self:GetCaster())
	EmitSoundOn("Hero_Bane.BrainSap.Target", target)
	local real_damage = ApplyDamage({
		victim = target,
		attacker = self:GetCaster(),
		damage = self:GetSpecialValueFor("brain_sap_damage"),
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self
	})
	local shard_secondary_target_heal_pct = self:GetSpecialValueFor("shard_secondary_target_heal_pct") / 100
	if not main then
		real_damage = real_damage * shard_secondary_target_heal_pct
	end
	if self:bIsUpgraded() then
		local heal = self:GetCaster():GetMaxHealth() - self:GetCaster():GetHealth()
		if heal > real_damage then
			self:GetCaster():HealWithParams(real_damage, self, false, true, self:GetCaster(), false)
		else
			self:GetCaster():HealWithParams(real_damage - heal, self, false, true, self:GetCaster(), false)
			self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_bane_brain_sap_lua", {duration = 10, barier = real_damage - heal})
		end
	else
		self:GetCaster():HealWithParams(real_damage, self, false, true, self:GetCaster(), false)
	end
end

modifier_bane_brain_sap_lua = class({})
--Classifications template
function modifier_bane_brain_sap_lua:IsHidden()
	return false
end

function modifier_bane_brain_sap_lua:IsDebuff()
	return false
end

function modifier_bane_brain_sap_lua:IsPurgable()
	return false
end

function modifier_bane_brain_sap_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bane_brain_sap_lua:IsStunDebuff()
	return false
end

function modifier_bane_brain_sap_lua:RemoveOnDeath()
	return true
end

function modifier_bane_brain_sap_lua:DestroyOnExpire()
	return true
end

function modifier_bane_brain_sap_lua:OnCreated(data)
	if not IsServer() then
		return
	end
	self.barrier_max = data.barier
    self.barrier_block = data.barier
	self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
end

function modifier_bane_brain_sap_lua:OnRefresh(data)
	if not IsServer() then
		return
	end
	self.barrier_max = self.barrier_max + data.barier
    self.barrier_block = self.barrier_block + data.barier
    self:SendBuffRefreshToClients()
end

function modifier_bane_brain_sap_lua:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_bane_brain_sap_lua:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_bane_brain_sap_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT
	}
end

function modifier_bane_brain_sap_lua:GetModifierIncomingDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
	if keys.original_damage >= self.barrier_block then
		self:Destroy()
        return self.barrier_block * (-1)
	else
		self.barrier_block = self.barrier_block - keys.original_damage
        self:SendBuffRefreshToClients()
		return keys.original_damage * (-1)
	end
end

function modifier_bane_brain_sap_lua:GetStatusEffectName()
	return "particles/status_fx/status_effect_shield_rune.vpcf"
end

function modifier_bane_brain_sap_lua:StatusEffectPriority()
	return 1
end
