zuus_lightning_bolt_lua_passive = zuus_lightning_bolt_lua_passive or class({})
function zuus_lightning_bolt_lua_passive:IsPurgable() return false end
function zuus_lightning_bolt_lua_passive:IsPurgeException() return false end
function zuus_lightning_bolt_lua_passive:RemoveOnDeath() return false end
function zuus_lightning_bolt_lua_passive:IsHidden() return true end

function zuus_lightning_bolt_lua_passive:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    self.ministun_duration = ability:GetSpecialValueFor("ministun_duration")
    self.cloud_bolt_interval = ability:GetSpecialValueFor("cloud_bolt_interval")
    self.cloud_radius = ability:GetSpecialValueFor("cloud_radius")
    self.interval = FrameTime()
    self:StartIntervalThink(self.interval)
    
    self:CreateParticle()
end

function zuus_lightning_bolt_lua_passive:CreateParticle()
    if self.particle then 
        ParticleManager:DestroyParticle(self.particle, false)
    end
    local parent = self:GetParent()
    self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zeus/zeus_cloud_passive.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(self.particle, 0, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControl(self.particle, 1, Vector(self.cloud_radius, self.cloud_radius, self.cloud_radius))
    ParticleManager:SetParticleControlEnt(self.particle, 2, parent, PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", Vector(), false)
    self:AddParticle(self.particle, false, false, -1, false, false)
end

function zuus_lightning_bolt_lua_passive:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent:IsAlive() then
        if self.particle then
            ParticleManager:DestroyParticle(self.particle, false)
            self.particle = nil
        end
        return
    end
    if parent:HasModifier("modifier_zuus_heavenly_jump_lua_sky") then return end
    if not self.particle then self:CreateParticle() end
    if self.particle then
        local cloud_radius = self:GetAbility():GetSpecialValueFor("cloud_radius")
        if cloud_radius ~= self.cloud_radius then
            self.cloud_radius = cloud_radius
            self:CreateParticle()
        end
    end

    AddFOWViewer(parent:GetTeamNumber(), parent:GetAbsOrigin(), 500, self.interval, false)

    self.cooldown = (self.cooldown or 0) - self.interval
    if self.cooldown > 0 then return end

    local origin = parent:GetAbsOrigin()
    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), origin, nil, self.cloud_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, FIND_CLOSEST, true)
    local enemy = enemies[1]
    if not enemy then return end
    local bolt_ability = self:GetAbility()
    if bolt_ability:GetLevel() <= 0 then return end
    bolt_ability:CastBolt(enemy)
    enemy_origin = enemy:GetOrigin()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zeus/zeus_cloud_strike.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(self.particle, 0, parent, PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControl(particle, 1, enemy_origin)
    self.cooldown = self.cloud_bolt_interval
end

function zuus_lightning_bolt_lua_passive:OnRefresh(data)
    self:OnCreated()
end