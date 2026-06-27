modifier_change_ground_cast = modifier_change_ground_cast or class({})
function modifier_change_ground_cast:IsPurgable() return false end
function modifier_change_ground_cast:IsPurgeException() return false end
function modifier_change_ground_cast:RemoveOnDeath() return true end
function modifier_change_ground_cast:IsHidden() return true end

function modifier_change_ground_cast:OnCreated(data)
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local start_pos = parent:GetAbsOrigin()
    start_pos.z = GetGroundHeight(start_pos, nil)
    local particle = ParticleManager:CreateParticle("amir4an/particles/earthshaker_god/amir4an_earthshaker_god_pre_cast_ult.vpcf", PATTACH_CUSTOMORIGIN, parent)
    ParticleManager:SetParticleControl(particle, 0, start_pos)
    ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControl(particle, 26, Vector(500, 0, 0))
    ParticleManager:SetParticleControl(particle, 27, Vector(255, 179, 64))
    self:AddParticle(particle, false, false, -1, false, false)

    self.z_velocity = 250 / self:GetDuration()
    self:ApplyVerticalMotionController()
end

function modifier_change_ground_cast:UpdateVerticalMotion(me, dt)
    local new_z = me:GetAbsOrigin().z + self.z_velocity * dt
    local new_pos = me:GetAbsOrigin()
    new_pos.z = new_z
    me:SetAbsOrigin(new_pos)
end