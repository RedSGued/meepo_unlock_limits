modifier_storm_spirit_electric_vortex_lasso = modifier_storm_spirit_electric_vortex_lasso or class({})

function modifier_storm_spirit_electric_vortex_lasso:IsPurgable() return false end
function modifier_storm_spirit_electric_vortex_lasso:IsPurgeException() return true end
function modifier_storm_spirit_electric_vortex_lasso:RemoveOnDeath() return true end

function modifier_storm_spirit_electric_vortex_lasso:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    caster:EmitSound("Hero_StormSpirit.ElectricVortex")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_electric_vortex_lasso.vpcf", PATTACH_POINT_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(particle, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    self:AddParticle(particle, true, false, -1, false, false)

    self.vsnd_time = 0
    self.vortex_duration = data.vortex_duration
    self.prev_position = self:GetCaster():GetAbsOrigin()
    self:StartIntervalThink(1/144)
end

function modifier_storm_spirit_electric_vortex_lasso:OnIntervalThink()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster:IsAlive() then self:Destroy() end
    self.vsnd_time = self.vsnd_time + 1/144
    if self.vsnd_time > 3 then
        caster:EmitSound("Hero_StormSpirit.ElectricVortex")
        self.vsnd_time = 0
    end
    local parent = self:GetParent()
    
    local caster_origin = caster:GetAbsOrigin()
    local move_speed = (caster_origin - self.prev_position):Length2D()
    self.prev_position = caster_origin
    local parent_origin = parent:GetAbsOrigin()
    local direction = caster_origin - parent_origin
    local distance = direction:Length2D()
    if distance < 300 then return end

    local velocity = direction:Normalized() * move_speed
    local new_origin = parent_origin + velocity
    new_origin.z = GetGroundHeight(new_origin, parent)
    parent:SetAbsOrigin(new_origin)

end

function modifier_storm_spirit_electric_vortex_lasso:OnDestroy()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:StopSound("Hero_StormSpirit.ElectricVortex")
    if self:GetRemainingTime() > 0 and caster:IsAlive() then return end
    local parent = self:GetParent()
    if not parent:IsAlive() then return end 
    parent:AddNewModifier(caster, self:GetAbility(), "modifier_storm_spirit_electric_vortex_lua", {duration=self.vortex_duration})
end

function modifier_storm_spirit_electric_vortex_lasso:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_storm_spirit_electric_vortex_lasso:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION
    }
end

function modifier_storm_spirit_electric_vortex_lasso:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end