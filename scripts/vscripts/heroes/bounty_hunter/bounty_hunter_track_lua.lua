bounty_hunter_track_lua = class({})

function bounty_hunter_track_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET
	end
	return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
end

function bounty_hunter_track_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "bounty_hunter_track_30lvl"
    end
    return "bounty_hunter_track"
end

function bounty_hunter_track_lua:OnSpellStart()
	EmitSoundOn("Hero_BountyHunter.Target", self:GetCaster())
	local target = self:GetCursorTarget()
	if target then
		if target:TriggerSpellAbsorb(self) then
			return
		end
		target:AddNewModifier(self:GetCaster(), self, "modifier_bounty_hunter_track", {duration = self:GetSpecialValueFor("duration") * (1 - target:GetStatusResistance())})
	elseif self:bIsUpgraded() then
		for i=0, 8 do
			local item = self:GetCaster():GetItemInSlot(i)
			if item and (item:GetAbilityName() == "item_phylactery" or item:GetAbilityName() == "item_angels_demise") and item:GetCooldownTimeRemaining() == 0 then
				item:StartCooldown(0.1)
			end
		end
		if map_edge.IsStashUnlocked then
			for i=DOTA_ITEM_STASH_MIN, DOTA_ITEM_STASH_MAX do
				local item = self:GetCaster():GetItemInSlot(i)
				if item and (item:GetAbilityName() == "item_phylactery" or item:GetAbilityName() == "item_angels_demise") and item:GetCooldownTimeRemaining() == 0 then
					item:StartCooldown(0.1)
				end
			end
		end
		local item = self:GetCaster():GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT )
		if item and (item:GetAbilityName() == "item_phylactery" or item:GetAbilityName() == "item_angels_demise") and item:GetCooldownTimeRemaining() == 0 then
			item:StartCooldown(0.1)
		end
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 99999,  DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			if unit:TriggerSpellAbsorb(self) then
				return
			end
			unit:AddNewModifier(self:GetCaster(), self, "modifier_bounty_hunter_track", {duration = self:GetSpecialValueFor("duration") * (1 - unit:GetStatusResistance())})
		end
	end
end
