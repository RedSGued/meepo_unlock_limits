LinkLuaModifier("modifier_treant_tower_custom_logic_moving", "heroes/treant/modifier_treant_tower_custom_logic", LUA_MODIFIER_MOTION_NONE)

modifier_treant_tower_custom_logic = class({})
function modifier_treant_tower_custom_logic:IsHidden() return true end
function modifier_treant_tower_custom_logic:IsPurgable() return false end
function modifier_treant_tower_custom_logic:IsPurgeException() return false end

function modifier_treant_tower_custom_logic:OnCreated(params)
    if not IsServer() then return end
    self.original_tower = EntIndexToHScript(params.original_tower)
    self.radius = params.radius
    self.limit = self:GetParent():GetBaseMoveSpeed()
    self.buffer = 50
	self.buffer_radius = self.radius - self.buffer
    self.destroy_vision = 0
    --------------- AI ------------------------

	self.current_target = nil
    self.time_back_to_spawn = 0
    self:GetParent():AddNewModifier(self:GetParent(), nil, "modifier_treant_tower_custom_logic_moving", {duration = 0.25})

    self:StartIntervalThink(FrameTime())
end

function modifier_treant_tower_custom_logic:DeclareFunctions()
	return
    {
		MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_EVENT_ON_DEATH,
	}
end

function modifier_treant_tower_custom_logic:GetModifierMoveSpeed_Limit()
	if not IsServer() then return end
    if GameRules:GetDOTATime(false, false) / 60 < 7 * 60 then return self.limit end
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetOrigin(), nil, 500, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
    if #units > 0 then
        return 100
    end
	return self.limit
end

