modifier_change_ground_walk = modifier_change_ground_walk or class({})
function modifier_change_ground_walk:IsPurgable() return false end
function modifier_change_ground_walk:IsPurgeException() return false end
function modifier_change_ground_walk:RemoveOnDeath() return true end
function modifier_change_ground_walk:IsHidden() return true end

function modifier_change_ground_walk:CheckState()
    return{
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
    }
end

function modifier_change_ground_walk:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), false)
end