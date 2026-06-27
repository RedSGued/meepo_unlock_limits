LinkLuaModifier("modifier_fissure_block", "heroes/earthshaker/earthshaker_fissure_custom/modifier_fissure_block", 0)
LinkLuaModifier("modifier_earthshaker_fissure_movement", "heroes/earthshaker/earthshaker_fissure_movement/modifier_earthshaker_fissure_movement", 0)

earthshaker_fissure_movement = earthshaker_fissure_movement or class({})

function earthshaker_fissure_movement:Precache(ctx)
    PrecacheResource("Particle", "particles/earthshaker/fissure_movement.vpcf", ctx)
end

function earthshaker_fissure_movement:OnAbilityUpgrade(up_abi)
    local abi_name = up_abi:GetAbilityName()
    if abi_name == "earthshaker_fissure_custom" then
        self:SetLevel(up_abi:GetLevel())
    elseif abi_name == self:GetAbilityName() then
        local abi_to_up = self:GetCaster():FindAbilityByName("earthshaker_fissure_custom")
        if abi_to_up then
            abi_to_up:SetLevel(up_abi:GetLevel())
        end
    end
end

function earthshaker_fissure_movement:OnSpellStart()
    local caster = self:GetCaster()
    local movement_duration = self:GetSpecialValueFor("movement_duration")
    caster:AddNewModifier(caster, self, "modifier_earthshaker_fissure_movement", {duration=movement_duration})
    local abi = caster:FindAbilityByName("earthshaker_fissure_custom")
    if abi then
        abi:UseResources(false, false, false, true)
    end
end