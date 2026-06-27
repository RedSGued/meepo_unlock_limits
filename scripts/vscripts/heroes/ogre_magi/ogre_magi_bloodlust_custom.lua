LinkLuaModifier("modifier_ogre_magi_bloodlust_custom_buff", "heroes/ogre_magi/ogre_magi_bloodlust_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ogre_magi_headspin", "heroes/ogre_magi/ogre_magi_bloodlust_custom", LUA_MODIFIER_MOTION_NONE)

ogre_magi_bloodlust_custom = class({})

function ogre_magi_bloodlust_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ogre_magi_bloodlust_30lvl"
    end
    return "ogre_magi_bloodlust"
end

function ogre_magi_bloodlust_custom:Precache( context )
    PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_bloodlust_cast.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_bloodlust_buff.vpcf", context )
    PrecacheResource( "particle", "particles/ogre_magi_boss/headspin/headspin.vpcf", context )
    PrecacheResource( "particle", "particles/ogre_magi_boss/headspin/headspin_impact.vpcf", context )
    PrecacheResource( "particle", "particles/ogre_hit_spin.vpcf", context )
end

function ogre_magi_bloodlust_custom:OnSpellStart(new_target, dumb)
	if not IsServer() then return end
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
    if new_target then
        target = new_target
    end
    self:GetCaster():EmitSound("Hero_OgreMagi.Bloodlust.Cast")
    self:TargetMultiCast(target)
    local units = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), target:GetOrigin(), nil, self:GetSpecialValueFor("multicast_bloodlust_aoe"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false )
    for i=#units, 1, -1 do
        if units[i] and units[i] == target then
            table.remove(units, i)
        end
    end
    local modifier_ogre_magi_multicast_custom = caster:FindModifierByName("modifier_ogre_magi_multicast_custom")
    if modifier_ogre_magi_multicast_custom then
        local count = modifier_ogre_magi_multicast_custom:GetMultiCastCount()
        if count > 0 then
            for i=1, count do
                Timers:CreateTimer(0.01*i, function()
                    if #units > 0 then
                        local new_targets = table.remove(units, RandomInt(1, #units))
                        self:TargetMultiCast(new_targets)
                    end
                end)
            end
        end
    end
    if self:bIsUpgraded() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ogre_magi_headspin", {duration = 5})
    end
end

function ogre_magi_bloodlust_custom:TargetMultiCast(target)
    local duration = self:GetSpecialValueFor( "duration" )
    target:AddNewModifier( self:GetCaster(), self, "modifier_ogre_magi_bloodlust_custom_buff", { duration = duration } )
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_ogre_magi/ogre_magi_bloodlust_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
    ParticleManager:SetParticleControlEnt( effect_cast, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0,0,0), true )
    ParticleManager:SetParticleControlEnt( effect_cast, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0,0,0), true )
    ParticleManager:SetParticleControlEnt( effect_cast, 3, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
    ParticleManager:ReleaseParticleIndex( effect_cast )
end

modifier_ogre_magi_bloodlust_custom_buff = class({})
function modifier_ogre_magi_bloodlust_custom_buff:IsPurgable() return true end

function modifier_ogre_magi_bloodlust_custom_buff:OnCreated( kv )
	self.model_scale = self:GetAbility():GetSpecialValueFor( "modelscale" )
	self.ms_bonus = self:GetAbility():GetSpecialValueFor( "bonus_movement_speed" )
	self.as_bonus = self:GetAbility():GetSpecialValueFor( "bonus_attack_speed" )
	local as_self = self:GetAbility():GetSpecialValueFor( "self_bonus" )
	if self:GetParent()==self:GetCaster() then
		self.as_bonus = as_self
	end
	if not IsServer() then return end
	self:GetParent():EmitSound("Hero_OgreMagi.Bloodlust.Target")
	EmitSoundOnClient( "Hero_OgreMagi.Bloodlust.Target.FP", self:GetParent():GetPlayerOwner() )
end

function modifier_ogre_magi_bloodlust_custom_buff:OnRefresh( kv )
	self:OnCreated( kv )
end

function modifier_ogre_magi_bloodlust_custom_buff:DeclareFunctions()
	return
    {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MODEL_SCALE,
	}
end

function modifier_ogre_magi_bloodlust_custom_buff:GetModifierAttackSpeedBonus_Constant()
	return self.as_bonus
end

function modifier_ogre_magi_bloodlust_custom_buff:GetModifierMoveSpeedBonus_Percentage()
	return self.ms_bonus
end

function modifier_ogre_magi_bloodlust_custom_buff:GetModifierModelScale()
	return self.model_scale
end

function modifier_ogre_magi_bloodlust_custom_buff:GetEffectName()
	return "particles/units/heroes/hero_ogre_magi/ogre_magi_bloodlust_buff.vpcf"
end

function modifier_ogre_magi_bloodlust_custom_buff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

modifier_ogre_magi_headspin = class({})
function modifier_ogre_magi_headspin:IsPurgable() return false end

function modifier_ogre_magi_headspin:OnCreated()
    self.magic_damage = -80
    self.radius = 200
    self.interval = 0.4
    if not IsServer() then return end
    self:OnIntervalThink()
    self:StartIntervalThink(self.interval)
    local particle = ParticleManager:CreateParticle("particles/ogre_magi_boss/headspin/headspin.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    self:GetParent():EmitSound("ogre_magi_spin")
end

function modifier_ogre_magi_headspin:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_DISABLE_TURNING
    }
end

function modifier_ogre_magi_headspin:GetModifierDisableTurning()
    return 1
end

function modifier_ogre_magi_headspin:GetOverrideAnimation()
    return ACT_DOTA_OVERRIDE_ABILITY_1
end

function modifier_ogre_magi_headspin:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("ogre_magi_spin")
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_4_END)
end

