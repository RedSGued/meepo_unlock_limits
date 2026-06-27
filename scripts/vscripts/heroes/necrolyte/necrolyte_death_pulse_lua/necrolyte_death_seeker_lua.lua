LinkLuaModifier("modifier_necrolyte_death_seeker_lua", "heroes/necrolyte/necrolyte_death_pulse_lua/necrolyte_death_seeker_lua", LUA_MODIFIER_MOTION_NONE)

necrolyte_death_seeker_lua = necrolyte_death_seeker_lua or class({})

function necrolyte_death_seeker_lua:OnStolen(hSourceAbility)
    local caster = self:GetCaster()
    local death_pulse = caster:FindAbilityByName("necrolyte_death_pulse_lua")
    if not death_pulse then
        death_pulse = caster:AddAbility("necrolyte_death_pulse_lua")
    end
    death_pulse:SetHidden(true)
    death_pulse:SetLevel(hSourceAbility:GetLevel())
end

function necrolyte_death_seeker_lua:OnUnStolen()
    local caster = self:GetCaster()
    local death_pulse = caster:FindAbilityByName("necrolyte_death_pulse_lua")
    if death_pulse then
        caster:RemoveAbility("necrolyte_death_pulse_lua")
    end
end

function necrolyte_death_seeker_lua:OnSpellStart()
    local caster = self:GetCaster()
    local enemy = self:GetCursorTarget()

    if enemy:TriggerSpellAbsorb(self) then
        return
    end

    local death_pulse = caster:FindAbilityByName("necrolyte_death_pulse_lua")
    if not death_pulse or death_pulse:GetLevel() == 0 then
        return
    end

    local projectile_multiplier = self:GetSpecialValueFor("projectile_multiplier")
    local projectile_speed = death_pulse:GetSpecialValueFor("projectile_speed") * projectile_multiplier / 100

    if projectile_speed == 0 then
        return
    end

    caster:EmitSound("Hero_Necrolyte.DeathSeeker")
    if enemy == caster then
        self:OnProjectileHit(nil, caster:GetAbsOrigin())
    end

    local delta = enemy:GetAbsOrigin() - caster:GetAbsOrigin()
    local distance = delta:Length2D()
    local direction = (delta):Normalized()
    local velocity = direction*projectile_speed
    caster:AddNewModifier(caster, self, "modifier_necrolyte_death_seeker_lua", {})
    ProjectileManager:CreateLinearProjectile({
        EffectName = "particles/units/heroes/hero_necrolyte/necrolyte_death_seeker_linear_enemy.vpcf",
        Ability = self,
        Source = caster,
        vSpawnOrigin = caster:GetAbsOrigin(),
        bProvidesVision = false,
        vVelocity = velocity,
        fDistance = distance
    })
end

function necrolyte_death_seeker_lua:OnProjectileHit(hTarget, vLocation)
    local caster = self:GetCaster()
    if not hTarget then
        FindClearSpaceForUnit(caster, vLocation, true)
        caster:RemoveModifierByName("modifier_necrolyte_death_seeker_lua")
        local death_pulse = caster:FindAbilityByName("necrolyte_death_pulse_lua")
        if death_pulse then death_pulse:OnSpellStart() end
        return
    end
end

modifier_necrolyte_death_seeker_lua = modifier_necrolyte_death_seeker_lua or class({})
function modifier_necrolyte_death_seeker_lua:IsPurgable() return false end
function modifier_necrolyte_death_seeker_lua:IsPurgeException() return false end
function modifier_necrolyte_death_seeker_lua:RemoveOnDeath() return true end
function modifier_necrolyte_death_seeker_lua:IsHidden() return true end

function modifier_necrolyte_death_seeker_lua:OnCreated()
    if not IsServer() then return end
    self:GetParent():AddNoDraw()
end

function modifier_necrolyte_death_seeker_lua:CheckState()
    return{
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
    }
end

function modifier_necrolyte_death_seeker_lua:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveNoDraw()
end