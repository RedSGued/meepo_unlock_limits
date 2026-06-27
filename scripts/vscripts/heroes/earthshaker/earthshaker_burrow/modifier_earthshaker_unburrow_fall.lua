modifier_earthshaker_unburrow_fall = modifier_earthshaker_unburrow_fall or class({})
function modifier_earthshaker_unburrow_fall:IsPurgable() return false end
function modifier_earthshaker_unburrow_fall:IsPurgeException() return false end
function modifier_earthshaker_unburrow_fall:RemoveOnDeath() return true end
function modifier_earthshaker_unburrow_fall:IsHidden() return false end

function modifier_earthshaker_unburrow_fall:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    MeepoBossMode:AddedOrdersModifier(self)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_blur.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    self:AddParticle(particle, false, false, -1, false, false)
    
    self.speed = data.speed
    self.acceleration = 2000
    self.going_to = parent:GetAbsOrigin()
    self.timeout = 0.3
    local duration = self.speed / self.acceleration
    self:ApplyVerticalMotionController()
    self:ApplyHorizontalMotionController()
end

function modifier_earthshaker_unburrow_fall:UpdateVerticalMotion(me, dt)
    if self.speed <= 0 and self.timeout >= 0 then
        self.timeout = self.timeout - dt
        self.speed = self.speed - self.acceleration / 10 * dt
    else
        self.speed = self.speed - self.acceleration * dt
    end
    local pos = me:GetAbsOrigin()
    local ground_height = GetGroundHeight(pos, nil)
    if pos.z < ground_height then
        self:Destroy()
    end
    pos.z = pos.z + self.speed * dt
    me:SetAbsOrigin(pos)
end

function modifier_earthshaker_unburrow_fall:OnHorizontalMotionInterrupted()
    self:Destroy()
end

function modifier_earthshaker_unburrow_fall:OnVerticalMotionInterrupted()
    self:Destroy()
end

function modifier_earthshaker_unburrow_fall:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION 
    }
end

function modifier_earthshaker_unburrow_fall:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_earthshaker_unburrow_fall:OnOrder(event)
    if self:GetParent():HasModifier("modifier_earthshaker_burrow") then return end
    local new_pos = event.new_pos
    if event.target then
        new_pos = event.target:GetAbsOrigin()
    end
    local orders = {
        [DOTA_UNIT_ORDER_MOVE_TO_POSITION] = true,
        [DOTA_UNIT_ORDER_ATTACK_MOVE] = true,
        [DOTA_UNIT_ORDER_CAST_POSITION] = true,
        [DOTA_UNIT_ORDER_ATTACK_TARGET] = true,
        [DOTA_UNIT_ORDER_MOVE_TO_TARGET] = true,
        [DOTA_UNIT_ORDER_CAST_TARGET] = true,

    }
    if event.unit == self:GetParent() and orders[event.order_type] then
        self.going_to = new_pos
    end
end

function modifier_earthshaker_unburrow_fall:CheckState()
    return {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
    }
end

function modifier_earthshaker_unburrow_fall:UpdateHorizontalMotion(me, dt)
    local pos = me:GetAbsOrigin()
    local speed = 600 * dt
    if (pos - self.going_to):Length2D() <= 0.3 then return end
    local delta = self.going_to - pos
    delta.z = 0
    local dir = delta:Normalized()
    local distance = delta:Length2D()
    speed = math.min(speed, distance)
    local new_pos = pos + dir * speed

    me:SetAbsOrigin(new_pos)
end

function modifier_earthshaker_unburrow_fall:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end