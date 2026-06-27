modifier_invoker_storm_wind_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_storm_wind_lua_cast_cd", "heroes/invoker/invoker_storm_wind_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_storm_wind_lua", "heroes/invoker/invoker_storm_wind_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_storm_wind_lua_thinker", "heroes/invoker/invoker_storm_wind_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_storm_wind_lua_slow", "heroes/invoker/invoker_storm_wind_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_storm_wind_lua()
    local kv = OrbController:GetAbilityKV("invoker_storm_wind_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_storm_wind_lua_cast_cd")
    if #custom_cd > 0 then
        kv.heal = 1
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_storm_wind_lua", kv)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_storm_wind_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_storm_wind_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_storm_wind_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_storm_wind_lua_cast_cd")
    if #custom_cd > 0 then
        kv.heal = 1
    end
    self.remenant:AddNewModifier(self.remenant, self, "modifier_invoker_storm_wind_lua", kv)
end

modifier_invoker_storm_wind_lua = class({})

function modifier_invoker_storm_wind_lua:IsHidden()	
	return true
end

function modifier_invoker_storm_wind_lua:IsPurgable()
	return false
end

function modifier_invoker_storm_wind_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_invoker_storm_wind_lua:OnCreated(kv)	
	self.spirits_numSpirits		= 0
	self.spirits_spiritsSpawned	= {}
	self.spirits_radius = 500
	self.duration = 10
	self.spirits_movementFactor	= 0
	if not IsServer() then
		return
	end
	EmitSoundOn("Hero_Invoker.Tornado", self:GetParent())
	self.slow = kv.slow
	self.damage_min = kv.damage_min
	self.damage_max = kv.damage_max
	self.tornado_count = math.floor(OrbController:GetOrbLevel("modifier_invoker_wex_lua") / 4) + 1
	self.spawn_point = self:GetCaster():GetAbsOrigin()
	self.currentRadius	= 100
    self:SetDuration(kv.duration, true)
	self.spirits_startTime		= GameRules:GetGameTime()
	self.direction = self:GetCaster():GetForwardVector()
	self.radius = 100
	self.value = 0
	for i=1, self.tornado_count do
		local newSpirit = CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_storm_wind_lua_thinker", {}, self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
		--local newSpirit = CreateUnitByName("npc_boss_gaveyard2_spell4_ghost", self:GetCaster():GetAbsOrigin(), true, nil, nil, DOTA_TEAM_BADGUYS )
		local spiritIndex = self.spirits_numSpirits + 1
		newSpirit.spirit_index = spiritIndex
		self.spirits_numSpirits = spiritIndex
		self.spirits_spiritsSpawned[spiritIndex] = newSpirit
	end
	self:StartIntervalThink(0.03)
end

function modifier_invoker_storm_wind_lua:OnDestroy()	
	if not IsServer() then
		return
	end
	StopSoundOn("Hero_Invoker.Tornado", self:GetParent())
    for _,unit in pairs(self.spirits_spiritsSpawned) do
        UTIL_Remove(unit)
    end
end

function modifier_invoker_storm_wind_lua:OnIntervalThink()
	local elapsedTime	= GameRules:GetGameTime() - self.spirits_startTime

	local idealNumSpiritsSpawned = elapsedTime / 0.1
	idealNumSpiritsSpawned = math.min( idealNumSpiritsSpawned, self.tornado_count )

	local deltaRadius = 6
	self.currentRadius = self.currentRadius + deltaRadius
	self.currentRadius = math.min( self.currentRadius, 650 )
	local currentRotationAngle	= elapsedTime * 300
	local rotationAngleOffset	= 360 / self.tornado_count

	local numSpiritsAlive = 0
	self.value = self.value + 1
	self.radius = math.min( self.radius + 8, 650 )

	if self.radius >= 650 then
		self:Destroy()
	end

	for k,v in pairs( self.spirits_spiritsSpawned ) do

		local new_vector = RotatePosition(Vector(0, 0, 0), QAngle(0, (rotationAngleOffset * k) + 5 * self.value, 0), self.direction)
        local position = self.spawn_point + new_vector * self.radius
		if not v or v:IsNull() then
			return
		end
        v:SetAbsOrigin(position)

		-- numSpiritsAlive = numSpiritsAlive + 1

		-- local rotationAngle = currentRotationAngle - rotationAngleOffset * ( k - 1 )
		-- local relPos = Vector( 0, self.currentRadius, 0 )
		-- relPos = RotatePosition( Vector(0,0,0), QAngle( 0, -rotationAngle, 0 ), relPos )

		-- local absPos = GetGroundPosition( relPos + self.spawn_point, v )

		-- v:SetAbsOrigin( absPos )
	end

	if self.spirits_numSpirits == self.tornado_count and numSpiritsAlive == 0 then
		return
	end
