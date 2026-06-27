-- earthshaker_boss
-- stone_shiled
-- stone_shield_value

modifier_earthshaker_stone_shield = modifier_earthshaker_stone_shield or class({})
function modifier_earthshaker_stone_shield:IsPurgable() return false end
function modifier_earthshaker_stone_shield:IsPurgeException() return false end
function modifier_earthshaker_stone_shield:RemoveOnDeath() return true end
function modifier_earthshaker_stone_shield:IsHidden() return false end
function modifier_earthshaker_stone_shield:GetPriority() return 9999 end
function modifier_earthshaker_stone_shield:StatusEffectPriority() return 9999 end

function modifier_earthshaker_stone_shield:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    self.barrier = self:GetAbility():GetSpecialValueFor("max_barrier") / 100 * parent:GetMaxHealth()
    self.max_barrier = self.barrier
    CustomNetTables:SetTableValue("stone_shield", tostring(parent:GetEntityIndex()), {stone_shield_value=self.barrier, max_shield_value=self.max_barrier})

    self:StartIntervalThink(FrameTime())
    self.particle = ParticleManager:CreateParticle("particles/stone_shield_progress_bar.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:SetParticleControl(self.particle, 3, Vector(1, 0, 0))
    self:AddParticle(self.particle, false, false, -1, false, true)
    parent:EmitSound("Hero_Medusa.StoneGaze.Stun")
end

function modifier_earthshaker_stone_shield:OnIntervalThink()
    if self:GetParent():GetHealth() == self:GetParent():GetMaxHealth() then
        self:GetAbility():EndCooldown()
        self:Destroy() 
    end
    local pct = self.barrier / self.max_barrier
    ParticleManager:SetParticleControl(self.particle, 3, Vector(pct, 0, 0))
end

function modifier_earthshaker_stone_shield:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
        MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
        MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE,
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE  
    }
end

function modifier_earthshaker_stone_shield:GetModifierMoveSpeed_Absolute()
    return self:GetAbility():GetSpecialValueFor("movespeed")
end

function modifier_earthshaker_stone_shield:GetModifierPercentageCasttime()
    return -self:GetAbility():GetSpecialValueFor("cast_time_slow")
end

function modifier_earthshaker_stone_shield:GetModifierAttackSpeedPercentage()
    return -self:GetAbility():GetSpecialValueFor("attack_speed_slow")
end

function modifier_earthshaker_stone_shield:GetModifierTurnRate_Percentage()
    return -self:GetAbility():GetSpecialValueFor("turn_rate_slow")
end

function modifier_earthshaker_stone_shield:CheckState()
    return {
    }
end

function modifier_earthshaker_stone_shield:GetStatusEffectName()
    return "particles/status_fx/status_effect_statue.vpcf"
end

function modifier_earthshaker_stone_shield:GetAbsoluteNoDamagePhysical(event)
    if not IsServer() then return end
    local target = event.target
    local damage_type = event.damage_type
    if target == self:GetParent() then
        local damage = event.damage - self.barrier
        self.barrier = math.max(0, self.barrier - event.damage)
        CustomNetTables:SetTableValue("stone_shield", tostring(target:GetEntityIndex()), {stone_shield_value=self.barrier, max_shield_value=self.max_barrier})
        -- if damage > 0 then
        --     ApplyDamage({
        --         attacker = event.attacker,
        --         victim = target,
        --         ability = self:GetAbility(),
        --         damage_type = event.damage_type,
        --         damage = damage,
        --         damage_flags = DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_IGNORES_MAGIC_ARMOR + DOTA_DAMAGE_FLAG_IGNORES_PHYSICAL_ARMOR + DOTA_DAMAGE_FLAG_REFLECTION
        --     })
        -- end
        if self.barrier == 0 then self:Destroy() end
    end
    return 1
end

function modifier_earthshaker_stone_shield:GetAbsoluteNoDamageMagical()
    return 1
end

function modifier_earthshaker_stone_shield:GetAbsoluteNoDamagePure()
    return 1
end

function modifier_earthshaker_stone_shield:GetModifierHealthRegenPercentage()
    return self:GetAbility():GetSpecialValueFor("health_regen")
end

function modifier_earthshaker_stone_shield:OnDestroy()
    if not IsServer() then return end
    CustomNetTables:SetTableValue("stone_shield", tostring(self:GetParent():GetEntityIndex()), {stone_shield_value=0, max_shield_value=0})
end