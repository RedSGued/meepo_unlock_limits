
LinkLuaModifier("modifier_aghanim_mech_attack_debuff", "heroes/aghanim/aghanim_mech_attack", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_attack_buff", "heroes/aghanim/aghanim_mech_attack", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_attack_cast", "heroes/aghanim/aghanim_mech_attack", LUA_MODIFIER_MOTION_NONE )

aghanim_mech_attack = class({})

function aghanim_mech_attack:Precache(context)
    PrecacheResource("particle", "particles/armor_debufff_aghanim.vpcf", context)
    PrecacheResource("particle", "particles/elder_aghs.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_mech_attack:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    local duration = 2.2
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_invul_scepter", {duration = 2.3})
    end
    self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_aghanim_mech_attack_cast", { duration = duration, x = point.x, y = point.y, } )
end

modifier_aghanim_mech_attack_cast = class({})

function modifier_aghanim_mech_attack_cast:IsHidden() return true end

function modifier_aghanim_mech_attack_cast:IsPurgable()
    return false
end

function modifier_aghanim_mech_attack_cast:OnCreated( kv )
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.team = self.parent:GetTeamNumber()
    self.charge = 2.2

    self.crit_mult = self:GetAbility():GetSpecialValueFor( "crit_mult" )
    self.turn_rate = 120
    self.interval = 0.03
    self.projectile_range = 2000 + self:GetCaster():GetCastRangeBonus()
    self.projectile_width = 150
    
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
    EmitSoundOn("Birzha.MechAttackStart", self:GetParent())
    self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_CAST_ABILITY_4, 1)

    self:StartIntervalThink( self.interval)

    local vec = Vector( kv.x, kv.y, 0 )

    self:SetDirection( vec )

    self.current_dir = self.target_dir

    self.face_target = true

    self.parent:SetForwardVector( self.current_dir )

    self.max_charge = false

    self.turn_speed = self.interval*self.turn_rate
end

function modifier_aghanim_mech_attack_cast:OnDestroy()
    if not IsServer() then return end

    StopSoundOn("Birzha.MechAttackStart", self:GetParent())
   -- self:GetParent():FadeGesture(ACT_DOTA_CAST_ABILITY_4)

    local direction = self.current_dir

    self:Shoot()
end

function modifier_aghanim_mech_attack_cast:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
    }
    return funcs
end

function modifier_aghanim_mech_attack_cast:OnOrder( params )
    if params.unit~=self:GetParent() then return end

    if params.order_type == DOTA_UNIT_ORDER_STOP or params.order_type == DOTA_UNIT_ORDER_HOLD_POSITION or params.order_type == DOTA_UNIT_ORDER_CONTINUE then
        return
    end

    if  params.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or
        params.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
    then
        self:SetDirection( params.new_pos )
    elseif 
        params.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or
        params.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET
    then
        self:SetDirection( params.target:GetOrigin() )
    end
end

function modifier_aghanim_mech_attack_cast:IllusionScepterDirection( target )
    self:SetDirection( target:GetOrigin() )
end

function modifier_aghanim_mech_attack_cast:GetModifierMoveSpeed_Limit()
    return 0.1
end

function modifier_aghanim_mech_attack_cast:GetModifierTurnRate_Percentage()
    return -self.turn_rate
end

function modifier_aghanim_mech_attack_cast:GetModifierDisableTurning()
    return 1
end

function modifier_aghanim_mech_attack_cast:CheckState()
    local state = {}
    state =
    { 
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
    }
    return state
end

function modifier_aghanim_mech_attack_cast:SetDirection( vec )
    if vec.x == self:GetCaster():GetAbsOrigin().x and vec.y == self:GetCaster():GetAbsOrigin().y then 
        vec = self:GetCaster():GetAbsOrigin() + 100*self:GetCaster():GetForwardVector()
    end
    self.target_dir = ((vec-self.parent:GetOrigin())*Vector(1,1,0)):Normalized()
    self.face_target = false
end

function modifier_aghanim_mech_attack_cast:TurnLogic()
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

function modifier_aghanim_mech_attack_cast:UpdateStack()
    local pct = math.min(1, (math.min( self:GetElapsedTime(), self.charge )/self.charge))
    pct = math.floor( pct*100 )
    self:SetStackCount( pct )
end

function modifier_aghanim_mech_attack_cast:OrderFilter( data )
    if #data.units>1 then return true end
    local unit
    for _,id in pairs(data.units) do
        unit = EntIndexToHScript( id )
    end
    if unit~=self.parent then return true end
    if data.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION then
        data.order_type = DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
    elseif data.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET or data.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET then
        local pos = EntIndexToHScript( data.entindex_target ):GetOrigin()
        data.order_type = DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
        data.position_x = pos.x
        data.position_y = pos.y
        data.position_z = pos.z
    end
    return true
end

