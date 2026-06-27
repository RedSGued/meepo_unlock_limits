LinkLuaModifier( "modifier_bounty_hunter_shuriken_toss_lua_dummy", "heroes/bounty_hunter/bounty_hunter_shuriken_toss_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bounty_hunter_shuriken_toss_debuff", "heroes/bounty_hunter/bounty_hunter_shuriken_toss_lua", LUA_MODIFIER_MOTION_NONE )

bounty_hunter_shuriken_toss_lua = class({})

function bounty_hunter_shuriken_toss_lua:Precache(context)
    PrecacheResource( "particle", 'particles/units/heroes/hero_bounty_hunter/bounty_hunter_suriken_toss.vpcf', context )
end

function bounty_hunter_shuriken_toss_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return self:GetSpecialValueFor("cast_range") + 1000
	end
	return self:GetSpecialValueFor("cast_range")
end

function bounty_hunter_shuriken_toss_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "bounty_hunter_shuriken_toss_30lvl"
    end
    return "bounty_hunter_shuriken_toss"
end

function bounty_hunter_shuriken_toss_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_POINT
	end
	return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
end

function bounty_hunter_shuriken_toss_lua:CastFilterResultTarget( hTarget )
    if not IsServer() then return UF_SUCCESS end
    local nResult = UnitFilter(
        hTarget,
        self:GetAbilityTargetTeam(),
        self:GetAbilityTargetType(),
        self:GetAbilityTargetFlags(),
        self:GetCaster():GetTeamNumber()
    )

    if nResult ~= UF_SUCCESS then
        return nResult
    end

    return UF_SUCCESS
end

function bounty_hunter_shuriken_toss_lua:OnSpellStart(new_target)
	if not IsServer() then return end

	local target = nil

	if new_target == nil then
		target = self:GetCursorTarget()
	else
		target = new_target
	end

	if target == nil then
		local point = self:GetCursorPosition()
		target = CreateUnitByName("npc_dota_companion", point, false, nil, nil, self:GetCaster():GetTeamNumber())
		target:AddNewModifier(self, nil, "modifier_bounty_hunter_shuriken_toss_lua_dummy", {})
	end

	local projectile_speed = self:GetSpecialValueFor("speed")

    local index = DoUniqueString("bounty_hunter_shuriken_toss_lua")
    local new_index = DoUniqueString("bounty_hunter_shuriken_toss_lua_new")

    self[index] = {}
    self[new_index] = {}

    local count = 0

	local shuriken_projectile = 
	{
		Target = target,
		Source = self:GetCaster(),
		Ability = self,
		EffectName = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_suriken_toss.vpcf",
		iMoveSpeed = projectile_speed,
		bDodgeable = true,
		bVisibleToEnemies = true,
		bReplaceExisting = false,
		bProvidesVision = false,
		ExtraData = {index = index, main_shuriken = true, count = count, new_index = new_index}
	}

    self[new_index][target:entindex()] = true

	ProjectileManager:CreateTrackingProjectile(shuriken_projectile)

	self:GetCaster():EmitSound("Hero_BountyHunter.Shuriken")
end


modifier_bounty_hunter_shuriken_toss_lua_dummy = class({})

function modifier_bounty_hunter_shuriken_toss_lua_dummy:IsHidden() return true end
function modifier_bounty_hunter_shuriken_toss_lua_dummy:IsPurgable() return false end

function modifier_bounty_hunter_shuriken_toss_lua_dummy:CheckState()
	return {
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
	}
end

function bounty_hunter_shuriken_toss_lua:StartShuriken(pre_target, target, index, new_index)
	if not IsServer() then return end
	local projectile_speed = self:GetSpecialValueFor("speed")

	local count = 0

	local shuriken_projectile = 
	{
		Target = target,
		Source = pre_target,
		Ability = self,
		EffectName = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_suriken_toss.vpcf",
		iMoveSpeed = projectile_speed,
		bDodgeable = true,
		bVisibleToEnemies = true,
		bReplaceExisting = false,
		bProvidesVision = false,
		ExtraData = {index = index, main_shuriken = true, count = count, new_index = new_index}
	}
    self[new_index][target:entindex()] = true
	ProjectileManager:CreateTrackingProjectile(shuriken_projectile)
