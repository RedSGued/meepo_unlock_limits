LinkLuaModifier("modifier_storm_spirit_electric_vortex_lua", "heroes/storm_spirit/storm_spirit_electric_vortex_lua/modifier_storm_spirit_electric_vortex_lua", 0)
LinkLuaModifier("modifier_storm_spirit_electric_vortex_lasso", "heroes/storm_spirit/storm_spirit_electric_vortex_lua/modifier_storm_spirit_electric_vortex_lasso", 0)

storm_spirit_electric_vortex_lua = storm_spirit_electric_vortex_lua or class({})

function storm_spirit_electric_vortex_lua:GetAbilityTextureName()
    return self:bIsUpgraded() and "storm_spirit_electric_vortex_30lvl" or "storm_spirit_electric_vortex"
end

function storm_spirit_electric_vortex_lua:GetBehavior()
    local is_scepter = self:GetCaster():HasScepter()
    if not is_scepter then
        return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
    else
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET
    end
end

function storm_spirit_electric_vortex_lua:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local enemy = self:GetCursorTarget()
    caster:EmitSound("Hero_StormSpirit.ElectricVortexCast")
    local vortex_duration_primary = self:GetDuration()
    local is_scepter = caster:HasScepter()
    local lasso_duration = self:GetSpecialValueFor("lasso_duration") / 100
    if not is_scepter then
        local vortex_duration = vortex_duration_primary * (1 - enemy:GetStatusResistance())
        if enemy:TriggerSpellAbsorb(self) then
            return
        end
        if self:bIsUpgraded() then
                enemy:RemoveModifierByName("modifier_storm_spirit_electric_vortex_lua")
                enemy:AddNewModifier(caster, self, "modifier_storm_spirit_electric_vortex_lasso", {duration=vortex_duration * lasso_duration, vortex_duration = vortex_duration*0.7})
        else
            enemy:AddNewModifier(caster, self, "modifier_storm_spirit_electric_vortex_lua", {duration=vortex_duration})
        end
    else
        local scepter_radius = self:GetSpecialValueFor("radius_scepter")
        local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, scepter_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false)
        for _, enemy in pairs(enemies) do
            local vortex_duration = vortex_duration_primary * (1 - enemy:GetStatusResistance())
            if self:bIsUpgraded() then
                    enemy:RemoveModifierByName("modifier_storm_spirit_electric_vortex_lua")
                enemy:AddNewModifier(caster, self, "modifier_storm_spirit_electric_vortex_lasso", {duration=vortex_duration * lasso_duration, vortex_duration = vortex_duration*0.7})
            else  
                enemy:AddNewModifier(caster, self, "modifier_storm_spirit_electric_vortex_lua", {duration=vortex_duration})
            end
        end
    end
end