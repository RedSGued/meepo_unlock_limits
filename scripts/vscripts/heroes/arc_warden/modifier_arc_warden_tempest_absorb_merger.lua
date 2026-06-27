LinkLuaModifier("modifier_arc_warden_tempest_absorb_buff", "heroes/arc_warden/modifier_arc_warden_tempest_absorb_buff", 0)

modifier_arc_warden_tempest_absorb_merger = modifier_arc_warden_tempest_absorb_merger or class({})
function modifier_arc_warden_tempest_absorb_merger:IsPurgable() return false end
function modifier_arc_warden_tempest_absorb_merger:IsPurgeException() return false end
function modifier_arc_warden_tempest_absorb_merger:RemoveOnDeath() return true end
function modifier_arc_warden_tempest_absorb_merger:IsHidden() return true end

function modifier_arc_warden_tempest_absorb_merger:OnCreated(data)
    if not IsServer() then return end
    local speed = self:GetAbility():GetSpecialValueFor("speed")
    local max_duration = self:GetAbility():GetSpecialValueFor("max_duration")
    local caster_pos = self:GetCaster():GetAbsOrigin()
    local tempest_pos = self:GetCaster():GetTempest():GetAbsOrigin()
    local distance = (caster_pos - tempest_pos):Length2D() / 2
    local center = (caster_pos - tempest_pos) / 2 + tempest_pos
    local speed = math.max(speed, distance/max_duration)
    self:GetParent():EmitSound("Hero_ArcWarden.Absorb.Cast")
    self:GetParent():EmitSound("Hero_ArcWarden.Absorb.Loop")
    self.forward = (center - self:GetParent():GetAbsOrigin())
    self.forward.z = 0
    self.forward = self.forward:Normalized()
    self.interval = 1/144
    self.velocity = self.forward * speed
    self.velocity.z = 0
    self:StartIntervalThink(self.interval)
    local duration = distance/speed
    self:SetDuration(duration, true)
    self:GetParent():AddActivityModifier("forcestaff_friendly")
    self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_FLAIL, 0.53333/duration)
    self:GetParent():Stop()
    self.new_hp = self:GetCaster():GetHealth() + self:GetParent():GetHealth()
    local charge_particle = ParticleManager:CreateParticle("particles/arc_warden_absorb/merger_charge.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(charge_particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
    self:AddParticle(charge_particle, false, false, -1, false, false)
    local charge_rune_particle = ParticleManager:CreateParticle("particles/arc_warden_absorb/charge_rune.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(charge_rune_particle, false, false, -1, false, false)
    if self:GetParent():IsTempestDouble() then
        local tempest_mod = self:GetParent():FindModifierByName("modifier_kill")
        local duration
        if tempest_mod then
            duration = tempest_mod:GetRemainingTime()
            tempest_mod:SetDuration(-1, true)
        end
        local owner = self:GetParent():GetOwnerEntity()
        local mod_merger = owner:FindModifierByName(self:GetName())
        mod_merger.buff_duration = duration
        local particle = ParticleManager:CreateParticle("particles/arc_warden_absorb/absorb_merger.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
        ParticleManager:SetParticleControlEnt(particle, 1, owner, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
        self:AddParticle(particle, false, false, -1, false, false)
    end
end

function modifier_arc_warden_tempest_absorb_merger:OnIntervalThink()
    parent = self:GetParent()
    parent:SetForwardVector(self.forward)
    parent_pos = parent:GetAbsOrigin()
    parent_pos = parent_pos + self.velocity * self.interval
    parent_pos.z = GetGroundHeight(parent_pos, nil)
    parent:SetAbsOrigin(parent_pos)
end

function modifier_arc_warden_tempest_absorb_merger:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent:IsAlive() then return end
    parent:StopSound("Hero_ArcWarden.Absorb.Loop")
    parent:RemoveGesture(ACT_DOTA_FLAIL)
    parent:ClearActivityModifiers()
    if parent:IsTempestDouble() then
        local new_hp = self.new_hp 
        Timers:CreateTimer(FrameTime(), function()
            caster:SetHealth(new_hp)
        end)
        parent:AddNoDraw()
        parent:Kill(nil, nil)
    else
        local tempest = parent:GetTempest() 
        parent:AddNewModifier(parent, self:GetAbility(), "modifier_arc_warden_tempest_absorb_buff", {duration=self.buff_duration})
    end
    if parent:IsAlive() then
        GridNav:DestroyTreesAroundPoint(parent:GetAbsOrigin(), parent:GetHullRadius(), true)
        FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
    end
end

function modifier_arc_warden_tempest_absorb_merger:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end