modifier_earthshaker_burrow = modifier_earthshaker_burrow or class({})
function modifier_earthshaker_burrow:IsPurgable() return false end
function modifier_earthshaker_burrow:IsPurgeException() return false end
function modifier_earthshaker_burrow:RemoveOnDeath() return true end
function modifier_earthshaker_burrow:IsHidden() return false end
function modifier_earthshaker_burrow:GetPriority() return MODIFIER_PRIORITY_ULTRA end

function modifier_earthshaker_burrow:OnCreated(data)
    self.damage_reduction = self:GetAbility():GetSpecialValueFor("damage_reduction")
    if not IsServer() then return end
    local parent = self:GetParent()
    MeepoBossMode:AddedOrdersModifier(self)
    parent:SwapAbilities("earthshaker_burrow", "earthshaker_unburrow", false, true)
    parent:SwapAbilities("earthshaker_fissure_custom", "earthshaker_fissure_movement", false, true)
    local abi = parent:FindAbilityByName("earthshaker_unburrow")

    self.particle = ParticleManager:CreateParticle("particles/earthshaker/fissure_movement/fissure_earthshaker_main.vpcf", PATTACH_WORLDORIGIN, parent)
    ParticleManager:SetParticleControl(self.particle, 0, parent:GetAbsOrigin() + parent:GetForwardVector() * 35)
    self:AddParticle(self.particle, false, false, -1, false, false)

    if abi then
        abi:StartCooldown(1)
    end

    --Motion Constants
    self.velocity = self:GetAbility():GetSpecialValueFor("movespeed_min")
    self.max_velocity = self:GetAbility():GetSpecialValueFor("movespeed_max")
    self.vel_increase = (self.max_velocity - self.velocity) / 3
    self.turn_to = parent:GetForwardVector()
    self.angle_speed = 270
    self:SetStackCount(1)

    self:ApplyHorizontalMotionController()
end

function modifier_earthshaker_burrow:UpdateHorizontalMotion(me, dt)
    local parent = self:GetParent()

    if self:GetStackCount() == 0 then 
        return 
    end

    if self.velocity < self.max_velocity then
        self.velocity = self.velocity + self.vel_increase * dt
    end
    local max_angle = dt * self.angle_speed
    local forward = parent:GetForwardVector()
    local angle_diff = VectorAngles(self.turn_to).y - VectorAngles(forward).y
    local sign = (angle_diff < 0) and -1 or 1
    local angle_diff = math.abs(angle_diff)
    if angle_diff > 180 then
        angle_diff = 360 - angle_diff
        sign = sign*-1
    end
    local angle_diff = math.min(max_angle, angle_diff) * sign
    local new_forward = RotatePosition(Vector(0, 0, 0), QAngle(0, angle_diff, 0), forward)
    local distance = self.velocity * dt
    
    local prev_pos = parent:GetAbsOrigin()
    local new_pos = prev_pos + new_forward * distance
    new_pos.z = GetGroundHeight(new_pos, nil)

    ParticleManager:SetParticleControl(self.particle, 0, new_pos + new_forward * 35)
    
    GridNav:DestroyTreesAroundPoint(new_pos, parent:GetHullRadius(), true)
    parent:SetAbsOrigin(new_pos)

    local angles = VectorAngles(new_forward)
    parent:SetAbsAngles(angles.x, angles.y, angles.z)
end

function modifier_earthshaker_burrow:OnHorizontalMotionInterrupted()
    self:Destroy()
end

function modifier_earthshaker_burrow:SetDirection(new_pos)
    local parent_pos = self:GetParent():GetAbsOrigin()
    if parent_pos == new_pos then return end
    new_pos.z = 0
    parent_pos.z = 0
    local tmp = self.turn_to
    self.turn_to = (new_pos - parent_pos):Normalized()
end

function modifier_earthshaker_burrow:OnOrderCustom(data)
    if data.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or data.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION or data.order_type == DOTA_UNIT_ORDER_ATTACK_MOVE then
		self:SetDirection(data.new_pos)
        return false
	elseif data.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or data.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET then
		self:SetDirection(data.target:GetOrigin())
        return false
    elseif data.order_type == DOTA_UNIT_ORDER_CAST_POSITION then
		self:SetDirection(data.new_pos)
    elseif data.order_type == DOTA_UNIT_ORDER_CAST_TARGET or data.order_type == DOTA_UNIT_ORDER_CAST_TARGET_TREE then
		self:SetDirection(data.target:GetOrigin())
    end	
    return true
end

function modifier_earthshaker_burrow:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        -- MODIFIER_PROPERTY_OVERRIDE_ANIMATION_RATE 
    }
end

function modifier_earthshaker_burrow:GetModifierModelScale()
    return 25
end

function modifier_earthshaker_burrow:GetOverrideAnimation()
    if self:GetStackCount() == 1 then
        return ACT_DOTA_RUN
    else
        return ACT_DOTA_IDLE
    end
end

function modifier_earthshaker_burrow:GetOverrideAnimationRate()
    return 24
end

function modifier_earthshaker_burrow:GetModifierDisableTurning()
    return 1
end

function modifier_earthshaker_burrow:GetModifierMoveSpeed_Absolute()
    return self:GetAbility():GetSpecialValueFor("movespeed")
end

function modifier_earthshaker_burrow:GetModifierModelChange()
    return "models/shaker_stones/magma_ball.vmdl"
end

function modifier_earthshaker_burrow:CheckState()
    return{
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        -- [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true
    }
end

function modifier_earthshaker_burrow:IsAura()
    return true
end

function modifier_earthshaker_burrow:IsAuraActiveOnDeath()
    return false
end

function modifier_earthshaker_burrow:GetAuraDuration()
    return FrameTime()
end

function modifier_earthshaker_burrow:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("lava_radius")
end

function modifier_earthshaker_burrow:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_earthshaker_burrow:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_earthshaker_burrow:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HEROES_AND_CREEPS
end

function modifier_earthshaker_burrow:GetModifierAura()
    return "modifier_earthshaker_burrow_passive_dmg"
end

function modifier_earthshaker_burrow:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:SwapAbilities("earthshaker_burrow", "earthshaker_unburrow", true, false)
    parent:SwapAbilities("earthshaker_fissure_custom", "earthshaker_fissure_movement", true, false)
    local abi = parent:FindAbilityByName("earthshaker_burrow")
    if abi then
        abi:UseResources(false, false, false, true)
    end
    local mod = parent:RemoveModifierByName("modifier_earthshaker_fissure_movement")
end