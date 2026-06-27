LinkLuaModifier("modifier_void_spirit_resonant_pulse", "heroes/void_spirit/void_spirit_resonant_pulse_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_void_spirit_resonant_pulse_invulnerable", "heroes/void_spirit/void_spirit_resonant_pulse_custom", LUA_MODIFIER_MOTION_NONE)

void_spirit_resonant_pulse_custom = class({})

function void_spirit_resonant_pulse_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "void_spirit_resonant_pulse_30lvl"
    end
    return "void_spirit_resonant_pulse"
end

function void_spirit_resonant_pulse_custom:Precache(context)
    PrecacheResource( "particle", "particles/status_fx/status_effect_void_spirit_pulse_buff.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_shield.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_buff.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_impact.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_absorb.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_shield_deflect.vpcf", context )
end

function void_spirit_resonant_pulse_custom:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor( "buff_duration" )
    caster:AddNewModifier(caster, self, "modifier_void_spirit_resonant_pulse", { duration = duration })
    if self:bIsUpgraded() then
        caster:AddNewModifier(caster, self, "modifier_void_spirit_resonant_pulse_invulnerable", { duration = 2 })
    end
end

modifier_void_spirit_resonant_pulse = class({})

function modifier_void_spirit_resonant_pulse:CreateWave(caster, new_damage)
    self.radius = self:GetAbility():GetSpecialValueFor( "radius" ) + 90
    self.speed = self:GetAbility():GetSpecialValueFor( "speed" )
    self.damage = self:GetAbility():GetSpecialValueFor( "damage" )
    self.return_speed = self:GetAbility():GetSpecialValueFor( "return_projectile_speed" )
    self.absorb_per_hero_hit = self:GetAbility():GetSpecialValueFor("absorb_per_hero_hit")
    if not IsServer() then return end
    self.damageTable = {attacker = caster, damage = self.damage, damage_type = self:GetAbility():GetAbilityDamageType(), ability = self:GetAbility()}
    local pulse = caster:AddNewModifier(caster, self:GetAbility(), "modifier_generic_ring_lua", {end_radius = self.radius, speed = self.speed, target_team = DOTA_UNIT_TARGET_TEAM_ENEMY, target_type = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC} )
    local pull_duration = self:GetAbility():GetSpecialValueFor( "duration" )
    local slow_duration = self:GetAbility():GetSpecialValueFor( "slow_duration" )
    local min_distance = self:GetAbility():GetSpecialValueFor( "min_distance" )
    local caster = self:GetCaster()
    pulse:SetCallback( function( enemy )
        self.damageTable.victim = enemy
        if pulse:GetCaster():HasModifier("modifier_void_spirit_resonant_pulse") then 
            self:PlayEffects3( enemy )
            self:PlayEffects4( pulse:GetCaster(), enemy )
            if enemy:IsHero() then
                self:SetStackCount(self:GetStackCount() + self.absorb_per_hero_hit)
            end
            ApplyDamage(self.damageTable)
            if self:GetCaster():HasScepter() then
                enemy:AddNewModifier(self:GetCaster(), self, "modifier_silence", {duration = self:GetAbility():GetSpecialValueFor("silence_duration_scepter")})
            end
        end
    end)
    self:PlayEffects1(new_damage)
end

function modifier_void_spirit_resonant_pulse:OnCreated( kv )
    self.max_shield = self:GetAbility():GetSpecialValueFor( "base_absorb_amount" )
    self.is_all_barrier = self:GetAbility():GetSpecialValueFor( "is_all_barrier" )
    self.parent = self:GetParent()
    if not IsServer() then return end
    self.shield = 0
    self.RemoveForDuel = true
    self:PlayEffects2()
    self:SetStackCount(self.max_shield)
    self:CreateWave(self:GetCaster())
    if self:GetAbility():bIsUpgraded() then
        self:GetAbility():SetActivated(false)
        self.current_charges = self:GetAbility():GetCurrentAbilityCharges()
        self:GetAbility():RefreshCharges()
    end
end

function modifier_void_spirit_resonant_pulse:OnRefresh(table)
    self.max_shield = self:GetAbility():GetSpecialValueFor( "base_absorb_amount" )
    self.parent = self:GetParent()
    if not IsServer() then return end
    self:PlayEffects2()
    self:SetStackCount(self:GetStackCount() + self.max_shield)
    self:CreateWave(self:GetCaster())
