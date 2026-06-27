modifier_treant_tower_free_movement = class({})
function modifier_treant_tower_free_movement:IsPurgable() return false end
function modifier_treant_tower_free_movement:IsPurgeException() return false end
function modifier_treant_tower_free_movement:RemoveOnDeath() return false end
function modifier_treant_tower_free_movement:GetTexture() return "action_lockhero" end
function modifier_treant_tower_free_movement:OnCreated()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end
function modifier_treant_tower_free_movement:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end