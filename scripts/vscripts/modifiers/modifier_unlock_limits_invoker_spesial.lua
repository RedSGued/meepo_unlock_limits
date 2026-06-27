modifier_unlock_limits_invoker_spesial = class({})
function modifier_unlock_limits_invoker_spesial:IsHidden() return true end
function modifier_unlock_limits_invoker_spesial:IsDebuff() return false end
function modifier_unlock_limits_invoker_spesial:IsPurgable() return false end
function modifier_unlock_limits_invoker_spesial:IsPurgeException() return false end
function modifier_unlock_limits_invoker_spesial:IsStunDebuff() return false end
function modifier_unlock_limits_invoker_spesial:RemoveOnDeath() return false end
function modifier_unlock_limits_invoker_spesial:DestroyOnExpire() return false end
function modifier_unlock_limits_invoker_spesial:CheckState()
    return 
    {
        [MODIFIER_STATE_CAN_USE_BACKPACK_ITEMS] = true,
        [MODIFIER_STATE_ATTACKS_ARE_MELEE] = true,
        [MODIFIER_STATE_CASTS_IGNORE_CHANNELING] = true
    }
end
function modifier_unlock_limits_invoker_spesial:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_IGNORE_ATTACKSPEED_LIMIT,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_DIRECT_MODIFICATION,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_unlock_limits_invoker_spesial:GetModifierIgnoreMovespeedLimit()
    return 1
end

function modifier_unlock_limits_invoker_spesial:GetModifierAttackSpeed_Limit()
    return 1
end

function modifier_unlock_limits_invoker_spesial:GetModifierMagicalResistanceDirectModification()
	return -0.1 * math.max(self:GetParent():GetIntellect(true) - 250, 0)
end

function modifier_unlock_limits_invoker_spesial:GetModifierPhysicalArmorBonus()
    if not IsServer() then return 0 end
    if self.lock then return 0 end
    self.lock = true
    local armor = self:GetParent():GetPhysicalArmorBaseValue()
    self.lock = false
    if armor < 150 then
        return 0
    else
        return 150 - armor
    end
end

function modifier_unlock_limits_invoker_spesial:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(1)
end

function modifier_unlock_limits_invoker_spesial:OnIntervalThink()
    if map_edge.IsStashUnlocked then
        for i=DOTA_ITEM_STASH_MIN, DOTA_ITEM_STASH_MAX do
            local item = self:GetParent():GetItemInSlot(i)
            if item then
                item:RefreshIntrinsicModifier()
            end
        end
    end
end

function modifier_unlock_limits_invoker_spesial:GetModifierOverrideAbilitySpecial(data)
	if data.ability and data.ability:GetCaster() == self:GetParent() then
		return 1
	end
	return 0
end

function modifier_unlock_limits_invoker_spesial:GetModifierOverrideAbilitySpecialValue(data)
    if data.ability_special_value == "AbilityBehavior" then
        return data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
    end
    if not data.ability:IsItem() then
        if data.ability and data.ability:GetCaster() == self:GetParent() then
            local name = data.ability:GetAbilityName()
            if data.ability:GetLevel() >= 7 and (name == "invoker_quas" or name == "invoker_wex" or name == "invoker_exort" or name == "invoker_quas_lua" or name == "invoker_wex_lua" or name == "invoker_exort_lua") then
                local bonus = CalculateDiff_orb(data.ability, data.ability_special_value)
                return bonus * data.ability:GetLevel()
            end
            local kv = GetAbilityKeyValuesByName(name)
            if kv and kv.AbilityValues and kv.AbilityValues[data.ability_special_value] then
                local value_kv = kv.AbilityValues[data.ability_special_value]
                local value_to_return
                if value_kv.levelkey then
                    local bonus = CalculateDiff_orb(data.ability, data.ability_special_value)
                    if value_kv.levelkey == "quaslevel" then
                        local quas = self:GetParent():FindAbilityByName("invoker_quas")
                        if quas and quas:GetLevel() >= 7 then
                            if name == "invoker_cold_snap" and data.ability_special_value == "freeze_cooldown" then
                                value_to_return = max(bonus * quas:GetLevel(), 0.1)
                            else
                                value_to_return = bonus * quas:GetLevel()
                            end
                        end
                    end
                    if value_kv.levelkey == "wexlevel" then
                        local wex = self:GetParent():FindAbilityByName("invoker_wex")
                        if wex and wex:GetLevel() >= 7 then
                            value_to_return = bonus * wex:GetLevel()
                        end
                    end
                    if value_kv.levelkey == "exortlevel" then
                        local exort = self:GetParent():FindAbilityByName("invoker_exort")
                        if exort and exort:GetLevel() >= 7 then
                            value_to_return = bonus * exort:GetLevel()
                        end
                    end
                end
                if value_to_return then
                    if value_kv.affected_by_aoe_increase then
                        return value_to_return + self:GetParent():GetAOEIncrease_Constant() * self:GetParent():GetAOEIncrease_Percentage()
                    end
                    return value_to_return
                end
                if value_kv.affected_by_aoe_increase then
                    return data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level) + self:GetParent():GetAOEIncrease_Constant() * self:GetParent():GetAOEIncrease_Percentage()
                end
            end
        end
        return data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
    else
        if data.ability:GetAbilityName() == "item_lesser_crit_lua" then
            if data.ability_special_value == "crit_multiplier" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level) - 100
                return value * self:GetParent():GetModifierStackCount("modifier_item_lesser_crit_lua", self:GetParent()) + 100
            end
            if data.ability_special_value == "bonus_damage" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
                return value * self:GetParent():GetModifierStackCount("modifier_item_lesser_crit_lua", self:GetParent())
            end
            if data.ability_special_value == "crit_chance" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
                return value * self:GetParent():GetModifierStackCount("modifier_item_lesser_crit_lua", self:GetParent())
            end
        end
        if data.ability:GetAbilityName() == "item_greater_crit_lua" then
            if data.ability_special_value == "crit_multiplier" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level) - 100
                return value * self:GetParent():GetModifierStackCount("modifier_item_greater_crit_lua", self:GetParent()) + 100
            end
            if data.ability_special_value == "bonus_damage" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
                return value * self:GetParent():GetModifierStackCount("modifier_item_greater_crit_lua", self:GetParent())
            end
            if data.ability_special_value == "crit_chance" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
                return value * self:GetParent():GetModifierStackCount("modifier_item_greater_crit_lua", self:GetParent())
            end
        end
        return data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
    end
end

function CalculateDiff_orb(ability, ability_special_value)
    local val_1 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 0)
    local val_2 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 1)
    local val_3 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 2)
    local val_4 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 3)
    local val_5 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 4)
    local val_6 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 5)
    local val_7 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 6)
    return ((val_7 - val_6) + (val_6 - val_5) + (val_5 - val_4) + (val_4 - val_3) + (val_3 - val_2) + (val_2 - val_1)) / 6
end