end

function modifier_void_spirit_resonant_pulse:OnDestroy()
    if not IsServer() then return end
    self:GetParent():EmitSound("Hero_VoidSpirit.Pulse.Destroy")
    if self:GetAbility():bIsUpgraded() then
        self:GetAbility():SetActivated(true)
        self:GetAbility():SetCurrentAbilityCharges(self.current_charges)
    end
end

function modifier_void_spirit_resonant_pulse:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_CONSTANT,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK
    }
end
function modifier_void_spirit_resonant_pulse:GetModifierIncomingPhysicalDamageConstant( params )
    if self.is_all_barrier > 0 then return end
    if IsClient() then 
        if params.report_max then 
            return self.max_shield 
        else 
            return self:GetStackCount()
        end 
    end
    self:PlayEffects5()
    if params.damage >= self:GetStackCount() then
        self:Destroy()
        return -self:GetStackCount()
    else
        self:SetStackCount(self:GetStackCount()-params.damage)
        return -params.damage
    end
end

function modifier_void_spirit_resonant_pulse:GetModifierIncomingDamageConstant( params )
    if self.is_all_barrier <= 0 then return end
    if IsClient() then 
        if params.report_max then 
            return self.max_shield 
        else 
            return self:GetStackCount()
        end 
    end
    self:PlayEffects5()
    if params.damage>=self:GetStackCount() then
        self:Destroy()
        return -self:GetStackCount()
    else
        self:SetStackCount(self:GetStackCount()-params.damage)
        return -params.damage
    end
end

function modifier_void_spirit_resonant_pulse:GetStatusEffectName()
	return "particles/status_fx/status_effect_void_spirit_pulse_buff.vpcf"
end

function modifier_void_spirit_resonant_pulse:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end

function modifier_void_spirit_resonant_pulse:PlayEffects1(new_damage)
    if not self then return end
    local radius = self.radius * 2
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleControlEnt(effect_cast, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl( effect_cast, 1, Vector( radius, radius, radius ) )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    self:GetParent():EmitSound("Hero_VoidSpirit.Pulse")
end

function modifier_void_spirit_resonant_pulse:PlayEffects2()
    if not self then return end
    local radius = 130
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_shield.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( effect_cast, 1, Vector( radius, radius, radius ) )
    ParticleManager:SetParticleControlEnt( effect_cast, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
    self:AddParticle( effect_cast, false, false, -1, false, false )
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    self:GetParent():EmitSound("Hero_VoidSpirit.Pulse.Cast")
end

function modifier_void_spirit_resonant_pulse:PlayEffects3( target )
    if not self then return end
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:SetParticleControlEnt( effect_cast, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:SetParticleControlEnt( effect_cast, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	target:EmitSound("Hero_VoidSpirit.Pulse.Target")
end

function modifier_void_spirit_resonant_pulse:PlayEffects4( parent, target )
    if not self then return end
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_absorb.vpcf", PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:SetParticleControlEnt( effect_cast, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0),  true )
	ParticleManager:SetParticleControlEnt( effect_cast, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true  )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

function modifier_void_spirit_resonant_pulse:PlayEffects5()
    if not self then return end
	local radius = 100
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/pulse/void_spirit_pulse_shield_deflect.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
	ParticleManager:SetParticleControlEnt( effect_cast, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( radius, radius, radius ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

modifier_void_spirit_resonant_pulse_invulnerable = class({})
function modifier_void_spirit_resonant_pulse_invulnerable:IsPurgable() return false end
function modifier_void_spirit_resonant_pulse_invulnerable:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE
    }
end
function modifier_void_spirit_resonant_pulse_invulnerable:GetStatusEffectName()
    return "particles/status_fx/status_effect_void_spirit_pulse_buff.vpcf"
end
function modifier_void_spirit_resonant_pulse_invulnerable:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end
function modifier_void_spirit_resonant_pulse_invulnerable:GetAbsoluteNoDamagePhysical()
    return 1
end
function modifier_void_spirit_resonant_pulse_invulnerable:GetAbsoluteNoDamageMagical()
    return 1
end
function modifier_void_spirit_resonant_pulse_invulnerable:GetAbsoluteNoDamagePure()
    return 1
end