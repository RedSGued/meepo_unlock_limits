LinkLuaModifier("modifier_generic_knockback_lua_aghanim", "heroes/aghanim/aghanim_blink_cast", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier("modifier_aghanim_blink_attack", "heroes/aghanim/aghanim_blink_cast", LUA_MODIFIER_MOTION_NONE )

aghanim_blink_cast = class({})

function aghanim_blink_cast:Precache( context )
    PrecacheResource( "particle", "particles/creatures/aghanim/aghanim_preimage.vpcf", context )
    PrecacheResource( "particle", "particles/aghanim_point_attack/aghanim_point_attack.vpcf", context )
    PrecacheResource( "particle", "particles/creatures/aghanim/aghanim_stomp_magical.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_elder_titan/elder_titan_echo_stomp_impact_magical.vpcf", context )
    PrecacheResource( "particle", "particles/generic_gameplay/generic_stunned.vpcf", context )
    PrecacheResource( "soundfile", "soundevents/custom_sounds.vsndevts", context )
    PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_elder_titan.vsndevts", context )
end

function aghanim_blink_cast:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function aghanim_blink_cast:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function aghanim_blink_cast:OnSpellStart()
    if not IsServer() then return end
    local origin = self:GetCaster():GetOrigin()
    local range = self:GetSpecialValueFor("distance")
    local point = origin + (self:GetCaster():GetForwardVector() * -1) * range
    self.point = self:GetCaster():GetAbsOrigin()
    local distance_teleport = (point - self:GetCaster():GetAbsOrigin()):Length2D()
    local dist_check = (point - self:GetCaster():GetAbsOrigin()):Length2D()
    local direciton = (point - self:GetCaster():GetAbsOrigin())
    direciton.z = 0
    direciton = direciton:Normalized()
    local knockback = self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_generic_knockback_lua_aghanim",
        {
            direction_x = direciton.x,
            direction_y = direciton.y,
            distance = distance_teleport,
            duration = 0.25,
        }
    )

    self:GetCaster():EmitSound("Birzha.VoidJump")

    local nFXIndex = ParticleManager:CreateParticle( "particles/creatures/aghanim/aghanim_preimage.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleControl( nFXIndex, 0, origin )
    ParticleManager:SetParticleControl( nFXIndex, 1, point )
    ParticleManager:SetParticleFoWProperties( nFXIndex, 0, 2, 64.0 )
    ParticleManager:ReleaseParticleIndex( nFXIndex )

    local callback = function( bInterrupted )
        FindClearSpaceForUnit( self:GetCaster(), self:GetCaster():GetAbsOrigin(), true )
        ProjectileManager:ProjectileDodge(self:GetCaster())
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_blink_attack", {duration = self:GetSpecialValueFor("ability_duration")})
    end

    knockback:SetEndCallback( callback )
end

modifier_generic_knockback_lua_aghanim = class({})

function modifier_generic_knockback_lua_aghanim:IsHidden()
    return true
end

function modifier_generic_knockback_lua_aghanim:IsPurgable()
    return false
end

function modifier_generic_knockback_lua_aghanim:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_generic_knockback_lua_aghanim:OnCreated( kv )
    if IsServer() then
        self.distance = kv.distance or 0
        self.height = kv.height or -1
        self.duration = kv.duration or 0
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

function modifier_generic_knockback_lua_aghanim:OnDestroy( kv )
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

function modifier_generic_knockback_lua_aghanim:SetEndCallback( func ) 
    self.EndCallback = func
end

function modifier_generic_knockback_lua_aghanim:CheckState()
    local state = {
        [MODIFIER_STATE_STUNNED] = self.stun,
    }
    return state
end

function modifier_generic_knockback_lua_aghanim:UpdateHorizontalMotion( me, dt )
    local parent = self:GetParent()
    local target = self.direction*self.distance*(dt/self.duration)
    parent:SetOrigin( parent:GetOrigin() + target )
end

function modifier_generic_knockback_lua_aghanim:OnHorizontalMotionInterrupted()
    if IsServer() then
        self.interrupted = true
        self:Destroy()
    end
end

function modifier_generic_knockback_lua_aghanim:UpdateVerticalMotion( me, dt )
    local time = dt/self.duration
    self.parent:SetOrigin( self.parent:GetOrigin() + Vector( 0, 0, self.vVelocity*dt ) )
    self.vVelocity = self.vVelocity - self.gravity*dt
end

function modifier_generic_knockback_lua_aghanim:OnVerticalMotionInterrupted()
    if IsServer() then
        self.interrupted = true
        self:Destroy()
    end
end

function modifier_generic_knockback_lua_aghanim:GetEffectName()
    if not IsServer() then return end
    if self.stun then
        return "particles/generic_gameplay/generic_stunned.vpcf"
    end
end

function modifier_generic_knockback_lua_aghanim:GetEffectAttachType()
    if not IsServer() then return end
    return PATTACH_OVERHEAD_FOLLOW
end

modifier_aghanim_blink_attack = class({})
function modifier_aghanim_blink_attack:IsPurgable() return false end
function modifier_aghanim_blink_attack:GetTexture() return "blink_attack" end

function modifier_aghanim_blink_attack:OnCreated()
    if not IsServer() then return end
    local aghanim_blink_attack = self:GetCaster():FindAbilityByName("aghanim_blink_attack")
    local particle = ParticleManager:CreateParticle("particles/aghanim_point_attack/aghanim_point_attack.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetAbility().point)
    ParticleManager:SetParticleControl(particle, 1, Vector(aghanim_blink_attack:GetSpecialValueFor("radius"), 0, 0))
    self:AddParticle(particle, false, false, -1, false, false)
    self:GetParent():SwapAbilities("aghanim_blink_cast", "aghanim_blink_attack", false, true)
end

function modifier_aghanim_blink_attack:OnDestroy()
    if not IsServer() then return end
    local aghanim_blink_cast = self:GetCaster():FindAbilityByName("aghanim_blink_cast")
    if aghanim_blink_cast then
        aghanim_blink_cast:EndCooldown()
        aghanim_blink_cast:UseResources(false, false, false, true)
    end
    self:GetParent():SwapAbilities("aghanim_blink_attack", "aghanim_blink_cast", false, true)
end
