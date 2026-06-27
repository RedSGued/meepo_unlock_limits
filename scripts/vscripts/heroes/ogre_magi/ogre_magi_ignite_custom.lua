LinkLuaModifier("modifier_ogre_magi_ignite_custom", "heroes/ogre_magi/ogre_magi_ignite_custom", LUA_MODIFIER_MOTION_NONE)

ogre_magi_ignite_custom = class({})

function ogre_magi_ignite_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ogre_magi_ignite_30lvl"
    end
    return "ogre_magi_ignite"
end

function ogre_magi_ignite_custom:Precache( context )
    PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_ignite.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_ignite_debuff.vpcf", context )
end

function ogre_magi_ignite_custom:OnSpellStart(new_target, dumb)
	if not IsServer() then return end
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
    if new_target then
        target = new_target
    end
    self:ThrowIgniteTarget(target)
    local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, self:GetSpecialValueFor("ignite_multicast_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, 0, false)
    for _,enemy in pairs(units) do 
        print("Ignite bonus", enemy:GetUnitName())
        self:ThrowIgniteTarget(enemy)
        break
    end
    local modifier_ogre_magi_multicast_custom = caster:FindModifierByName("modifier_ogre_magi_multicast_custom")
    if modifier_ogre_magi_multicast_custom then
        local multicast_units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetOrigin(), nil, self:GetCastRange(target:GetOrigin(), target) + 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false )
        local count = modifier_ogre_magi_multicast_custom:GetMultiCastCount()
        if count > 0 then
            for i=1, count do
                local new_target = target
                if #multicast_units <= 0 then
                    multicast_units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetOrigin(), nil, self:GetCastRange(target:GetOrigin(), target) + 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false )
                end
                if #multicast_units > 1 then
                    for i=#multicast_units, 1, -1 do
                        if multicast_units[i] and multicast_units[i] == target then
                            table.remove(multicast_units, i)
                        end
                    end
                    new_target = table.remove(multicast_units, RandomInt(1, #multicast_units))
                end
                Timers:CreateTimer(0.6*i, function()
                    print("Ignite multicast", new_target:GetUnitName())
                    self:ThrowIgniteTarget(new_target)
                end)
            end
        end
    end
end

function ogre_magi_ignite_custom:ThrowIgniteTarget(target)
	local info = 
    {
		Target = target,
		Source = self:GetCaster(),
		Ability = self,	
		EffectName = "particles/units/heroes/hero_ogre_magi/ogre_magi_ignite.vpcf",
		iMoveSpeed = self:GetSpecialValueFor( "projectile_speed" ),
		bDodgeable = true,
	}
    ProjectileManager:CreateTrackingProjectile(info)
	self:GetCaster():EmitSound("Hero_OgreMagi.Ignite.Cast")
end

function ogre_magi_ignite_custom:OnProjectileHit_ExtraData( target, location, data)
    if not target then return end
    if target:TriggerSpellAbsorb( self ) then return end
    if target:IsMagicImmune() then return end
    if target:IsInvulnerable() then return end
    if target:IsOutOfGame() then return end
    local duration = self:GetSpecialValueFor( "duration" ) * (1 - target:GetStatusResistance())
    local mod = target:FindModifierByName("modifier_ogre_magi_ignite_custom")
    if mod then
        mod:SetDuration(mod:GetRemainingTime() + duration, true)
    else
        target:AddNewModifier( self:GetCaster(), self, "modifier_ogre_magi_ignite_custom", { duration = duration } )
    end
    self:GetCaster():EmitSound("Hero_OgreMagi.Ignite.Target")
end

modifier_ogre_magi_ignite_custom = class({})

function modifier_ogre_magi_ignite_custom:IsPurgable() return true end

function modifier_ogre_magi_ignite_custom:OnCreated( kv )
	self.slow = self:GetAbility():GetSpecialValueFor( "slow_movement_speed_pct" )
	self.damage = self:GetAbility():GetSpecialValueFor( "burn_damage" )
	self.ability = self:GetAbility()
	if not IsServer() then return end
	local damage = self.damage
	self.damageTable = { victim = self:GetParent(), attacker = self:GetCaster(), damage = damage, damage_type = self.ability:GetAbilityDamageType(), ability = self.ability, }
    local effect_name = "particles/units/heroes/hero_ogre_magi/ogre_magi_ignite_debuff.vpcf"
    local particle = ParticleManager:CreateParticle(effect_name, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, false)
	self:StartIntervalThink( 1 )
end

function modifier_ogre_magi_ignite_custom:OnRefresh( kv )	
	self:OnCreated(kv)
end

function modifier_ogre_magi_ignite_custom:OnIntervalThink()
    if not IsServer() then return end
	ApplyDamage( self.damageTable )
    self:GetParent():EmitSound("Hero_OgreMagi.Ignite.Damage")
end

function modifier_ogre_magi_ignite_custom:CheckState()
    if self:GetAbility():bIsUpgraded() then
        return
        {
            [MODIFIER_STATE_TETHERED] = true
        }
    end
end

function modifier_ogre_magi_ignite_custom:DeclareFunctions()
	return
    {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}
end

function modifier_ogre_magi_ignite_custom:GetModifierMoveSpeedBonus_Percentage()
	return self.slow
end