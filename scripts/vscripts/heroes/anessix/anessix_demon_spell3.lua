anessix_demon_spell3 = class({})

LinkLuaModifier("modifier_anessix_demon_revenge_controll", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_demon_revenge_target", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)

function anessix_demon_spell3:Precache(context)
    PrecacheResource( "particle", 'particles/anessix/anessix_demon_crush/anessix_demon_crush_ambient.vpcf', context )
end

function anessix_demon_spell3:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_anessix_demon_revenge_controll")
    local target = mod.target
    mod:Destroy()
    local order = {
        UnitIndex = self:GetCaster():entindex(),
        OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
        TargetIndex = target:entindex(),
    }
    local radius = self:GetSpecialValueFor("radius")
    local pcf = ParticleManager:CreateParticle("particles/anessix/anessix_demon_crush/anessix_demon_crush_ambient.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(pcf, 1, Vector(radius,0,0))
    ParticleManager:ReleaseParticleIndex(pcf)
    ExecuteOrderFromTable( order )
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_demon_revenge_controll", {target = target:entindex()})
    self:GetCaster():FindAbilityByName("anessix_demon_spell1"):SetActivated(false)
    self:GetCaster():FindAbilityByName("anessix_demon_spell2"):SetActivated(false)
    local duration = self:GetSpecialValueFor("duration")
    local damage = self:GetSpecialValueFor("damage")
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = duration * (1 - unit:GetStatusResistance())})
        ApplyDamage({
            victim = unit,
            attacker = self:GetCaster(),
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage_flags = 0,
            ability = self
        })
    end
end