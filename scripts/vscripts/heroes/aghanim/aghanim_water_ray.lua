
LinkLuaModifier("modifier_aghanim_water_ray", "heroes/aghanim/aghanim_water_ray", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_water_ray_motion", "heroes/aghanim/aghanim_water_ray", LUA_MODIFIER_MOTION_BOTH)

aghanim_water_ray = class({})

function aghanim_water_ray:Precache(context)
    PrecacheResource("particle", "particles/creatures/aghanim/aghanim_beam_channel.vpcf", context)
    PrecacheResource("particle", "particles/creatures/aghanim/staff_beam_water.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_tidehunter/tidehunter_gush_splash.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_water_ray:OnAbilityPhaseStart()
    if IsServer() then
        self.nChannelFX = ParticleManager:CreateParticle( "particles/creatures/aghanim/aghanim_beam_channel.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
    end
    return true
end

function aghanim_water_ray:OnAbilityPhaseInterrupted()
    if IsServer() then
        if self.nChannelFX then
            ParticleManager:DestroyParticle(self.nChannelFX, true)
        end
    end
end

function aghanim_water_ray:OnSpellStart()
    if not IsServer() then return end

    local point = self:GetCursorPosition()

    local direction = point - self:GetCaster():GetAbsOrigin()

    local distance = direction:Length2D()

    direction = direction:Normalized()

    if distance > (self:GetSpecialValueFor("max_distance")+ self:GetCaster():GetCastRangeBonus()) then
        point = self:GetCaster():GetAbsOrigin() + direction * (self:GetSpecialValueFor("max_distance")+ self:GetCaster():GetCastRangeBonus())
    end

    if distance < self:GetSpecialValueFor("min_distance") then
        point = self:GetCaster():GetAbsOrigin() + direction * self:GetSpecialValueFor("min_distance")
    end

    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_water_ray", {duration = self:GetSpecialValueFor("duration"), x = point.x, y = point.y, z = point.z })
end

modifier_aghanim_water_ray = class({})

function modifier_aghanim_water_ray:GetTexture() return "aghanim_water_ray" end

function modifier_aghanim_water_ray:IsPurgable() return false end

function modifier_aghanim_water_ray:OnCreated(params)
    if not IsServer() then return end
    
    MeepoBossMode:AddedOrdersModifier(self)
    local aghanim_water_ray_stop = self:GetCaster():FindAbilityByName("aghanim_water_ray_stop")
    if aghanim_water_ray_stop then
        aghanim_water_ray_stop:SetLevel(1)
    end

    self:GetParent():SwapAbilities("aghanim_water_ray", "aghanim_water_ray_stop", false, true)

    self.point = Vector(params.x, params.y, params.z)

    self.npc_dummy_unit = CreateUnitByName("npc_dummy_unit", self.point, false, nil, nil, self:GetParent():GetTeamNumber())
    self.npc_dummy_unit:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_aghanim_water_ray_motion", {})
    self.dummy = self.npc_dummy_unit
    self.effect_time = 0
    self.nBeamFXIndex = ParticleManager:CreateParticle( "particles/creatures/aghanim/staff_beam_water.vpcf", PATTACH_CUSTOMORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControlEnt( self.nBeamFXIndex, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_staff_fx", self:GetCaster():GetAbsOrigin(), true )
    ParticleManager:SetParticleControlEnt( self.nBeamFXIndex, 1, self.dummy, PATTACH_ABSORIGIN_FOLLOW, nil, self.dummy:GetOrigin(), true )
    ParticleManager:SetParticleControlEnt( self.nBeamFXIndex, 2, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, nil, self.dummy:GetOrigin(), true )
    ParticleManager:SetParticleControlEnt( self.nBeamFXIndex, 9, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true )

    EmitSoundOn( "Birzha.RayAgh", self:GetCaster() )

    self:StartIntervalThink(FrameTime())
end

function modifier_aghanim_water_ray:OnIntervalThink()
    if not IsServer() then return end

    if self.dummy and self.dummy:IsNull() then return end

    if self:GetParent():IsStunned() or self:GetParent():IsSilenced() then
        self:Destroy()
        return
    end

    local heal = self:GetAbility():GetSpecialValueFor("heal")
    local base_heal = self:GetAbility():GetSpecialValueFor("base_heal")

    local direction = self.point - self.dummy:GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()

    local new_point = self.dummy:GetAbsOrigin() + direction * (550 * FrameTime())
    local dir_min_c = self:GetCaster():GetAbsOrigin() - new_point
    local distance = dir_min_c:Length2D()
    dir_min_c.z = 0
    local direction_min = dir_min_c:Normalized()

    if distance < self:GetAbility():GetSpecialValueFor("min_distance") - 50 then
        local dir = new_point - self:GetCaster():GetAbsOrigin()
        local len = dir:Length2D()
        dir.z = 0
        dir = dir:Normalized()
        new_point = new_point + dir * (self:GetAbility():GetSpecialValueFor("min_distance") - 150)
    end

    new_point = GetGroundPosition(new_point, nil)

    AddFOWViewer(self:GetCaster():GetTeamNumber(), self.dummy:GetAbsOrigin(), 100, FrameTime(), false)
    self.dummy.origin = new_point

    if self.effect_time <= 0.4 then
        self.effect_time = self.effect_time + FrameTime()
    end

    local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), new_point, nil, 100, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )

    for _,enemy in pairs( enemies ) do
        
        if self.effect_time >= 0.4 then
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_tidehunter/tidehunter_gush_splash.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy)
            ParticleManager:SetParticleControl(particle, 0, enemy:GetAbsOrigin())
            ParticleManager:SetParticleControl(particle, 3, enemy:GetAbsOrigin())
            ParticleManager:ReleaseParticleIndex(particle)
            self.effect_time = 0
        end
        local healing = (self:GetCaster():GetMaxMana() / 100 * heal) + base_heal
        enemy:Heal(healing * FrameTime(), self:GetAbility())
    end

    local direction2 = self.dummy:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()
    direction2.z = 0
    direction2 = direction2:Normalized()

    self:GetCaster():SetForwardVector(direction2)
end

function modifier_aghanim_water_ray:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SwapAbilities("aghanim_water_ray_stop", "aghanim_water_ray", false, true)
    self:GetCaster():RemoveGesture(ACT_DOTA_CHANNEL_ABILITY_3)
    if self.dummy and not self.dummy:IsNull() then
        self.dummy:RemoveModifierByName("modifier_mum_meat_hook_hook_thinker")
    end
    if self:GetAbility().nChannelFX then
        ParticleManager:DestroyParticle(self:GetAbility().nChannelFX, false)
    end
    if self.nBeamFXIndex then
        ParticleManager:DestroyParticle(self.nBeamFXIndex, false)
    end
    StopSoundOn( "Birzha.RayAgh", self:GetCaster() )
end

function modifier_aghanim_water_ray:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_DISABLE_TURNING,
    }
end

function modifier_aghanim_water_ray:CheckState()
    local state = 
    {
        [ MODIFIER_STATE_DISARMED ] = true,
        [ MODIFIER_STATE_ROOTED ] = true,
    }
    return state
end

function modifier_aghanim_water_ray:GetOverrideAnimation()
    return ACT_DOTA_CHANNEL_ABILITY_3
end

function modifier_aghanim_water_ray:GetModifierDisableTurning()
    return 1
end

function modifier_aghanim_water_ray:OnOrder( params )
    if not IsServer() then return end

    if params.unit == self:GetParent() then
        local validMoveOrders =
        {
            [DOTA_UNIT_ORDER_ATTACK_TARGET] = true,
            [DOTA_UNIT_ORDER_MOVE_TO_TARGET] = true,
            [DOTA_UNIT_ORDER_MOVE_TO_POSITION] = true,
            [DOTA_UNIT_ORDER_ATTACK_MOVE] = true,
            [DOTA_UNIT_ORDER_PICKUP_ITEM] = true,
            [DOTA_UNIT_ORDER_PICKUP_RUNE] = true,
        }

        local stop_orders =
        {
            [DOTA_UNIT_ORDER_STOP] = true,
            [DOTA_UNIT_ORDER_HOLD_POSITION] = true,
            [DOTA_UNIT_ORDER_CONTINUE] = true,
            [DOTA_UNIT_ORDER_CAST_POSITION] = true,
            [DOTA_UNIT_ORDER_CAST_TARGET] = true,
            [DOTA_UNIT_ORDER_CAST_NO_TARGET] = true,
            [DOTA_UNIT_ORDER_HOLD_POSITION] = true,
        }

        if stop_orders[params.order_type] then
            self:Destroy()
            self:GetParent():Stop()
            return
        end

        if validMoveOrders[params.order_type] then
            local vTargetPos = params.new_pos
            if params.target ~= nil and params.target:IsNull() == false then
                vTargetPos = params.target:GetAbsOrigin()
            end

            local direction = vTargetPos - self:GetCaster():GetAbsOrigin()

            local distance = direction:Length2D()

            direction = direction:Normalized()

            if distance > (self:GetAbility():GetSpecialValueFor("max_distance")+ self:GetCaster():GetCastRangeBonus()) then
                vTargetPos = self:GetCaster():GetAbsOrigin() + direction * (self:GetAbility():GetSpecialValueFor("max_distance")+ self:GetCaster():GetCastRangeBonus())
            end

            if distance < self:GetAbility():GetSpecialValueFor("min_distance") then
                vTargetPos = self:GetCaster():GetAbsOrigin() + direction * self:GetAbility():GetSpecialValueFor("min_distance")
            end

            self.point = vTargetPos
        end
    end
end

modifier_aghanim_water_ray_motion = class({})
function modifier_aghanim_water_ray_motion:IsHidden() return true end
function modifier_aghanim_water_ray_motion:IsPurgable() return false end
function modifier_aghanim_water_ray_motion:IsPurgeException() return false end
function modifier_aghanim_water_ray_motion:CheckState()
    return 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_aghanim_water_ray_motion:OnCreated(params)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self:ApplyHorizontalMotionController()
    self:ApplyVerticalMotionController()
    self:StartIntervalThink(0.1)
end

function modifier_aghanim_water_ray_motion:OnIntervalThink()
    self:ApplyHorizontalMotionController()
    self:ApplyVerticalMotionController()
end

function modifier_aghanim_water_ray_motion:UpdateHorizontalMotion( me, dt )
    if not self:GetParent().origin then return end
    self:GetParent():SetAbsOrigin(self:GetParent().origin)
end

function modifier_aghanim_water_ray_motion:UpdateVerticalMotion( me, dt )
    local origin = self:GetParent():GetAbsOrigin()
    origin.z = GetGroundHeight(origin, me)
    self:GetParent():SetAbsOrigin(origin)
end

aghanim_water_ray_stop = class({})

function aghanim_water_ray_stop:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():RemoveModifierByName("modifier_aghanim_water_ray")
end
