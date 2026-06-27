modifier_earthshaker_fissure_aftershock_controller = modifier_earthshaker_fissure_aftershock_controller or class({})
function modifier_earthshaker_fissure_aftershock_controller:IsPurgable() return false end
function modifier_earthshaker_fissure_aftershock_controller:IsPurgeException() return false end
function modifier_earthshaker_fissure_aftershock_controller:RemoveOnDeath() return false end
function modifier_earthshaker_fissure_aftershock_controller:IsHidden() return true end

function modifier_earthshaker_fissure_aftershock_controller:OnCreated(data)
    if not IsServer() then return end
end

function modifier_earthshaker_fissure_aftershock_controller:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
    }
end

function modifier_earthshaker_fissure_aftershock_controller:DoAfterShock()
    local unit = self:GetParent()
    local thinkers = unit.fissure_thinkers
    if not thinkers then return end
    local aftershock = self:GetParent():FindAbilityByName("earthshaker_aftershock")
    if not aftershock then return end
    local range_bonus_per_interval = aftershock:GetSpecialValueFor("aftershock_range_increase_per_level_interval")
    local bonus = 0
    if range_bonus_per_interval then
        bonus = range_bonus_per_interval * math.floor(unit:GetLevel() / aftershock:GetSpecialValueFor("aftershock_range_level_interval"))
    end
    local radius = aftershock:GetSpecialValueFor("aftershock_range")
    local stun_duration = aftershock:GetSpecialValueFor("AbilityDuration") * self:GetAbility():GetSpecialValueFor("shard_aftershock_stun_duration_pct") / 100
    if stun_duration == 0 then return end
    local after_targets = {}
    local damage = aftershock:GetSpecialValueFor("aftershock_damage")
    for thinker, _ in pairs(thinkers) do
        local enemies = FindUnitsInRadius(unit:GetTeam(), thinker:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false)
        for _, enemy in pairs(enemies) do
            if not after_targets[enemy] then
                after_targets[enemy] = true
                ApplyDamage({
                    victim = enemy,
                    attacker = unit,
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = aftershock
                })
                enemy:AddNewModifier(unit, self:GetAbility(), "modifier_stunned", {duration=stun_duration * (1 - enemy:GetStatusResistance())})
            end
        end
        local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_aftershock.vpcf", PATTACH_WORLDORIGIN, unit)
        ParticleManager:SetParticleControl(particle, 0, thinker:GetAbsOrigin())
        ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
        ParticleManager:ReleaseParticleIndex(particle)
    end
end

function modifier_earthshaker_fissure_aftershock_controller:OnAbilityExecuted(event)
    local unit = event.unit
    if unit ~= self:GetParent() then return end
    if event.ability:IsItem() then return end
    if event.ability:GetChannelTime() > 0 then return end
    self:DoAfterShock()
end