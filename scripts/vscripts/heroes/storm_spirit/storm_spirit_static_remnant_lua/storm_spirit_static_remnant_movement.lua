storm_spirit_static_remnant_movement = storm_spirit_static_remnant_movement or class({})

function storm_spirit_static_remnant_movement:IsPurgable() return false end
function storm_spirit_static_remnant_movement:IsPurgeException() return false end
function storm_spirit_static_remnant_movement:RemoveOnDeath() return true end
function storm_spirit_static_remnant_movement:DestroyOnExpire() return true end

function storm_spirit_static_remnant_movement:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local start_pos = parent:GetAbsOrigin()
    self.end_pos = self:GetCaster():GetCursorPosition()
    local distance = (self.end_pos - start_pos):Length2D()
    
    self.particle = data.particle

    self.move_speed = ability:GetSpecialValueFor("static_remnant_travel_speed")
    self.velocity = self.move_speed * (self.end_pos - start_pos):Normalized()
    
    local duration = distance / self.move_speed
    self:SetDuration(duration, true)
    self:StartIntervalThink(1/144)
end

function storm_spirit_static_remnant_movement:OnIntervalThink()
    local parent = self:GetParent()
    local cur_origin = parent:GetAbsOrigin()
    local new_origin = cur_origin + self.velocity * 1/144
    new_origin.z = GetGroundHeight(new_origin, nil)

    self:GetParent():SetAbsOrigin(new_origin)
end

function storm_spirit_static_remnant_movement:OnDestroy()
    if not IsServer() then return end
    if self:GetRemainingTime() > 0 then return end
    self:GetParent():SetAbsOrigin(self.end_pos)
end