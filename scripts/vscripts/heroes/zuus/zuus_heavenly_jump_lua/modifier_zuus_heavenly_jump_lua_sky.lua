modifier_zuus_heavenly_jump_lua_sky = modifier_zuus_heavenly_jump_lua_sky or class({})
function modifier_zuus_heavenly_jump_lua_sky:IsPurgable() return false end
function modifier_zuus_heavenly_jump_lua_sky:IsPurgeException() return false end
function modifier_zuus_heavenly_jump_lua_sky:RemoveOnDeath() return true end
function modifier_zuus_heavenly_jump_lua_sky:IsHidden() return false end

function modifier_zuus_heavenly_jump_lua_sky:OnCreated(data)
    local ability = self:GetAbility()
    self.movespeed = ability:GetSpecialValueFor("sky_movespeed")
    if not IsServer() then return end    
    local parent = self:GetParent()
    self:SetDuration(data.duration + 0.25, true)

    self.is_uping = true
    self.up_speed = (1200 - parent:GetAbsOrigin().z)/0.25
    self.interval = 1/144
    self.time = 0
    self.sky_radius = ability:GetSpecialValueFor("sky_radius")
    self.stun_duration = ability:GetSpecialValueFor("stun_duration")
    self:StartIntervalThink(self.interval)
    
    self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zeus/zeus_sky_aoe.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.particle, 0, parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(self.particle, 1, Vector(self.sky_radius, 0, 0))
    self:AddParticle(self.particle, false, false, -1, false, false)
end

function modifier_zuus_heavenly_jump_lua_sky:OnIntervalThink()
    if not IsServer() then return end
    self.time = self.time + self.interval
    local parent = self:GetParent()
    local origin = parent:GetAbsOrigin()
    ParticleManager:SetParticleControl(self.particle, 0, Vector(origin.x, origin.y, GetGroundHeight(origin, nil)))
    if self.time <= 0.25 then
        local new_origin = Vector(origin.x, origin.y, origin.z + self.up_speed * self.interval)

        parent:SetAbsOrigin(new_origin)
    else
        self.is_uping = false
        parent:AddNoDraw()
    end
end

function modifier_zuus_heavenly_jump_lua_sky:CanParentBeAutoAttacked()
	return false
end

function modifier_zuus_heavenly_jump_lua_sky:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE
    }
end

function modifier_zuus_heavenly_jump_lua_sky:GetModifierMoveSpeed_Absolute()
    return self.movespeed
end

function modifier_zuus_heavenly_jump_lua_sky:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_STUNNED] = self.is_uping,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_zuus_heavenly_jump_lua_sky:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent:IsAlive() then return end
    local origin = parent:GetAbsOrigin()
    parent:RemoveNoDraw()
    parent:SetAbsOrigin(Vector(origin.x, origin.y, GetGroundHeight(origin, nil)))
    parent:EmitSound("Hero_Zuus.LightningBolt")

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zeus/zeus_sky_endcap.vpcf", PATTACH_ABSORIGIN, parent)
    ParticleManager:SetParticleControl(particle, 1, Vector(self.sky_radius, 0, 0))
    ParticleManager:ReleaseParticleIndex(particle)

    local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(), origin, nil, self.sky_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false
    )

    for _, enemy in pairs(enemies) do
        ApplyDamage({
            attacker = self:GetParent(),
            victim = enemy,
            ability = self:GetAbility(),
            damage = self:GetAbility():GetSpecialValueFor("damage"),
            damage_type = DAMAGE_TYPE_MAGICAL
        })
        enemy:AddNewModifier(parent, self:GetAbility(), "modifier_stunned", {duration = self.stun_duration})
    end

    parent:SwapAbilities("zuus_heavenly_jump_lua", "zuus_heavenly_jump_lua_end", true, false)
end