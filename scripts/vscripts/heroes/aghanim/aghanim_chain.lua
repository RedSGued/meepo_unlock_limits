
LinkLuaModifier("modifier_aghanim_chain", "heroes/aghanim/aghanim_chain", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_chain_pull", "heroes/aghanim/aghanim_chain", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier("modifier_aghanim_chain_damage", "heroes/aghanim/aghanim_chain", LUA_MODIFIER_MOTION_BOTH )

aghanim_chain = class({})

function aghanim_chain:Precache(context)
    PrecacheResource("particle", "particles/aghanim_blood.vpcf", context)
    PrecacheResource("particle", "particles/aghanim_new_chain.vpcf", context)
    PrecacheResource("particle", "particles/status_fx/status_effect_rupture.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_chain:OnSpellStart()
    if not IsServer() then return end
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb(self) then self:GetCaster():Interrupt() return end
    self.target = target
    self:GetCaster():EmitSound("Birzha.LichChain")
    target:EmitSound("Birzha.LichChain")
    target:AddNewModifier(self:GetCaster(), self, "modifier_aghanim_chain", {duration = self:GetChannelTime() })
end

function aghanim_chain:OnChannelFinish(bInterrupted)

    if self.target then
        local target_buff = self.target:FindModifierByName("modifier_aghanim_chain")
        if target_buff then
            target_buff:Destroy()
        end
    end

    if bInterrupted then return end
end

modifier_aghanim_chain = class({})

function modifier_aghanim_chain:GetTexture() return "aghanim_chain" end

function modifier_aghanim_chain:IsDebuff() return true end

function modifier_aghanim_chain:OnCreated()
    if not IsServer() then return end
    self.hook_particle = ParticleManager:CreateParticle( "particles/aghanim_new_chain.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleAlwaysSimulate( self.hook_particle )
    ParticleManager:SetParticleControlEnt( self.hook_particle, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_chain", self:GetCaster():GetOrigin() + Vector( 0, 0, 96 ), true )
    self:AddParticle(self.hook_particle, false, false, -1, false, false)

    self.start_damage = false
    self.dmg_interval = 1
    self.anim_interval = 0

    self.dist_anim = (self:GetAbility().target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D()

    self.dist_anim_2 = 0

    local dir = self:GetAbility().target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()
    self.dir = dir:Normalized()

    self:StartIntervalThink(FrameTime())
    self:OnIntervalThink()
end

function modifier_aghanim_chain:OnIntervalThink()
    if not IsServer() then return end

    if self.start_damage then
        self.dmg_interval = self.dmg_interval + FrameTime()
        if self.dmg_interval >= 1 then
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_chain_damage", {duration = 3})
            self.dmg_interval = 0
        end
    else
        self.anim_interval = self.anim_interval + FrameTime()
        if self.anim_interval >= 0.2 then
            self.start_damage = true
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_chain_pull", {duration = self:GetAbility():GetChannelTime()})
            ParticleManager:SetParticleControlEnt( self.hook_particle, 1, self:GetAbility().target, PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetAbility().target:GetOrigin() + Vector( 0, 0, 96 ), true )
        end

        if self.dist_anim_2 >= self.dist_anim then
            self.dist_anim_2 = self.dist_anim
        else
            self.dist_anim_2 = self.dist_anim_2 + (self.dist_anim / 0.2 * FrameTime())
        end

        ParticleManager:SetParticleControl(self.hook_particle, PATTACH_ABSORIGIN_FOLLOW, (self:GetCaster():GetAbsOrigin() + self.dir * self.dist_anim_2) + Vector( 0, 0, 150 ) )
    end
end

function modifier_aghanim_chain:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveModifierByName("modifier_aghanim_chain_pull")
    if self:GetCaster():IsChanneling() then
        self:GetAbility():EndChannel(false)
        self:GetCaster():MoveToPositionAggressive(self:GetParent():GetAbsOrigin())
    end
end

modifier_aghanim_chain_damage = class({})

function modifier_aghanim_chain_damage:OnCreated()
    if not IsServer() then return end
    self.damage = self:GetAbility():GetSpecialValueFor("damage") / self:GetDuration()
    local particle = ParticleManager:CreateParticle("particles/aghanim_blood.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(1)
end

function modifier_aghanim_chain_damage:OnIntervalThink()
    if not IsServer() then return end
    ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = self.damage, damage_type = DAMAGE_TYPE_MAGICAL})
end

function modifier_aghanim_chain_damage:GetStatusEffectName()
    return "particles/status_fx/status_effect_rupture.vpcf"
end

function modifier_aghanim_chain_damage:StatusEffectPriority()
    return 500
end

modifier_aghanim_chain_pull = class({})

function modifier_aghanim_chain_pull:IsHidden() return true end

function modifier_aghanim_chain_pull:OnCreated(params)
    if not IsServer() then return end

    self.pull_units_per_second = self:GetAbility():GetSpecialValueFor("range") / self:GetAbility():GetSpecialValueFor("duration")

    local distance = self:GetCaster():GetAbsOrigin() - self:GetParent():GetAbsOrigin()
    distance.z = 0

    if self:ApplyHorizontalMotionController() == false then 
        self:Destroy()
        return
    end
end

function modifier_aghanim_chain_pull:UpdateHorizontalMotion( me, dt )
    if not IsServer() then return end
    local distance = self:GetCaster():GetOrigin() - me:GetOrigin()

    if distance:Length2D() > 60 then
        me:SetOrigin( me:GetOrigin() + distance:Normalized() * self.pull_units_per_second * dt )
    end
end

function modifier_aghanim_chain_pull:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveHorizontalMotionController( self )
end

function modifier_aghanim_chain_pull:CheckState()
    return 
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_aghanim_chain_pull:DeclareFunctions()
    return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION}
end

function modifier_aghanim_chain_pull:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end
