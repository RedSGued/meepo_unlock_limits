modifier_treant_filler_death_timer = modifier_treant_filler_death_timer or class({})
function modifier_treant_filler_death_timer:IsPurgable() return false end
function modifier_treant_filler_death_timer:IsPurgeException() return false end
function modifier_treant_filler_death_timer:RemoveOnDeath() return false end
function modifier_treant_filler_death_timer:IsHidden() return true end

function modifier_treant_filler_death_timer:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_LIFETIME_FRACTION
    }
end

function modifier_treant_filler_death_timer:OnDestroy()
    if not IsServer() then return end
    if not self:GetParent():HasModifier("modifier_treant_filler_ability_activate_active") then 
        self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_treant_filler_ability_activate_active", {})
    end
    self:GetParent():FindAbilityByName("treant_filler_ability_burrow"):OnSpellStart()
end

function modifier_treant_filler_death_timer:GetUnitLifetimeFraction()
    return self:GetRemainingTime() / self:GetDuration()
end