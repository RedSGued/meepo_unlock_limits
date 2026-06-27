modifier_treant_tower_thinker = class({})
function modifier_treant_tower_thinker:IsPurgable() return false end
function modifier_treant_tower_thinker:IsHidden() return true end
function modifier_treant_tower_thinker:IsPurgeException() return false end
function modifier_treant_tower_thinker:OnCreated(params)
    if not IsServer() then return end
    -- local particle_thinker = ParticleManager:CreateParticle("particles/units/heroes/hero_treant/treant_eyesintheforest.vpcf", PATTACH_WORLDORIGIN, nil)
    -- ParticleManager:SetParticleControl(particle_thinker, 0, self:GetParent():GetAbsOrigin())
    -- ParticleManager:SetParticleControl(particle_thinker, 1, Vector(params.radius, params.radius, params.radius))
    -- self:AddParticle(particle_thinker, false, false, -1, false, false)
end