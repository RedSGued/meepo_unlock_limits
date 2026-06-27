ember_spirit_searing_chains_30lvl = class({})

function ember_spirit_searing_chains_30lvl:GetCastRange(vLocation, hTarget)
    if self:bIsUpgraded() then
        return 700
    end
    return self:GetSpecialValueFor("radius")
end

function ember_spirit_searing_chains_30lvl:GetBehavior()
    if self:bIsUpgraded() then
        return DOTA_ABILITY_BEHAVIOR_POINT
    end
    return self.BaseClass.GetBehavior(self)
end

function ember_spirit_searing_chains_30lvl:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ember_spirit_searing_chains_30lvl"
    end
    return "ember_spirit_searing_chains"
end

function ember_spirit_searing_chains_30lvl:OnSpellStart()
    if not self.cast_table then
        self.cast_table = {}
    end
    local ability = self:GetCaster():FindAbilityByName("ember_spirit_fire_remnant_30lvl")
    local remnant_chains = self:GetSpecialValueFor("remnant_chains")
    local max_targets = self:GetSpecialValueFor("unit_count")
    EmitSoundOn("Hero_EmberSpirit.SearingChains.Cast", self:GetCaster())
    if self:bIsUpgraded() then
        local direction_original = (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized()
        for i=1,4 do
            local direction = RotatePosition(Vector(0,0,0), QAngle(0,90 * i,0), direction_original)
            local cast = DoUniqueString("cast")
            local projectile = ProjectileManager:CreateLinearProjectile({
                Source = self:GetCaster(),
                Ability = self,
                vSpawnOrigin = self:GetCaster():GetAbsOrigin(),
                
                bDeleteOnHit = false,
                
                iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
                iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
                iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
                
                EffectName = "",
                fDistance = self:GetSpecialValueFor("distance"),
                fStartRadius = 300,
                fEndRadius = 300,
                vVelocity = direction * 1000,
        
                bProvidesVision = false,
                ExtraData = {cast = cast}
            })
            self.cast_table[cast] = 0
            direction.z = 0
            local particle = ParticleManager:CreateParticle("particles/ember_w/ember_w.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile))
            ParticleManager:SetParticleControlTransformForward( particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile), direction )
            Timers:CreateTimer(0, function()
                if ProjectileManager:IsValidProjectile(projectile) then
                    if particle then
                        ParticleManager:SetParticleControl(particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile))
                        ParticleManager:SetParticleControl(particle, 3, ProjectileManager:GetLinearProjectileLocation(projectile))
                        ParticleManager:SetParticleControlTransformForward( particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile), direction )
                        ParticleManager:SetParticleControlTransformForward( particle, 3, ProjectileManager:GetLinearProjectileLocation(projectile), direction )
                    end
                else
                    if particle then
                        ParticleManager:DestroyParticle(particle, false)
                        ParticleManager:ReleaseParticleIndex(particle)
                        self.cast_table[cast] = nil
                    end
                end
                return 0.01
            end)
            if #ability.remenants > 0 and ability:bIsUpgraded() then
                for _,rem in pairs(ability.remenants) do
                    self:CastChainsRemenant_normal(rem)
                end
            end
        end
    else
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"),  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        if #units > max_targets then
            units = table.random_some(units, max_targets)
        end
        for _,unit in pairs(units) do
            unit:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_searing_chains_lua", {duration = self:GetSpecialValueFor("duration") * (1 - unit:GetStatusResistance())})
        end
        if #ability.remenants > 0 and (ability:bIsUpgraded() or remnant_chains) then
            for _,rem in pairs(ability.remenants) do
                if remnant_chains then
                    self:CastChainsRemenant_normal(rem)
                else
                    Timers:CreateTimer(RandomFloat(0.2, 0.6),function()
                        self:CastChainsRemenant_normal(rem)
                    end)
                end
            end
        end
    end
end

function ember_spirit_searing_chains_30lvl:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
    if hTarget ~= nil then
        if ExtraData.remenant then
            self.cast_table[ExtraData.cast] = self.cast_table[ExtraData.cast] + 1
            hTarget:AddNewModifier(EntIndexToHScript(ExtraData.remenant), self, "modifier_ember_spirit_searing_chains_lua", {duration = self:GetSpecialValueFor("duration") * (1 - hTarget:GetStatusResistance()), mult = self.cast_table[ExtraData.cast]})
        else
            self.cast_table[ExtraData.cast] = self.cast_table[ExtraData.cast] + 1
            hTarget:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_searing_chains_lua", {duration = self:GetSpecialValueFor("duration"), mult = self.cast_table[ExtraData.cast]})
        end
    end
end

function ember_spirit_searing_chains_30lvl:CastChainsRemenant_normal(remenant)
    local direction = (self:GetCursorPosition() - remenant:GetAbsOrigin()):Normalized()
    local iParticleID = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_fire_remnant.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(iParticleID, 0, remenant:GetAbsOrigin())
    ParticleManager:SetParticleFoWProperties(iParticleID, 0, -1, 500)
    ParticleManager:SetParticleControlEnt(iParticleID, 1, self:GetCaster(), PATTACH_CUSTOMORIGIN_FOLLOW, nil, remenant:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(iParticleID, 2, Vector(3, 0, 0))
    remenant:AddNoDraw()
    Timers:CreateTimer(0.3,function()
        ParticleManager:DestroyParticle(iParticleID, true)
        ParticleManager:ReleaseParticleIndex(iParticleID)
        remenant:RemoveNoDraw()
    end)
    local max_targets = self:GetSpecialValueFor("unit_count")
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), remenant:GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"),  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    if #units > max_targets then
        units = table.random_some(units, max_targets)
    end
    for _,unit in pairs(units) do
        unit:AddNewModifier(remenant, self, "modifier_ember_spirit_searing_chains_lua", {duration = self:GetSpecialValueFor("duration") * (1 - unit:GetStatusResistance())})
    end
