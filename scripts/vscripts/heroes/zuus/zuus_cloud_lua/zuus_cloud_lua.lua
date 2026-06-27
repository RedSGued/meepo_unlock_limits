LinkLuaModifier("modifier_zuus_cloud_lua", "heroes/zuus/zuus_cloud_lua/modifier_zuus_cloud_lua", 0)

zuus_cloud_lua = zuus_cloud_lua or class({})

function zuus_cloud_lua:GetAOERadius()
    return self:GetSpecialValueFor("cloud_radius")
end

function zuus_cloud_lua:OnSpellStart()
    if not IsServer() then return end
    local origin = self:GetCursorPosition()
    local caster = self:GetCaster()
    local cloud_hp = self:GetSpecialValueFor("hits_to_kill_tooltip")
    local duration = self:GetSpecialValueFor("cloud_duration")
    local cloud_unit = CreateUnitByName("npc_dota_zeus_cloud", origin, false, caster, caster, caster:GetTeamNumber())
    cloud_unit:AddNewModifier(caster, self, "modifier_pips", {pips_count = cloud_hp})
    cloud_unit:AddNewModifier(caster, self, "modifier_zuus_cloud_lua", {})
    cloud_unit:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
end