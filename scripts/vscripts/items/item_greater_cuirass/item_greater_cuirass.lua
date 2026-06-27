LinkLuaModifier("modifier_item_greater_cuirass", "items/item_greater_cuirass/modifier_item_greater_cuirass", 0)
LinkLuaModifier("modifier_item_greater_crimson", "items/item_greater_cuirass/modifier_item_greater_crimson", 0)
LinkLuaModifier("modifier_item_greater_crimson_cooldown", "items/item_greater_cuirass/modifier_item_greater_crimson_cooldown", 0)
item_greater_cuirass = item_greater_cuirass or class({})

function item_greater_cuirass:IsRefreshable()
    return false
end

function item_greater_cuirass:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

function item_greater_cuirass:OnSpellStart()
    if not IsServer() then return end
    local radius = self:GetCastRange(Vector(), nil)
    local caster = self:GetCaster()
    caster:EmitSound("Item.CrimsonGuard.Cast")
    local reapply_time = self:GetSpecialValueFor("tooltip_reapply_time")
    local duration = self:GetSpecialValueFor("duration")
    local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
    for _, unit in pairs(units) do
        local particle = ParticleManager:CreateParticle("particles/items2_fx/vanguard_active_launch.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
        ParticleManager:SetParticleControlEnt(particle, 0, unit, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(), false)
        ParticleManager:SetParticleControl(particle, 1, Vector(0, 0, 250))
        ParticleManager:SetParticleControl(particle, 2, Vector(125, 0, 0))
        ParticleManager:ReleaseParticleIndex(particle)
        if not unit:HasModifier("modifier_item_greater_crimson_cooldown") then
            unit:AddNewModifier(caster, self, "modifier_item_greater_crimson", {duration=duration})
            -- unit:AddNewModifier(caster, self, "modifier_item_greater_crimson_cooldown", {duration=reapply_time})
        end
    end
end

function item_greater_cuirass:GetIntrinsicModifierName()
    return "modifier_item_greater_cuirass"
end