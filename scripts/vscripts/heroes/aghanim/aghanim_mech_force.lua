
LinkLuaModifier("modifier_aghanim_mech_force_generic_knockback_lua", "heroes/aghanim/aghanim_mech_force", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier("modifier_aghanim_mech_force_debuff", "heroes/aghanim/aghanim_mech_force", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_force_thinker", "heroes/aghanim/aghanim_mech_force", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_force_slow", "heroes/aghanim/aghanim_mech_force", LUA_MODIFIER_MOTION_NONE )

aghanim_mech_force = class({})

function aghanim_mech_force:Precache(context)
    PrecacheResource("particle", "particles/aghs_fire_debuff.vpcf", context)
    PrecacheResource("particle", "particles/econ/events/fall_2021/force_staff_fall_2021.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_mech_force:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function aghanim_mech_force:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function aghanim_mech_force:OnSpellStart()
    if not IsServer() then return end
    local origin = self:GetCaster():GetOrigin()

    local range = self:GetSpecialValueFor("distance")

    local point = origin + self:GetCaster():GetForwardVector() * range

    local distance_teleport = (point - self:GetCaster():GetAbsOrigin()):Length2D()

    local dist_check = (point - self:GetCaster():GetAbsOrigin()):Length2D()

    local direciton = (point - self:GetCaster():GetAbsOrigin())
    direciton.z = 0
    direciton = direciton:Normalized()

    local knockback = self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_aghanim_mech_force_generic_knockback_lua",
        {
            direction_x = direciton.x,
            direction_y = direciton.y,
            distance = distance_teleport,
            duration = 0.5,
        }
    )

    self:GetCaster():EmitSound("Birzha.VoidJump")

    local callback = function( bInterrupted )
        FindClearSpaceForUnit( self:GetCaster(), self:GetCaster():GetAbsOrigin(), true )
    end

    knockback:SetEndCallback( callback )
end

modifier_aghanim_mech_force_generic_knockback_lua = class({})

function modifier_aghanim_mech_force_generic_knockback_lua:IsHidden()
    return true
end

function modifier_aghanim_mech_force_generic_knockback_lua:IsPurgable()
    return false
end

function modifier_aghanim_mech_force_generic_knockback_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end


function modifier_aghanim_mech_force_generic_knockback_lua:OnCreated( kv )
    if IsServer() then
        self.distance = kv.distance or 0
        self.height = kv.height or -1
        self.duration = kv.duration or 0
        self.distance_eff = 150
        self.position_eff = self:GetCaster():GetAbsOrigin()
        if kv.direction_x and kv.direction_y then
            self.direction = Vector(kv.direction_x,kv.direction_y,0):Normalized()
        else
            self.direction = -(self:GetParent():GetForwardVector())
        end
        self.tree = kv.tree_destroy_radius or self:GetParent():GetHullRadius()

        if kv.IsStun then self.stun = kv.IsStun==1 else self.stun = false end
        if kv.IsFlail then self.flail = kv.IsFlail==1 else self.flail = true end

        
        if self.duration == 0 then
            self:Destroy()
            return
        end

        
        self.parent = self:GetParent()
        self.origin = self.parent:GetOrigin()

        
        self.hVelocity = self.distance/self.duration

        
        local half_duration = self.duration/2
        self.gravity = 2*self.height/(half_duration*half_duration)
        self.vVelocity = self.gravity*half_duration

        
        if self.distance>0 then
            if self:ApplyHorizontalMotionController() == false then 
                self:Destroy()
                return
            end
        end
        if self.height>=0 then
            if self:ApplyVerticalMotionController() == false then 
                self:Destroy()
                return
            end
        end

        
        if self.flail then
            self:SetStackCount( 1 )
        elseif self.stun then
            self:SetStackCount( 2 )
        end
    else
        self.anim = self:GetStackCount()
        self:SetStackCount( 0 )
    end
end

function modifier_aghanim_mech_force_generic_knockback_lua:OnRefresh( kv )
    if not IsServer() then return end
end

function modifier_aghanim_mech_force_generic_knockback_lua:OnDestroy( kv )
    if not IsServer() then return end

    if not self.interrupted then
        
        if self.tree>0 then
            GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), self.tree, true )
        end
    end

    if self.EndCallback then
        self.EndCallback( self.interrupted )
    end

    self:GetParent():InterruptMotionControllers( true )
end



function modifier_aghanim_mech_force_generic_knockback_lua:SetEndCallback( func ) 
    self.EndCallback = func
end



function modifier_aghanim_mech_force_generic_knockback_lua:CheckState()
    local state = {
        [MODIFIER_STATE_STUNNED] = self.stun,
    }

    return state
end



