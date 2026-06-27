LinkLuaModifier("storm_spirit_static_remnant_thinker", "heroes/storm_spirit/storm_spirit_static_remnant_lua/storm_spirit_static_remnant_thinker", 0)
LinkLuaModifier("storm_spirit_static_remnant_movement", "heroes/storm_spirit/storm_spirit_static_remnant_lua/storm_spirit_static_remnant_movement", 0)

storm_spirit_static_remnant_lua = storm_spirit_static_remnant_lua or class({})

function storm_spirit_static_remnant_lua:OnAbilityUpgrade(hAbility)
    local ability_name = hAbility:GetAbilityName()
    local level = hAbility:GetLevel()
    local level_needed = hAbility:GetUpgradeLevel()
    local caster = self:GetCaster()
    if ability_name == "storm_spirit_overload" and level == level_needed then
        local ability = caster:AddAbility("storm_spirit_overload_lua")
        ability:SetLevel(level)
        caster:SwapAbilities("storm_spirit_overload", "storm_spirit_overload_lua", false, true)
    end
end

function storm_spirit_static_remnant_lua:GetBehavior()
    local is_point_targeted = self:GetSpecialValueFor("is_point_targeted") == 1
    return is_point_targeted and DOTA_ABILITY_BEHAVIOR_POINT or DOTA_ABILITY_BEHAVIOR_NO_TARGET
end

function storm_spirit_static_remnant_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "storm_spirit_static_remnant_30lvl"
    else
        return "storm_spirit_static_remnant"
    end
end

function storm_spirit_static_remnant_lua:GetCastRange()
    if IsServer() then return end

    local cast_range = self:GetSpecialValueFor("AbilityCastRange")
    return cast_range
end

function storm_spirit_static_remnant_lua:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local cursor_position = self:GetCursorPosition()
    local behavior = self:GetBehavior()
    local origin = caster:GetAbsOrigin()
    local remnant_life_duration = self:GetDuration()
    caster:EmitSound("Hero_StormSpirit.StaticRemnantPlant")
    remnant_thinker = CreateUnitByName("npc_dota_stormspirit_remnant", origin, false, caster, caster, caster:GetTeamNumber())

    if behavior == DOTA_ABILITY_BEHAVIOR_POINT then --Facet
        local particle_name = "particles/units/heroes/hero_stormspirit/stormspirit_moving_remnant.vpcf"
        if self:bIsUpgraded() then
            particle_name = "particles/units/heroes/hero_stormspirit/stormspirit_moving_remnant_30lvl.vpcf"
        end
        particle = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN, caster)
        ParticleManager:SetParticleControlEnt(particle, 0, remnant_thinker, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), true)
        ParticleManager:SetParticleControlEnt(particle, 1, caster, PATTACH_ABSORIGIN, "attach_hitloc", Vector(0, 0, 0), true)
        remnant_thinker:AddNewModifier(caster, self, "storm_spirit_static_remnant_thinker", {duration = remnant_life_duration, particle = particle})
        remnant_thinker:AddNewModifier(caster, self, "storm_spirit_static_remnant_movement", {particle = particle})
    elseif behavior == DOTA_ABILITY_BEHAVIOR_NO_TARGET then --No facet
        local particle_name = "particles/units/heroes/hero_stormspirit/stormspirit_static_remnant.vpcf"
        if self:bIsUpgraded() then
            particle_name = "particles/units/heroes/hero_stormspirit/stormspirit_static_remnant_30lvl_spirit_static_remnant.vpcf"
        end
        particle = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN, caster)
        ParticleManager:SetParticleControlEnt(particle, 1, caster, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
        ParticleManager:SetParticleControl(particle, 2, Vector(RandomInt(29, 34), caster:GetModelScale(), 0))
    
        remnant_thinker:AddNewModifier(caster, self, "storm_spirit_static_remnant_thinker", {duration = remnant_life_duration, particle = particle})
    end
end

function storm_spirit_static_remnant_lua:OnProjectileHit_ExtraData(hTarget, vLocation)
    if not hTarget then return end
    local caster = self:GetCaster()
    local multiplier = self:GetSpecialValueFor("static_remnant_attack_damage_perc") / 100
    caster:PerformAttack(hTarget, true, true, true, false, false, true, false)
    ApplyDamage({
        victim = hTarget,
        attacker = caster,
        damage = caster:GetAverageTrueAttackDamage(nil) * multiplier,
        damage_type = DAMAGE_TYPE_PHYSICAL,
    })
end