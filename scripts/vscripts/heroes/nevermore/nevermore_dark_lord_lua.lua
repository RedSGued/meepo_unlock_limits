LinkLuaModifier("modifier_nevermore_dark_lord_lua_aura", "heroes/nevermore/nevermore_dark_lord_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_nevermore_dark_lord_lua_debuff", "heroes/nevermore/nevermore_dark_lord_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_nevermore_dark_lord_lua_aura_buffer", "heroes/nevermore/nevermore_dark_lord_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_nevermore_dark_lord_lua_fear", "heroes/nevermore/nevermore_dark_lord_lua", LUA_MODIFIER_MOTION_NONE)

nevermore_dark_lord_lua = class({})

function nevermore_dark_lord_lua:GetBehavior()
    if self:bIsUpgraded() then
        return DOTA_ABILITY_BEHAVIOR_POINT
    end
    return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function nevermore_dark_lord_lua:GetCooldown(iLevel)
    if self:bIsUpgraded() then
        return 50
    end
    return 0
end

function nevermore_dark_lord_lua:GetManaCost(iLevel)
    if self:bIsUpgraded() then
        return 150
    end
    return 0
end

function nevermore_dark_lord_lua:OnSpellStart()
	local speed = self:GetSpecialValueFor("speed")
	local range = self:GetSpecialValueFor("range")
	local angle = self:GetSpecialValueFor("angle") / 2
	local duration = self:GetSpecialValueFor("duration")
	local direction = (self:GetCaster():GetAbsOrigin() - self:GetCursorPosition()):Normalized()
	local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_generic_ring_lua", 
	{
        end_radius = range,
        speed = speed,
        target_team = DOTA_UNIT_TARGET_TEAM_ENEMY,
        target_type = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        IsCircle = false,
		direction_x = direction.x,
		direction_y = direction.y,
		angle = angle,
    }, 
	self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
	self:GetCaster():EmitSound("Hero_Nevermore.RequiemOfSouls")

    thinker:FindModifierByName("modifier_generic_ring_lua"):SetCallback(function(enemy)
		enemy:AddNewModifier(thinker, self, "modifier_nevermore_dark_lord_lua_fear", {duration = duration})
    end)

	local particle = ParticleManager:CreateParticle("amir4an/particles/heroes/undying/amir4anmods_undying_wave_recruit.vpcf", PATTACH_WORLDORIGIN, thinker)
    ParticleManager:SetParticleControl(particle, 0, thinker:GetAbsOrigin())
    ParticleManager:SetParticleControlForward(particle, 0, direction)
    ParticleManager:SetParticleControl(particle, 1, Vector(217, 54, 70))
    ParticleManager:SetParticleControl(particle, 2, Vector(120, speed, range/speed))
    ParticleManager:ReleaseParticleIndex(particle)
end

function nevermore_dark_lord_lua:GetIntrinsicModifierName()
	return "modifier_nevermore_dark_lord_lua_aura"
end

modifier_nevermore_dark_lord_lua_aura = class({})

function modifier_nevermore_dark_lord_lua_aura:IsHidden() return true end
function modifier_nevermore_dark_lord_lua_aura:IsPurgable() return false end
function modifier_nevermore_dark_lord_lua_aura:IsDebuff() return false end

function modifier_nevermore_dark_lord_lua_aura:OnCreated()
	self.presence_radius = self:GetAbility():GetSpecialValueFor("presence_radius")
end

function modifier_nevermore_dark_lord_lua_aura:OnIntervalThink()
	local parent = self:GetParent()
	if parent:PassivesDisabled() then return end
	local enemies = FindUnitsInRadius(parent:GetTeam(), parent:GetAbsOrigin(), nil, self.presence_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, self.target_type, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false)
	for _, enemy in pairs(enemies) do
		local duration = 3 * (1 - enemy:GetStatusResistance())
		enemy:AddNewModifier(parent, self:GetAbility(), "modifier_nevermore_dark_lord_lua_debuff", {duration=duration})
	end
end

function modifier_nevermore_dark_lord_lua_aura:OnRefresh()
	self:OnCreated()
end

function modifier_nevermore_dark_lord_lua_aura:GetAuraEntityReject(target)
	if not target:CanEntityBeSeenByMyTeam(self:GetCaster()) or (self:GetCaster():GetTeam() == target:GetTeam() and self:GetCaster() ~= target) then
		return true 
	end
	return false
end

function modifier_nevermore_dark_lord_lua_aura:GetAuraDuration()
	return 3
end

function modifier_nevermore_dark_lord_lua_aura:GetAuraRadius()
	return self.presence_radius
end

function modifier_nevermore_dark_lord_lua_aura:GetAuraSearchFlags()
	return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE
end

function modifier_nevermore_dark_lord_lua_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_nevermore_dark_lord_lua_aura:GetAuraSearchType()
    local special_bonus_unique_nevermore_3 = self:GetCaster():FindAbilityByName("special_bonus_unique_nevermore_3")
	if special_bonus_unique_nevermore_3 and special_bonus_unique_nevermore_3:GetLevel() > 0 then
		return DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BUILDING
	end
	return DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO
