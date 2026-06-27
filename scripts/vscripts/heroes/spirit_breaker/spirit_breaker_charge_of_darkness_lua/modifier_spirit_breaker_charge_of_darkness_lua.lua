modifier_spirit_breaker_charge_of_darkness_lua = class({})
function modifier_spirit_breaker_charge_of_darkness_lua:IsPurgable() return false end
function modifier_spirit_breaker_charge_of_darkness_lua:CheckState()
    return
    {
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end
function modifier_spirit_breaker_charge_of_darkness_lua:OnCreated( kv )
	self.parent = self:GetParent()
	self.bonus_ms = self:GetAbility():GetSpecialValueFor( "movement_speed" )
	self.radius = self:GetAbility():GetSpecialValueFor( "bash_radius" )
	self.duration = self:GetAbility():GetSpecialValueFor( "stun_duration" )
	if not IsServer() then return end
    self:GetParent():Stop()
    MeepoBossMode:AddedOrdersModifier(self)
    self.targets = {}
    self:GetAbility():SetActivated(false)
    self:GetAbility():EndCooldown()
    self.parent = self:GetParent()
    self.turn_rate = 360
    self.current_dir = self:GetParent():GetForwardVector()
    self:SetDirection( Vector(self:GetParent():GetAbsOrigin().x, self:GetParent():GetAbsOrigin().y, 0) ) 
    self.turn_speed = 0.01*self.turn_rate
    self.parent:EmitSound("Hero_Spirit_Breaker.ChargeOfDarkness")
    self:StartIntervalThink(0.01)
    self.duration = 0
end

function modifier_spirit_breaker_charge_of_darkness_lua:OnIntervalThink()
    if not IsServer() then return end
    if self:GetParent():IsStunned() or self:GetParent():IsRooted() then
        self:Destroy()
        return
    end
    if self:GetParent():IsCurrentlyHorizontalMotionControlled() or self:GetParent():IsCurrentlyVerticalMotionControlled() then
        self:Destroy()
        return
    end
    self:TurnLogic()
    local origin = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * (self:GetCaster():GetIdealSpeed() * 0.01)
    origin = GetGroundPosition(origin, self:GetCaster())
    self:GetCaster():SetAbsOrigin(origin)
    self:BashLogic()
    self.duration = self.duration + 0.01
end

function modifier_spirit_breaker_charge_of_darkness_lua:SetDirection( vec )
    if vec.x == self:GetCaster():GetAbsOrigin().x and vec.y == self:GetCaster():GetAbsOrigin().y then 
        vec = self:GetCaster():GetAbsOrigin() + 100*self:GetCaster():GetForwardVector()
    end
    self.target_dir = ((vec-self.parent:GetOrigin())*Vector(1,1,0)):Normalized()
    self.face_target = false
end

function modifier_spirit_breaker_charge_of_darkness_lua:TurnLogic()
    if self.face_target then return end
    local current_angle = VectorToAngles( self.current_dir ).y
    local target_angle = VectorToAngles( self.target_dir ).y
    local angle_diff = AngleDiff( current_angle, target_angle )
    local sign = -1
    if angle_diff<0 then sign = 1 end
    if math.abs( angle_diff )<1.1*self.turn_speed then
        self.current_dir = self.target_dir
        self.face_target = true
    else
        self.current_dir = RotatePosition( Vector(0,0,0), QAngle(0, sign*self.turn_speed, 0), self.current_dir )
    end
    local a = self.parent:IsCurrentlyHorizontalMotionControlled()
    local b = self.parent:IsCurrentlyVerticalMotionControlled()
    if not (a or b) then
        self.parent:SetForwardVector( self.current_dir )
    end
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetModifierDisableTurning()
    return 1
end

function modifier_spirit_breaker_charge_of_darkness_lua:OnDestroy()
	if not IsServer() then return end
    self:GetCaster():StartGesture(ACT_DOTA_SPIRIT_BREAKER_CHARGE_END)
	GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), 100, true )
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
    self:GetAbility():SetActivated(true)
    self:GetAbility():UseResources(false, false, false, true)
    if self:GetAbility():GetSpecialValueFor("charge_for_max_linger") > 0 then
        local bonus_duration = (self.duration / self:GetAbility():GetSpecialValueFor("charge_for_max_linger")) * self:GetAbility():GetSpecialValueFor("linger_time_max")
        bonus_duration = math.max(bonus_duration, self:GetAbility():GetSpecialValueFor("linger_time_min"))
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_spirit_breaker_charge_of_darkness_lua_bonus", {duration = bonus_duration})
    end
