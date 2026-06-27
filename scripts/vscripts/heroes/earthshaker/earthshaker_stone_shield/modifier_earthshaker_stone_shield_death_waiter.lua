modifier_earthshaker_stone_shield_death_waiter = modifier_earthshaker_stone_shield_death_waiter or class({})
function modifier_earthshaker_stone_shield_death_waiter:IsPurgable() return false end
function modifier_earthshaker_stone_shield_death_waiter:IsPurgeException() return false end
function modifier_earthshaker_stone_shield_death_waiter:RemoveOnDeath() return false end
function modifier_earthshaker_stone_shield_death_waiter:IsHidden() return true end

function modifier_earthshaker_stone_shield_death_waiter:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MIN_HEALTH,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_earthshaker_stone_shield_death_waiter:OnTakeDamage(event)
    local unit = event.unit
    local attacker = event.attacker
    if unit ~= self:GetParent() then return end
    if attacker and attacker:IsCreep() then return end
    local ability = self:GetAbility()
    local hp = self:GetParent():GetMaxHealth() * ability:GetSpecialValueFor("health_pct") / 100
    if unit:GetHealth() <= hp and ability:IsCooldownReady() then
        ability:UseResources(false, false, false, true)
        unit:Purge(false, true, false, true, true)
        unit:AddNewModifier(unit, ability, "modifier_earthshaker_stone_shield", {})
    end
end

function modifier_earthshaker_stone_shield_death_waiter:GetMinHealth()
    if self:GetAbility():IsCooldownReady() then
        return 1
    else 
        return 0 
    end
end