end

function bounty_hunter_shuriken_toss_lua:OnProjectileHit_ExtraData(target, location, ExtraData)
    if not IsServer() then return end
    if target == nil then return end
    self[ExtraData.index][target:entindex()] = true

    local damage = self:GetSpecialValueFor("bonus_damage")
    local duration = self:GetSpecialValueFor("ministun")
    local slow_duration = self:GetSpecialValueFor("slow_duration")

    local bounce_aoe = self:GetSpecialValueFor("bounce_aoe")

    target:EmitSound("Hero_BountyHunter.Shuriken.Impact")

	if target:TriggerSpellAbsorb(self) then
		return nil
	end

    if target:IsMagicImmune() then return end
    
    if self:GetCaster():HasScepter() then
        local bounty_hunter_jinada_lua = self:GetCaster():FindAbilityByName("bounty_hunter_jinada_lua")
        if bounty_hunter_jinada_lua and bounty_hunter_jinada_lua:GetLevel() > 0 then
        	self:GetCaster().jinada_shuriken = true
        	self:GetCaster():PerformAttack(target, true, true, true, false, false, false, true)
        	self:GetCaster().jinada_shuriken = false
        end
    end

    ApplyDamage({attacker = self:GetCaster(), victim = target, ability = self, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})

    target:AddNewModifier(self:GetCaster(), self, "modifier_bounty_hunter_shuriken_toss_debuff", {duration = slow_duration * (1 - target:GetStatusResistance())})

    if ExtraData.main_shuriken ~= 0 then
	    local units = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), target:GetAbsOrigin(), nil, bounce_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false )
		for _, unit in pairs(units) do
			if unit:HasModifier("modifier_bounty_hunter_track") and self[ExtraData.index][unit:entindex()] == nil then
				self:StartShuriken(target, unit, ExtraData.index, ExtraData.new_index)
				break
			end
		end
	end

	if target:GetUnitName() == "npc_dota_companion" then
		UTIL_Remove(target)
	end
end

function bounty_hunter_shuriken_toss_lua:OnProjectileThink_ExtraData(vLocation, ExtraData)
    local radius_bonus = self:GetSpecialValueFor("passthrough_width")
    local units_bonus = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), vLocation, nil, radius_bonus, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false )
    for _, unit_bonus in pairs(units_bonus) do
        local damage = self:GetSpecialValueFor("bonus_damage")
        if self[ExtraData.new_index][unit_bonus:entindex()] == nil then
            self[ExtraData.new_index][unit_bonus:entindex()] = true
            ApplyDamage({attacker = self:GetCaster(), victim = unit_bonus, ability = self, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
			if self:GetCaster():HasScepter() then
				local bounty_hunter_jinada_lua = self:GetCaster():FindAbilityByName("bounty_hunter_jinada_lua")
				if bounty_hunter_jinada_lua and bounty_hunter_jinada_lua:GetLevel() > 0 then
					self:GetCaster().jinada_shuriken = true
					self:GetCaster():PerformAttack(unit_bonus, true, true, true, false, false, false, true)
					self:GetCaster().jinada_shuriken = false
				end
			end
        end
    end
end

modifier_bounty_hunter_shuriken_toss_debuff = class({})

function modifier_bounty_hunter_shuriken_toss_debuff:OnCreated()
	self.slow = self:GetAbility():GetSpecialValueFor("slow")
end

function modifier_bounty_hunter_shuriken_toss_debuff:DeclareFunctions()
	return 
	{
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
	}
end

function modifier_bounty_hunter_shuriken_toss_debuff:GetModifierMoveSpeedBonus_Percentage()
	return -self.slow
end