end

function modifier_spirit_breaker_charge_of_darkness_lua:DeclareFunctions()
	local funcs = 
    {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_PROPERTY_IGNORE_CAST_ANGLE 
	}
	return funcs
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetOverrideAnimation()
    return ACT_DOTA_RUN
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetActivityTranslationModifiers()
    return "charge"
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetModifierIgnoreCastAngle()
    return 1
end

function modifier_spirit_breaker_charge_of_darkness_lua:OnOrder( params )
    if params.unit == self:GetParent() then
        local cancel_commands = 
        {
            [DOTA_UNIT_ORDER_HOLD_POSITION]     = true,
            [DOTA_UNIT_ORDER_STOP]              = true
        }
        if cancel_commands[params.order_type] then
            if not self:IsNull() then
                self.interrupted = true
                self:Destroy()
            end
        end
        if params.ability then
            if bit.band( params.ability:GetBehaviorInt(), DOTA_ABILITY_BEHAVIOR_IMMEDIATE ) ~= 0 then return end
            self:Destroy()
        end
    end
end

function modifier_spirit_breaker_charge_of_darkness_lua:OnOrderCustom( pos, target )
    if target ~= nil then
        self:SetDirection( target:GetAbsOrigin() )
        return
    end
    self:SetDirection( pos )
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetModifierMoveSpeedBonus_Constant()
	return self.bonus_ms
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetModifierIgnoreMovespeedLimit()
	return 1
end

function modifier_spirit_breaker_charge_of_darkness_lua:BashLogic()
	local loc = self.parent:GetOrigin()
	local enemies = FindUnitsInRadius( self.parent:GetTeamNumber(), loc, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
	for _,enemy in pairs(enemies) do
		if not self.targets[enemy] then
			self.targets[enemy] = true
            Timers:CreateTimer(2, function() 
                if self then
                    self.targets[enemy] = false
                end
            end)
            local spirit_breaker_greater_bash_custom = self:GetCaster():FindAbilityByName("spirit_breaker_greater_bash")
            local duration = spirit_breaker_greater_bash_custom:GetSpecialValueFor("duration") * (1 - enemy:GetStatusResistance())
            if spirit_breaker_greater_bash_custom and spirit_breaker_greater_bash_custom:GetLevel() > 0 then
                enemy:AddNewModifier(self.parent, spirit_breaker_greater_bash_custom, "modifier_knockback", {
                    duration = duration,
                    should_stun = 1,
                    center_x = loc.x,
                    center_y = loc.y,
                    center_z = loc.z
                })
                local damge_movespeed = spirit_breaker_greater_bash_custom:GetSpecialValueFor("damage")
                local damage = self.parent:GetIdealSpeed() * damge_movespeed/100
                local damageTable = 
                {
                    victim = enemy,
                    attacker = self.parent,
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = spirit_breaker_greater_bash_custom,
                }
                ApplyDamage( damageTable )
                self:PlayEffects( enemy, not enemy:IsHero() )
            end
		end
	end
    if #enemies > 0 and self:GetDuration() <= 0 then
        self:SetDuration(10, true)
    end
end

function modifier_spirit_breaker_charge_of_darkness_lua:PlayEffects( target, isCreep )
	local sound_cast = "Hero_Spirit_Breaker.GreaterBash"
	if isCreep then
		sound_cast = "Hero_Spirit_Breaker.GreaterBash.Creep"
	end
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_spirit_breaker/spirit_breaker_greater_bash.vpcf", PATTACH_POINT_FOLLOW, target )
	ParticleManager:SetParticleControlEnt( effect_cast, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:ReleaseParticleIndex( effect_cast )
    target:EmitSound(sound_cast)
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetEffectName()
	return "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge.vpcf"
end

function modifier_spirit_breaker_charge_of_darkness_lua:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end