function modifier_treant_tower_custom_logic:CustomOnDeath(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if self.original_thinker and not self.original_thinker:IsNull() then
        self.original_thinker:Destroy()
    end
    local backdoor = self.original_tower:FindAbilityByName("backdoor_protection")
    if not backdoor then
        backdoor = self.original_tower:FindAbilityByName("backdoor_protection_in_base")
    end
    if backdoor then backdoor:SetActivated(false) end
    self.original_tower:RemoveModifierByName("modifier_backdoor_protection")
    self.original_tower:RemoveModifierByName("modifier_backdoor_protection_active")
    self.original_tower:RemoveModifierByName("modifier_backdoor_protection_in_base")
    local modifier_treant_tower_disabled = self.original_tower:FindModifierByName("modifier_treant_tower_disabled")
    if modifier_treant_tower_disabled then
        modifier_treant_tower_disabled:Destroy()
    end
    ApplyDamage({victim = self.original_tower, attacker = params.attacker, damage = self.original_tower:GetMaxHealth() * 2, damage_type = DAMAGE_TYPE_PURE})
end

function modifier_treant_tower_custom_logic:OnDestroy()
    if not IsServer() then return end
    local modifier_treant_tower_disabled = self.original_tower:FindModifierByName("modifier_treant_tower_disabled")
    if modifier_treant_tower_disabled then
        modifier_treant_tower_disabled:Destroy()
    end
end

function modifier_treant_tower_custom_logic:OnIntervalThink()
	if self.original_tower == nil then return end
    if self.original_tower:IsNull() then return end
    if self.original_tower:IsAlive() then
        cur_hp = self:GetParent():GetHealth()
        if cur_hp > 0 then
            self.original_tower:SetHealth(cur_hp)
        end
    end
    if self:GetParent():IsMoving() then
        self:GetParent():AddNewModifier(self:GetParent(), nil, "modifier_treant_tower_custom_logic_moving", {})
        self.destroy_vision = 0
    else
        self.destroy_vision = self.destroy_vision + FrameTime()
        if self.destroy_vision >= 0.3 then
            self:GetParent():RemoveModifierByName("modifier_treant_tower_custom_logic_moving")
            self.destroy_vision = 0
        end
    end
    self:BuffLogic()
    self:DistanceLogic()
    -- self:MovementLogicAuto()
end

function modifier_treant_tower_custom_logic:BuffLogic()
    if self.original_tower:HasModifier("modifier_invulnerable") then
        self:GetParent():AddNewModifier(self:GetParent(), nil, "modifier_invulnerable", {})
    else
        self:GetParent():RemoveModifierByName("modifier_invulnerable")
    end
    if self.original_tower:HasModifier("modifier_fountain_glyph") and not self:GetParent():HasModifier("modifier_fountain_glyph") then
        local modifier_fountain_glyph = self.original_tower:FindModifierByName("modifier_fountain_glyph")
        if modifier_fountain_glyph then
            self:GetParent():AddNewModifier(self:GetParent(), nil, "modifier_fountain_glyph", {duration = modifier_fountain_glyph:GetRemainingTime()})
        end
    end
end

function modifier_treant_tower_custom_logic:DistanceLogic()
	local vectorToPair = self.original_tower:GetOrigin() - self:GetParent():GetOrigin()
	local facingAngle = self:GetParent():GetAnglesAsVector().y
	local angleToPair = VectorToAngles(vectorToPair).y
	local angleDifference = math.abs(AngleDiff( angleToPair, facingAngle ))
    local find_direction = vectorToPair:Normalized()
	local distanceToPair = vectorToPair:Length2D()
    if self:GetParent():HasModifier("modifier_treant_tower_free_movement") then
        self.limit = self:GetParent():GetBaseMoveSpeed()
        if self.particle_binding then
            ParticleManager:DestroyParticle(self.particle_binding, false)
            self.particle_binding = nil
        end
        return
    else
        if not self.particle_binding then
            local particle = ParticleManager:CreateParticle("particles/treant_protector_boss/tower_binding/tower_binding.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
            ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
            ParticleManager:SetParticleControl(particle, 1, self.original_tower:GetAbsOrigin())
            self:AddParticle(particle, false, false, -1, false, false)
            self.particle_binding = particle
        end
        if distanceToPair > self.radius then
            local new_position = self:GetParent():GetAbsOrigin() + find_direction * (650 * FrameTime())
            GridNav:DestroyTreesAroundPoint(self:GetParent():GetAbsOrigin(), 200, true)
            self:GetParent():SetAbsOrigin(GetGroundPosition(new_position, nil))
            self.movement_clear = true
        elseif self.movement_clear then
            FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
            self.movement_clear = nil
        end
    end
	if distanceToPair < self.buffer_radius then
		self.limit = self:GetParent():GetBaseMoveSpeed()
	elseif distanceToPair < 700 then
		if angleDifference > 90 then
			local interpolate = math.min( (distanceToPair-self.buffer_radius)/self.buffer, 1 )
			self.limit = (1-interpolate) * self:GetParent():GetBaseMoveSpeed()
			if self.limit < 1 then
				self.limit = 0.01
			end
		else
			self.limit = self:GetParent():GetBaseMoveSpeed()
		end
		self:GetParent():InterruptMotionControllers( true )
	else
		self.limit = self:GetParent():GetBaseMoveSpeed()
	end
end

function modifier_treant_tower_custom_logic:CheckState()
    return
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_treant_tower_custom_logic:MovementLogicAuto()
    if self.is_control_id ~= nil then return end
    local current_target = nil

    local spawn_point = self.original_tower:GetAbsOrigin()

    -- Поиск цели в радиусе
    if self.current_target and not self.current_target:IsNull() and self.current_target:IsAlive() then
        current_target = self.current_target
        local length = (spawn_point - self.current_target:GetAbsOrigin()):Length2D()
        if length >= self.radius then
            current_target = nil
        end
    else
        local find_targets = FindUnitsInRadius(self:GetParent():GetTeamNumber(), spawn_point, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, FIND_CLOSEST, false)
        for _, find_target in pairs(find_targets) do
            if find_target and not find_target:IsNull() and find_target:IsAlive() then
                current_target = find_target
                self.current_target = find_target
                break
            end
        end
    end

    -- Атакуем цель
    if current_target ~= nil then
        self.time_back_to_spawn = 0
        self.afk_stay = nil
        self:GetParent():MoveToTargetToAttack(current_target)
    else
        self.time_back_to_spawn = self.time_back_to_spawn + FrameTime()
        if self.time_back_to_spawn >= 3 and not self.afk_stay then
            self:GetParent():MoveToPosition(spawn_point)
            self.afk_stay = true
            self.time_back_to_spawn = 0
        end
    end
end

modifier_treant_tower_custom_logic_moving = class({})
function modifier_treant_tower_custom_logic_moving:IsHidden() return true end
function modifier_treant_tower_custom_logic_moving:IsPurgable() return false end
function modifier_treant_tower_custom_logic_moving:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_PROVIDES_FOW_POSITION
    }
end

function modifier_treant_tower_custom_logic_moving:GetModifierProvidesFOWVision()
    return 1
end