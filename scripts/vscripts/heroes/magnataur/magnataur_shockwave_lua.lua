magnataur_shockwave_lua = class({})

function magnataur_shockwave_lua:OnStolen(hSourceAbility)
    if hSourceAbility:GetAbilityName() == "magnataur_shockwave_lua" then
        self.main_ability = self:GetCaster():AddAbility("magnataur_shockwave")
        self.main_ability:SetHidden(true)
    end
end

function magnataur_shockwave_lua:OnUnStolen()
    if self.main_ability then
        self:GetCaster():RemoveAbilityByHandle(self.main_ability)
    end
end

function magnataur_shockwave_lua:OnUpgrade()
    if self.main_ability then
		self.main_ability:SetLevel(self:GetLevel())
    end
end

function magnataur_shockwave_lua:OnSpellStart()
    if not IsServer() then return end
	if not self.main_ability then
    	self.main_ability = self:GetCaster():AddAbility("magnataur_shockwave")
        self.main_ability:SetHidden(true)
	end
    if self.main_ability then
		self.main_ability:SetLevel(self:GetLevel())
        self.main_ability:OnSpellStart()
    end
end