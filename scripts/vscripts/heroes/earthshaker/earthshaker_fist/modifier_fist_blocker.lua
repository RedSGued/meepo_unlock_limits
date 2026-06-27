modifier_fist_blocker = modifier_fist_blocker or class({})
function modifier_fist_blocker:IsPurgable() return false end
function modifier_fist_blocker:IsPurgeException() return false end
function modifier_fist_blocker:RemoveOnDeath() return true end
function modifier_fist_blocker:IsHidden() return false end

function modifier_fist_blocker:OnCreated(data)
    if not IsServer() then return end
    self:GetParent():SetHullRadius(128)
end

function modifier_fist_blocker:OnDestroy()
    if not IsServer() then return end
    UTIL_Remove(self:GetParent())
end