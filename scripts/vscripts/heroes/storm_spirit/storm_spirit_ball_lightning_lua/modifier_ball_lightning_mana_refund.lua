modifier_ball_lightning_mana_refund = modifier_ball_lightning_mana_refund or class({})

function modifier_ball_lightning_mana_refund:IsPurgable() return false end
function modifier_ball_lightning_mana_refund:IsPurgeException() return false end
function modifier_ball_lightning_mana_refund:RemoveOnDeath() return false end

function modifier_ball_lightning_mana_refund:OnDestroy()
    if not IsServer() then return end
    if self:GetRemainingTime() > 0 then
        return
    end
    local parent = self:GetParent()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_keeper_of_the_light/keeper_of_the_light_chakra_magic.vpcf", PATTACH_POINT_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(particle, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
    ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
    parent:EmitSound("Hero_KeeperOfTheLight.ChakraMagic.Target")
    parent:GiveMana(parent:GetMaxMana())
end