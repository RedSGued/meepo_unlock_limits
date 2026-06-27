storm_spirit_static_remnant_thinker = storm_spirit_static_remnant_thinker or class({})

function storm_spirit_static_remnant_thinker:IsPurgable() return false end
function storm_spirit_static_remnant_thinker:IsPurgeException() return false end
function storm_spirit_static_remnant_thinker:RemoveOnDeath() return true end
function storm_spirit_static_remnant_thinker:DestroyOnExpire() return true end

function storm_spirit_static_remnant_thinker:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    parent:AddNoDraw()
    self.particle = data.particle
    self.remnant_activate_aoe = ability:GetSpecialValueFor("static_remnant_radius")
    self.damage_aoe = ability:GetSpecialValueFor("static_remnant_damage_radius")
    self.activate_time = ability:GetSpecialValueFor("static_remnant_delay")
    self.damage = ability:GetSpecialValueFor("static_remnant_damage")
    self.static_remnant_vision_radius_day = ability:GetSpecialValueFor("static_remnant_vision_radius_day")
    self.static_remnant_vision_radius_night = ability:GetSpecialValueFor("static_remnant_vision_radius_night")
    self.time = 0
    self.is_upgraded = ability:bIsUpgraded()
    self:StartIntervalThink(FrameTime())
    self.attack_cooldown = 0

    self.is_attacking = false
    self.sequence_frame = 0
    self.sequence_number = RandomInt(29, 34)
end

function storm_spirit_static_remnant_thinker:DoAnimation()
    -- print(self.is_attacking, self.sequence_frame, self.attack_cooldown)
    if self.is_attacking and self.sequence_frame < 30 then
        self.sequence_frame = self.sequence_frame + 1
        if self.sequence_frame == 15 then
            local projectile = ProjectileManager:CreateTrackingProjectile({
                EffectName = "particles/units/heroes/hero_stormspirit/stormspirit_base_attack.vpcf",
                Source = self:GetParent(),
                Ability = self:GetAbility(),
                Target = self.enemy,
                iMoveSpeed = self:GetCaster():GetProjectileSpeed()
            })
        end
    elseif self.is_attacking and self.sequence_frame == 30 then
        self.is_attacking = false 
        self.sequence_frame = 0
        self.sequence_number = RandomInt(29, 34)
    elseif not self.is_attacking and self.sequence_frame < 15 then
        self.sequence_frame = self.sequence_frame + 1
    end

    ParticleManager:SetParticleControl(self.particle, 2, Vector(self.sequence_number, self:GetCaster():GetModelScale(), self.sequence_frame))
end

function storm_spirit_static_remnant_thinker:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()

    if self.is_upgraded and not parent:HasModifier("storm_spirit_static_remnant_movement") then
        self:DoAnimation()
    end

    local caster = self:GetCaster()
    local vision_radius = GameRules:IsDaytime() and self.static_remnant_vision_radius_day or self.static_remnant_vision_radius_night
    AddFOWViewer(parent:GetTeamNumber(), parent:GetAbsOrigin(), vision_radius, FrameTime(), false)
    self.time = self.time + FrameTime()
    if self.time < self.activate_time then return end
    
    if self.is_upgraded and not parent:HasModifier("storm_spirit_static_remnant_movement") then
        local attack_range = caster:Script_GetAttackRange()
        local enemies = FindUnitsInRadius(
            parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, attack_range, DOTA_UNIT_TARGET_TEAM_ENEMY, 
            DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, FIND_CLOSEST, false
        )
        local enemy = enemies[1]
        if enemy and self.attack_cooldown == 0 then
            self.enemy = enemy
            self.attack_cooldown = 1
            self.is_attacking = true
            self.sequence_number = 24
            self.sequence_frame = 0
        else
            self.attack_cooldown = max(0, self.attack_cooldown - FrameTime())
        end
    end

    local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, self.remnant_activate_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false
    )
    if #enemies <= 0 then return end
    self:DamageEnemies()
end

function storm_spirit_static_remnant_thinker:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true, 
        [MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true
    }
end

function storm_spirit_static_remnant_thinker:DamageEnemies()
    local parent = self:GetParent()
    parent:EmitSound("Hero_StormSpirit.StaticRemnantExplode")
    local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, self.damage_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false
    )
    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy, 
            attacker = self:GetCaster(),
            damage = self.damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self:GetAbility()
        })
    end
    self:Destroy()
end

function storm_spirit_static_remnant_thinker:OnDestroy()
    if not IsServer() then return end
    if self:GetRemainingTime() <= 0 then
        self:DamageEnemies()
    end
    local parent = self:GetParent()
    ParticleManager:DestroyParticle(self.particle, false)
    if parent and not parent:IsNull() then
        UTIL_Remove(parent)
    end
end