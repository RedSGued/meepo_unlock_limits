ember_spirit_flame_guard_30lvl = class({})

function ember_spirit_flame_guard_30lvl:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ember_spirit_flame_guard_30lvl"
    end
    return "ember_spirit_flame_guard"
end

function ember_spirit_flame_guard_30lvl:GetAbilityTargetFlags()
    return DOTA_UNIT_TARGET_HEROES_AND_CREEPS
end

function ember_spirit_flame_guard_30lvl:OnSpellStart()
    local ability = self:GetCaster():FindAbilityByName("ember_spirit_fire_remnant_30lvl")
	if #ability.remenants > 0 and ability:bIsUpgraded() then
		for _,rem in pairs(ability.remenants) do
            Timers:CreateTimer(RandomFloat(0.2, 0.6),function()
                self:CastGuardRemenant(rem)
            end)
		end
	end
    if self:bIsUpgraded() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_flame_guard_30lvl", {duration = self:GetSpecialValueFor("duration")})
    else
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_flame_guard", {duration = self:GetSpecialValueFor("duration")})
    end
end

function ember_spirit_flame_guard_30lvl:CastGuardRemenant(remenant)
    local direction = (self:GetCursorPosition() - remenant:GetAbsOrigin()):Normalized()
    local iParticleID = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_fire_remnant.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(iParticleID, 0, remenant:GetAbsOrigin())
    ParticleManager:SetParticleFoWProperties(iParticleID, 0, -1, 500)
    ParticleManager:SetParticleControlEnt(iParticleID, 1, self:GetCaster(), PATTACH_CUSTOMORIGIN_FOLLOW, nil, remenant:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(iParticleID, 2, Vector(3, 0, 0))
    remenant:AddNoDraw()
    Timers:CreateTimer(0.3,function()
        ParticleManager:DestroyParticle(iParticleID, true)
        ParticleManager:ReleaseParticleIndex(iParticleID)
        remenant:RemoveNoDraw()
    end)
    if self:bIsUpgraded() then
        remenant:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_flame_guard_30lvl", {duration = self:GetSpecialValueFor("duration")})
    else
        remenant:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_flame_guard", {duration = self:GetSpecialValueFor("duration")})
    end
end

LinkLuaModifier("modifier_ember_spirit_flame_guard_30lvl", "heroes/ember_spirit/ember_spirit_flame_guard_30lvl.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ember_spirit_flame_guard_30lvl_debuff", "heroes/ember_spirit/ember_spirit_flame_guard_30lvl.lua", LUA_MODIFIER_MOTION_NONE)

modifier_ember_spirit_flame_guard_30lvl = class({})
--Classifications template
function modifier_ember_spirit_flame_guard_30lvl:IsHidden()
    return false
end

function modifier_ember_spirit_flame_guard_30lvl:IsDebuff()
    return false
end

function modifier_ember_spirit_flame_guard_30lvl:IsPurgable()
    return true
end

function modifier_ember_spirit_flame_guard_30lvl:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_ember_spirit_flame_guard_30lvl:IsStunDebuff()
    return false
end

function modifier_ember_spirit_flame_guard_30lvl:RemoveOnDeath()
    return true
end

function modifier_ember_spirit_flame_guard_30lvl:DestroyOnExpire()
    return true
end

function modifier_ember_spirit_flame_guard_30lvl:OnCreated()
    self.barrier_max = self:GetAbility():GetSpecialValueFor("absorb_amount")
    self.barrier_block = self:GetAbility():GetSpecialValueFor("absorb_amount")
    self.shield_pct_absorb = self:GetAbility():GetSpecialValueFor("shield_pct_absorb")
    if not IsServer() then
        return
    end
    self:GetParent():EmitSound("Gigawatt.StormCloud.Cast")
    self:GetParent():EmitSound("Gigawatt.StormCloud.Lp")
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    local particle = ParticleManager:CreateParticle("particles/ember_e/ember_e.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(100, 0, 150))
    ParticleManager:SetParticleControl(particle, 2, Vector(5, 0, 0))
    ParticleManager:SetParticleControlEnt(particle, 3, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(particle, 5, Vector(self.radius, 0, 0))
    self:AddParticle(particle, true, false, -1, false, false)
    -- self:StartIntervalThink(0.2)
end

function modifier_ember_spirit_flame_guard_30lvl:OnIntervalThink()
    for i=1, 26 do
        local random_point = (self:GetParent():GetAbsOrigin() + RandomVector(self.radius))
        local particle = ParticleManager:CreateParticle("particles/ember_e/ember_e_lighting.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
        ParticleManager:SetParticleControl(particle, 1, random_point)
        ParticleManager:SetParticleControl(particle, 2, self:GetParent():GetAbsOrigin() + Vector(0,0,200))
        ParticleManager:ReleaseParticleIndex(particle)
    end
end

function modifier_ember_spirit_flame_guard_30lvl:OnDestroy()
    if not IsServer() then
        return
    end
    self:GetParent():StopSound("Gigawatt.StormCloud.Lp")
    self:GetParent():EmitSound("Gigawatt.StormCloud.End")
end

function modifier_ember_spirit_flame_guard_30lvl:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_ember_spirit_flame_guard_30lvl:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_ember_spirit_flame_guard_30lvl:CheckState()
    return {
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
    }
end

function modifier_ember_spirit_flame_guard_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_SPELL_DAMAGE_CONSTANT
	}
end

function modifier_ember_spirit_flame_guard_30lvl:GetModifierIncomingSpellDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
	if keys.damage_type == DAMAGE_TYPE_MAGICAL then
        local damage_to_block = keys.original_damage *  self.shield_pct_absorb / 100
		if damage_to_block >= self.barrier_block then
			self:Destroy()
            return self.barrier_block * (-1)
		else
			self.barrier_block = self.barrier_block - damage_to_block
            self:SendBuffRefreshToClients()
			return damage_to_block * (-1)
		end
	end
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_ember_spirit_flame_guard_30lvl:IsAura()
    return true
end

function modifier_ember_spirit_flame_guard_30lvl:GetModifierAura()
    return "modifier_ember_spirit_flame_guard_30lvl_debuff"
end

function modifier_ember_spirit_flame_guard_30lvl:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("radius")
end

function modifier_ember_spirit_flame_guard_30lvl:GetAuraDuration()
    return 0.5
end

function modifier_ember_spirit_flame_guard_30lvl:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_ember_spirit_flame_guard_30lvl:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HEROES_AND_CREEPS 
end

function modifier_ember_spirit_flame_guard_30lvl:GetAuraSearchFlags()
    return 0
end

modifier_ember_spirit_flame_guard_30lvl_debuff = class({})
--Classifications template
function modifier_ember_spirit_flame_guard_30lvl_debuff:IsHidden()
    return false
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:IsDebuff()
    return true
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:IsPurgable()
    return false
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_ember_spirit_flame_guard_30lvl_debuff:IsStunDebuff()
    return false
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:RemoveOnDeath()
    return true
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:DestroyOnExpire()
    return true
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:OnCreated()
    if not IsServer() then
        return
    end
    self.tick_interval = self:GetAbility():GetSpecialValueFor("tick_interval")
    self:StartIntervalThink(self.tick_interval)
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:OnIntervalThink()
    if not self:GetParent():CanBeSeenByAnyOpposingTeam() and not self:GetParent():IsCreep() then
        return
    end
    local particle = ParticleManager:CreateParticle("particles/ember_e/ember_e_lighting.vpcf", PATTACH_WORLDORIGIN, self:GetAuraOwner())
    ParticleManager:SetParticleControl(particle, 1, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 2, self:GetAuraOwner():GetAbsOrigin() + Vector(0,0,200))
    ParticleManager:ReleaseParticleIndex(particle)
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self:GetAbility():GetSpecialValueFor("damage_per_second") * self.tick_interval,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("slow")
end

function modifier_ember_spirit_flame_guard_30lvl_debuff:GetModifierAttackSpeedBonus_Constant()
    return -200
end