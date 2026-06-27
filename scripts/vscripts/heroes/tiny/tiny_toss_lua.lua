tiny_toss_lua = class({})

function tiny_toss_lua:GetBehavior()
	if self:GetSpecialValueFor("check_talent") == 1 then
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_RUNE_TARGET
	end
	return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_RUNE_TARGET
end

function tiny_toss_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.tiny_avalanche_30lvl and hUpgradeAbility:GetAbilityName() == "tiny_avalanche" and hUpgradeAbility:bIsUpgraded() then
		self.tiny_avalanche_30lvl = true
		local abi = self:GetCaster():AddAbility("tiny_avalanche_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("tiny_avalanche", "tiny_avalanche_30lvl", false, true)
	end
	if hUpgradeAbility:GetAbilityName() == "special_bonus_unique_tiny_2" then
		self:EnableAbilityChargesOnTalentUpgrade( hUpgradeAbility, "special_bonus_unique_tiny_2" )
		self.BaseClass.OnAbilityUpgrade( self, hUpgradeAbility )
		self:RefreshCharges()
	end
end

function tiny_toss_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "tiny_toss_30lvl"
    end
	if self:GetCaster():HasModifier("modifier_tiny_prestige_check") then
        return "tiny/ti9_immortal/tiny_toss_immortal"
    end
    return "tiny_toss"
end

function tiny_toss_lua:GetAOERadius()
	return self:GetSpecialValueFor( "radius" )
end

function tiny_toss_lua:CastFilterResultTarget( hTarget )
	if self:GetCaster() == hTarget then
		return UF_FAIL_CUSTOM
	end
	return UF_SUCCESS
end

function tiny_toss_lua:GetCustomCastErrorTarget( hTarget )
	if self:GetCaster() == hTarget then
		return "#dota_hud_error_cant_cast_on_self"
	end

	return "#dota_hud_error_nothing_to_toss"
end

function tiny_toss_lua:OnSpellStart()
	if self:GetCursorTarget() ~= nil and self:GetCursorTarget():TriggerSpellAbsorb(self) then
		return
	end
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self:GetCaster():GetOrigin(),nil,self:GetSpecialValueFor( "grab_radius" ),DOTA_UNIT_TARGET_TEAM_BOTH,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS + DOTA_UNIT_TARGET_FLAG_NO_INVIS,FIND_CLOSEST,false)
	local target
	for _,unit in pairs(units) do
		if (unit~=self:GetCaster()) and (not unit:FindModifierByName( 'modifier_generic_arc_lua' )) then
			target = unit
			break
		end
	end
    if self:bIsUpgraded() and not target then
        target = self:GetCaster()
    end
	local arc
	if self:GetCursorTarget() == nil then
		arc = target:AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
			target_x = self:GetCursorPosition().x,
			target_y = self:GetCursorPosition().y,
			duration = self:GetSpecialValueFor( "duration" ),
			speed = (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Length2D() / self:GetSpecialValueFor( "duration" ),
			height = 1200,
			start_offset = GetGroundHeight(target:GetAbsOrigin(), target),
			end_offset = GetGroundHeight(self:GetCursorPosition(), target),
			fix_duration = true,
			isStun = true,
			activity = ACT_DOTA_FLAIL,
		})
	else
		arc = target:AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
			duration = self:GetSpecialValueFor( "duration" ),
			height = 1200,
			start_offset = GetGroundHeight(target:GetAbsOrigin(), target),
			end_offset = GetGroundHeight(self:GetCursorTarget():GetAbsOrigin(), target),
			target = self:GetCursorTarget():entindex(),
			fix_duration = true,
			isStun = true,
			activity = ACT_DOTA_FLAIL,
		})
	end
	arc.IsToss = true
	local radius = self:GetSpecialValueFor( "radius" )
	local abi = self:GetCaster():FindAbilityByName("tiny_grow_lua")
	local damage = self:GetSpecialValueFor( "toss_damage" ) 
	local bonus_land_damage_pct = self:GetSpecialValueFor( "bonus_land_damage_pct" )

	if abi and abi:GetLevel() > 0 then
		damage = damage + abi:GetSpecialValueFor("toss_bonus_damage")
	end
	if bonus_land_damage_pct > 0 then
		damage = damage * (1 + bonus_land_damage_pct * 0.01)
	end
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_tiny/tiny_toss_blur.vpcf", PATTACH_POINT_FOLLOW, target)
	arc:AddParticle(pcf, false, false, -1, false, false)
	EmitSoundOn("Ability.TossThrow",self:GetCaster())
	EmitSoundOn("Hero_Tiny.Toss.Target",target)

	arc:SetEndCallback(function( interrupted )
		if interrupted then return end

		local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),target:GetOrigin(),nil,radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,0,0,false)

		local damageTable = {
			attacker = self:GetCaster(),
			damage = damage,
			damage_type = self:GetAbilityDamageType(),
			ability = self
		}

		local land_movement_slow = self:GetSpecialValueFor( "land_movement_slow" )
		local land_attack_slow = self:GetSpecialValueFor( "land_attack_slow" )
		local land_debuff_duration = self:GetSpecialValueFor( "land_debuff_duration" )

		for _,enemy in pairs(enemies) do
			damageTable.victim = enemy
			ApplyDamage(damageTable)
			if land_debuff_duration > 0 then
				enemy:AddNewModifier(self:GetCaster(), self, "modifier_tiny_toss_lua_slow", {duration = land_debuff_duration * (1-enemy:GetStatusResistance())})
			end
		end

		GridNav:DestroyTreesAroundPoint( target:GetOrigin(), 250, false )
		FindClearSpaceForUnit(target, target:GetOrigin(), false)
		EmitSoundOn( "Ability.TossImpact", target )
	end)

end

function tiny_toss_lua:OnAbilityPhaseStart()
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self:GetCaster():GetOrigin(),nil,self:GetSpecialValueFor( "grab_radius" ),DOTA_UNIT_TARGET_TEAM_BOTH,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS + DOTA_UNIT_TARGET_FLAG_NO_INVIS,FIND_CLOSEST,false)
	local target
	for _,unit in pairs(units) do
		if (unit~=self:GetCaster()) and (not unit:FindModifierByName( 'modifier_generic_arc_lua' )) then
			target = unit
			break
		end
	end
	if target == nil and self:GetLevel() < 30 then
        local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
		CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", { message = "dota_hud_error_cant_toss" })
	end

	return target ~= nil or self:bIsUpgraded()
end

LinkLuaModifier( "modifier_tiny_toss_lua_slow", "heroes/tiny/tiny_toss_lua.lua", LUA_MODIFIER_MOTION_NONE )

modifier_tiny_toss_lua_slow = class({})
--Classifications template
function modifier_tiny_toss_lua_slow:IsHidden()
	return false
end

function modifier_tiny_toss_lua_slow:IsDebuff()
	return true
end

function modifier_tiny_toss_lua_slow:IsPurgable()
	return true
end

function modifier_tiny_toss_lua_slow:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_tiny_toss_lua_slow:IsStunDebuff()
	return false
end

function modifier_tiny_toss_lua_slow:RemoveOnDeath()
	return true
end

function modifier_tiny_toss_lua_slow:DestroyOnExpire()
	return true
end

function modifier_tiny_toss_lua_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_tiny_toss_lua_slow:GetModifierMoveSpeedBonus_Percentage()
	return -self:GetAbility():GetSpecialValueFor( "land_movement_slow" )
end

function modifier_tiny_toss_lua_slow:GetModifierAttackSpeedBonus_Constant()
	return -self:GetAbility():GetSpecialValueFor( "land_attack_slow" )
end