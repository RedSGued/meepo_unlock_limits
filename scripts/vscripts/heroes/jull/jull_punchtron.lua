LinkLuaModifier( "modifier_jull_punchtron", "heroes/jull/jull_punchtron", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_generic_knockback_lua", "modifiers/modifier_generic_knockback_lua", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier( "modifier_jull_punchtron_magic_immunity", "heroes/jull/jull_punchtron", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jull_punchtron_pull_debuff", "heroes/jull/jull_punchtron", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jull_punchtron_pull_caster", "heroes/jull/jull_punchtron", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jull_punchtron_pull_cast_ability", "heroes/jull/jull_punchtron", LUA_MODIFIER_MOTION_NONE )

jull_punchtron = class({})

function jull_punchtron:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/jull/jull_punchtron_fist.vpcf', context )
    PrecacheResource( "particle", 'particles/jull_pull_punch.vpcf', context )
end

function jull_punchtron:OnAbilityUpgrade( hAbility )
	if not IsServer() then return end
    if hAbility:GetAbilityName() == "special_bonus_unique_jull_3" then
        self.BaseClass.OnAbilityUpgrade( self, hAbility )
        self:EnableAbilityChargesOnTalentUpgrade( hAbility, "special_bonus_unique_jull_3" )
        self:RefreshCharges()
    end
end

function jull_punchtron:OnSpellStart()
    if not IsServer() then return end
    self.point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 100
    local delay_cast = self:GetSpecialValueFor("delay_cast")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_jull_punchtron_pull_cast_ability", {duration = delay_cast})
end

