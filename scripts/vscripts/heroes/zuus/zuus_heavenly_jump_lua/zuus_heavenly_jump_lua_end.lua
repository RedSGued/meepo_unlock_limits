zuus_heavenly_jump_lua_end = zuus_heavenly_jump_lua_end or class({})

function zuus_heavenly_jump_lua_end:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    caster:RemoveModifierByName("modifier_zuus_heavenly_jump_lua_sky")
end

function zuus_heavenly_jump_lua_end:GetAssociatedPrimaryAbilities()
    return "zuus_heavenly_jump_lua"
end

function zuus_heavenly_jump_lua_end:IsHiddenWhenStolen()
    return true
end