end

modifier_invoker_storm_wind_lua_thinker = class({})
--Classifications template
function modifier_invoker_storm_wind_lua_thinker:IsHidden()
    return true
end

function modifier_invoker_storm_wind_lua_thinker:OnCreated()
	if not IsServer() then
		return
	end
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/tornados_circle/tornados_circle.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
end

-- Aura template
function modifier_invoker_storm_wind_lua_thinker:IsAura()
    return true
end

function modifier_invoker_storm_wind_lua_thinker:GetModifierAura()
    return "modifier_invoker_storm_wind_lua_slow"
end

function modifier_invoker_storm_wind_lua_thinker:GetAuraRadius()
    return 250
end

function modifier_invoker_storm_wind_lua_thinker:GetAuraDuration()
    return 1
end

function modifier_invoker_storm_wind_lua_thinker:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_invoker_storm_wind_lua_thinker:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_invoker_storm_wind_lua_thinker:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE
end

modifier_invoker_storm_wind_lua_slow = class({})
--Classifications template
function modifier_invoker_storm_wind_lua_slow:GetTexture()
    return "invoker_storm_wind_lua"
end

function modifier_invoker_storm_wind_lua_slow:IsHidden()
    return false
end

function modifier_invoker_storm_wind_lua_slow:IsDebuff()
    return true
end

function modifier_invoker_storm_wind_lua_slow:IsPurgable()
    return false
end

function modifier_invoker_storm_wind_lua_slow:RemoveOnDeath()
    return true
end

function modifier_invoker_storm_wind_lua_slow:DestroyOnExpire()
    return true
end

function modifier_invoker_storm_wind_lua_slow:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_invoker_storm_wind_lua_slow:OnCreated()
    if IsClient() then
        return
    end
	local mod = self:GetCaster():FindModifierByName("modifier_invoker_storm_wind_lua")
	if mod then
		self.slow = mod.slow
		self.damage_min = mod.damage_min
		self.damage_max = mod.damage_max
	end
	self:SetHasCustomTransmitterData( true )
	self:SendBuffRefreshToClients()
	local len = 250 / (self:GetParent():GetAbsOrigin() - self:GetAuraOwner():GetAbsOrigin()):Length2D()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = (self.damage_max - self.damage_min) * len + self.damage_min,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	})
	-- self:StartIntervalThink(0.25)
end

function modifier_invoker_storm_wind_lua_slow:OnRefresh()
	if not IsServer() then
		return
	end
	local len = 250 / (self:GetParent():GetAbsOrigin() - self:GetAuraOwner():GetAbsOrigin()):Length2D()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = (self.damage_max - self.damage_min) * len + self.damage_min,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	})
	-- self:StartIntervalThink(0.25)
end

function modifier_invoker_storm_wind_lua_slow:OnIntervalThink()
	local len = 250 / (self:GetParent():GetAbsOrigin() - self:GetAuraOwner():GetAbsOrigin()):Length2D()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = (self.damage_max - self.damage_min) * len + self.damage_min,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	})
end

function modifier_invoker_storm_wind_lua_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_invoker_storm_wind_lua_slow:GetModifierMoveSpeedBonus_Percentage()
    return self:GetParent():IsDebuffImmune() and 0 or -self.slow
end

function modifier_invoker_storm_wind_lua_slow:AddCustomTransmitterData()
	return {
		slow = self.slow,
	}
end

function modifier_invoker_storm_wind_lua_slow:HandleCustomTransmitterData( data )
	self.slow = data.slow
end

function modifier_invoker_storm_wind_lua_slow:CheckState()
	return {
		[MODIFIER_STATE_SILENCED] = true
	}
end