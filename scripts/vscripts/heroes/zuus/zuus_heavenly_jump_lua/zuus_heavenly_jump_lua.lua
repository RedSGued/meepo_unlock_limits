LinkLuaModifier("modifier_zuus_heavenly_jump_lua_sky", "heroes/zuus/zuus_heavenly_jump_lua/modifier_zuus_heavenly_jump_lua_sky", 0)

zuus_heavenly_jump_lua = zuus_heavenly_jump_lua or class({})

function zuus_heavenly_jump_lua:GetAssociatedSecondaryAbilities()
    return "zuus_heavenly_jump_lua_end"
end

function zuus_heavenly_jump_lua:Precache(context)
    local particles = {
        "particles/units/heroes/hero_zeus/zeus_sky_aoe.vpcf",
        "particles/units/heroes/hero_zeus/zeus_sky_endcap.vpcf",
    }

    for _, particle in pairs(particles) do
        PrecacheResource("particle", particle, context)
    end
end

function zuus_heavenly_jump_lua:DoParticle(enemy)
    local caster = self:GetCaster()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_shard_head.vpcf", PATTACH_POINT_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(particle, 0, caster, PATTACH_POINT_FOLLOW, "attach_attack1", Vector(), false)
    ParticleManager:SetParticleControlEnt(particle, 1, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControlEnt(particle, 2, caster, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), false)
end

function zuus_heavenly_jump_lua:OnSpellStart()
    local caster = self:GetCaster()
    local targets = self:GetSpecialValueFor("targets")
    local radius = self:GetSpecialValueFor("range")
    local debuff_duration = self:GetSpecialValueFor("duration")
    local sky_duration = self:GetSpecialValueFor("sky_duration")
    local damage = self:GetSpecialValueFor("damage")
    caster:EmitSound("Hero_Zuus.StaticField")
    caster:AddNewModifier(caster, self, "modifier_zuus_heavenly_jump_lua_sky", {duration = sky_duration})

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(), caster:GetOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_CLOSEST, false
    )
    for i = 1, targets do
        local enemy = enemies[i]
        if enemy then
            ApplyDamage({
                attacker = caster,
                victim = enemy,
                ability = self,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL
            })
            enemy:AddNewModifier(caster, self, "modifier_zuus_static_field_slow", {duration = debuff_duration})
            self:DoParticle(enemy)
        else break end
    end

    local ability_end = caster:FindAbilityByName("zuus_heavenly_jump_lua_end")
    caster:SwapAbilities("zuus_heavenly_jump_lua_end", "zuus_heavenly_jump_lua", true, false)
    ability_end:StartCooldown(0.3)
end