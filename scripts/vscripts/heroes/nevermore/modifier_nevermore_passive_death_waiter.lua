modifier_nevermore_passive_death_waiter = modifier_nevermore_passive_death_waiter or class({})
function modifier_nevermore_passive_death_waiter:IsPurgable() return false end
function modifier_nevermore_passive_death_waiter:IsPurgeException() return false end
function modifier_nevermore_passive_death_waiter:RemoveOnDeath() return true end
function modifier_nevermore_passive_death_waiter:IsHidden() return true end

function modifier_nevermore_passive_death_waiter:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MIN_HEALTH,
        MODIFIER_EVENT_ON_TAKEDAMAGE 
    }
end

function modifier_nevermore_passive_death_waiter:GetMinHealth()
	if self:GetAbility():bIsUpgraded() and self:GetParent():IsAlive() and not self:GetParent():HasModifier("modifier_nevermore_passive_death_waiter_cooldown") and not self:GetParent():PassivesDisabled() then
		return 1
	end
	return 0
end

function modifier_nevermore_passive_death_waiter:OnTakeDamage(event)
    local parent = self:GetParent()
    if parent:PassivesDisabled() then return end
	if event.unit == parent and self:GetAbility():bIsUpgraded() and not self:GetParent():HasModifier("modifier_nevermore_passive_death_waiter_cooldown") then
		local ability = self:GetAbility()
        local health_pct = 5
        local health = parent:GetHealth()
        local max_health = parent:GetMaxHealth()
        local pct = health / max_health * 100
        if not parent:HasModifier("modifier_nevermore_passive_death_waiter_cooldown") and pct <= health_pct then
            parent:AddNewModifier(parent, ability, "modifier_nevermore_passive_death_waiter_active", {duration = 3})
            parent:AddNewModifier(parent, ability, "modifier_nevermore_passive_death_waiter_cooldown", {duration = 60})
		end
	end
end

modifier_nevermore_passive_death_waiter_cooldown = class({})
function modifier_nevermore_passive_death_waiter_cooldown:IsHidden() return false end
function modifier_nevermore_passive_death_waiter_cooldown:IsDebuff() return true end
function modifier_nevermore_passive_death_waiter_cooldown:IsPurgable() return false end
function modifier_nevermore_passive_death_waiter_cooldown:IsPurgeException() return false end
function modifier_nevermore_passive_death_waiter_cooldown:IsStunDebuff() return false end
function modifier_nevermore_passive_death_waiter_cooldown:RemoveOnDeath() return false end
function modifier_nevermore_passive_death_waiter_cooldown:DestroyOnExpire() return true end

modifier_nevermore_passive_death_waiter_active = modifier_nevermore_passive_death_waiter_active or class({})
function modifier_nevermore_passive_death_waiter_active:IsPurgable() return false end
function modifier_nevermore_passive_death_waiter_active:IsPurgeException() return false end
function modifier_nevermore_passive_death_waiter_active:RemoveOnDeath() return true end
function modifier_nevermore_passive_death_waiter_active:IsHidden() return false end

function modifier_nevermore_passive_death_waiter_active:OnCreated(data)
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
    local parent = self:GetParent()
    parent:AddNoDraw()
    self:GetParent():Purge(false, true, false, true, true)
    self.thinker = CreateModifierThinker(parent, self:GetAbility(), "modifier_invulnerable", {duration=self:GetDuration()}, parent:GetAbsOrigin(), parent:GetTeamNumber(), false)
    self.thinker:FollowEntity(parent, false)
    self.nevermore_requiem_lua = parent:FindAbilityByName("nevermore_requiem_lua")
    self.timer = 1
    self.radius = self.nevermore_requiem_lua:GetSpecialValueFor("requiem_line_width_start")

    self.speed = self.nevermore_requiem_lua:GetSpecialValueFor("requiem_line_speed")

    self.direction = parent:GetForwardVector()
    self.next_direction = self.direction
    self.turn_speed = math.pi-- от 0 до 2pi rad/sec
    self.interval = 1/144
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/sf_necromastery_attack.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.thinker)
    ParticleManager:SetParticleControlEnt(particle, 1, self.thinker, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(), false)
    ParticleManager:SetParticleControl(particle, 2, Vector(self.speed * 0.95, 0, 0))
    ParticleManager:SetParticleControl(particle, 5, Vector(self.radius, 0, 0))
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(self.interval)
    parent:Stop()
end

function modifier_nevermore_passive_death_waiter_active:OnIntervalThink()
    self.timer = self.timer - self.interval
    local parent = self:GetParent()
    parent:Stop()
    -- New direction
    
    local angle = self:GetAngleDelta(self.direction, self.next_direction)
    self.direction = self:RotateVector(self.direction, angle)
    -- New posiiton
    local delta = self.direction * self.speed * self.interval
    local new_pos = parent:GetAbsOrigin() + delta
    new_pos.z = GetGroundHeight(new_pos, nil)
    parent:SetAbsOrigin(new_pos)
    if self.timer > 0 then return end

    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), new_pos, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 1, false)
    if #enemies > 0 then
        local enemy = enemies[1]
        self.nevermore_requiem_lua:OnProjectileHit_ExtraData(enemy, enemy:GetAbsOrigin(), {})
        self:Destroy()
    end
end

function modifier_nevermore_passive_death_waiter_active:SetDirection(new_pos)
    local parent_pos = self:GetParent():GetOrigin()
    if new_pos == parent_pos then return end
    local new_direction = (new_pos - parent_pos):Normalized()
    self.next_direction = new_direction
end

function modifier_nevermore_passive_death_waiter_active:GetAngleDelta(v1, v2)
    if v1:Length2D() == 0 or v2:Length2D() == 0 then
        return 0 
    end
    local dot_product = v1.x * v2.x + v1.y * v2.y

    local length_v1 = v1:Length2D()
    local length_v2 = v2:Length2D()
    
    local cos_angle = dot_product / (length_v1 * length_v2)
    cos_angle = math.max(-1, math.min(1, cos_angle))
    local angle = math.acos(cos_angle)
    local angle = math.min(angle, self.turn_speed * self.interval)

    local cross_product = v1.x * v2.y - v1.y * v2.x
    if cross_product < 0 then
        angle = -angle
    end
    
    return angle
end

function modifier_nevermore_passive_death_waiter_active:RotateVector(v, angle)
    local cos_angle = math.cos(angle)
    local sin_angle = math.sin(angle)
    local new_x = v.x * cos_angle - v.y * sin_angle
    local new_y = v.x * sin_angle + v.y * cos_angle
    return Vector(new_x, new_y, 0)
end

function modifier_nevermore_passive_death_waiter_active:OnOrderCustom(data)
	if data.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or data.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION then
		self:SetDirection( data.new_pos )
	elseif data.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or data.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET then
		self:SetDirection( data.target:GetOrigin() )
	end	
end

function modifier_nevermore_passive_death_waiter_active:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_nevermore_passive_death_waiter_active:OnDestroy()
    if not IsServer() then return end
    self:GetParent():Purge(false, true, false, true, true)
    self:GetParent():RemoveNoDraw()
    UTIL_Remove(self.thinker)
end