end

function ember_spirit_searing_chains_30lvl:CastChainsRemenant_line(remenant)
    local direction_original = (self:GetCursorPosition() - remenant:GetAbsOrigin()):Normalized()
    for i=1,4 do
        local direction = RotatePosition(Vector(0,0,0), QAngle(0,90 * i,0), direction_original)
        local iParticleID = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_fire_remnant.vpcf", PATTACH_CUSTOMORIGIN, nil)
        ParticleManager:SetParticleControl(iParticleID, 0, remenant:GetAbsOrigin())
        ParticleManager:SetParticleFoWProperties(iParticleID, 0, -1, 500)
        ParticleManager:SetParticleControlEnt(iParticleID, 1, self:GetCaster(), PATTACH_CUSTOMORIGIN_FOLLOW, nil, remenant:GetAbsOrigin(), true)
        ParticleManager:SetParticleControlForward(iParticleID, 1, direction)
        ParticleManager:SetParticleControl(iParticleID, 2, Vector(3, 0, 0))
        remenant:AddNoDraw()
        Timers:CreateTimer(0.3,function()
            ParticleManager:DestroyParticle(iParticleID, true)
            ParticleManager:ReleaseParticleIndex(iParticleID)
            remenant:RemoveNoDraw()
        end)
        local cast = DoUniqueString("cast")
        local projectile = ProjectileManager:CreateLinearProjectile({
            Source = self:GetCaster(),
            Ability = self,
            vSpawnOrigin = remenant:GetAbsOrigin(),
            
            bDeleteOnHit = false,
            
            iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
            iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
            iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            
            EffectName = "",
            fDistance = self:GetSpecialValueFor("distance"),
            fStartRadius = 300,
            fEndRadius = 300,
            vVelocity = direction * 1000,

            bProvidesVision = false,
            ExtraData = {remenant = remenant:entindex(), cast = cast}
        })
        self.cast_table[cast] = 0
        direction.z = 0
        local particle = ParticleManager:CreateParticle("particles/ember_w/ember_w.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile))
        ParticleManager:SetParticleControlTransformForward( particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile), direction )
        Timers:CreateTimer(0, function()
            if ProjectileManager:IsValidProjectile(projectile) then
                if particle then
                    ParticleManager:SetParticleControl(particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile))
                    ParticleManager:SetParticleControl(particle, 3, ProjectileManager:GetLinearProjectileLocation(projectile))
                    ParticleManager:SetParticleControlTransformForward( particle, 0, ProjectileManager:GetLinearProjectileLocation(projectile), direction )
                    ParticleManager:SetParticleControlTransformForward( particle, 3, ProjectileManager:GetLinearProjectileLocation(projectile), direction )
                end
            else
                if particle then
                    ParticleManager:DestroyParticle(particle, false)
                    ParticleManager:ReleaseParticleIndex(particle)
                    self.cast_table[cast] = nil
                end
            end
            return 0.01
        end)
    end
end

LinkLuaModifier("modifier_ember_spirit_searing_chains_lua", "heroes/ember_spirit/ember_spirit_searing_chains_30lvl", LUA_MODIFIER_MOTION_NONE)

modifier_ember_spirit_searing_chains_lua = class({})
--Classifications template
function modifier_ember_spirit_searing_chains_lua:IsHidden()
    return false
end

function modifier_ember_spirit_searing_chains_lua:IsDebuff()
    return true
end

function modifier_ember_spirit_searing_chains_lua:IsPurgable()
    return true
end

function modifier_ember_spirit_searing_chains_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_ember_spirit_searing_chains_lua:IsStunDebuff()
    return false
end

function modifier_ember_spirit_searing_chains_lua:RemoveOnDeath()
    return true
end

function modifier_ember_spirit_searing_chains_lua:DestroyOnExpire()
    return true
end

function modifier_ember_spirit_searing_chains_lua:OnCreated(data)
    if not IsServer() then
        return
    end
    if data.mult and data.mult >= 1 then
        self.damage = self:GetAbility():GetSpecialValueFor("damage_per_second") * data.mult / 2
    else
        self.damage = self:GetAbility():GetSpecialValueFor("damage_per_second") / 2
    end
    self:StartIntervalThink(0.5)
    local impact_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_searing_chains_start.vpcf", PATTACH_ABSORIGIN, self:GetParent())
	ParticleManager:SetParticleControl(impact_pfx, 0, self:GetCaster():GetAbsOrigin())
	ParticleManager:SetParticleControl(impact_pfx, 1, self:GetParent():GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(impact_pfx)
    self:GetParent():EmitSound("Hero_EmberSpirit.SearingChains.Target")
end

function modifier_ember_spirit_searing_chains_lua:OnIntervalThink()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

function modifier_ember_spirit_searing_chains_lua:GetEffectName()
	return "particles/units/heroes/hero_ember_spirit/ember_spirit_searing_chains_debuff.vpcf"
end

function modifier_ember_spirit_searing_chains_lua:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_ember_spirit_searing_chains_lua:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true
    }
end