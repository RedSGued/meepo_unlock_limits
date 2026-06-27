LinkLuaModifier("modifier_earthshaker_burrow", "heroes/earthshaker/earthshaker_burrow/modifier_earthshaker_burrow", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_earthshaker_burrow_passive_dmg", "heroes/earthshaker/earthshaker_burrow/modifier_earthshaker_burrow_passive_dmg", LUA_MODIFIER_MOTION_HORIZONTAL)

earthshaker_burrow = earthshaker_burrow or class({})

function earthshaker_burrow:Precache(ctx)
    PrecacheResource("Particle", "particles/earthshaker/earthshaker_burrow/earthshaker_burrow.vpcf", ctx)
    PrecacheResource("Particle", "particles/earthshaker_burrow/burrow_anim.vpcf", ctx)
    PrecacheResource("Particle", "particles/earthshaker/fissure_movement/fissure_earthshaker_main.vpcf", ctx)
    PrecacheResource("Model", "models/shaker_stones/magma_ball.vmdl", ctx)
end

function earthshaker_burrow:Spawn()
    if not IsServer() then return end
    self:SetLevel(1)
end

function earthshaker_burrow:OnAbilityPhaseStart()
    -- local duration = self:GetCastPoint() * self:GetCastPointModifier()
    self.particle = ParticleManager:CreateParticle("particles/earthshaker_burrow/burrow_anim.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    local rate = 1 / self:GetCastPointModifier()
    local duration = self:GetCastPoint() * self:GetCastPointModifier()
    ParticleManager:SetParticleControl(self.particle, 1, Vector(duration, duration, duration))
    self:GetCaster():StartGestureWithPlaybackRate(ACT_DOTA_CAST_ABILITY_5, rate)
    self:GetCaster():EmitSound("Hero_NyxAssassin.Burrow.In")
end

function earthshaker_burrow:OnAbilityPhaseInterrupted()
    self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_5)
    ParticleManager:DestroyParticle(self.particle, false)
end

function earthshaker_burrow:OnUpgrade()
    local caster = self:GetCaster()
    local abi = caster:FindAbilityByName("earthshaker_unburrow")
    if abi then
        abi:SetLevel(self:GetLevel())
    end
end

function earthshaker_burrow:PlayEffect()
    local caster = self:GetCaster()
    caster:EmitSound("Earthshaker.Burrow.Cast")
    local particle = ParticleManager:CreateParticle("particles/earthshaker/earthshaker_burrow/earthshaker_burrow.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, caster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)
end

function earthshaker_burrow:OnSpellStart()
    self:PlayEffect()

    local caster = self:GetCaster()
    caster:EmitSound("Earthshaker.burrow.Idle")
    caster:AddNewModifier(caster, self, "modifier_earthshaker_burrow", {duration = self:GetSpecialValueFor("duration")})
end