function modifier_aghanim_mech_attack_cast:UpdateEffect()
    local startpos = self.parent:GetAbsOrigin()
    local endpos = startpos + self.current_dir * self.projectile_range
    ParticleManager:SetParticleControl( self.effect_cast, 0, startpos )
    ParticleManager:SetParticleControl( self.effect_cast, 1, endpos )
end

function modifier_aghanim_mech_attack_cast:OnIntervalThink()
    if not IsServer() then
        self:UpdateStack()
        return
    end

    self:UpdateStack()

    self:TurnLogic()

    local startpos = self.parent:GetOrigin()
    local visions = self.projectile_range/self.projectile_width
    local delta = self.parent:GetForwardVector() * self.projectile_width

    if not self.charged and self:GetElapsedTime()>self.charge then
        self.charged = true
    end

    local remaining = self:GetRemainingTime()

    local seconds = math.ceil( remaining )

    local isHalf = (seconds-remaining)>0.5

    if isHalf then seconds = seconds-1 end
end

function modifier_aghanim_mech_attack_cast:Shoot(new_pct)
    if not IsServer() then return end
    local direction = self.current_dir

    self:GetParent():EmitSound("Birzha.MechAttackEnd")

    local direction = self:GetCaster():GetForwardVector()

    local point = self:GetCaster():GetAbsOrigin() + direction * self:GetAbility():GetSpecialValueFor("distance")

    local particle = ParticleManager:CreateParticle("particles/elder_aghs.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, point)
    ParticleManager:SetParticleControl(particle, 3, Vector(0,0,0))

    local buff = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mech_attack_buff", {})

    local units = FindUnitsInLine(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), point, nil, 150, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES)

    for _, unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self:GetAbility():GetSpecialValueFor("stun") * (1-unit:GetStatusResistance())})
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mech_attack_debuff", {duration = self:GetAbility():GetSpecialValueFor("duration") * (1-unit:GetStatusResistance())})
        self:GetCaster():PerformAttack( unit, true, true, true, true, false, false, true)
    end

    local creeps = FindUnitsInLine(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), point, nil, 150, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES)
    for _, creep in pairs(creeps) do
        creep:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self:GetAbility():GetSpecialValueFor("stun") * (1-creep:GetStatusResistance())})
        creep:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mech_attack_debuff", {duration = self:GetAbility():GetSpecialValueFor("duration") * (1-creep:GetStatusResistance())})
        self:GetCaster():PerformAttack( creep, true, true, true, true, false, false, true)
    end

    EmitSoundOnLocationWithCaster(point, "Birzha.MechAttackEnd", self:GetCaster())

    self:GetCaster():EmitSound("Birzha.MechAttackEnd")

    buff:Destroy()

    local modifier_aghanim_change_style_main_mech = self:GetCaster():FindModifierByName("modifier_aghanim_change_style_main_mech")
    if modifier_aghanim_change_style_main_mech then
        modifier_aghanim_change_style_main_mech.cooldown = #units
    end

    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_remove_aghanim_styles_add", {duration = 0.5})
end

modifier_aghanim_mech_attack_buff = class({})

function modifier_aghanim_mech_attack_buff:IsHidden()
    return true
end

function modifier_aghanim_mech_attack_buff:IsDebuff()
    return false
end

function modifier_aghanim_mech_attack_buff:IsPurgable()
    return false
end

function modifier_aghanim_mech_attack_buff:OnCreated( kv )
    self.bonus_crit = self:GetAbility():GetSpecialValueFor( "crit_mult" )
    self.bonus_damage = (self:GetCaster():GetMaxMana() / 100 * self.bonus_crit) + self:GetAbility():GetSpecialValueFor("orig_damage")
end

function modifier_aghanim_mech_attack_buff:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL
    }

    return funcs
end

function modifier_aghanim_mech_attack_buff:GetModifierProcAttack_BonusDamage_Magical()
    return self.bonus_damage
end

modifier_aghanim_mech_attack_debuff = class({})
function modifier_aghanim_mech_attack_debuff:GetTexture() return "aghanim_attack" end
function modifier_aghanim_mech_attack_debuff:IsPurgeException() return false end
function modifier_aghanim_mech_attack_debuff:IsPurgable() return false end

function modifier_aghanim_mech_attack_debuff:DeclareFunctions()
    local funcs = {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_DECREPIFY_UNIQUE}
    return funcs
end

function modifier_aghanim_mech_attack_debuff:OnCreated()
    self.armor = self:GetAbility():GetSpecialValueFor("armor")
end

function modifier_aghanim_mech_attack_debuff:GetModifierMagicalResistanceDecrepifyUnique()
    return self.armor
end

function modifier_aghanim_mech_attack_debuff:GetEffectName()
    return "particles/armor_debufff_aghanim.vpcf"
end

function modifier_aghanim_mech_attack_debuff:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end