function modifier_aghanim_mech_force_generic_knockback_lua:UpdateHorizontalMotion( me, dt )
    local parent = self:GetParent()
    
    
    local target = self.direction*self.distance*(dt/self.duration)

    if true then
        local distance = (self:GetCaster():GetAbsOrigin() - self.position_eff):Length2D()
        local direction = (self.position_eff - self:GetCaster():GetAbsOrigin()):Normalized()
        self.position_eff = self:GetCaster():GetAbsOrigin()

        self.distance_eff = self.distance_eff + distance

        if self.distance_eff >= 150 then 
            self.distance_eff = 0
            CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mech_force_thinker", {duration = self:GetAbility():GetSpecialValueFor("fire_duration"), x = direction.x, y = direction.y}, self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
        end
    end

    if true then
        local targets = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetParent():GetOrigin(), nil, 150, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
        for _,enemy in pairs(targets) do
            enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mech_force_slow", {duration = 1 * (1-enemy:GetStatusResistance())})
        end
    end

    parent:SetOrigin( parent:GetOrigin() + target )
end

function modifier_aghanim_mech_force_generic_knockback_lua:OnHorizontalMotionInterrupted()
    if IsServer() then
        self.interrupted = true
        self:Destroy()
    end
end

function modifier_aghanim_mech_force_generic_knockback_lua:UpdateVerticalMotion( me, dt )
    
    local time = dt/self.duration

    
    self.parent:SetOrigin( self.parent:GetOrigin() + Vector( 0, 0, self.vVelocity*dt ) )

    
    self.vVelocity = self.vVelocity - self.gravity*dt
end

function modifier_aghanim_mech_force_generic_knockback_lua:OnVerticalMotionInterrupted()
    if IsServer() then
        self.interrupted = true
        self:Destroy()
    end
end

function modifier_aghanim_mech_force_generic_knockback_lua:GetEffectName()
    return "particles/econ/events/fall_2021/force_staff_fall_2021.vpcf"
end

function modifier_aghanim_mech_force_generic_knockback_lua:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

modifier_aghanim_mech_force_thinker = class({})
function modifier_aghanim_mech_force_thinker:IsHidden() return true end
function modifier_aghanim_mech_force_thinker:IsPurgable() return false end

function modifier_aghanim_mech_force_thinker:OnCreated(params)
    if not IsServer() then return end
    self.radius = 180
    self.duration = self:GetAbility():GetSpecialValueFor("fire_duration")
    self.interval = 0.5
    self.duration_debuff= self:GetAbility():GetSpecialValueFor("debuff_duration")
    self.dir = Vector(params.x, params.y, 0)
    self.start_pos = self:GetParent():GetAbsOrigin() - self.dir*self.radius/2
    self.end_pos = self:GetParent():GetAbsOrigin() + self.dir*self.radius/2

    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(self.pfx, 0, self.start_pos)
    ParticleManager:SetParticleControl(self.pfx, 1, self.end_pos)
    ParticleManager:SetParticleControl(self.pfx, 2, Vector(self.duration, 0, 0))
    ParticleManager:SetParticleControl(self.pfx, 3, Vector(self.radius, 0, 0))
    ParticleManager:SetParticleControl(self.pfx, 60, Vector(0, 0, 255))
    ParticleManager:SetParticleControl(self.pfx, 61, Vector(1, 1, 1))
    self:AddParticle( self.pfx, false, false, -1, false, false ) 
    self:StartIntervalThink(FrameTime())
end

function modifier_aghanim_mech_force_thinker:OnIntervalThink()
    if not IsServer() then return end
    if self:GetAbility() == nil then return end
    local targets = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetParent():GetOrigin(), nil, 180, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
    for _,enemy in pairs(targets) do
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mech_force_debuff", {duration = self.duration_debuff * (1-enemy:GetStatusResistance())})
    end
end

modifier_aghanim_mech_force_debuff = class({})
function modifier_aghanim_mech_force_debuff:GetTexture() return "aghanim_force" end
function modifier_aghanim_mech_force_debuff:OnCreated()
    self.slow = -30
    self.damage = 80
    if not IsServer() then return end
    self:StartIntervalThink(0.5)
end

function modifier_aghanim_mech_force_debuff:OnIntervalThink()
    if not IsServer() then return end
    ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = self.damage * 0.5, damage_type = DAMAGE_TYPE_MAGICAL})
end

function modifier_aghanim_mech_force_debuff:GetEffectName()
    return "particles/aghs_fire_debuff.vpcf"
end

function modifier_aghanim_mech_force_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_aghanim_mech_force_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_aghanim_mech_force_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end

modifier_aghanim_mech_force_slow = class({})

function modifier_aghanim_mech_force_slow:GetTexture() return "aghanim_force" end

function modifier_aghanim_mech_force_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_aghanim_mech_force_slow:GetModifierMoveSpeedBonus_Percentage()
    return -100
end
