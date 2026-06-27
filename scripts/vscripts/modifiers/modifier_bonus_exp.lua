modifier_bonus_exp = modifier_bonus_exp or class({})
function modifier_bonus_exp:IsPurgable() return false end
function modifier_bonus_exp:IsPurgeException() return false end
function modifier_bonus_exp:RemoveOnDeath() return false end
function modifier_bonus_exp:IsHidden() return false end
function modifier_bonus_exp:GetTexture() return "ability_capture" end

function modifier_bonus_exp:OnCreated(data)
    self.exp_per_stack = 50
    if not IsServer() then return end
    self:SetHasCustomTransmitterData(true)
    self.stacks = 2
    self:StartIntervalThink(15)
end

function modifier_bonus_exp:AddCustomTransmitterData()
    self.transmitter_data = self.transmitter_data or {}
    self.transmitter_data =
    {
        stacks = self.stacks
    }
	return self.transmitter_data
end

function modifier_bonus_exp:HandleCustomTransmitterData(data)
    if data.stacks then 
        self.stacks = data.stacks 
    end
end

function modifier_bonus_exp:OnIntervalThink()
    if not IsServer() then return end
    self:GetParent().exp_bonus = true
    self:GetParent():AddExperience(self.exp_per_stack * self.stacks, DOTA_ModifyXP_HeroAbility, false, true)
    self:GetParent().exp_bonus = false
    self.stacks = self.stacks + 1
    self:SendBuffRefreshToClients()
end

function modifier_bonus_exp:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_bonus_exp:OnTooltip()
    return self.exp_per_stack * self.stacks
end