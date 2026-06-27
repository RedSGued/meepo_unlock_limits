LinkLuaModifier("modifier_fissure_block", "heroes/earthshaker/earthshaker_fissure_custom/modifier_fissure_block", 0)
LinkLuaModifier("modifier_earthshaker_fissure_aftershock_controller", "heroes/earthshaker/earthshaker_fissure_custom/modifier_earthshaker_fissure_aftershock_controller", 0)

earthshaker_fissure_custom = earthshaker_fissure_custom or class({})

function earthshaker_fissure_custom:GetIntrinsicModifierName()
    return "modifier_earthshaker_fissure_aftershock_controller"
end

function earthshaker_fissure_custom:Spawn()
    if not IsServer() then return end
    Timers:CreateTimer(FrameTime(), function()
        self:GetCaster().fissure_thinkers = {}
    end)
end

function earthshaker_fissure_custom:OnSpellStart()
    local caster = self:GetCaster()    
    local start_pos = caster:GetAbsOrigin()
    local max_dist = self:GetCastRange(Vector(0, 0, 0), nil)
    local fissure_duration = self:GetSpecialValueFor("fissure_duration")
    local fissure_radius = self:GetSpecialValueFor("fissure_radius")
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    local fissure_damage = self:GetSpecialValueFor("fissure_damage")
    
    local dir = (self:GetCursorPosition() - start_pos):Normalized()
    if dir:Length2D() == 0 then
        dir = caster:GetForwardVector()
    end 
    local end_pos = dir * max_dist + start_pos
    
    local enemies = FindUnitsInLine(caster:GetTeam(), start_pos, end_pos, nil, fissure_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0)
    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = fissure_damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })
        enemy:AddNewModifier(caster, self, "modifier_stunned", {duration=stun_duration * (1 - enemy:GetStatusResistance())})
    end

    block_hull = 24
    local dist = self:GetCaster():GetHullRadius() + block_hull + 2
    while dist <= max_dist do
        local pos = start_pos + dir * dist
        local thinker = CreateModifierThinker(caster, self, "modifier_fissure_block", {duration=fissure_duration}, pos, caster:GetTeam(), true)
        ResolveNPCPositions(pos, block_hull + 10)
        dist = dist + block_hull * 2
    end

    local sound_cast = "Hero_EarthShaker.Fissure"
	EmitSoundOnLocationWithCaster( start_pos, sound_cast, caster )
	EmitSoundOnLocationWithCaster( end_pos, sound_cast, caster )
    local particle_name = ParticleManager:GetParticleReplacement("particles/units/heroes/hero_earthshaker/earthshaker_fissure.vpcf", self:GetCaster())
    local particle = ParticleManager:CreateParticle(particle_name, PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(particle, 0, start_pos)
    ParticleManager:SetParticleControl(particle, 1, end_pos)
    ParticleManager:SetParticleControl(particle, 2, Vector(fissure_duration, 0, 0))
    ParticleManager:SetParticleAlwaysSimulate(particle)
    ParticleManager:SetParticleShouldCheckFoW(particle, false)
    
    local abi = caster:FindAbilityByName("earthshaker_fissure_movement")
    if abi then
        abi:UseResources(false, false, false, true)
    end
end

