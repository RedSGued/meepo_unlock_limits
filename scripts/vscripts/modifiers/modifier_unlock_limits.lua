require("configs/limits_data")

modifier_unlock_limits = class({})
function modifier_unlock_limits:IsHidden() return true end
function modifier_unlock_limits:IsDebuff() return false end
function modifier_unlock_limits:IsPurgable() return false end
function modifier_unlock_limits:IsPurgeException() return false end
function modifier_unlock_limits:IsStunDebuff() return false end
function modifier_unlock_limits:RemoveOnDeath() return false end
function modifier_unlock_limits:DestroyOnExpire() return false end

modifier_unlock_limits.limits = ability_value_limits
modifier_unlock_limits.cache = modifier_unlock_limits.cache or {}
modifier_unlock_limits.abi_value_exceptions = 
{
    "AbilityCastRange",
    "AbilityCooldown",
    "AbilityChargeRestoreTime",
    "AbilityManaCost",
    "AbilityChannelTime",
}

shopkeeper_items = 
{
    ["item_shopkeeper_aegis"] = true,
    ["item_shopkeeper_cyclone"] = true,
    ["item_shopkeeper_cheese"] = true,
    ["item_shopkeeper_octarine_core"] = true,
    ["item_shopkeeper_sheepstick"] = true,
    ["item_shopkeeper_force_staff"] = true,
}

modifier_unlock_limits.abi_special_value_aoe_increase = modifier_unlock_limits.abi_special_value_aoe_increase or {}

----------------------------------------------------------------------------------------
--CUSTOM LIMIT FUNCTIONS
----------------------------------------------------------------------------------------
function modifier_unlock_limits:limit_after_max(ability, ability_special_value, cange_walue, value_unlimited)
    return value_unlimited ~= 0 and ability:GetLevelSpecialValueNoOverride(ability_special_value, ability:GetLevel() - 1) + cange_walue * max(ability:GetLevel() - 4, 0)
end

function modifier_unlock_limits:return_unlimitet(ability, ability_special_value, cange_walue, value_unlimited)
    return value_unlimited
end

function modifier_unlock_limits:change_start_with_step(ability, ability_special_value, cange_walue, value_unlimited)
    return value_unlimited ~= 0 and cange_walue.start + (ability:GetLevel() - 1) * cange_walue.step
end
----------------------------------------------------------------------------------------
--HELPER FUNCTION
----------------------------------------------------------------------------------------

function modifier_unlock_limits:GetCacheValue(ability, ability_special_value)
    local ability_level = ability:GetLevel()
    local ability_name = ability:GetName()
    local cached_ability = self.cache[ability_name]
    if not (cached_ability and cached_ability.level == ability_level) then return end
    if not cached_ability.spec_values[ability_special_value] then return end
    if not cached_ability.talent_check[ability_special_value] == ability:GetLevelSpecialValueNoOverride(ability_special_value, 1) then return end
    return cached_ability.spec_values[ability_special_value]
end

function modifier_unlock_limits:CacheValue(ability, ability_special_value, value)
    local ability_level = ability:GetLevel()
    local ability_name = ability:GetName()
    local cache_table = self.cache[ability_name] or {}
    local spec_values = 
    {
        [ability_special_value] = value
    }
    local talent_check = 
    {
        [ability_special_value] = ability:GetLevelSpecialValueNoOverride(ability_special_value, 1)
    }
    if not cache_table.level then
        self.cache[ability_name] = cache_table
        cache_table.level = ability_level
    end
    if not cache_table.level == ability_level then
        cache_table.level = ability_level
    end
    cache_table.spec_values = spec_values
    cache_table.talent_check = talent_check
end

function modifier_unlock_limits:GetExceptionLimits(ability, ability_level, ability_special_value, ability_base_max_level)
    if ability_special_value == "AbilityCastRange" then
        res_value = ability:GetLevelSpecialValueNoOverride(ability_special_value, ability_base_max_level - 1)
    elseif ability_special_value == "AbilityCooldown" or ability_special_value == "AbilityChargeRestoreTime" then
        res_value = ability:GetLevelSpecialValueNoOverride(ability_special_value, ability_base_max_level - 1)
    elseif ability_special_value == "AbilityManaCost" then
        res_value = math.min(bonus * (ability_level - ability_base_max_level - 1) + ability:GetLevelSpecialValueNoOverride(ability_special_value, 2), 5000)
    elseif ability_special_value == "AbilityChannelTime" then
        res_value = math.max(bonus * (ability_level - ability_base_max_level - 1) + ability:GetLevelSpecialValueNoOverride(ability_special_value, 2), 0.01)
    end
    return res_value
end

