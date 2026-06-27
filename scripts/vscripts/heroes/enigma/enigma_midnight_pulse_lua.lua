LinkLuaModifier( "modifier_enigma_midnight_pulse_lua", "heroes/enigma/enigma_midnight_pulse_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_enigma_midnight_pulse_lua_debuff", "heroes/enigma/enigma_midnight_pulse_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_enigma_midnight_pulse_lua_shard", "heroes/enigma/enigma_midnight_pulse_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_enigma_midnight_pulse_lua_shard_debuff", "heroes/enigma/enigma_midnight_pulse_lua.lua", LUA_MODIFIER_MOTION_NONE )

enigma_midnight_pulse_lua = class({})

function enigma_midnight_pulse_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "enigma_midnight_pulse_30lvl"
	end
	return "enigma_midnight_pulse"
end

function enigma_midnight_pulse_lua:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function enigma_midnight_pulse_lua:OnSpellStart()
    if not IsServer() then return end
    local duration = self:GetSpecialValueFor("duration")
    CreateModifierThinker(self:GetCaster(), self, "modifier_enigma_midnight_pulse_lua", {duration = duration}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_enigma_midnight_pulse_lua = class({})

function modifier_enigma_midnight_pulse_lua:OnCreated()
    if not IsServer() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_enigma/enigma_midnight_pulse.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( particle, 0, self:GetParent():GetOrigin() )
    ParticleManager:SetParticleControl( particle, 1, Vector( self.radius, 0, 0 ) )
    self:AddParticle( particle, false, false, -1, false, false )
    self:GetParent():EmitSound("Hero_Enigma.Midnight_Pulse")

	if self:GetAbility():bIsUpgraded() then
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_enigma_midnight_pulse_lua_shard", {})
	end
end

function modifier_enigma_midnight_pulse_lua:OnDestroy()
    if not IsServer() then
        return
    end
    UTIL_Remove(self:GetParent())
end

function modifier_enigma_midnight_pulse_lua:IsAura()
    return true
end

function modifier_enigma_midnight_pulse_lua:GetModifierAura()
    return "modifier_enigma_midnight_pulse_lua_debuff"
end

function modifier_enigma_midnight_pulse_lua:GetAuraRadius()
    return self.radius
end

function modifier_enigma_midnight_pulse_lua:GetAuraDuration()
    return 0
end

function modifier_enigma_midnight_pulse_lua:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_enigma_midnight_pulse_lua:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_enigma_midnight_pulse_lua:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_enigma_midnight_pulse_lua_debuff = class({})

function modifier_enigma_midnight_pulse_lua_debuff:OnCreated()
    if not IsServer() then return end
    local tick_rate = self:GetAbility():GetSpecialValueFor("tick_rate")
    self:StartIntervalThink(tick_rate)
end

function modifier_enigma_midnight_pulse_lua_debuff:OnIntervalThink()
    if not IsServer() then return end
    local tick_rate = self:GetAbility():GetSpecialValueFor("tick_rate")
    local damage = self:GetAbility():GetSpecialValueFor("base_damage") + (self:GetParent():GetHealth() / 100 * self:GetAbility():GetSpecialValueFor("damage_percent"))
    ApplyDamage({ victim = self:GetParent(), attacker = self:GetCaster(), damage = damage * tick_rate, damage_type = self:GetAbility():GetAbilityDamageType(), ability = self:GetAbility() })
end

function modifier_enigma_midnight_pulse_lua_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_enigma_midnight_pulse_lua_debuff:OnTooltip()
    return self:GetAbility():GetSpecialValueFor("base_damage") + (self:GetParent():GetHealth() / 100 * self:GetAbility():GetSpecialValueFor("damage_percent"))
end

modifier_enigma_midnight_pulse_lua_shard = class({})

function modifier_enigma_midnight_pulse_lua_shard:OnCreated()
    if not IsServer() then return end
    self.radius = 600
    -- local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole_scepter.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    -- ParticleManager:SetParticleControl(particle, 1, Vector(self.radius,1,1))
    -- self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_enigma_midnight_pulse_lua_shard:IsAura()
    return true
end

function modifier_enigma_midnight_pulse_lua_shard:GetModifierAura()
    return "modifier_enigma_midnight_pulse_lua_shard_debuff"
end

function modifier_enigma_midnight_pulse_lua_shard:GetAuraRadius()
    return self.radius
end

function modifier_enigma_midnight_pulse_lua_shard:GetAuraDuration()
    return 0
end

function modifier_enigma_midnight_pulse_lua_shard:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_enigma_midnight_pulse_lua_shard:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_enigma_midnight_pulse_lua_shard:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_enigma_midnight_pulse_lua_shard_debuff = class({})

function modifier_enigma_midnight_pulse_lua_shard_debuff:OnCreated()
    if not IsServer() then return end
    self.center = self:GetAuraOwner():GetAbsOrigin()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole_scepter_pull_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 1, self.center)
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(FrameTime())
end

function modifier_enigma_midnight_pulse_lua_shard_debuff:OnIntervalThink()
    if not IsServer() then return end
    local direction = self.center - self:GetParent():GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()
    local scepter_drag_speed = 175
    local new_pos = self:GetParent():GetAbsOrigin() + direction * (scepter_drag_speed * FrameTime())
    FindClearSpaceForUnit(self:GetParent(), new_pos, false)
end

function modifier_enigma_midnight_pulse_lua_shard_debuff:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_enigma_midnight_pulse_lua_shard_debuff:CheckState()
    local state = 
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
    return state
end