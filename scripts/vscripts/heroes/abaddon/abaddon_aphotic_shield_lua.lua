LinkLuaModifier( "modifier_abaddon_aphotic_shield_lua", "heroes/abaddon/abaddon_aphotic_shield_lua.lua", LUA_MODIFIER_MOTION_NONE )

abaddon_aphotic_shield_lua = class({})

function abaddon_aphotic_shield_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "abaddon_aphotic_shield_30lvl"
    end
    return "abaddon_aphotic_shield"
end

function abaddon_aphotic_shield_lua:OnSpellStart()
	self:GetCursorTarget():Purge(false, true, false, true, true)
	self:GetCursorTarget():RemoveModifierByName("modifier_abaddon_aphotic_shield_lua")
	self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_abaddon_aphotic_shield_lua", {duration = self:GetSpecialValueFor("duration")})
end

modifier_abaddon_aphotic_shield_lua = class({})
--Classifications template
function modifier_abaddon_aphotic_shield_lua:IsHidden()
	return false
end

function modifier_abaddon_aphotic_shield_lua:IsDebuff()
	return false
end

function modifier_abaddon_aphotic_shield_lua:IsPurgable()
	return false
end

function modifier_abaddon_aphotic_shield_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_aphotic_shield_lua:IsStunDebuff()
	return false
end

function modifier_abaddon_aphotic_shield_lua:RemoveOnDeath()
	return true
end

function modifier_abaddon_aphotic_shield_lua:DestroyOnExpire()
	return true
end

function modifier_abaddon_aphotic_shield_lua:OnCreated()
	if not IsServer() then
		return
	end
end

function modifier_abaddon_aphotic_shield_lua:OnCreated()
    if not IsServer() then
        return
    end
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.absorb_to_damage = self:GetAbility():GetSpecialValueFor("absorb_to_damage")
    self.absorb_damage_aoe = self:GetAbility():GetSpecialValueFor("absorb_damage_aoe")
	EmitSoundOn("Hero_Abaddon.AphoticShield.Cast", self:GetCaster())
	EmitSoundOn("Hero_Abaddon.AphoticShield.Target", self:GetParent())
    self.barrier_max = self:GetAbility():GetSpecialValueFor("damage_absorb")
    self.barrier_block = self:GetAbility():GetSpecialValueFor("damage_absorb")
	if self:GetAbility():bIsUpgraded() then
		self.barrier_max = self.barrier_max + self:GetCaster():GetHealth() * 0.5
		self.barrier_block = self.barrier_block + self:GetCaster():GetHealth() * 0.5
	end
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
	local name = "particles/units/heroes/hero_abaddon/abaddon_aphotic_shield.vpcf"
	if self.radius == 0 then
		name = "particles/units/heroes/hero_abaddon/abaddon_avernal_mist.vpcf"
	end
	local nFX = ParticleManager:CreateParticle(name, PATTACH_POINT_FOLLOW, self:GetParent())
	local sRadius = self:GetParent():GetModelRadius() * 0.6 + 25
	local vFX = Vector(sRadius,0,sRadius)
	ParticleManager:SetParticleControlEnt(nFX, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(nFX, 1, vFX)
	ParticleManager:SetParticleControl(nFX, 2, vFX)
	ParticleManager:SetParticleControl(nFX, 4, vFX)
	ParticleManager:SetParticleControl(nFX, 5, vFX)
	self:AddParticle(nFX, false, false, -1, false, false)
end

function modifier_abaddon_aphotic_shield_lua:OnDestroy()
	if not IsServer() then
		return
	end
	StopSoundOn("Hero_Abaddon.AphoticShield.Loop", self:GetCaster())
	if self.radius == 0 then
		return
	end
	EmitSoundOn("Hero_Abaddon.AphoticShield.Destroy", self:GetParent())
	if self.radius > 0 then
		local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			ApplyDamage({
				victim = unit,
				attacker = self:GetCaster(),
				damage = self.barrier_max,
				damage_type = DAMAGE_TYPE_MAGICAL,
				damage_flags = DOTA_DAMAGE_FLAG_NONE,
				ability = self:GetAbility()
			})
		end
	end
end

function modifier_abaddon_aphotic_shield_lua:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_abaddon_aphotic_shield_lua:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_abaddon_aphotic_shield_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_abaddon_aphotic_shield_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT
	}
end

function modifier_abaddon_aphotic_shield_lua:GetModifierIncomingDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
	
	if keys.attacker:IsBuilding() then return end
	if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return end
	if keys and FlagExist(keys.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) then return end

	if self.absorb_damage_aoe > 0 then
		local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.absorb_damage_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		local damage_to_return = keys.damage / #units
		for _,unit in pairs(units) do
			ApplyDamage({
				victim = unit,
				attacker = self:GetCaster(),
				damage = damage_to_return,
				damage_type = DAMAGE_TYPE_MAGICAL,
				damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
				ability = self:GetAbility()
			})
			local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_abaddon/abaddon_burning_shield.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
			ParticleManager:SetParticleControlEnt(pcf, 1, unit, PATTACH_POINT_FOLLOW, "attach_hitloc", unit:GetAbsOrigin(), true)
			ParticleManager:ReleaseParticleIndex(pcf)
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