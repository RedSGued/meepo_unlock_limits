modifier_storm_spirit_electric_vortex_lua = modifier_storm_spirit_electric_vortex_lua or class({})

function modifier_storm_spirit_electric_vortex_lua:IsPurgable() return false end
function modifier_storm_spirit_electric_vortex_lua:IsPurgeException() return true end
function modifier_storm_spirit_electric_vortex_lua:RemoveOnDeath() return true end

function modifier_storm_spirit_electric_vortex_lua:OnCreated()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local parent = self:GetParent()
        self.vsnd_time = 0
    parent:EmitSound("Hero_StormSpirit.ElectricVortex")
    local ability = self:GetAbility()
    local pull_distance = ability:GetSpecialValueFor("electric_vortex_pull_distance")
    local duration = ability:GetDuration()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_electric_vortex.vpcf", PATTACH_ABSORIGIN, caster)
    ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    self:AddParticle(particle, true, false, -1, false, false)
    self.end_pos = caster:GetAbsOrigin()
    self.tether_range = ability:GetSpecialValueFor("electric_vortex_pull_tether_range")
    self.move_speed = pull_distance / duration
    self:StartIntervalThink(1/144)
end

function modifier_storm_spirit_electric_vortex_lua:OnIntervalThink()
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local parent_origin = parent:GetAbsOrigin()
    self.vsnd_time = self.vsnd_time + 1/144
    if self.vsnd_time > 3 then
        parent:EmitSound("Hero_StormSpirit.ElectricVortex")
        self.vsnd_time = 0
    end
    local delta_vector = self.end_pos - parent_origin
    local distance_to_center = delta_vector:Length2D()

    if distance_to_center > self.tether_range then 
        self:Destroy()
        return
    elseif distance_to_center < 0.1 then 
        return
    end

    local direction_to_center = delta_vector:Normalized()
    local velocity = direction_to_center * self.move_speed

    local new_origin = parent_origin + velocity * 1/144
    new_origin.z = GetGroundHeight(new_origin, parent)

    parent:SetAbsOrigin(new_origin)
end

function modifier_storm_spirit_electric_vortex_lua:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_storm_spirit_electric_vortex_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION
    }
end

function modifier_storm_spirit_electric_vortex_lua:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_storm_spirit_electric_vortex_lua:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:StopSound("Hero_StormSpirit.ElectricVortex")
    if not parent:IsAlive() then return end
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local overload_duration = ability:GetSpecialValueFor("enemy_overload_duration")
    local overload_ability = caster:FindAbilityByName("storm_spirit_overload")
    if overload_ability and overload_ability:GetLevel() <= 0 then
        overload_duration = 0
    end
    parent:AddNewModifier(caster, overload_ability, "modifier_storm_spirit_enemy_overload", {duration=overload_duration})
end