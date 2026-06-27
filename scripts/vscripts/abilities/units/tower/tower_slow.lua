LinkLuaModifier("modifier_tower_slow_aura", "abilities/units/tower/tower_slow", 0)
LinkLuaModifier("modifier_tower_slow_debuff", "abilities/units/tower/tower_slow", 0)

tower_slow = tower_slow or class({})

function tower_slow:Spawn()
    if not IsServer() then return end
    self:SetLevel(1)
end

function tower_slow:GetIntrinsicModifierName()
    return "modifier_tower_slow_aura"
end

modifier_tower_slow_aura = modifier_tower_slow_aura or class({})
function modifier_tower_slow_aura:IsPurgable() return false end
function modifier_tower_slow_aura:IsPurgeException() return false end
function modifier_tower_slow_aura:RemoveOnDeath() return false end
function modifier_tower_slow_aura:IsHidden() return true end
function modifier_tower_slow_aura:IsAura() return true end
function modifier_tower_slow_aura:GetCastRange(vLocation, hTarget) return self:GetAbility():GetSpecialValueFor("radius") end

function modifier_tower_slow_aura:OnCreated(data)
    if not IsServer() then return end
    self:StartIntervalThink(FrameTime())
end

function modifier_tower_slow_aura:OnIntervalThink()
    if GameRules:GetDOTATime(false, false) < 420 then return end
    local unit_name = self:GetParent():GetUnitName()
    local is_particle = not string.find(unit_name, "tower4")
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    if is_particle and not self.particle then
        local particle = ParticleManager:CreateParticle("amir4an/particles/heroes/undying/amir4anmods_undying_tower_ground_ambient.vpcf", PATTACH_ABSORIGIN, self:GetParent())
        ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
        if string.find(unit_name, "badguys") then
            ParticleManager:SetParticleControl(particle, 1, Vector(255, 0, 0))
        else
            ParticleManager:SetParticleControl(particle, 1, Vector(0, 255, 212))
        end    
        ParticleManager:SetParticleControl(particle, 2, Vector(700, 0, 0))
        ParticleManager:SetParticleControl(particle, 3, self:GetParent():GetAbsOrigin())
        self:AddParticle(particle, false, false, -1, false, false)
        self.particle = particle
    end
    self:StartIntervalThink(-1)
end

function modifier_tower_slow_aura:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE 
    }
end

function modifier_tower_slow_aura:GetModifierIncomingDamage_Percentage()
    return -self:GetAbility():GetSpecialValueFor("damage_resistance")
end

function modifier_tower_slow_aura:GetAuraRadius()
    return self.radius
end

function modifier_tower_slow_aura:GetAuraDuration()
    return FrameTime()
end

function modifier_tower_slow_aura:GetAuraSearchFlags()
    return 0
end

function modifier_tower_slow_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY 
end

function modifier_tower_slow_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HEROES_AND_CREEPS
end

function modifier_tower_slow_aura:GetModifierAura()
    if self:GetParent():HasModifier("modifier_treant_tower_disabled") then return end
    return "modifier_tower_slow_debuff"
end

modifier_tower_slow_debuff = modifier_tower_slow_debuff or class({})
function modifier_tower_slow_debuff:IsPurgable() return false end
function modifier_tower_slow_debuff:IsPurgeException() return false end
function modifier_tower_slow_debuff:RemoveOnDeath() return true end
function modifier_tower_slow_debuff:IsHidden() return false end

function modifier_tower_slow_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_DISABLE_HEALING 
    }
end

function modifier_tower_slow_debuff:GetModifierMoveSpeedBonus_Percentage()
    if GameRules:GetDOTATime(false, false) < 420 then return 0 end
    return -self:GetAbility():GetSpecialValueFor("slow_pct")
end

function modifier_tower_slow_debuff:GetDisableHealing()
    if GameRules:GetDOTATime(false, false) < 420 then return 0 end
    return 1
end