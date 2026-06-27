LinkLuaModifier("zuus_lightning_bolt_lua_passive", "heroes/zuus/zuus_lightning_bolt_lua/zuus_lightning_bolt_lua_passive", 0)
LinkLuaModifier("zuus_lightning_bolt_lua_truesight", "heroes/zuus/zuus_lightning_bolt_lua/zuus_lightning_bolt_lua_truesight", 0)

zuus_lightning_bolt_lua = zuus_lightning_bolt_lua or class({})

function zuus_lightning_bolt_lua:GetBehavior()
    if self:GetAOERadius() then
        return DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_POINT
    end
    return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_POINT
end

function zuus_lightning_bolt_lua:GetAOERadius()
    local aoe_talent = self:GetCaster():FindAbilityByName("special_bonus_unique_zeus_5")
    local is_aoe = false
    if aoe_talent and aoe_talent:GetLevel() == 1 then
        is_aoe = true
    end
    if not is_aoe then
        return nil
    end
    return self:GetSpecialValueFor("spread_aoe")
end

function zuus_lightning_bolt_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "zuus_lightning_bolt_30lvl"
    end
    return "zuus_lightning_bolt"
end

function zuus_lightning_bolt_lua:GetIntrinsicModifierName()
    if not IsServer() then return end
    if self:bIsUpgraded() and self:GetCaster():IsRealHero() then
        return "zuus_lightning_bolt_lua_passive"
    end
end

function zuus_lightning_bolt_lua:Precache(context)
    local particles = {
        "particles/units/heroes/hero_zeus/zeus_cloud_passive.vpcf",
    }
    for _, particle in pairs(particles) do
        PrecacheResource("particle", particle, context)
    end
end

function zuus_lightning_bolt_lua:CastBolt(target)
    CreateModifierThinker(self:GetCaster(), self, "zuus_lightning_bolt_lua_truesight", {duration = self:GetSpecialValueFor("sight_duration")}, target:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
    target:AddNewModifier(caster, self, "modifier_stunned", {duration = self:GetSpecialValueFor("ministun_duration") * (1 - target:GetStatusResistance())})
    ApplyDamage({
        victim = target,
        attacker = self:GetCaster(),
        damage = self:GetSpecialValueFor("damage"),
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = DOTA_DAMAGE_FLAG_NONE,
        ability = self
    })
    target:EmitSound("Hero_Zuus.LightningBolt")
end

function zuus_lightning_bolt_lua:OnSpellStart()
    local target = self:GetCursorTarget()
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), nil, self:GetSpecialValueFor("spread_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, FIND_CLOSEST, true) 

    if not target and #enemies == 0 then
        self:CreateParticle(self:GetCursorPosition())
        CreateModifierThinker(self:GetCaster(), self, "zuus_lightning_bolt_lua_truesight", {duration = self:GetSpecialValueFor("sight_duration")}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
        return 
    end

    local aoe = self:GetAOERadius()
    if aoe then
        for _, enemy in pairs(enemies) do
            self:CreateParticle(enemy:GetAbsOrigin())
            self:CastBolt(enemy)
        end
        return
    end

    local target = enemies[1]
    if target:TriggerSpellAbsorb(self) then
        self:CreateParticle(target:GetAbsOrigin())
        return
    end

    self:CreateParticle(target:GetAbsOrigin())
    self:CastBolt(target)
end

function zuus_lightning_bolt_lua:CreateParticle(position)    
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_lightning_bolt_glow_fx.vpcf", PATTACH_WORLDORIGIN, target)
    ParticleManager:SetParticleControl(particle, 0, Vector(position.x, position.y, 2000))
    ParticleManager:SetParticleControl(particle, 1, position)
    ParticleManager:SetParticleControl(particle, 2, position)
    ParticleManager:ReleaseParticleIndex(particle)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_lightning_bolt.vpcf", PATTACH_WORLDORIGIN, target)
    ParticleManager:SetParticleControl(particle, 0, Vector(position.x, position.y, 8000))
    ParticleManager:SetParticleControl(particle, 1, position)
    ParticleManager:SetParticleControl(particle, 2, position)
    ParticleManager:ReleaseParticleIndex(particle)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_static_field.vpcf", PATTACH_POINT_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(particle)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_lightning_bolt_start.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0,0,0), true)
    ParticleManager:ReleaseParticleIndex(particle)
end
