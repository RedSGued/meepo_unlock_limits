anessix_phantom_pain = class({})

LinkLuaModifier("modifier_anessix_phantom_pain", "heroes/anessix/anessix_phantom_pain", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_phantom_pain_aura", "heroes/anessix/anessix_phantom_pain", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_phantom_pain_bush", "heroes/anessix/anessix_phantom_pain", LUA_MODIFIER_MOTION_NONE)

function anessix_phantom_pain:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/anessix/anessix_summon_golem.vpcf', context )
end

function anessix_phantom_pain:OnUpgrade()
    if not self:GetCaster():HasModifier("modifier_anessix_phantom_pain") then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_phantom_pain", {})
    end
end

modifier_anessix_phantom_pain = class({})
--Classifications template
function modifier_anessix_phantom_pain:IsHidden()
    return true
end

function modifier_anessix_phantom_pain:IsDebuff()
    return false
end

function modifier_anessix_phantom_pain:IsPurgable()
    return false
end

function modifier_anessix_phantom_pain:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_phantom_pain:IsStunDebuff()
    return false
end

function modifier_anessix_phantom_pain:RemoveOnDeath()
    return false
end

function modifier_anessix_phantom_pain:DestroyOnExpire()
    return false
end

function modifier_anessix_phantom_pain:OnCreated()
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.damage_reduction = self:GetAbility():GetSpecialValueFor("damage_reduction")
end

function modifier_anessix_phantom_pain:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.damage_reduction = self:GetAbility():GetSpecialValueFor("damage_reduction")
end

function modifier_anessix_phantom_pain:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_anessix_phantom_pain:GetModifierIncomingDamage_Percentage()
    if self:GetParent():IsHero() then
        return 0
    end
    return self.damage_reduction
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_anessix_phantom_pain:IsAura()
    return self:GetParent():IsRealHero()
end

function modifier_anessix_phantom_pain:GetModifierAura()
    return "modifier_anessix_phantom_pain_aura"
end

function modifier_anessix_phantom_pain:GetAuraRadius()
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("radius")
    end
    return self.radius
end

function modifier_anessix_phantom_pain:GetAuraDuration()
    return 0.5
end

function modifier_anessix_phantom_pain:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_anessix_phantom_pain:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_anessix_phantom_pain:GetAuraSearchFlags()
    return 0
end

modifier_anessix_phantom_pain_aura = class({})
--Classifications template
function modifier_anessix_phantom_pain_aura:IsHidden()
    return true
end

function modifier_anessix_phantom_pain_aura:IsDebuff()
    return true
end

function modifier_anessix_phantom_pain_aura:IsPurgable()
    return false
end

function modifier_anessix_phantom_pain_aura:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_phantom_pain_aura:IsStunDebuff()
    return false
end

function modifier_anessix_phantom_pain_aura:RemoveOnDeath()
    return true
end

function modifier_anessix_phantom_pain_aura:DestroyOnExpire()
    return true
end

function modifier_anessix_phantom_pain_aura:OnDestroy()
    if not IsServer() then
        return
    end
    if self:GetParent():HasModifier("modifier_anessix_demon_revenge_target") then
        return
    end
    if not self:GetParent():IsAlive() then
        local caster = self:GetCaster()
        local health = self:GetCaster():GetMaxHealth() * self:GetAbility():GetSpecialValueFor("health") / 100
        local damage = self:GetAbility():GetSpecialValueFor("damage")
        local regen = self:GetAbility():GetSpecialValueFor("regen")
        local armor = self:GetAbility():GetSpecialValueFor("armor")
        local mana = self:GetAbility():GetSpecialValueFor("mana")
        local move_speed = self:GetAbility():GetSpecialValueFor("move_speed")

        local unit = CreateUnitByName("npc_dota_anessix_golem_small", self:GetParent():GetOrigin(), true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
        unit:SetBaseMaxHealth(health)
        unit:SetMaxHealth(health)
        unit:SetHealth(health)
        -- unit:SetBaseHealthRegen(regen)
        unit:SetPhysicalArmorBaseValue(armor)
        unit:SetBaseDamageMin(damage)
        unit:SetBaseDamageMax(damage)
        unit:SetMaxMana(mana)
        unit:SetBaseMoveSpeed(move_speed)
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kill", {duration = self:GetAbility():GetSpecialValueFor("life_time")})
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_anessix_phantom_pain", {})
        if self:GetCaster():FindAbilityByName("special_bonus_unique_anessix7"):GetLevel() > 0 then
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_anessix_phantom_pain_bush", {})
        end
        local pcf = ParticleManager:CreateParticle("particles/underlords/anessix/anessix_summon_golem.vpcf", PATTACH_POINT_FOLLOW, unit)
        ParticleManager:SetParticleControl(pcf, 0, unit:GetAbsOrigin())
        ParticleManager:SetParticleControl(pcf, 1, unit:GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex(pcf)
        unit.spawned = true
        unit:SetContextThink("auto_controll", function(unit)
            local target = caster:FindAbilityByName("anessix_demon_revenge").target
            if target ~= nil then
                unit:MoveToTargetToAttack(target)
                return 0.1
            end
            if unit.spawned or unit:GetAggroTarget() == nil then
                unit.spawned = false
                local units = FindUnitsInRadius(caster:GetTeamNumber(), unit:GetAbsOrigin(), nil, 1200,  DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_CLOSEST, false)
                if units[1] ~= nil then
                    unit:MoveToTargetToAttack(units[1])
                    return 0.1
                end
            end
            if unit.spawned or unit:GetAggroTarget() == nil then
                unit.spawned = false
                local units = FindUnitsInRadius(caster:GetTeamNumber(), unit:GetAbsOrigin(), nil, 5000,  DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
                if units[1] ~= nil then
                    unit:MoveToTargetToAttack(units[1])
                    return 0.1
                end
            end
            return 0.1
        end, 0.1)
    end
end


modifier_anessix_phantom_pain_bush = class({})
--Classifications template
function modifier_anessix_phantom_pain_bush:IsHidden()
    return false
end

function modifier_anessix_phantom_pain_bush:IsDebuff()
    return false
end

function modifier_anessix_phantom_pain_bush:IsPurgable()
    return false
end

function modifier_anessix_phantom_pain_bush:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_phantom_pain_bush:IsStunDebuff()
    return false
end

function modifier_anessix_phantom_pain_bush:RemoveOnDeath()
    return true
end

function modifier_anessix_phantom_pain_bush:DestroyOnExpire()
    return true
end

function modifier_anessix_phantom_pain_bush:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_anessix_phantom_pain_bush:OnAttackLanded(data)
    if data.attacker == self:GetParent() then
        data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = 1 * (1- data.target:GetStatusResistance())})
    end
endetParent() then
        data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = 1 * (1- data.target:GetStatusResistance())})
    end
end