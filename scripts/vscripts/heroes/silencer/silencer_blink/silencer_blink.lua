LinkLuaModifier("modifier_silencer_blink_cooldowner", "heroes/silencer/silencer_blink/modifier_silencer_blink_cooldowner", 0)

silencer_blink = silencer_blink or class({})

function silencer_blink:GetCastRange()
    if IsClient() then return self:GetSpecialValueFor("max_cast_range") end
end

function silencer_blink:Precache(context)
    PrecacheResource("particle", "particles/econ/events/nexon_hero_compendium_2014/blink_dagger_start_nexon_hero_cp_2014.vpcf", context)
    PrecacheResource("particle", "particles/econ/events/nexon_hero_compendium_2014/blink_dagger_end_nexon_hero_cp_2014.vpcf", context)
end

function silencer_blink:Spawn()
    if not IsServer() then return end
    Timers:CreateTimer(FrameTime(), function()
        self:SetLevel(1)
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_silencer_blink_cooldowner", {})
    end)
end

function silencer_blink:OnSpellStart()
    local caster = self:GetCaster()
    local start_particle = ParticleManager:CreateParticle("particles/econ/events/nexon_hero_compendium_2014/blink_dagger_start_nexon_hero_cp_2014.vpcf", PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(start_particle, 0, caster:GetAbsOrigin())
    ProjectileManager:ProjectileDodge(caster)
    local new_position = self:GetCursorPosition()
    local max_range = self:GetSpecialValueFor("max_cast_range")
    local delta = new_position - caster:GetAbsOrigin()
    local direction = delta:Normalized()
    local distance = delta:Length2D()
    if distance > max_range then
        new_position = direction * max_range + caster:GetAbsOrigin()
    end
    FindClearSpaceForUnit(caster, new_position, true)
    local end_particle = ParticleManager:CreateParticle("particles/econ/events/nexon_hero_compendium_2014/blink_dagger_end_nexon_hero_cp_2014.vpcf", PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(end_particle, 0, caster:GetAbsOrigin())
    EmitSoundOn("DOTA_Item.BlinkDagger.Activate", self:GetParent())
end