function jull_punchtron:UseAbility()
    if not IsServer() then return end
    self:GetCaster():EmitSound("Underlord_Jull.Punchtron_Impact")
	local caster = self:GetCaster()
	local radius = self:GetSpecialValueFor("range")
	local angle = 60
	local duration = 0.3
	local distance = self:GetSpecialValueFor("knockback_distance")
    local stun_duration = self:GetSpecialValueFor("stun_duration")
	local enemies = FindUnitsInRadius( caster:GetTeamNumber(), caster:GetOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
	local buff = caster:AddNewModifier( caster, self, "modifier_jull_punchtron", {} )
	local origin = caster:GetOrigin()
	local cast_direction = self:GetCaster():GetForwardVector()
	local cast_angle = VectorToAngles( cast_direction ).y
	local caught = false
	for _,enemy in pairs(enemies) do
		local enemy_direction = (enemy:GetOrigin() - origin):Normalized()
		local enemy_angle = VectorToAngles( enemy_direction ).y
		local angle_diff = math.abs( AngleDiff( cast_angle, enemy_angle ) )
		if angle_diff<=angle then
            enemy:RemoveModifierByName("modifier_jull_punchtron_pull_debuff")
			caster:PerformAttack( enemy, true, true, true, true, false, false, true)
			enemy:AddNewModifier( caster, self, "modifier_generic_knockback_lua", { duration = duration, distance = distance, height = 30, direction_x = enemy_direction.x, direction_y = enemy_direction.y})
            local stun_duration = self:GetSpecialValueFor("stun_duration") * (1-enemy:GetStatusResistance())
            enemy:AddNewModifier(caster, self, "modifier_stunned", {duration = stun_duration + duration})
			caught = true
		end
	end
	buff:Destroy()
end

modifier_jull_punchtron_pull_cast_ability = class({})
function modifier_jull_punchtron_pull_cast_ability:IsPurgable() return false end
function modifier_jull_punchtron_pull_cast_ability:IsPurgeException() return false end
function modifier_jull_punchtron_pull_cast_ability:IsHidden() return false end
function modifier_jull_punchtron_pull_cast_ability:OnCreated()
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
    self.parent = self:GetParent()
    self.turn_rate = 120
    self:SetDirection( Vector(self:GetAbility().point.x, self:GetAbility().point.y, 0) ) 
    self.current_dir = self.target_dir
    self.turn_speed = FrameTime()*self.turn_rate
    if self:GetAbility():GetSpecialValueFor("magic_immune") == 1 then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_jull_punchtron_magic_immunity", {})
    end
    self.effect = ParticleManager:CreateParticle("particles/underlords/jull/jull_punchtron_fist.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt(self.effect, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), true)
    self:AddParticle(self.effect, false, false, -1, false, false)
    self:GetCaster():EmitSound("Underlord_Jull.Punchtron_Intro")
    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_jull_punchtron_pull_caster", {})
    self:StartIntervalThink(FrameTime())
end
function modifier_jull_punchtron_pull_cast_ability:OnIntervalThink()
    if not IsServer() then return end
    if self:GetCaster():IsStunned() or self:GetCaster():IsSilenced() then
        self.interrupt = true
        self:Destroy()
        return
    end
    self:TurnLogic()
end
function modifier_jull_punchtron_pull_cast_ability:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():StopSound("Underlord_Jull.Punchtron_Intro")
    local modifier_jull_punchtron_magic_immunity = self:GetCaster():FindModifierByName("modifier_jull_punchtron_magic_immunity")
    if modifier_jull_punchtron_magic_immunity then
        modifier_jull_punchtron_magic_immunity:Destroy()
    end
    local modifier_jull_punchtron_pull_caster = self:GetCaster():FindModifierByName("modifier_jull_punchtron_pull_caster")
    if modifier_jull_punchtron_pull_caster then
        modifier_jull_punchtron_pull_caster:Destroy()
    end
    if self.effect then
        ParticleManager:DestroyParticle(self.effect, false)
        self.effect = nil
    end
    if self.interrupt then return end
    self:GetParent():Stop()
    self:GetAbility():UseAbility()
end

function modifier_jull_punchtron_pull_cast_ability:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
    }
    return funcs
end

function modifier_jull_punchtron_pull_cast_ability:GetModifierMoveSpeed_Limit()
    return 0.1
end

function modifier_jull_punchtron_pull_cast_ability:GetModifierDisableTurning()
    return 1
end

function modifier_jull_punchtron_pull_cast_ability:OnOrder(data)
    local order_type = data.order_type
    if data.unit ~= self:GetParent() then return end
    if order_type == DOTA_UNIT_ORDER_STOP or order_type == DOTA_UNIT_ORDER_HOLD_POSITION or order_type == DOTA_UNIT_ORDER_CONTINUE then
        self.interrupt = true
        self:Destroy()
        self:GetParent():Stop()
        return
    end

    if order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or
        order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
    then
        self:SetDirection(data.new_pos)
    elseif 
        order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or
        order_type==DOTA_UNIT_ORDER_ATTACK_TARGET
    then
        self:SetDirection(data.target:GetAbsOrigin())
    end
end

function modifier_jull_punchtron_pull_cast_ability:SetDirection( vec )
    if vec.x == self:GetCaster():GetAbsOrigin().x and vec.y == self:GetCaster():GetAbsOrigin().y then 
        vec = self:GetCaster():GetAbsOrigin() + 100*self:GetCaster():GetForwardVector()
    end
    self.target_dir = ((vec-self.parent:GetOrigin())*Vector(1,1,0)):Normalized()
    self.face_target = false
end

function modifier_jull_punchtron_pull_cast_ability:TurnLogic()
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

















modifier_jull_punchtron = class({})
function modifier_jull_punchtron:IsHidden() return true end
function modifier_jull_punchtron:IsDebuff() return false end
function modifier_jull_punchtron:IsPurgable() return false end

function modifier_jull_punchtron:OnCreated( kv )
	self.bonus_damage = self:GetAbility():GetSpecialValueFor( "bonus_damage" )
	self.bonus_crit = self:GetAbility():GetSpecialValueFor( "critical_damage" )
end

function modifier_jull_punchtron:DeclareFunctions()
	local funcs = 
    {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE_POST_CRIT,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
	}
	return funcs
end

function modifier_jull_punchtron:GetModifierPreAttack_BonusDamagePostCrit( params )
	if not IsServer() then return end
	return self.bonus_damage
end

function modifier_jull_punchtron:GetModifierPreAttack_CriticalStrike( params )
	return self.bonus_crit
end

modifier_jull_punchtron_magic_immunity = class({})
function modifier_jull_punchtron_magic_immunity:IsHidden() return true end
function modifier_jull_punchtron_magic_immunity:IsPurgeException() return false end
function modifier_jull_punchtron_magic_immunity:IsPurgable() return false end
function modifier_jull_punchtron_magic_immunity:CheckState()
    return
    {
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
    }
end
function modifier_jull_punchtron_magic_immunity:GetEffectName()
    return "particles/items_fx/black_king_bar_avatar.vpcf"
end
function modifier_jull_punchtron_magic_immunity:GetStatusEffectName()
    return "particles/status_fx/status_effect_avatar.vpcf"
end
function modifier_jull_punchtron_magic_immunity:StatusEffectPriority()
    return 99999
end

modifier_jull_punchtron_pull_caster = class({})
function modifier_jull_punchtron_pull_caster:IsHidden() return true end
function modifier_jull_punchtron_pull_caster:IsPurgeException() return false end
function modifier_jull_punchtron_pull_caster:IsPurgable() return false end
function modifier_jull_punchtron_pull_caster:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(FrameTime())
end
function modifier_jull_punchtron_pull_caster:OnIntervalThink()
    if not IsServer() then return end
    local angle = 70
    local radius = self:GetAbility():GetSpecialValueFor("range_pull")
    local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
	local origin = self:GetCaster():GetOrigin()
	local cast_direction = self:GetCaster():GetForwardVector()
	local cast_angle = VectorToAngles( cast_direction ).y
	for _,enemy in pairs(enemies) do
		local enemy_direction = (enemy:GetOrigin() - origin):Normalized()
		local enemy_angle = VectorToAngles( enemy_direction ).y
		local angle_diff = math.abs( AngleDiff( cast_angle, enemy_angle ) )
		if angle_diff<=angle then
            enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_jull_punchtron_pull_debuff", {duration = 0.1})
		end
	end
end
modifier_jull_punchtron_pull_debuff = class({})
function modifier_jull_punchtron_pull_debuff:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/jull_pull_punch.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(FrameTime())
end
function modifier_jull_punchtron_pull_debuff:OnIntervalThink()
    if not IsServer() then return end
    local caster_point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 75
    local dir = caster_point - self:GetParent():GetAbsOrigin()
    local length = dir:Length2D()
    dir.z = 0
    dir = dir:Normalized()
    if length > 20 then
        local point = self:GetParent():GetAbsOrigin() + dir * (self:GetAbility():GetSpecialValueFor("speed_pull") * FrameTime())
        self:GetParent():SetAbsOrigin(point)
    end
end
function modifier_jull_punchtron_pull_debuff:CheckState()
    return
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end
function modifier_jull_punchtron_pull_debuff:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end