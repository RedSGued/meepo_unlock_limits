LinkLuaModifier("modifier_undying_decay_buff_lua", "heroes/undying/undying_decay_lua/modifier_undying_decay_buff_lua", 0)
LinkLuaModifier("modifier_undying_decay_debuff_lua", "heroes/undying/undying_decay_lua/modifier_undying_decay_debuff_lua", 0)

if not undying_arms_control_modifier then 
    undying_arms_control_modifier = class({})
end


function undying_arms_control_modifier:OnCreated(data)
    if not IsServer() then return end
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_truesight", {})
    local particle_name = "amir4an/particles/heroes/undying/amir4anmods_undying_hands_debuff_ambient.vpcf"
    local particle = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    self:AddParticle(particle, false, false, -1, false, false)

    -- self.collector_modifier = self:GetCaster():FindModifierByName("modifier_undying_infect_hero_stack_collector")
    self.decay_ability = self:GetCaster():FindAbilityByName("undying_decay_lua")
    self.str_steal = self:GetAbility():GetSpecialValueFor("str_steal")
    local attack_interval = self:GetAbility():GetSpecialValueFor("attack_interval")
    local control_duration = self:GetAbility():GetSpecialValueFor("control_duration")
    self:SetDuration(control_duration, true)
    self:StartIntervalThink(attack_interval)
end

function undying_arms_control_modifier:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()

    if not parent then return end
    if not parent:IsAlive() then
        self:Destroy()
    end
    caster.bane_attack = true

    parent:AddNewModifier(caster, self.decay_ability, "modifier_undying_decay_debuff_lua", {duration = 60, str_steal = self.str_steal, decay_duration = 60})
    caster:AddNewModifier(caster, self.decay_ability, "modifier_undying_decay_buff_lua", {duration = 60, str_steal = self.str_steal, decay_duration = 60})
    caster:PerformAttack(parent, true, true, true, true, false, false, true)
    
    caster.bane_attack = false
end

function undying_arms_control_modifier:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveModifierByName("modifier_truesight")
end

function undying_arms_control_modifier:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION 
    }
end

function undying_arms_control_modifier:GetPriority()
    return MODIFIER_PRIORITY_HIGH
end

function undying_arms_control_modifier:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function undying_arms_control_modifier:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true
    }
end

function undying_arms_control_modifier:IsHidden()
    return false
end

function undying_arms_control_modifier:IsPurgable()
    return false
end