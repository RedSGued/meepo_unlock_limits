modifier_no_limit_hero_handler = class({})
function modifier_no_limit_hero_handler:IsHidden() return true end
function modifier_no_limit_hero_handler:IsPurgable() return false end
function modifier_no_limit_hero_handler:IsPurgeException() return false end
function modifier_no_limit_hero_handler:RemoveOnDeath() return false end
function modifier_no_limit_hero_handler:OnCreated()
    self.parent = self:GetParent()
    if not IsServer() then return end
    self:SetHasCustomTransmitterData(true)
    self.attack_range = 0
    self.movement_speed = 0
    self.status_resistance = 0
    self.mod_name_to_fix = 
    {
        modifier_item_phase_boots = 50,
        modifier_item_boots_of_travel_2 = 110,
        modifier_item_boots_of_travel = 90,
        modifier_item_boots_of_speed = 45,
        modifier_item_wind_lace = 20,
    }
    self:StartIntervalThink(0.1)
end

function modifier_no_limit_hero_handler:AddCustomTransmitterData()
    self.transmitter_data = self.transmitter_data or {}
    self.transmitter_data =
    {
        attack_range = self.attack_range,
        movement_speed = self.movement_speed,
        status_resistance = self.status_resistance
    }
	return self.transmitter_data
end

function modifier_no_limit_hero_handler:HandleCustomTransmitterData(data)
    self.attack_range = data.attack_range
    self.movement_speed = data.movement_speed
    self.status_resistance = data.status_resistance
end

function modifier_no_limit_hero_handler:OnIntervalThink()
    if not IsServer() then return end
    bIsOutside, new_pos = self.parent:IsOutsideTheMap()
    if bIsOutside then
        FindClearSpaceForUnit(self.parent, new_pos, true)
    end
    local modifier_item_hurricane_pike = #self:GetParent():FindAllModifiersByName("modifier_item_hurricane_pike")
    local modifier_item_dragon_lance = #self:GetParent():FindAllModifiersByName("modifier_item_dragon_lance")
    if self:GetParent():IsRangedAttacker() then
        self.attack_range = math.max((modifier_item_hurricane_pike + modifier_item_dragon_lance) * 150 - 150,0)
    else
        self.attack_range = math.max((modifier_item_hurricane_pike + modifier_item_dragon_lance) * 150,0)
    end

    local max = 0
    local total = 0
    
    for name, value in pairs(self.mod_name_to_fix) do
        local count = #self.parent:FindAllModifiersByName(name)
        if count > 0 then
            total = total + value * count
            if value > max then
                max = value
            end
        end
    end

    local mod_t = self.parent:FindAllModifiersByName("modifier_item_tranquil_boots")
    local count = #mod_t
    if count > 0 then
        local mod = mod_t[1]
        local value = mod:GetAbility():GetCooldownTimeRemaining() ~= -1 and 65 or 40
        total = total + value * count
        if value > max then
            max = value
        end
    end

    local count = #self.parent:FindAllModifiersByName("modifier_item_power_treads")
    if count > 0 then
        local value = self.parent:IsRangedAttacker() and 45 or 55
        total = total + value * count
        if value > max then
            max = value
        end
    end

    self.movement_speed = total - max

    if GameRules:GetDOTATime(false, false) / 60 >= 5 then
        self.status_resistance = 25
    end

    local modifier_slark_essence_shift_buff = self.parent:FindAllModifiersByName("modifier_slark_essence_shift_buff")
    if #modifier_slark_essence_shift_buff > 300 then
        table.sort(modifier_slark_essence_shift_buff, function(a, b)
            return a:GetRemainingTime() < b:GetRemainingTime()
        end)
        for i = 1, 10 do
            local mod = modifier_slark_essence_shift_buff[i]
            if mod then
                mod:Destroy()
            end
        end
    end

    self:SendBuffRefreshToClients()
end

function modifier_no_limit_hero_handler:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
    }
end

function modifier_no_limit_hero_handler:GetModifierStatusResistanceStacking()
    return self.status_resistance
end

function modifier_no_limit_hero_handler:GetModifierAttackRangeBonus()
    return self.attack_range
end

function modifier_no_limit_hero_handler:GetModifierMoveSpeedBonus_Constant()
    return self.movement_speed
end