end

function modifier_nevermore_dark_lord_lua_aura:GetModifierAura()
	return "modifier_nevermore_dark_lord_lua_debuff"
end

function modifier_nevermore_dark_lord_lua_aura:IsAura()
	if self:GetCaster():PassivesDisabled() then
		return false
	end
	return true
end

function modifier_nevermore_dark_lord_lua_aura:DeclareFunctions()
	return
	{
		-- MODIFIER_EVENT_ON_DEATH
	}
end

function modifier_nevermore_dark_lord_lua_aura:CustomOnDeath(params)
	local target = params.unit
	if self:GetCaster():GetTeamNumber() == target:GetTeamNumber() then return end
	if target:IsReincarnating() then return end
	if not self:GetCaster():IsRealHero() then return end
	if not target:IsRealHero() then return end

	if ((self:GetCaster():GetAbsOrigin() - target:GetAbsOrigin()):Length2D() <= self:GetAbility():GetSpecialValueFor("presence_radius")) or (params.attacker and params.attacker == self:GetParent()) then
		local modifier_nevermore_dark_lord_lua_aura_buffer = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_nevermore_dark_lord_lua_aura_buffer", {duration = self:GetAbility():GetSpecialValueFor("kill_buff_duration")})
		modifier_nevermore_dark_lord_lua_aura_buffer:SetStackCount(modifier_nevermore_dark_lord_lua_aura_buffer:GetStackCount() + self:GetAbility():GetSpecialValueFor("bonus_armor_per_stack"))
	end
end

modifier_nevermore_dark_lord_lua_debuff =  class({})

function modifier_nevermore_dark_lord_lua_debuff:IsHidden() return false end
function modifier_nevermore_dark_lord_lua_debuff:IsPurgable() return false end

function modifier_nevermore_dark_lord_lua_debuff:DeclareFunctions()
	return 
	{
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
  	}
end

function modifier_nevermore_dark_lord_lua_debuff:GetModifierPhysicalArmorBonus()
	local bonus = 0
	if self:GetCaster():HasModifier("modifier_nevermore_dark_lord_lua_aura_buffer") then
		bonus = self:GetCaster():GetModifierStackCount("modifier_nevermore_dark_lord_lua_aura_buffer", self:GetCaster())
	end
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("presence_armor_reduction") - bonus
	end
end


modifier_nevermore_dark_lord_lua_aura_buffer = class({})
function modifier_nevermore_dark_lord_lua_aura_buffer:IsPurgable() return false end
function modifier_nevermore_dark_lord_lua_aura_buffer:IsPurgeException() return false end
function modifier_nevermore_dark_lord_lua_aura_buffer:IsHidden() return true end

modifier_nevermore_dark_lord_lua_fear = class({})
function modifier_nevermore_dark_lord_lua_fear:IsHidden() return false end
function modifier_nevermore_dark_lord_lua_fear:IsDebuff() return true end
function modifier_nevermore_dark_lord_lua_fear:IsPurgable() return true end
function modifier_nevermore_dark_lord_lua_fear:IsPurgeException() return false end
function modifier_nevermore_dark_lord_lua_fear:IsStunDebuff() return true end
function modifier_nevermore_dark_lord_lua_fear:RemoveOnDeath() return true end
function modifier_nevermore_dark_lord_lua_fear:DestroyOnExpire() return true end

function modifier_nevermore_dark_lord_lua_fear:OnCreated()
    local ability = self:GetAbility()
    self.enemy_movespeed = 100
    if not IsServer() then return end
    EmitGlobalSound("MeepoBoss.Fort.FearFort")
    local parent = self:GetParent()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ringmaster/ringmaster_mesmerize_debuff.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(particle, 2, parent, PATTACH_OVERHEAD_FOLLOW, "", Vector(), false)
    self:AddParticle(particle, false, false, -1, false, false)
    self.original_id = parent:GetPlayerOwnerID()
    self:StartIntervalThink(FrameTime())
    self.end_pos = self:GetCaster():GetAbsOrigin()
end

function modifier_nevermore_dark_lord_lua_fear:OnIntervalThink()
    local parent = self:GetParent()
    if parent then
        parent:MoveToPosition(self.end_pos)
    end
end

function modifier_nevermore_dark_lord_lua_fear:OnDestroy()
	if not IsServer() then return end
	FindClearSpaceForUnit(self:GetCaster(), self:GetParent():GetAbsOrigin(), false)
end

function modifier_nevermore_dark_lord_lua_fear:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE 
    }
end

function modifier_nevermore_dark_lord_lua_fear:GetModifierMoveSpeed_Absolute()
    return self.enemy_movespeed
end

function modifier_nevermore_dark_lord_lua_fear:CheckState()
    return {
        [MODIFIER_STATE_FEARED] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_DISARMED] = true
    }
end

function modifier_nevermore_dark_lord_lua_fear:OnDestroy()
    if not IsServer() then return end
    self:GetParent():Stop()
end