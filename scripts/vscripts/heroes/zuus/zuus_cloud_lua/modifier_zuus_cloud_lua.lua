modifier_zuus_cloud_lua = modifier_zuus_cloud_lua or class({})
function modifier_zuus_cloud_lua:IsPurgable() return false end
function modifier_zuus_cloud_lua:IsPurgeException() return false end
function modifier_zuus_cloud_lua:RemoveOnDeath() return true end
function modifier_zuus_cloud_lua:IsHidden() return true end

function modifier_zuus_cloud_lua:CheckState()
    return {
        [MODIFIER_STATE_FORCED_FLYING_VISION] = true
    }
end

function modifier_zuus_cloud_lua:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    self.cloud_bolt_interval = ability:GetSpecialValueFor("cloud_bolt_interval")
    self.cloud_radius = ability:GetSpecialValueFor("cloud_radius")
    self.interval = FrameTime()
    self.bolt_ability = self:GetCaster():FindAbilityByName("zuus_lightning_bolt_lua")
    self:StartIntervalThink(self.interval)
    
    self:CreateParticle()
end

function modifier_zuus_cloud_lua:CreateParticle()
    if self.particle then 
        ParticleManager:DestroyParticle(self.particle, false)
    end
    local parent = self:GetParent()
    self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zeus/zeus_cloud.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(self.particle, 0, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControl(self.particle, 1, Vector(self.cloud_radius, self.cloud_radius, self.cloud_radius))
    ParticleManager:SetParticleControlEnt(self.particle, 2, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), false)
    self:AddParticle(self.particle, false, false, -1, false, false)
end

function modifier_zuus_cloud_lua:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()

    self.cooldown = (self.cooldown or 0) - self.interval
    if self.cooldown > 0 then return end

    local origin = parent:GetAbsOrigin()
    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), origin, nil, self.cloud_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, FIND_CLOSEST, true)
    local enemy = enemies[1]
    if not enemy then return end
    enemy_origin = enemy:GetOrigin()
    local bolt_ability = self:GetAbility()
    if self.bolt_ability:GetLevel() <= 0 then return end
    self.bolt_ability:CastBolt(enemy)
    parent:MakeVisibleToTeam(parent:GetTeamNumber() == DOTA_TEAM_GOODGUYS and DOTA_TEAM_BADGUYS or DOTA_TEAM_GOODGUYS, self.cloud_bolt_interval)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zeus/zeus_cloud_strike.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(self.particle, 0, parent, PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControl(particle, 1, enemy_origin)
    self.cooldown = self.cloud_bolt_interval
end