require("configs/abilities_info")

function C_DOTABaseAbility:GetUpgradeLevel()
    return ABILITIES_LIST_LEVELS_INFO[self:GetAbilityName()] or 30
end

function C_DOTA_BaseNPC:HasShard()
    return self:HasModifier("modifier_item_aghanims_shard")
end

C_DOTA_BaseNPC.aoe_increase_constant = 0
C_DOTA_BaseNPC.aoe_increase_percentage = 1

function C_DOTA_BaseNPC:GetAOEIncrease_Constant()
    return self.aoe_increase_constant
end

function C_DOTA_BaseNPC:GetAOEIncrease_Percentage()
    return self.aoe_increase_percentage
end

function C_DOTABaseAbility:bIsUpgraded()
    return self:GetLevel() >= self:GetUpgradeLevel()
end

function C_DOTABaseAbility:GetAltCastState()
    return self.alt_casted or false
end