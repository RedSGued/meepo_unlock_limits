LinkLuaModifier("modifier_void_spirit_astral_step_custom", "heroes/void_spirit/void_spirit_astral_step_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_void_spirit_astral_step_custom_handler", "heroes/void_spirit/void_spirit_astral_step_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_void_spirit_astral_step_custom_crit", "heroes/void_spirit/void_spirit_astral_step_custom", LUA_MODIFIER_MOTION_NONE)

void_spirit_astral_step_custom = class({})

function void_spirit_astral_step_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "void_spirit_astral_step_30lvl"
    end
    return "void_spirit_astral_step"
end

function void_spirit_astral_step_custom:Precache(context)
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_impact.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_debuff.vpcf", context )
    PrecacheResource( "particle", "particles/status_fx/status_effect_void_spirit_astral_step_debuff.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_dmg.vpcf", context )
end

function void_spirit_astral_step_custom:GetIntrinsicModifierName()
    return "modifier_void_spirit_astral_step_custom_handler"
end

function void_spirit_astral_step_custom:AddMark(enemy)
    local delay = self:GetSpecialValueFor( "pop_damage_delay" )
    enemy:AddNewModifier( self:GetCaster(), self, "modifier_void_spirit_astral_step_custom",  {duration = delay} )
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy )
    ParticleManager:ReleaseParticleIndex( effect_cast )
end

function void_spirit_astral_step_custom:OnSpellStart()
    self:CastSpell(self:GetCaster(), self:GetCursorPosition())
end

function void_spirit_astral_step_custom:CastSpell(caster, point)
    local origin = caster:GetOrigin()
    local max_dist = self:GetSpecialValueFor( "max_travel_distance" )
    local min_dist = self:GetSpecialValueFor( "min_travel_distance" )
    if point == origin then 
        point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector()*10
    end
    local vec = (point - caster:GetAbsOrigin())
    if vec:Length2D() > max_dist + caster:GetCastRangeBonus() then 
        point = caster:GetAbsOrigin() + vec:Normalized()*(max_dist + caster:GetCastRangeBonus())
    else 
        if vec:Length2D() < min_dist then 
            point = caster:GetAbsOrigin() + vec:Normalized()*min_dist
        end
    end
    self:Strike(point)
end

function void_spirit_astral_step_custom:Strike(point)
    local caster = self:GetCaster()
    local origin = self:GetCaster():GetAbsOrigin()
    local radius = self:GetSpecialValueFor( "radius" )
    local target = GetGroundPosition( point, nil )
    self:GetCaster():EmitSound("Hero_VoidSpirit.AstralStep.Start")
    FindClearSpaceForUnit( caster, target, true )
    self:GetCaster():EmitSound("Hero_VoidSpirit.AstralStep.End")
    local enemies = FindUnitsInLine( caster:GetTeamNumber(), origin, target, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES )
    local no_cleave = caster:AddNewModifier(caster, self, "modifier_tidehunter_anchor_smash_caster", {})
    local crit
    local crit_mod
    local talent = caster:FindAbilityByName("special_bonus_unique_void_spirit_8")
    if talent then
        crit = talent:GetSpecialValueFor("value")
        if talent:GetLevel() >= 1 then
            crit_mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_void_spirit_astral_step_custom_crit", {crit = crit})
        end
    end
    for _,enemy in pairs(enemies) do
        self:AddMark(enemy)
        caster:PerformAttack( enemy, true, true, true, false, true, false, true )
        if not enemy:IsAlive() then
            if self:bIsUpgraded() then
                self:GetCaster():GiveMana(self:GetCaster():GetMaxMana())
            end
        end
    end
    if no_cleave then 
        no_cleave:Destroy()
    end
    if crit_mod then 
        crit_mod:Destroy()
    end
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_2_END)
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast, 0, origin )
	ParticleManager:SetParticleControl( effect_cast, 1, target )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

modifier_void_spirit_astral_step_custom = class({})
function modifier_void_spirit_astral_step_custom:IsHidden() return false end
function modifier_void_spirit_astral_step_custom:IsDebuff() return true end
function modifier_void_spirit_astral_step_custom:IsStunDebuff() return false end
function modifier_void_spirit_astral_step_custom:IsPurgable() return true end
function modifier_void_spirit_astral_step_custom:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_void_spirit_astral_step_custom:OnCreated( kv )
    self.slow = -self:GetAbility():GetSpecialValueFor( "movement_slow_pct" )
    if not IsServer() then return end
end

function modifier_void_spirit_astral_step_custom:OnDestroy()
    if not IsServer() then return end
    if not self:GetParent() then return end
    if self:GetParent():IsNull() then return end
    if not self:GetParent():IsAlive() then return end
    self.damage = self:GetAbility():GetSpecialValueFor( "pop_damage" )
    ApplyDamage({victim = self:GetParent(), attacker = self:GetCaster(), damage = self.damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_dmg.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    self:GetParent():EmitSound("Hero_VoidSpirit.AstralStep.MarkExplosion")
end

function modifier_void_spirit_astral_step_custom:DeclareFunctions()
	return
    {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}
end

function modifier_void_spirit_astral_step_custom:GetModifierMoveSpeedBonus_Percentage()
	return self.slow
end

function modifier_void_spirit_astral_step_custom:GetEffectName()
	return "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_debuff.vpcf"
end

function modifier_void_spirit_astral_step_custom:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_void_spirit_astral_step_custom:GetStatusEffectName()
	return "particles/status_fx/status_effect_void_spirit_astral_step_debuff.vpcf"
end

function modifier_void_spirit_astral_step_custom:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end

modifier_void_spirit_astral_step_custom_handler = class({})
function modifier_void_spirit_astral_step_custom_handler:IsHidden() return true end
function modifier_void_spirit_astral_step_custom_handler:IsPurgable() return false end
function modifier_void_spirit_astral_step_custom_handler:IsPurgeException() return false end
function modifier_void_spirit_astral_step_custom_handler:RemoveOnDeath() return false end
function modifier_void_spirit_astral_step_custom_handler:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_DEATH
    }
end
function modifier_void_spirit_astral_step_custom_handler:CustomOnDeath(params)
    if params.attacker ~= self:GetParent() then return end
    if params.unit:GetTeamNumber() == self:GetParent():GetTeamNumber() then return end
    if params.inflictor ~= self:GetAbility() then return end
    if self:GetAbility():bIsUpgraded() then
        self:GetParent():GiveMana(self:GetParent():GetMaxMana())
    end
end

modifier_void_spirit_astral_step_custom_crit = class({})
function modifier_void_spirit_astral_step_custom_crit:IsHidden() return true end
function modifier_void_spirit_astral_step_custom_crit:IsDebuff() return false end
function modifier_void_spirit_astral_step_custom_crit:IsPurgable() return false end
function modifier_void_spirit_astral_step_custom_crit:IsPurgeException() return false end
function modifier_void_spirit_astral_step_custom_crit:IsStunDebuff() return false end
function modifier_void_spirit_astral_step_custom_crit:RemoveOnDeath() return false end
function modifier_void_spirit_astral_step_custom_crit:DestroyOnExpire() return false end

function modifier_void_spirit_astral_step_custom_crit:OnCreated(data)
    if not IsServer() then return end
    self.crit = data.crit
end

function modifier_void_spirit_astral_step_custom_crit:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE
    }
end

function modifier_void_spirit_astral_step_custom_crit:GetModifierPreAttack_CriticalStrike()
    return self.crit
end