function modifier_unlock_limits:IsAOEIncrease(ability, ability_special_value, value)
    local ability_name = ability:GetAbilityName()
    if not self.abi_special_value_aoe_increase[ability_name] then
        self.abi_special_value_aoe_increase[ability_name] = {}
        ability_key_values = GetAbilityKeyValuesByName(ability_name)
        local ability_values = ability_key_values.AbilityValues or {}
        for name, value in pairs(ability_values) do
            if value.affected_by_aoe_increase then
                self.abi_special_value_aoe_increase[ability_name][name] = true
            else 
                self.abi_special_value_aoe_increase[ability_name][name] = false
            end
        end
    end
    if value ~= 0 then
        return self.abi_special_value_aoe_increase[ability_name][ability_special_value]
    end
    return false
end

function modifier_unlock_limits:GetLimit(ability, ability_special_value, bonus, can_be_negative)
    local ability_name = ability:GetAbilityName()
    local ability_level = ability:GetLevel()
    local ability_type = abilities_kv:GetAbilityType(ability)
    local ability_base_max_level = ability_type == "ABILITY_TYPE_ULTIMATE" and 3 or 4
    local cache_value
    if (ability_level < ability_base_max_level) and (not _G.ability_special_changes[ability_name] or not _G.ability_special_changes[ability_name][ability_special_value]) then return end 
    cache_value = self:GetCacheValue(ability, ability_special_value)
    if cache_value then
        return cache_value
    end
    if table.contains(self.abi_value_exceptions, ability_special_value) then
        return self:GetExceptionLimits(ability, ability_level, ability_special_value, ability_base_max_level)
    end
    if ability_name == "muerta_the_calling" then 
        if ability_special_value ~= "damage" or ability_special_value ~= "duration" or ability_special_value ~= "silence_duration" then
            return ability:GetLevelSpecialValueNoOverride(ability_special_value, 3)
        end
    end
    local value_unlimited = ability:GetLevelSpecialValueNoOverride(ability_special_value, ability_level)    
    value_unlimited = value_unlimited
    if not can_be_negative then
        value_unlimited = math.max(bonus * (ability:GetLevel() - ability_base_max_level) + value_unlimited, 0.01)
    else
        value_unlimited = math.min(bonus * (ability:GetLevel() - ability_base_max_level) + value_unlimited, -0.01)
    end
    if not self.limits[ability_name] or not self.limits[ability_name][ability_special_value] then
        self:CacheValue(ability, ability_special_value, value_unlimited)
        return value_unlimited
    end
    local limit_table = self.limits[ability_name][ability_special_value]
    local value_limited = limit_table[1]
    local func_limited = limit_table[2]
    local res_value
    if func_limited == math.min or func_limited == math.max then
        res_value = func_limited(value_limited, value_unlimited)
    else
        res_value = self[func_limited](self, ability, ability_special_value, value_limited, value_unlimited)
    end
    self:CacheValue(ability, ability_special_value, res_value)
    return res_value
end

function modifier_unlock_limits:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(1)
end

function modifier_unlock_limits:OnIntervalThink()
    if map_edge.IsStashUnlocked then
        for i=DOTA_ITEM_STASH_MIN, DOTA_ITEM_STASH_MAX do
            local item = self:GetParent():GetItemInSlot(i)
            if item then
                item:RefreshIntrinsicModifier()
            end
        end
    end
end

function modifier_unlock_limits:CheckState()
    return 
    {
        [MODIFIER_STATE_CAN_USE_BACKPACK_ITEMS] = true,
        [MODIFIER_STATE_ATTACKS_ARE_MELEE] = true,
        [MODIFIER_STATE_CASTS_IGNORE_CHANNELING] = true
    }
end

function modifier_unlock_limits:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_IGNORE_ATTACKSPEED_LIMIT,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_DIRECT_MODIFICATION,
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
    }
end

function modifier_unlock_limits:GetModifierDamageOutgoing_Percentage(data)
    if not data then return 0 end
    local target = data.target
    if target and target.GetUnitName and target:GetUnitName() == "npc_dota_hero_meepo" then
        return 15
    end
    return 0
end

function modifier_unlock_limits:GetModifierIgnoreMovespeedLimit()
    return 1
end

function modifier_unlock_limits:GetModifierAttackSpeed_Limit()
    return 1
end

function modifier_unlock_limits:GetModifierMagicalResistanceDirectModification()
	return -0.1 * math.max(self:GetParent():GetIntellect(true) - 250, 0)
end

function modifier_unlock_limits:GetModifierPhysicalArmorBonus()
    if not IsServer() then
        return 0
    end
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

function modifier_unlock_limits:GetModifierOverrideAbilitySpecial(data)
	if data.ability and data.ability:GetCaster() == self:GetParent() then
        if data.ability:GetAbilityName() == "phantom_assassin_blur" then return end
		return 1
	end
	return 0
