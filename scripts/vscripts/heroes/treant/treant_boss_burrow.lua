LinkLuaModifier("modifier_treant_boss_burrow", "heroes/treant/treant_boss_burrow", LUA_MODIFIER_MOTION_NONE)

treant_boss_burrow = class({})

function treant_boss_burrow:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_nyx_assassin/nyx_assassin_burrow.vpcf", context)
end

function treant_boss_burrow:OnSpellStart()
    if not IsServer() then return end
    local duration = self:GetSpecialValueFor("duration")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_boss_burrow", {duration = duration})
end

modifier_treant_boss_burrow = class({})
function modifier_treant_boss_burrow:IsPurgable() return false end

function modifier_treant_boss_burrow:OnCreated()
    if not IsServer() then return end
    local treant_boss_unburrow = self:GetParent():FindAbilityByName("treant_boss_unburrow")
    if treant_boss_unburrow then
        treant_boss_unburrow:SetLevel(1)
        treant_boss_unburrow:StartCooldown(1)
    end

    self:GetCaster():EmitSound("trent_burrow_start")

    EmitSoundOn("trent_burrow", self:GetParent())

    self:GetCaster():SwapAbilities("treant_boss_burrow", "treant_boss_unburrow", false, true)

    local particle = ParticleManager:CreateParticle( "particles/treant_protector_boss/underground_movement/underground_movement.vpcf", PATTACH_CUSTOMORIGIN, nil )
	ParticleManager:SetParticleControlEnt( particle, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetParent():GetAbsOrigin(), true )
	ParticleManager:SetParticleControlForward( particle, 0, self:GetParent():GetForwardVector() )
    ParticleManager:SetParticleFoWProperties(particle, 0, -1, 600)
    self:AddParticle(particle, false, false, -1, false, false)
    self:GetParent():AddEffects( EF_NODRAW )
    self:GetAbility():EndCooldown()
    self:GetAbility():SetActivated(false)

    local particle_2 = ParticleManager:CreateParticle( "particles/treant_protector_boss/underground_movement/underground_movement_start.vpcf", PATTACH_WORLDORIGIN, nil )
    ParticleManager:SetParticleControl(particle_2, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle_2)

    --self:StartIntervalThink(FrameTime())
end

function modifier_treant_boss_burrow:OnIntervalThink()
    if not IsServer() then return end
    self:AnimateRun()
end

function modifier_treant_boss_burrow:AnimateRun()
    if self.particle_run then
        ParticleManager:DestroyParticle( self.particle_run, false )
        self.particle_run = nil
    end
	local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_nyx_assassin/nyx_assassin_burrow.vpcf", PATTACH_CUSTOMORIGIN, nil )
	ParticleManager:SetParticleControl( particle, 0, self:GetParent():GetAbsOrigin() )
	ParticleManager:SetParticleControlForward( particle, 0, self:GetParent():GetForwardVector() )
    self.particle_run = particle
end

function modifier_treant_boss_burrow:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE
    }
end

function modifier_treant_boss_burrow:GetModifierMoveSpeed_Absolute()
    return self:GetAbility():GetSpecialValueFor("speed")
end

function modifier_treant_boss_burrow:CheckState()
	return
	{
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_MAGIC_IMMUNE] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
	}
end

function modifier_treant_boss_burrow:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveEffects( EF_NODRAW )
    if self.particle_run then
        ParticleManager:DestroyParticle( self.particle_run, false )
    end
    StopSoundOn("trent_burrow", self:GetParent())
    self:GetCaster():EmitSound("trent_burrow_end")
    self:GetAbility():SetActivated(true)
    self:GetAbility():UseResources(false, false, false, true)
    self:GetCaster():SwapAbilities("treant_boss_unburrow", "treant_boss_burrow", false, true)
    local particle_2 = ParticleManager:CreateParticle( "particles/treant_protector_boss/underground_movement/underground_movement_start.vpcf", PATTACH_WORLDORIGIN, nil )
    ParticleManager:SetParticleControl(particle_2, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle_2)
end

treant_boss_unburrow = class({})

function treant_boss_unburrow:OnSpellStart()
    if not IsServer() then return end
    local modifier_treant_boss_burrow = self:GetCaster():FindModifierByName("modifier_treant_boss_burrow")
    if modifier_treant_boss_burrow then
        modifier_treant_boss_burrow:Destroy()
    end
end