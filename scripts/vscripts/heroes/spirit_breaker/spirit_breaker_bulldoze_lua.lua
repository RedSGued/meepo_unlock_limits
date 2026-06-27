spirit_breaker_bulldoze_lua = spirit_breaker_bulldoze_lua or class({})

-- function spirit_breaker_bulldoze_lua:OnUpgrade()
--     if not IsServer() then return end
--     local caster = self:GetCaster()
--     caster:RemoveModifierByName("modifier_spirit_breaker_bulldoze")
--     caster:AddNewModifier(caster, self, 'modifier_spirit_breaker_bulldoze', {})
-- end

function spirit_breaker_bulldoze_lua:GetIntrinsicModifierName()
    return "modifier_spirit_breaker_bulldoze"
end