function modifier_ogre_magi_headspin:CustomOnAbilityFullyCast( params )
    if not IsServer() then return end
    if params.unit == self:GetParent() then
        if params.ability ~= self:GetAbility() and not params.ability:IsItem() then
            self:Destroy()
        end
    end
end

function modifier_ogre_magi_headspin:OnIntervalThink()
    if not IsServer() then return end
    local damage = self:GetParent():GetAverageTrueAttackDamage(nil)
    local enemies = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for _, enemy in ipairs(enemies) do
        if not enemy:IsAttackImmune() then
            ApplyDamage({victim = enemy, attacker = self:GetCaster(), damage = damage, damage_type = DAMAGE_TYPE_PHYSICAL, ability = self:GetAbility()})
            self:GetCaster():PerformAttack(enemy, true, true, true, true, false, true, true)
        end
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ogre_magi_headspin_debuff", {duration = self:GetAbility():GetSpecialValueFor("slow_duration")})
        local particle = ParticleManager:CreateParticle("particles/ogre_magi_boss/headspin/headspin_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy)
        ParticleManager:SetParticleControlEnt(particle, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
        ParticleManager:ReleaseParticleIndex(particle)
        local particle_2 = ParticleManager:CreateParticle("particles/ogre_hit_spin.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy)
        ParticleManager:SetParticleControlEnt(particle_2, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
        ParticleManager:ReleaseParticleIndex(particle_2)
        enemy:EmitSound("Hero_OgreMagi.Attack")
        enemy:EmitSound("Hero_OgreMagi.Attack.Impact")
    end
    if not self:GetParent():IsAlive() then
        self:Destroy()
    end
end

function modifier_ogre_magi_headspin:CheckState()
    return
    {
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_ogre_magi_headspin:GetModifierIncomingDamage_Percentage(params)
	if not IsServer() then return end
	if not params.attacker then return end
	if not params.inflictor then return end
	if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then 
		return -100 
	end
	local behavior = params.inflictor:GetAbilityTargetFlags()
	if bit.band(behavior, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES) == 0 then
    	if params.damage_type == DAMAGE_TYPE_MAGICAL then 
        	return self.magic_damage
    	end
    	if params.damage_type == DAMAGE_TYPE_PURE then 
        	return -100
   		end
	end
end

function modifier_ogre_magi_headspin:GetModifierMagicalResistanceBonus()
	if not IsClient() then return end
	return self.magic_damage * -1
end

function modifier_ogre_magi_headspin:AddCustomTransmitterData() 
	return 
	{
		magic_damage = self.magic_damage,
	} 
end

function modifier_ogre_magi_headspin:HandleCustomTransmitterData(data)
	self.magic_damage  = data.magic_damage
end

modifier_ogre_magi_headspin_debuff = class({})
function modifier_ogre_magi_headspin_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end
function modifier_ogre_magi_headspin_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -30
end