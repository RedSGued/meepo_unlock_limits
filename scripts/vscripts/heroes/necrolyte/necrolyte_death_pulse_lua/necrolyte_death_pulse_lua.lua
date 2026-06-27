necrolyte_death_pulse_lua = necrolyte_death_pulse_lua or class({})

function necrolyte_death_pulse_lua:IsHiddenAbilityCastable()
    return true
end

function necrolyte_death_pulse_lua:GetAOERadius()
    return self:GetSpecialValueFor("area_of_effect")
end

function necrolyte_death_pulse_lua:GetCooldown(iLevel)
    return self.BaseClass.GetCooldown(self, iLevel) - self:GetCaster():FindAbilityByName("special_bonus_unique_necrophos"):GetSpecialValueFor("value")
end

function necrolyte_death_pulse_lua:OnSpellStart()
    local caster = self:GetCaster()
    local radius = self:GetAOERadius()
    local projectile_speed = self:GetSpecialValueFor("projectile_speed")
    local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false)
    caster:EmitSound("Hero_Necrolyte.DeathPulse")
    for _, unit in pairs(units) do
        ProjectileManager:CreateTrackingProjectile({
            EffectName = "particles/units/heroes/hero_necrolyte/necrolyte_pulse_enemy.vpcf",
            Ability = self,
            Source = caster,
            bProvidesVision = false,
            Target = unit,
            iMoveSpeed = projectile_speed,
            bDodgeable = false,
            bReplaceExisting = false,
            iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
        })
    end
end

function necrolyte_death_pulse_lua:OnProjectileHit(hTarget, vLocation)
    if not hTarget then return end
    local caster = self:GetCaster()
    if hTarget:GetTeamNumber() == caster:GetTeamNumber() then
        hTarget:HealWithParams(self:GetSpecialValueFor("heal"), self, false, true, caster, false)
    else
        ApplyDamage({
            victim = hTarget,
            attacker = caster,
            ability = self,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage = self:GetSpecialValueFor("damage"),
        })
    end
end