abilities_kv = abilities_kv or class({})
abilities_kv.abilities = {}

function abilities_kv:GetAbilityType(ability)
    local ability_name = ability:GetAbilityName()
    return self.abilities[ability_name].ability_type
end

function abilities_kv:GetKeyValue(ability, ability_special_value)
    local ability_name = ability:GetAbilityName()
    if self.abilities[ability_name] and self.abilities[ability_name][ability_special_value] then
        bonus = self.abilities[ability_name][ability_special_value].bonus
        sum = self.abilities[ability_name][ability_special_value].sum
        can_be_negative = self.abilities[ability_name][ability_special_value].can_be_negative
        return bonus, sum, can_be_negative
    else
        return self:SaveKeyValue(ability, ability_special_value)
    end
end

function abilities_kv:SaveKeyValue(ability, ability_special_value)
    local ability_name = ability:GetAbilityName()
    local kv = GetAbilityKeyValuesByName(ability:GetAbilityName())
    local ability_type = kv.AbilityType
    local bonus, sum, can_be_negative = self:CalculateDiff(ability, ability_special_value, ability_type)
    local spec_val_table = 
    {
        bonus = bonus,
        sum = sum,
        can_be_negative = can_be_negative,
    }
    if not self.abilities[ability_name] then
        self.abilities[ability_name] = {}
    end
    self.abilities[ability_name].ability_type = ability_type
    self.abilities[ability_name][ability_special_value] = spec_val_table
    return bonus, sum, can_be_negative
end

function abilities_kv:CalculateDiff(ability, ability_special_value, abi_type)
    if abi_type == "ABILITY_TYPE_ULTIMATE" then
        local val_1 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 0)
        local val_2 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 1)
        local val_3 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 2)
        local can_be_negative = false
        if val_1 == 0 and val_2 == 0 and val_3 == 0 then
            return 0,0
        end
        if val_1 == 1 and val_2 == 1 and val_3 == 1 then
            return 1,0
        end
        if val_1 == -1 and val_2 == -1 and val_3 == -1 then
            return -1,0, true
        end
        if val_1 < 0 and val_2 < 0 and val_3 < 0 then
            can_be_negative = true
        end
        return ((val_3 - val_2) + (val_2 - val_1)) / 2, ((val_3 - val_2) + (val_2 - val_1)), can_be_negative
    else
        local val_1 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 0)
        local val_2 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 1)
        local val_3 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 2)
        local val_4 = ability:GetLevelSpecialValueNoOverride(ability_special_value, 3)
        local can_be_negative = false
        if val_1 == 0 and val_2 == 0 and val_3 == 0 and val_4 == 0 then
            return 0,0
        end
        if val_1 == 1 and val_2 == 1 and val_3 == 1 and val_4 == 1 then
            return 1,0
        end
        if val_1 == -1 and val_2 == -1 and val_3 == -1 and val_4 == -1 then
            return -1,0, true
        end
        if val_1 < 0 and val_2 < 0 and val_3 < 0 and val_4 < 0 then
            can_be_negative = true
        end
        return ((val_4 - val_3) + (val_3 - val_2) + (val_2 - val_1)) / 3, ((val_4 - val_3) + (val_3 - val_2) + (val_2 - val_1)), can_be_negative
    end
end