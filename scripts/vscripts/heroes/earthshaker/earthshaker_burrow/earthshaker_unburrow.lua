LinkLuaModifier("modifier_earthshaker_unburrow_fall", "heroes/earthshaker/earthshaker_burrow/modifier_earthshaker_unburrow_fall", LUA_MODIFIER_MOTION_BOTH)
earthshaker_unburrow = earthshaker_unburrow or class({})

function earthshaker_unburrow:Spawn()
    if not IsServer() then return end
    self:SetLevel(1)
end

function earthshaker_unburrow:Precache(ctx)
    PrecacheResource("Particle", "particles/earthshaker/earthshaker_burrow/earthshaker_unburrow.vpcf", ctx)
	PrecacheResource("particle", "particles/earthshaker_fist/earthshaker_fist.vpcf", ctx)
	PrecacheResource("particle", "particles/earthshaker/fissure_movement/fissure_earthshaker_main.vpcf", ctx)
    PrecacheResource("Particle", "particles/earthshaker_unburrow/earthshaker_unburrow_glow.vpcf", ctx)
end

function earthshaker_unburrow:PlayEffect()
    local caster = self:GetCaster()
    local delta_time = GameRules:GetGameTime() - self:GetChannelStartTime()
    if delta_time < self:GetChannelTime() / 2 then
        caster:EmitSound("Earthshaker.UnBurrow.Easy")
    else
        caster:EmitSound("Earthshaker.UnBurrow.Hard")
    end
    local particle = ParticleManager:CreateParticle("particles/earthshaker/earthshaker_burrow/earthshaker_unburrow.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 2, caster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)
end

function earthshaker_unburrow:PlayEffectStrong()
    local caster = self:GetCaster()
    local pos = caster:GetAbsOrigin()
    pos.z = GetGroundHeight(pos, nil)
    local particle = ParticleManager:CreateParticle("particles/earthshaker_fist/earthshaker_fist.vpcf", PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(particle, 0, pos)
    ParticleManager:ReleaseParticleIndex(particle)
end

function earthshaker_unburrow:DamageEnemies(time)
    local caster = self:GetCaster()
    local team = caster:GetTeam()

    local radius = self:GetSpecialValueFor("radius")
    local damage_min = self:GetSpecialValueFor("damage_min")
    local damage_max = self:GetSpecialValueFor("damage_max")
    local damage = damage_min + (damage_max - damage_min) / self:GetChannelTime() * time
    local knock_distance_min = self:GetSpecialValueFor("knock_distance_min")
    local knock_distance_max = self:GetSpecialValueFor("knock_distance_max") 
    local knock_distance = knock_distance_min + (knock_distance_max - knock_distance_min) / self:GetChannelTime() * time
    local pos = caster:GetAbsOrigin()
    local enemies = FindUnitsInRadius(team, pos, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false)
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    for _, enemy in pairs(enemies) do
        local dir = (enemy:GetAbsOrigin() - pos):Normalized()
        local mod = enemy:AddNewModifier(caster, self, "modifier_generic_arc_lua", {
            dir_x = dir.x,
            dir_y = dir.y,
            fix_duration = true,
            duration = self:GetSpecialValueFor("stun_duration") * (1 - enemy:GetStatusResistance()),
            distance = knock_distance,
            height = 375,
            isStun = true,
            activity = ACT_DOTA_FLAIL
        })
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            ability = self,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage = damage
        })
    end
end

function earthshaker_unburrow:WeakJump(time)
    local caster = self:GetCaster()
    local height_min = 75
    local height_max = 300
    local fall_dur_min = 0.4
    local fall_dur_max = 1
    local height = height_min + (height_max - height_min) / 2 * time
    local fall_dur = fall_dur_min + (fall_dur_max - fall_dur_min) / 2 * time

    caster:AddNewModifier(caster, self, "modifier_generic_arc_lua", {
        height = height,
        activity = ACT_DOTA_FLAIL,
        fix_duration = true,
        duration = fall_dur,
        isStun = true,
		distance = 0,
        speed = 0,
    })

    local controller = caster:FindModifierByName("modifier_earthshaker_fissure_aftershock_controller")
    if controller then
        controller:DoAfterShock()
    end
end

function earthshaker_unburrow:StrongJump(time)
    local caster = self:GetCaster()
    Timers:CreateTimer(0.1, function()
        self:JumpInit(time)
        caster:AddNewModifier(caster, self, "modifier_earthshaker_unburrow_fall", {speed=1000})
    end)
    self:PlayEffectStrong()
end

function earthshaker_unburrow:JumpInit(time)
    local caster = self:GetCaster()
    caster:StopSound("Earthshaker.Unburrow.Charge")
    caster:RemoveModifierByName("modifier_earthshaker_burrow")
    -- caster:RemoveModifierByName("modifier_earthshaker_fissure_movement")

    self:DamageEnemies(time)
    self:PlayEffect()
    ParticleManager:DestroyParticle(self.particle, false)
end

function earthshaker_unburrow:OnChannelFinish(bInterrupted)
    local caster = self:GetCaster()
    self:StartCooldown(self:GetSpecialValueFor("cooldown") * caster:GetCooldownReduction())
    local time = GameRules:GetGameTime() - self:GetChannelStartTime()    
    if time < 2 then
        self:WeakJump(time)
        self:JumpInit(time)
    else
        self:StrongJump(time)
    end
end

function earthshaker_unburrow:OnSpellStart()
    self.particle = ParticleManager:CreateParticle("particles/earthshaker_unburrow/earthshaker_unburrow_glow.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    self:GetCaster():StopSound("Earthshaker.burrow.Idle")
    self:GetCaster():EmitSound("Earthshaker.Unburrow.Charge")

    local modif = self:GetCaster():FindModifierByName("modifier_earthshaker_burrow")
    if modif then
        modif:SetDuration(-1, true)
        modif:SetStackCount(0)
    end
end