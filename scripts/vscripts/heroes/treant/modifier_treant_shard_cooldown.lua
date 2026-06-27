LinkLuaModifier("modifier_treant_shard_cooldown_indicator", "heroes/treant/modifier_treant_shard_cooldown", 0)

modifier_treant_shard_cooldown_indicator = modifier_treant_shard_cooldown_indicator or class({})
function modifier_treant_shard_cooldown_indicator:IsPurgable() return false end
function modifier_treant_shard_cooldown_indicator:IsPurgeException() return false end
function modifier_treant_shard_cooldown_indicator:RemoveOnDeath() return false end
function modifier_treant_shard_cooldown_indicator:IsHidden() return false end

modifier_treant_shard_cooldown_waiter = modifier_treant_shard_cooldown_waiter or class({})
function modifier_treant_shard_cooldown_waiter:IsPurgable() return false end
function modifier_treant_shard_cooldown_waiter:IsPurgeException() return false end
function modifier_treant_shard_cooldown_waiter:RemoveOnDeath() return false end
function modifier_treant_shard_cooldown_waiter:IsHidden() return true end

function modifier_treant_shard_cooldown_waiter:OnCreated(table)
    if not IsServer() then return end
    self:StartIntervalThink(FrameTime())
end

function modifier_treant_shard_cooldown_waiter:OnIntervalThink()
    if self:GetAbility():GetCooldownTimeRemaining() > 0 and not self:GetParent():HasModifier("modifier_treant_shard_cooldown_indicator") then
        self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_treant_shard_cooldown_indicator", {duration = self:GetAbility():GetCooldownTimeRemaining()})
    end
end