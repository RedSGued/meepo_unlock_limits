modifier_earthshaker_fissure_movement = modifier_earthshaker_fissure_movement or class({})

function modifier_earthshaker_fissure_movement:IsPurgable() return false end
function modifier_earthshaker_fissure_movement:IsPurgeException() return false end
function modifier_earthshaker_fissure_movement:RemoveOnDeath() return true end
function modifier_earthshaker_fissure_movement:IsHidden() return false end

function modifier_earthshaker_fissure_movement:SetDirection(new_pos)
    local parent_pos = self:GetParent():GetAbsOrigin()
    if parent_pos == new_pos then return end
    new_pos.z = 0
    parent_pos.z = 0
    local tmp = self.turn_to
    self.turn_to = (new_pos - parent_pos):Normalized()
end

function modifier_earthshaker_fissure_movement:OnOrderCustom(data)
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

function modifier_earthshaker_fissure_movement:OnCreated(data)
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
    local parent = self:GetParent()
    local abi = self:GetAbility()

    --Cache
    self.hull_radius = 24
    self.distance_cooldown = 0
    self.sound_cooldown = 0
    self.enemies_check = {}
    self.burrow_modifier = parent:FindModifierByName("modifier_earthshaker_burrow")
    self.fissure_abi = parent:FindAbilityByName("earthshaker_fissure_custom")
    if not self.fissure_abi then
        self.fissure_abi = self:GetAbility()
    end
    
    --AbilityValues
    self.fissure_radius = abi:GetSpecialValueFor("fissure_radius")
    self.stun_duration = abi:GetSpecialValueFor("stun_duration")
    self.fissure_damage = abi:GetSpecialValueFor("fissure_damage")
    self.fissure_duration = abi:GetSpecialValueFor("fissure_duration")
    
    --Particle
    self.fissure_particle = ParticleManager:CreateParticle("particles/earthshaker/fissure_movement.vpcf", PATTACH_WORLDORIGIN, parent)
    ParticleManager:SetParticleControl(self.fissure_particle, 0, parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(self.fissure_particle, 1, Vector(self.fissure_duration + self:GetDuration(), 0, 0))
    ParticleManager:SetParticleAlwaysSimulate(self.fissure_particle)
    ParticleManager:SetParticleShouldCheckFoW(self.fissure_particle, false)

    self.prev_pos = parent:GetAbsOrigin()
    
    self:StartIntervalThink(FrameTime())
    -- self:ApplyHorizontalMotionController()
end

function modifier_earthshaker_fissure_movement:OnIntervalThink()
    local parent = self:GetParent()
    local new_pos = parent:GetAbsOrigin()
    ParticleManager:SetParticleControl(self.fissure_particle, 0, new_pos)
        
    -- if self.burrow_modifier then
    --     local duration = self.burrow_modifier:GetRemainingTime()
    --     if duration < self:GetRemainingTime() then
    --         self.burrow_modifier:SetDuration(self:GetRemainingTime(), true)
    --     end
    -- end

    local distance = (self.prev_pos - new_pos):Length2D()
    self.distance_cooldown = self.distance_cooldown - distance

    if self.distance_cooldown <= 0 then
        local thinker = CreateModifierThinker(parent, self.fissure_abi, "modifier_fissure_block", {duration = self.fissure_duration + self:GetRemainingTime()}, new_pos, parent:GetTeam(), true)
        local enemies = FindUnitsInLine(parent:GetTeam(), self.prev_pos, new_pos, nil, self.fissure_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0)
        for _, enemy in pairs(enemies) do
            if not self.enemies_check[enemy] then
                enemy:AddNewModifier(parent, self, "modifier_stunned", {duration=self.stun_duration * (1 - enemy:GetStatusResistance())})
                ApplyDamage({
                    victim = enemy,
                    attacker = parent,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = self:GetAbility(),
                    damage = self.fissure_damage,
                })
                self.enemies_check[enemy] = true
            end
        end
        ResolveNPCPositions(new_pos, self.fissure_radius)
        self.distance_cooldown = self.hull_radius
    end

    if self.sound_cooldown <= 0 then
        parent:EmitSoundParams("Hero_EarthShaker.Footsteps", 1, 8, 0)
        self.sound_cooldown = self.hull_radius * 1.5
    end
    
    GridNav:DestroyTreesAroundPoint(new_pos, parent:GetHullRadius(), true)
    self.prev_pos = new_pos
end

function modifier_earthshaker_fissure_movement:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    local abi = self:GetAbility()
    local pos = parent:GetAbsOrigin()
    local particle = self.fissure_particle
    pos.z = GetGroundHeight(pos, nil)
    ParticleManager:SetParticleControl(particle, 0, pos)
end





-- function modifier_earthshaker_fissure_movement:UpdateHorizontalMotion(me, dt)
--     local parent = self:GetParent()
    
--     if self.burrow_modifier then
--         local duration = self.burrow_modifier:GetRemainingTime()
--         if duration < self:GetRemainingTime() then
--             self.burrow_modifier:SetDuration(self:GetRemainingTime(), true)
--         end
--     end

--     local max_angle = dt * self.angle_speed
--     local forward = parent:GetForwardVector()
--     local angle_diff = VectorAngles(self.turn_to).y - VectorAngles(forward).y
--     local sign = (angle_diff < 0) and -1 or 1
--     local angle_diff = math.abs(angle_diff)
--     if angle_diff > 180 then
--         angle_diff = 360 - angle_diff
--         sign = sign*-1
--     end
--     local angle_diff = math.min(max_angle, angle_diff) * sign
--     local new_forward = RotatePosition(Vector(0, 0, 0), QAngle(0, angle_diff, 0), forward)
--     local distance = self.velocity * dt
    
--     local prev_pos = parent:GetAbsOrigin()
--     local new_pos = prev_pos + new_forward * distance
--     new_pos.z = GetGroundHeight(new_pos, nil)

--     ParticleManager:SetParticleControl(self.particle, 0, new_pos + new_forward * 75)

--     self.distance_cooldown = self.distance_cooldown - distance
--     self.sound_cooldown = self.sound_cooldown - distance
--     if self.distance_cooldown <= 0 then
--         local thinker = CreateModifierThinker(parent, self.fissure_abi, "modifier_fissure_block", {duration = self.fissure_duration + self:GetRemainingTime()}, new_pos, parent:GetTeam(), true)
--         local enemies = FindUnitsInLine(parent:GetTeam(), prev_pos, new_pos, nil, self.fissure_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0)
--         for _, enemy in pairs(enemies) do
--             if not self.enemies_check[enemy] then
--                 enemy:AddNewModifier(parent, self, "modifier_stunned", {duration=self.stun_duration * (1 - enemy:GetStatusResistance())})
--                 ApplyDamage({
--                     victim = enemy,
--                     attacker = parent,
--                     damage_type = DAMAGE_TYPE_MAGICAL,
--                     ability = self:GetAbility(),
--                     damage = self.fissure_damage,
--                 })
--                 self.enemies_check[enemy] = true
--             end
--         end
--         ResolveNPCPositions(new_pos, self.fissure_radius)
--         self.distance_cooldown = self.hull_radius
--     end

--     if self.sound_cooldown <= 0 then
--         parent:EmitSoundParams("Hero_EarthShaker.Footsteps", 1, 8, 0)
--         self.sound_cooldown = self.hull_radius * 1.5
--     end
    
--     GridNav:DestroyTreesAroundPoint(new_pos, parent:GetHullRadius(), true)
--     parent:SetAbsOrigin(new_pos)
--     ParticleManager:SetParticleControl(self.fissure_particle, 0, new_pos)

--     local angles = VectorAngles(new_forward)
--     parent:SetAbsAngles(angles.x, angles.y, angles.z)
-- end

-- function modifier_earthshaker_fissure_movement:OnHorizontalMotionInterrupted()
--     self:Destroy()
-- end