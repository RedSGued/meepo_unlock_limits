item_greater_recipe = item_greater_recipe or class({})

function item_greater_recipe:OnSpellStart()
    local caster = self:GetCaster()
    CustomGameEventManager:Send_ServerToPlayer(caster:GetPlayerOwner(), "event_open_craft", {ent_index=caster:GetEntityIndex()})
end