end

function modifier_unlock_limits:GetModifierOverrideAbilitySpecialValue(data)
    if not data.ability:GetCaster() == self:GetParent() then return end
    if data.ability_special_value == "AbilityBehavior" then
        return data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
    end
    if data.ability and data.ability:GetCaster() == self:GetParent() then
        if not data.ability:IsItem() then
            if data.ability_special_value ~= "AbilityManaCost" and data.ability_special_value ~= "AbilityCastRange" and data.ability_special_value ~= "AbilityCooldown"
                and data.ability_special_value ~= "AbilityCharges" and data.ability_special_value ~= "AbilityChargeRestoreTime" then
            end
            local bonus, sum, can_be_negative = abilities_kv:GetKeyValue(data.ability, data.ability_special_value)
            local ability_type = abilities_kv:GetAbilityType(data.ability)
            if _G.ability_special_changes[data.ability:GetAbilityName()] and _G.ability_special_changes[data.ability:GetAbilityName()][data.ability_special_value] then
                goto skip_check
            end
            if (sum == 0) and (bonus == 0 or bonus == 1) then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
                if self:IsAOEIncrease(data.ability, data.ability_special_value, value) then
                    value = value + data.ability:GetCaster():GetAOEIncrease_Constant() * data.ability:GetCaster():GetAOEIncrease_Percentage()
                end
                return value
            end
            ::skip_check::
            if data.ability_special_value == "radius" and data.ability:GetAbilityName() == "faceless_void_time_zone_30lvl" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability:GetLevel()) + (data.ability:GetLevel() - data.ability:GetUpgradeLevel()) * 25
                if self:IsAOEIncrease(data.ability, data.ability_special_value, value) then
                    value = value + data.ability:GetCaster():GetAOEIncrease_Constant() * data.ability:GetCaster():GetAOEIncrease_Percentage()
                end
                return value
            end
            if data.ability_special_value == "radius" and data.ability:GetAbilityName() == "faceless_void_chronosphere_30lvl" then
                local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability:GetLevel()) + (data.ability:GetLevel() - data.ability:GetUpgradeLevel()) * 25
                if self:IsAOEIncrease(data.ability, data.ability_special_value, value) then
                    value = value + data.ability:GetCaster():GetAOEIncrease_Constant() * data.ability:GetCaster():GetAOEIncrease_Percentage()
                end
                return value
            end
            local res_value = self:GetLimit(data.ability, data.ability_special_value, bonus, can_be_negative)
            if res_value then 
                if self:IsAOEIncrease(data.ability, data.ability_special_value, res_value) then
                    res_value = res_value + data.ability:GetCaster():GetAOEIncrease_Constant() * data.ability:GetCaster():GetAOEIncrease_Percentage()
                end
                return res_value
            end
            local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
            if self:IsAOEIncrease(data.ability, data.ability_special_value, value) then
                value = value + data.ability:GetCaster():GetAOEIncrease_Constant() * data.ability:GetCaster():GetAOEIncrease_Percentage()
            end
            return value
        else
            if shopkeeper_items[data.ability:GetAbilityName()] then
                local bonus, sum, can_be_negative = abilities_kv:GetKeyValue(data.ability, data.ability_special_value)
                local ability_type = abilities_kv:GetAbilityType(data.ability)
                local value_unlimited = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value,data. ability:GetLevel())    
                if not can_be_negative then
                    value_unlimited = math.max(bonus * (data.ability:GetLevel() - 3) + value_unlimited, 0.01)
                else
                    value_unlimited = math.min(bonus * (data.ability:GetLevel() - 3) + value_unlimited, -0.01)
                end
                if data.ability:GetAbilityName() == "item_shopkeeper_octarine_core" and data.ability_special_value == "bonus_cooldown" then
                    value_unlimited = math.min(25, value_unlimited)
                end
                if data.ability:GetAbilityName() == "item_shopkeeper_force_staff" and data.ability_special_value == "max_distance" then
                    value_unlimited = math.min(1400, value_unlimited)
                end

                if value_unlimited then 
                    if self:IsAOEIncrease(data.ability, data.ability_special_value, res_value) then
                        value_unlimited = value_unlimited + data.ability:GetCaster():GetAOEIncrease_Constant() * data.ability:GetCaster():GetAOEIncrease_Percentage()
                    end
                    return value_unlimited
                end
            end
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
            value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
            if self:IsAOEIncrease(data.ability, data.ability_special_value) then
                value = value + data.ability:GetCaster():GetAOEIncrease_Constant()
                value = value * data.ability:GetCaster():GetAOEIncrease_Percentage()
            end
            return value
        end
    end
end