LinkLuaModifier("undying_arms_control_modifier", "heroes/undying/undying_arms/undying_arms_control_modifier", 0)

if not undying_arms then
    undying_arms = class({})
end

function undying_arms:OnUpgrade()
    local caster = self:GetCaster()

    local soul_rip = caster:FindAbilityByName("undying_soul_rip")
    soul_rip:SetLevel(self:GetLevel())
end

function undying_arms:GetCooldown(iLevel)
    return self.BaseClass.GetCooldown(self, iLevel) / self:GetCaster():GetCooldownReduction()
end

function undying_arms:OnSpellStart()
    if not IsServer() then return end

    local target = self:GetCursorTarget()
    local caster = self:GetCaster()

    if target then
        local soul_rip = caster:FindAbilityByName("undying_soul_rip")
        if soul_rip then
            soul_rip:OnSpellStart()
        end
        self:EndCooldown()
        self:StartCooldown(soul_rip:GetCooldown(soul_rip:GetLevel()) * caster:GetCooldownReduction())
        return
    end

    local end_pos = self:GetCursorPosition()
    local start_pos = self:GetCaster():GetOrigin()
    local radius = self:GetSpecialValueFor("radius")
    local speed = self:GetSpecialValueFor("speed")
    local time = self:GetSpecialValueFor("time")
    
    self.sound_time = 1.8
    self.sound_unit = CreateModifierThinker(caster, self, "modifier_invulnerable", {}, caster:GetAbsOrigin(), caster:GetTeamNumber(), false)

    caster:AddNewModifier(caster, self, "modifier_heavens_halberd_debuff", {duration = time})

    local projectile_info = {
        EffectName = "amir4an/particles/heroes/undying/amir4anmods_undying_hands_abilities_ambient.vpcf",
        Ability = self,
        Source = caster,
        vSpawnOrigin = start_pos,

        vVelocity = (end_pos - start_pos):Normalized() * speed,
        fDistance = time * speed,
        fStartRadius = radius,
        fEndRadius = radius,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP + DOTA_UNIT_TARGET_BASIC,
        iUnitTargetFlags = self:GetAbilityTargetFlags(),

        bProvidesVision = true,
		iVisionRadius = 500,
		iVisionTeamNumber = caster:GetTeamNumber(),
    }
    local projectile = ProjectileManager:CreateLinearProjectile(projectile_info)
end

function undying_arms:OnProjectileHit(hTarget, vLocation)
    local caster = self:GetCaster()
    if not hTarget then 
        local caster = caster

        if self.sound_unit then
            UTIL_Remove(self.sound_unit)
        end
        return
    end
    
    local damage = self:GetSpecialValueFor("damage")
    local caster_damage = caster:GetAverageTrueAttackDamage(nil)
    
    ApplyDamage({ victim = hTarget, attacker = caster, damage = damage + caster_damage, damage_type = DAMAGE_TYPE_PHYSICAL, ability = self })

    if hTarget:IsAlive() and hTarget:IsRealHero() then
        hTarget:AddNewModifier(caster, self, "undying_arms_control_modifier", {})
    end
end

function undying_arms:OnProjectileThink(vLocation)
    if not IsServer() then return end
    if not self.sound_unit then return end
    self.sound_time = self.sound_time + FrameTime()
    self.sound_unit:SetAbsOrigin(vLocation)
    if self.sound_time >= 1.8 then
        self.sound_time = 0
        self.sound_unit:EmitSound("MeepoBoss.undying.ArmsLoop")
    end
end

function undying_arms:IsRefreshable()
    return false
end