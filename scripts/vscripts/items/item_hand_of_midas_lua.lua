item_hand_of_midas_lua = class({})

item_hand_of_midas_lua.exception_list = {
	["npc_dota_roshan"] = true,
	["npc_dota_miniboss"] = true,
	["npc_dota_techies_atomic_bomb"] = true,
	["npc_map_edge_boss"] = true,
}

function item_hand_of_midas_lua:GetIntrinsicModifierName()
	return "modifier_item_hand_of_midas_lua"
end

function item_hand_of_midas_lua:CastFilterResultTarget(target)
    if not IsServer() then return end
	if self.exception_list[target:GetUnitName()] then
		return UF_FAIL_ANCIENT
	end
	return UnitFilter( target, self:GetAbilityTargetTeam(), self:GetAbilityTargetType(), self:GetAbilityTargetFlags(), self:GetCaster():GetTeamNumber() )
end

function item_hand_of_midas_lua:OnSpellStart(new_target)
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
    if new_target then
        target = new_target
    end
	local xpMult = self:GetSpecialValueFor("xp_multiplier")
	local defaultXPBounty = target:GetDeathXP()
	local bonusGold = self:GetSpecialValueFor("bonus_gold")
	local player = caster:GetPlayerOwner()
	local playerID = caster:GetPlayerOwnerID()

	local midas_particle = ParticleManager:CreateParticle("particles/items2_fx/hand_of_midas.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:SetParticleControlEnt(midas_particle, 1, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), false)
	ParticleManager:ReleaseParticleIndex(midas_particle)

	if player then
		local real_gold = bonusGold * math.max(math.floor(GameRules:GetDOTATime(false, false) / (600 - 180)) * 2, 1)
	  	SendOverheadEventMessage(player, OVERHEAD_ALERT_GOLD, target, real_gold, player)
	  	if not caster:IsHero() or caster:IsTempestDouble() or caster:GetClassname() == "npc_dota_lone_druid_bear" then
			caster = player:GetAssignedHero()
	  	end
	end

	target:EmitSound("DOTA_Item.Hand_Of_Midas")
 
	if caster.AddExperience then
	  	caster:AddExperience(defaultXPBounty*(xpMult), DOTA_ModifyXP_CreepKill, false, false)
	end
    
	if caster.ModifyGoldFiltered then
		caster:ModifyGoldFiltered(bonusGold, true, DOTA_ModifyGold_CreepKill)
	end

	target:SetDeathXP(0)
	target:SetMinimumGoldBounty(0)
	target:SetMaximumGoldBounty(0)
  
	target:Kill(self, caster)

    if not new_target then
	    self:SpendCharge(0)
    end

	self:GetCaster():AddItemByName("item_madstone_bundle")
end

function item_hand_of_midas_lua:GetIntrinsicModifierName()
	return "modifier_item_hand_of_midas_lua"
end

LinkLuaModifier("modifier_item_hand_of_midas_lua", "items/item_hand_of_midas_lua", LUA_MODIFIER_MOTION_NONE)

modifier_item_hand_of_midas_lua = class({})
--Classifications template
function modifier_item_hand_of_midas_lua:IsHidden()
	return true
end

function modifier_item_hand_of_midas_lua:IsDebuff()
	return false
end

function modifier_item_hand_of_midas_lua:IsPurgable()
	return false
end

function modifier_item_hand_of_midas_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_hand_of_midas_lua:IsStunDebuff()
	return false
end

function modifier_item_hand_of_midas_lua:RemoveOnDeath()
	return false
end

function modifier_item_hand_of_midas_lua:DestroyOnExpire()
	return false
end

function modifier_item_hand_of_midas_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_item_hand_of_midas_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
end