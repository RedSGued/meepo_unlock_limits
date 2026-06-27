modifier_change_ground_jump = modifier_change_ground_jump or class({})
function modifier_change_ground_jump:IsPurgable() return false end
function modifier_change_ground_jump:IsPurgeException() return false end
function modifier_change_ground_jump:RemoveOnDeath() return true end
function modifier_change_ground_jump:IsHidden() return true end

function modifier_change_ground_jump:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:StartGestureWithPlaybackRate(ACT_DOTA_CAST_EMP, 1)
    local abi = self:GetAbility()

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_blur.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    self:AddParticle(particle, false, false, -1, false, false)

    local end_pos = abi:GetCursorPosition()
    local start_pos = parent:GetAbsOrigin()
    start_pos.z = GetGroundHeight(start_pos, nil) + 250

    self.velocity_z = (end_pos.z - start_pos.z) / self:GetDuration()

    end_pos.z = 0
    start_pos.z = 0

    self.velocity = (end_pos - start_pos):Normalized() * (end_pos -start_pos):Length2D() / self:GetDuration()

    self:ApplyHorizontalMotionController()
    self:ApplyVerticalMotionController()
end

function modifier_change_ground_jump:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
    }
end

function modifier_change_ground_jump:UpdateHorizontalMotion(me, dt)
    local new_pos = me:GetAbsOrigin() + self.velocity * dt
    me:SetAbsOrigin(new_pos)
end

function modifier_change_ground_jump:UpdateVerticalMotion(me, dt)
    local pos = me:GetAbsOrigin()
    local new_z = pos.z + self.velocity_z * dt
    pos.z = new_z
    me:SetAbsOrigin(pos)
end


function modifier_change_ground_jump:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), false)
    self:GetAbility():OnGroundHit()
end