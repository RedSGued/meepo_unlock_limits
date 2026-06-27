
furion_teleportation_lua = class({})

function furion_teleportation_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "furion_teleportation_30lvl"
    end
    return "furion_teleportation"
end

function furion_teleportation_lua:OnAbilityUpgrade(hUpgradeAbility)
	if hUpgradeAbility:GetAbilityName() == "furion_force_of_nature_30lvl" then
		local force_of_nature = self:GetCaster():FindAbilityByName("furion_force_of_nature")
		if force_of_nature then
			force_of_nature:SetLevel(hUpgradeAbility:GetLevel())
		end
	end
	if not self.furion_force_of_nature_30lvl and hUpgradeAbility:GetAbilityName() == "furion_force_of_nature" and hUpgradeAbility:bIsUpgraded() then
		self.furion_force_of_nature_30lvl = true
		local abi = self:GetCaster():AddAbility("furion_force_of_nature_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("furion_force_of_nature", "furion_force_of_nature_30lvl", false, true)
		-- self:GetCaster():AddNewModifier(self:GetCaster(), abi, "modifier_furion_force_of_nature_30lvl", {})
		local f = function(unit)
			if unit:GetUnitName() == "npc_dota_furion_treant" then
				unit:AddAbility("fution_treant_explotion")
				unit.ironwood_treant = abi:GetSpecialValueFor("siege_treants") == 1
			end
		end
		AddFunctionToSpawnedUnit(f)
	end
	if not self.furion_wrath_of_nature_30lvl and hUpgradeAbility:GetAbilityName() == "furion_wrath_of_nature" and hUpgradeAbility:bIsUpgraded() then
		self.furion_wrath_of_nature_30lvl = true
		local abi = self:GetCaster():AddAbility("furion_wrath_of_nature_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("furion_wrath_of_nature", "furion_wrath_of_nature_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_furion_wrath_of_nature_30lvl", {})
	end
	if hUpgradeAbility:GetAbilityName() == "furion_wrath_of_nature_30lvl" then
		local abi = self:GetCaster():FindAbilityByName("furion_wrath_of_nature")
		if abi then
			abi:SetLevel(hUpgradeAbility:GetLevel())
		end
	end
end

function furion_teleportation_lua:OnAbilityPhaseStart()
	self.vTargetPosition = self:GetCursorPosition()
	local nTeam = self:GetCaster():GetTeamNumber()
	local nEnemyTeam = nil
	if nTeam == DOTA_TEAM_GOODGUYS then
		nEnemyTeam = DOTA_TEAM_BADGUYS
	else
		nEnemyTeam = DOTA_TEAM_GOODGUYS
	end

	self.nFXIndexStart = ParticleManager:CreateParticle( "particles/units/heroes/hero_furion/furion_teleport.vpcf", PATTACH_CUSTOMORIGIN, nil )
	ParticleManager:SetParticleControl( self.nFXIndexStart, 0, self:GetCaster():GetOrigin() )
	ParticleManager:SetParticleControl( self.nFXIndexStart, 2, Vector( 1, 0, 0 ) )

	self.nFXIndexEnd = ParticleManager:CreateParticleForTeam( "particles/units/heroes/hero_furion/furion_teleport_end.vpcf", PATTACH_CUSTOMORIGIN, nil, nEnemyTeam )
	ParticleManager:SetParticleControl( self.nFXIndexEnd, 1, self.vTargetPosition )
	ParticleManager:SetParticleControl( self.nFXIndexEnd, 2, Vector ( 1, 0, 0 ) )

	self.nFXIndexEndTeam = ParticleManager:CreateParticleForTeam( "particles/units/heroes/hero_furion/furion_teleport_end_team.vpcf", PATTACH_CUSTOMORIGIN, nil, nTeam )
	ParticleManager:SetParticleControl( self.nFXIndexEndTeam, 1, self.vTargetPosition )
	ParticleManager:SetParticleControl( self.nFXIndexEndTeam, 2, Vector ( 1, 0, 0 ) )

	if self:bIsUpgraded() then
		local pfx = ParticleManager:CreateParticleForTeam( "particles/units/heroes/hero_furion/furion_curse_of_forest_cast.vpcf", PATTACH_CUSTOMORIGIN, nil, nTeam )
		ParticleManager:SetParticleControl( pfx, 0, self:GetCaster():GetAbsOrigin() )
		ParticleManager:SetParticleControl( pfx, 1, Vector ( 700, 0, 0 ) )
	end

	MinimapEvent( nTeam, self:GetCaster(), self.vTargetPosition.x, self.vTargetPosition.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, self:GetCastPoint() )

	local kv = {
		duration = self:GetCastPoint(),
		target_x = self.vTargetPosition.x,
		target_y = self.vTargetPosition.y,
		target_z = self.vTargetPosition.z
	}

	EmitSoundOn("Hero_Furion.Teleport_Grow", self:GetCaster())

	return true
end

function furion_teleportation_lua:OnAbilityPhaseInterrupted()
	ParticleManager:SetParticleControl( self.nFXIndexStart, 2, Vector( 0, 0, 0 ) )
	ParticleManager:SetParticleControl( self.nFXIndexEnd, 2, Vector( 0, 0, 0 ) )
	ParticleManager:SetParticleControl( self.nFXIndexEndTeam, 2, Vector( 0, 0, 0 ) )

	ParticleManager:DestroyParticle( self.nFXIndexStart, false )
	ParticleManager:DestroyParticle( self.nFXIndexEnd, false )
	ParticleManager:DestroyParticle( self.nFXIndexEndTeam, false )

	StopSoundOn("Hero_Furion.Teleport_Grow", self:GetCaster())

	MinimapEvent( self:GetCaster():GetTeamNumber(), self:GetCaster(), 0, 0, DOTA_MINIMAP_EVENT_CANCEL_TELEPORTING, 0 )
end

function furion_teleportation_lua:OnSpellStart()
	local start_pos = self:GetCaster():GetAbsOrigin()
	local duration = self:GetSpecialValueFor("buff_duration")

    local nCasterID = self:GetCaster():GetPlayerOwnerID()
	
	if self:bIsUpgraded() then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), start_pos, nil, 700, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			local nTargetID = unit:GetPlayerOwnerID()
			local bHelpAllowed = true
			
			if unit:IsRealHero() and nTargetID ~= -1 then
				local bHelpDisabled = PlayerResource:IsDisableHelpSetForPlayerID(nTargetID, nCasterID)
				bHelpAllowed = not bHelpDisabled
			end
			
			if bHelpAllowed then
				ProjectileManager:ProjectileDodge( unit )
				FindClearSpaceForUnit( unit, self.vTargetPosition, true )
				unit:StartGesture( ACT_DOTA_TELEPORT_END )
				unit:AddNewModifier(self:GetCaster(), self, "modifier_furion_teleportation_lua", {duration = duration})
			end
		end
	else
		ProjectileManager:ProjectileDodge( self:GetCaster() )
		FindClearSpaceForUnit( self:GetCaster(), self.vTargetPosition, true )
		self:GetCaster():StartGesture( ACT_DOTA_TELEPORT_END )
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_furion_teleportation_lua", {duration = duration})
	end

	EmitSoundOn("Hero_Furion.Teleport_Appear", self:GetCaster())

	ParticleManager:DestroyParticle( self.nFXIndexStart, false )
	ParticleManager:DestroyParticle( self.nFXIndexEnd, false )
	ParticleManager:DestroyParticle( self.nFXIndexEndTeam, false )
end

LinkLuaModifier( "modifier_furion_wrath_of_nature_30lvl", "heroes/furion/furion_teleportation_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_furion_teleportation_lua", "heroes/furion/furion_teleportation_lua.lua", LUA_MODIFIER_MOTION_NONE )

modifier_furion_wrath_of_nature_30lvl = class({})
--Classifications template
function modifier_furion_wrath_of_nature_30lvl:IsHidden()
	return true
end

function modifier_furion_wrath_of_nature_30lvl:IsDebuff()
	return true
end

function modifier_furion_wrath_of_nature_30lvl:IsPurgable()
	return true
end

function modifier_furion_wrath_of_nature_30lvl:IsPurgeException()
	return true
end

-- Optional Classifications
function modifier_furion_wrath_of_nature_30lvl:IsStunDebuff()
	return true
end

function modifier_furion_wrath_of_nature_30lvl:RemoveOnDeath()
	return true
end

function modifier_furion_wrath_of_nature_30lvl:DestroyOnExpire()
	return true
end

function modifier_furion_wrath_of_nature_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_furion_wrath_of_nature_30lvl:CustomOnAbilityFullyCast(data)
	if data.ability == self:GetAbility() then
		AddFOWViewer(self:GetParent():GetTeamNumber(), self:GetAbility():GetCursorPosition(), 700, 10, false)
	end
end

modifier_furion_teleportation_lua = class({})
function modifier_furion_teleportation_lua:IsHidden() return false end
function modifier_furion_teleportation_lua:IsDebuff() return false end
function modifier_furion_teleportation_lua:IsPurgable() return true end
function modifier_furion_teleportation_lua:IsPurgeException() return false end
function modifier_furion_teleportation_lua:IsStunDebuff() return false end
function modifier_furion_teleportation_lua:RemoveOnDeath() return true end
function modifier_furion_teleportation_lua:DestroyOnExpire() return true end

function modifier_furion_teleportation_lua:OnCreated()
	if not IsServer() then return end
	self:SetHasCustomTransmitterData( true )
	self.barrier_block = self:GetAbility():GetSpecialValueFor("barrier")
	self.barrier_max = self:GetAbility():GetSpecialValueFor("barrier")
    self:SendBuffRefreshToClients()
end

function modifier_furion_teleportation_lua:OnRefresh()
	if not IsServer() then return end
	self.barrier_block = self:GetAbility():GetSpecialValueFor("barrier")
	self.barrier_max = self:GetAbility():GetSpecialValueFor("barrier")
    self:SendBuffRefreshToClients()
end

function modifier_furion_teleportation_lua:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_furion_teleportation_lua:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_furion_teleportation_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT
	}
end

function modifier_furion_teleportation_lua:GetModifierIncomingDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
	-- if keys.damage_type == DAMAGE_TYPE_MAGICAL then
		if keys.original_damage >= self.barrier_block then
			self:Destroy()
            return self.barrier_block * (-1)
		else
			self.barrier_block = self.barrier_block - keys.original_damage
            self:SendBuffRefreshToClients()
			return keys.original_damage * (-1)
		end
	-- end
end