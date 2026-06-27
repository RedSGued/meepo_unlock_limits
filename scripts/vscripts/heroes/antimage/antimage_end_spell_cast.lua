antimage_end_spell_cast = class({})

function antimage_end_spell_cast:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_antimage_ability_channel")
    if mod then
        mod.active = true
        mod:Destroy()
    end
end

function antimage_end_spell_cast:GetAbilityTextureName()
    return "antimage_blink_30lvl"
end