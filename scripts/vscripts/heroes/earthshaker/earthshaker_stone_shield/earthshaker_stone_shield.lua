LinkLuaModifier("modifier_earthshaker_stone_shield_death_waiter", "heroes/earthshaker/earthshaker_stone_shield/modifier_earthshaker_stone_shield_death_waiter", 0)
LinkLuaModifier("modifier_earthshaker_stone_shield", "heroes/earthshaker/earthshaker_stone_shield/modifier_earthshaker_stone_shield", 0)

earthshaker_stone_shield = earthshaker_stone_shield or class({})

function earthshaker_stone_shield:Precache(ctx)
    PrecacheResource("particle", "particles/stone_shield_progress_bar.vpcf", ctx)
    PrecacheResource("particle", "particles/status_fx/status_effect_statue.vpcf", ctx)
end

function earthshaker_stone_shield:GetIntrinsicModifierName()
    if self:GetCaster():IsIllusion() then
        return
    end
    return "modifier_earthshaker_stone_shield_death_waiter"
end