LinkLuaModifier("modifier_zuus_arc_lightning_lua_static_electricity", "heroes/zuus/zuus_arc_lightning_lua/modifier_zuus_arc_lightning_lua_static_electricity", 0)

zuus_arc_lightning_lua = zuus_arc_lightning_lua or class({})

function zuus_arc_lightning_lua:OnAbilityUpgrade(hAbility)
    local ability_name = hAbility:GetAbilityName()
    local level = hAbility:GetLevel()
    local level_needed = hAbility:GetUpgradeLevel()
    local caster = self:GetCaster()
    if ability_name == "zuus_thundergods_wrath" and level == level_needed then
        hAbility:SetStealable(false)
        local ability = caster:AddAbility("zuus_thundergods_wrath_lua")
        ability:SetLevel(level)
        caster:SwapAbilities("zuus_thundergods_wrath", "zuus_thundergods_wrath_lua", false, true)
        ability:StartCooldown(hAbility:GetCooldownTimeRemaining())
    end
    if ability_name == "zuus_heavenly_jump" and level == level_needed then
        local ability = caster:AddAbility("zuus_heavenly_jump_lua")
        ability:SetLevel(level)
        caster:SwapAbilities("zuus_heavenly_jump", "zuus_heavenly_jump_lua", false, true)
        ability:StartCooldown(hAbility:GetCooldownTimeRemaining())
        local ability = caster:AddAbility("zuus_heavenly_jump_lua_end")
        ability:SetLevel(1)
    end
end

function zuus_arc_lightning_lua:GetAbilityTextureName()
    return self:bIsUpgraded() and "zuus_arc_lightning_30lvl" or "zuus_arc_lightning"
end

function zuus_arc_lightning_lua:Precache(context)
    local particles = {
        "particles/units/heroes/hero_zuus/zuus_static_electricity_counter_stack.vpcf",
        "particles/units/heroes/hero_zuus/zuus_static_electricity_stack.vpcf",
        "particles/units/heroes/hero_zuus/zuus_arc_lightning_head.vpcf",
        "particles/units/heroes/hero_zuus/zuus_static_electricity_ambient.vpcf"
    }
    for _, particle in pairs(particles) do
        PrecacheResource("particle", particle, context)
    end
end

function zuus_arc_lightning_lua:FindNextEnemy(prev_enemy, enemies_cache)
    local caster = self:GetCaster()
    local damage = self:GetSpecialValueFor("arc_damage")
    local radius = self:GetSpecialValueFor("radius")

    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), prev_enemy:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_CLOSEST, false)
    for _, enemy in pairs(enemies) do
        local ent_index = enemy:GetEntityIndex()
        if not enemies_cache[ent_index] then
            enemy:EmitSound("Hero_Zuus.ArcLightning.Cast")
            enemies_cache[ent_index] = true
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self
            })
            DoParticle(prev_enemy, enemy)
            return enemy
        end
    end
end

function DoParticle(from, to)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_arc_lightning.vpcf", PATTACH_POINT_FOLLOW, from)
    ParticleManager:SetParticleControlEnt(particle, 0, from, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControlEnt(particle, 1, to, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:ReleaseParticleIndex(particle)
end

function zuus_arc_lightning_lua:CreateLightning(enemy, pct)
    local caster = self:GetCaster()
    local jump_count = self:GetSpecialValueFor("jump_count")
    local jump_delay = self:GetSpecialValueFor("jump_delay")
    local damage = self:GetSpecialValueFor("arc_damage")
    damage = damage * pct
    local arc_count = 1
    local enemies_cache = {}

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_arc_lightning_head.vpcf", PATTACH_POINT_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(particle, 0, caster, PATTACH_POINT_FOLLOW, "attach_attack1", Vector(), false)
    ParticleManager:SetParticleControlEnt(particle, 1, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:ReleaseParticleIndex(particle)

    ApplyDamage({
        victim = enemy,
        attacker = caster,
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self
    })
    local ent_index = enemy:GetEntityIndex()
    enemies_cache[ent_index] = true
    caster:EmitSound("Hero_Zuus.ArcLightning.Cast")
    local modifier = CreateModifierThinker(caster, self, "modifier_invulnerable", {}, Vector(0, 0, 0), DOTA_TEAM_NEUTRALS, false)
    local ability = self
    Timers:CreateTimer(jump_delay, function()
        if arc_count > jump_count then return end
        if not enemy then 
            UTIL_Remove(modifier)
            return 
        end
        arc_count = arc_count + 1
        enemy = ability:FindNextEnemy(enemy, enemies_cache)
        return jump_delay
    end)
end

function zuus_arc_lightning_lua:OnSpellStart()
    local caster = self:GetCaster()
    local enemy = self:GetCursorTarget()
    if enemy:TriggerSpellAbsorb(self) then
        DoParticle(caster, enemy)
        return
    end
    if self:bIsUpgraded() and (caster:GetUnitName() == "npc_dota_hero_zuus" or self:IsStolen()) then
        caster:AddNewModifier(caster, self, "modifier_zuus_arc_lightning_lua_static_electricity", {duration = 4})
    end
    self:CreateLightning(enemy, 1)
end