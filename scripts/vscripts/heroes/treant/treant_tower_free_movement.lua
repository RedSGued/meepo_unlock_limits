LinkLuaModifier("modifier_treant_tower_free_movement", "heroes/treant/modifier_treant_tower_free_movement", 0)

treant_tower_free_movement = class({})

function treant_tower_free_movement:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), nil, "modifier_treant_tower_free_movement", {duration = self:GetSpecialValueFor("duration")})
end