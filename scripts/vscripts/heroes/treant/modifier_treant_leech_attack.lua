LinkLuaModifier("modifier_treant_leech_attack", "heroes/treant/modifier_treant_leech_attack", 0)

modifier_treant_leech_attack_waiter = modifier_treant_leech_attack_waiter or class({})
function modifier_treant_leech_attack_waiter:IsPurgable() return false end
function modifier_treant_leech_attack_waiter:IsPurgeException() return false end
function modifier_treant_leech_attack_waiter:RemoveOnDeath() return false end
function modifier_treant_leech_attack_waiter:IsHidden() return true end

function modifier_treant_leech_attack_waiter:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST 
    }
end

function modifier_treant_leech_attack_waiter:CustomOnAbilityFullyCast(event)
    if event.target and event.ability:GetAbilityName() == "treant_leech_seed_30lvl" then
        event.target:AddNewModifier(self:GetParent(), nil, "modifier_treant_leech_attack", {duration = event.ability:GetSpecialValueFor("duration")})
    end
end

modifier_treant_leech_attack = modifier_treant_leech_attack or class({})
function modifier_treant_leech_attack:IsPurgable() return true end
function modifier_treant_leech_attack:IsPurgeException() return true end
function modifier_treant_leech_attack:RemoveOnDeath() return true end
function modifier_treant_leech_attack:IsHidden() return true end

function modifier_treant_leech_attack:OnCreated(data)
    if not IsServer() then return end
    self:StartIntervalThink(1)
    self:OnIntervalThink()
end

function modifier_treant_leech_attack:OnIntervalThink()
    self:GetCaster():PerformAttack(self:GetParent(), true, true, true, true, false, false, true)
end