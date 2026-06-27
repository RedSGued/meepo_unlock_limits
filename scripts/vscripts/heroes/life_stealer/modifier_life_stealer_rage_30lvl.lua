LinkLuaModifier("modifier_life_stealer_rage_30lvl_leashed", "heroes/life_stealer/modifier_life_stealer_rage_30lvl", 0)

modifier_life_stealer_rage_30lvl = class({})
function modifier_life_stealer_rage_30lvl:IsHidden() return true end
function modifier_life_stealer_rage_30lvl:IsDebuff() return false end
function modifier_life_stealer_rage_30lvl:IsPurgable() return false end
function modifier_life_stealer_rage_30lvl:IsPurgeException() return false end
function modifier_life_stealer_rage_30lvl:IsStunDebuff() return false end
function modifier_life_stealer_rage_30lvl:RemoveOnDeath() return false end
function modifier_life_stealer_rage_30lvl:DestroyOnExpire() return false end

function modifier_life_stealer_rage_30lvl:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    }
end

function modifier_life_stealer_rage_30lvl:CustomOnAbilityFullyCast(data)
    if data.ability == self:GetAbility() then
        local duration = self:GetAbility():GetSpecialValueFor("duration")
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _,unit in pairs(units) do
            if not unit:IsAncient() then
                unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_life_stealer_rage_30lvl_leashed", {duration = duration * (1 - unit:GetStatusResistance())})
            end
        end
    end
end

modifier_life_stealer_unfettered_30lvl = modifier_life_stealer_rage_30lvl

modifier_life_stealer_rage_30lvl_leashed = class({})
function modifier_life_stealer_rage_30lvl_leashed:IsHidden() return false end
function modifier_life_stealer_rage_30lvl_leashed:IsDebuff() return true end
function modifier_life_stealer_rage_30lvl_leashed:IsPurgable() return false end
function modifier_life_stealer_rage_30lvl_leashed:IsPurgeException() return false end
function modifier_life_stealer_rage_30lvl_leashed:IsStunDebuff() return false end
function modifier_life_stealer_rage_30lvl_leashed:RemoveOnDeath() return true end
function modifier_life_stealer_rage_30lvl_leashed:DestroyOnExpire() return true end

function modifier_life_stealer_rage_30lvl_leashed:OnCreated()
    self.maxDistance = 800
    self.BreakDistance = 2000
    if not IsServer() then return end

    local particle = ParticleManager:CreateParticle("particles/heroes/lifestealer/binding.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)

    self:StartIntervalThink(FrameTime())
end

function modifier_life_stealer_rage_30lvl_leashed:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), false)
end

function modifier_life_stealer_rage_30lvl_leashed:OnIntervalThink()
    local distance = (self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D()
	local direction = (self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized()
    
    if distance > self.BreakDistance then
        self:Destroy()
        return
    end

	if distance >= self.maxDistance then 
        local frame_move = self:GetCaster():GetIdealSpeedNoSlows() * FrameTime()
        frame_move = min(frame_move, 20)
		self:GetParent():SetAbsOrigin(GetGroundPosition(self:GetParent():GetAbsOrigin(), self:GetParent()) - direction * frame_move)
	end
end

function modifier_life_stealer_rage_30lvl_leashed:CheckState()
    return {
        [MODIFIER_STATE_TETHERED] = self:GetParent():IsDebuffImmune() or nil,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = self:GetParent():IsDebuffImmune() or nil,
    }
end

function modifier_life_stealer_rage_30lvl_leashed:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_LIMIT
    }
end

function modifier_life_stealer_rage_30lvl_leashed:GetModifierMoveSpeed_Limit(data)
    if not IsServer() then return end
    if (self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D() > self.maxDistance then
        if self:GetParent():IsDebuffImmune() then
            return
        end
        local parent_angle = VectorAngles((self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized()).y
        local unit_angle = self:GetParent():GetAnglesAsVector().y
        local wall_angle = math.abs( AngleDiff( parent_angle, unit_angle ) )
        if wall_angle<=90 then
            return 0.1
        end
    end
end