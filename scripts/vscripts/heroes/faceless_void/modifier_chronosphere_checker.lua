modifier_chronosphere_checker = modifier_chronosphere_checker or class({})
function modifier_chronosphere_checker:IsPurgable() return false end
function modifier_chronosphere_checker:IsPurgeException() return false end
function modifier_chronosphere_checker:RemoveOnDeath() return false end
function modifier_chronosphere_checker:IsHidden() return true end

function modifier_chronosphere_checker:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST 
    }
end

function modifier_chronosphere_checker:CustomOnAbilityFullyCast(event)
    local ability = event.ability
    local unit = event.unit
    if unit == self:GetParent() then
        if ability:GetAbilityName() == "faceless_void_time_zone_30lvl" or ability:GetAbilityName() == "faceless_void_chronosphere_30lvl" or
        ability:GetAbilityName() == "faceless_void_time_zone" or ability:GetAbilityName() == "faceless_void_chronosphere" then
            local cooldown = ability:GetCooldownTimeRemaining()
            ability:EndCooldown()
            ability:SetActivated(false)
            Timers:CreateTimer(ability:GetSpecialValueFor("duration"), function()
                ability:SetActivated(true)
                ability:StartCooldown(cooldown)
            end)
        end
    end
end