LinkLuaModifier("modifier_sven_storm_bolt_alt", "heroes/sven/sven_storm_bolt_lua/modifier_sven_storm_bolt_alt", LUA_MODIFIER_MOTION_NONE)

sven_storm_bolt_lua = sven_storm_bolt_lua or class({})

function sven_storm_bolt_lua:GetCastRange(vLocation, hTarget)
    local bonus_radius = self:GetCaster():HasScepter() and self:GetSpecialValueFor("cast_range_bonus_scepter") or 0
    return self.BaseClass.GetCastRange(self, vLocation, hTarget) + bonus_radius
end

function sven_storm_bolt_lua:GetAOERadius()
    return self:GetSpecialValueFor("bolt_aoe")
end

function sven_storm_bolt_lua:GetBehavior()
    local additive = self:GetCaster():HasScepter() and 1099511627776 or 0
    local behavior = self.BaseClass.GetBehavior(self)
    return tonumber(tostring(behavior)) + additive
end

function sven_storm_bolt_lua:OnSpellStart()
    local caster = self:GetCaster()
    if self:GetAltCastState() then
        caster:AddNewModifier(caster, self, "modifier_sven_storm_bolt_alt", {})
    end

    local target = self:GetCursorTarget()
    
    caster:EmitSound("Hero_Sven.StormBolt")

    local vision_radius = self:GetSpecialValueFor("vision_radius")
    local bolt_speed = self:GetSpecialValueFor("bolt_speed")
    
    ProjectileManager:CreateTrackingProjectile({
        EffectName = "particles/units/heroes/hero_sven/sven_spell_storm_bolt.vpcf",
        Ability = self,
        Source = caster,
        bProvidesVision = true,
        iVisionRadius = vision_radius,
        iVisionTeamNumber = caster:GetTeamNumber(),
        Target = target,
        iMoveSpeed = bolt_speed,
        bDodgeable = true,
        ExtraData = {alt_casted = self:GetAltCastState()}
    })
end

function sven_storm_bolt_lua:BoltHit(vLocation)
    local caster = self:GetCaster()
    local bolt_aoe = self:GetSpecialValueFor("bolt_aoe")
    local bolt_stun_duration = self:GetSpecialValueFor("bolt_stun_duration")
    local damage = self:GetSpecialValueFor("damage") + (caster:HasScepter() and self:GetSpecialValueFor("scepter_bonus_damage") or 0)

    local units = FindUnitsInRadius(caster:GetTeamNumber(), vLocation, nil, bolt_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false)
    for _, unit in pairs(units) do
        unit:Purge(true, false, true, false, false)
        unit:AddNewModifier(caster, self, "modifier_stunned", {duration=bolt_stun_duration*(1 - unit:GetStatusResistance())})
        ApplyDamage({
            victim = unit,
            attacker = caster,
            ability = self,
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
        })
    end
end

function sven_storm_bolt_lua:OnProjectileHit_ExtraData(hTarget, vLocation, data)
    if data.alt_casted then
        self:GetCaster():RemoveModifierByName("modifier_sven_storm_bolt_alt")
        FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), true)
    end

    EmitSoundOnLocationWithCaster(vLocation, "Hero_Sven.StormBoltImpact", self:GetCaster())
    if not hTarget then
       self:BoltHit(vLocation)
       return 
    end
    
    if hTarget:TriggerSpellAbsorb(self) then
        return
    end
    self:BoltHit(vLocation) 
end

function sven_storm_bolt_lua:OnProjectileThink_ExtraData(vLocation, data)
    if data.alt_casted == 1 then
        self:GetCaster():SetAbsOrigin(Vector(vLocation.x, vLocation.y, GetGroundHeight(vLocation, nil)))
    end
end