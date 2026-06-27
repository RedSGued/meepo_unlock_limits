modifier_movespeed_boots_fix = class({})
function modifier_movespeed_boots_fix:IsHidden() return true end
function modifier_movespeed_boots_fix:IsDebuff() return false end
function modifier_movespeed_boots_fix:IsPurgable() return false end
function modifier_movespeed_boots_fix:IsPurgeException() return false end
function modifier_movespeed_boots_fix:IsStunDebuff() return false end
function modifier_movespeed_boots_fix:RemoveOnDeath() return false end
function modifier_movespeed_boots_fix:DestroyOnExpire() return false end
function modifier_movespeed_boots_fix:OnCreated()
    if not IsServer() then return end
    self.mod_name_to_fix = 
    {
        modifier_item_phase_boots = 50,
        modifier_item_boots_of_travel_2 = 110,
        modifier_item_boots_of_travel = 90,
        modifier_item_boots_of_speed = 45,
        modifier_item_wind_lace = 20,
    }
    self.stacks = 0
    self:SetHasCustomTransmitterData(true)
    self:StartIntervalThink(0.5)
end

function modifier_movespeed_boots_fix:OnIntervalThink()
    if not IsServer() then return end
    local max = 0
    local total = 0
    for name, value in pairs(mod_name_to_fix) do
        local count = #hHero:FindAllModifiersByName(name)
        if count > 0 then
            total = total + value * count
            if value > max then
                max = value
            end
        end
    end
    local mod_t = hHero:FindAllModifiersByName("modifier_item_tranquil_boots")
    local count = #mod_t
    if count > 0 then
        local mod = mod_t[1]
        local value = mod:GetAbility():GetCooldownTimeRemaining() ~= -1 and 65 or 40
        total = total + value * count
        if value > max then
            max = value
        end
    end
    local count = #hHero:FindAllModifiersByName("modifier_item_power_treads")
    if count > 0 then
        local value = hHero:IsRangedAttacker() and 45 or 55
        total = total + value * count
        if value > max then
            max = value
        end
    end
    self.stacks = total - max
    self:SendBuffRefreshToClients()
end

function modifier_movespeed_boots_fix:AddCustomTransmitterData()
    self.transmitter_data = self.transmitter_data or {}
    self.transmitter_data =
    {
        stacks = self.stacks
    }
	return self.transmitter_data
end

function modifier_movespeed_boots_fix:HandleCustomTransmitterData(data)
    if data.stacks then 
        self.stacks = data.stacks 
    end
end

function modifier_movespeed_boots_fix:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
    }
end

function modifier_movespeed_boots_fix:GetModifierMoveSpeedBonus_Constant()
    return self:GetStackCount()
end