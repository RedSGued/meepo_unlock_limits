LinkLuaModifier("modifier_bounty_hunter_cutpurse_lua", "heroes/bounty_hunter/bounty_hunter_cutpurse_lua", LUA_MODIFIER_MOTION_NONE)

bounty_hunter_cutpurse_lua = bounty_hunter_cutpurse_lua or class({})

function bounty_hunter_cutpurse_lua:GetIntrinsicModifierName()
    return "modifier_bounty_hunter_cutpurse_lua"
end

modifier_bounty_hunter_cutpurse_lua = modifier_bounty_hunter_cutpurse_lua or class({})
function modifier_bounty_hunter_cutpurse_lua:IsPurgable() return false end
function modifier_bounty_hunter_cutpurse_lua:IsPurgeException() return false end
function modifier_bounty_hunter_cutpurse_lua:RemoveOnDeath() return false end
function modifier_bounty_hunter_cutpurse_lua:IsHidden() return true end

function modifier_bounty_hunter_cutpurse_lua:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST 
    }
end

function modifier_bounty_hunter_cutpurse_lua:CustomOnAbilityFullyCast(event)
    local target = event.target
    if not target then return end
    if event.unit == self:GetParent() and target ~= event.unit and event.ability and not event.ability:IsItem()  then
        local gold_change = self:GetAbility():GetSpecialValueFor("gold_steal")
        target:ModifyGold(-gold_change, false, DOTA_ModifyGold_AbilityGold)
        local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_cutpurse.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:SetParticleControlEnt(particle, 1, event.unit, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
        event.unit:EmitSound("Hero_BountyHunter.Jinada")
        event.unit:ModifyGold(gold_change, false, DOTA_ModifyGold_AbilityGold)
    end
end