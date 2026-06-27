monkey_king_tree_dance_lua = class({})

function monkey_king_tree_dance_lua:OnStolen(hSourceAbility)
    if hSourceAbility:GetAbilityName() == "monkey_king_tree_dance_lua" then
        self.main_ability = self:GetCaster():AddAbility("monkey_king_tree_dance")
		self.main_ability:SetStolen(true)
        self.main_ability:SetHidden(true)
    end
end

function monkey_king_tree_dance_lua:OnUnStolen()
    if self.main_ability then
        self:GetCaster():RemoveAbilityByHandle(self.main_ability)
    end
end

function monkey_king_tree_dance_lua:OnUpgrade()
    if self.main_ability then
		self.main_ability:SetLevel(self:GetLevel())
    end
end

function monkey_king_tree_dance_lua:OnSpellStart()
    if not IsServer() then return end
	if not self.main_ability then
    	self.main_ability = self:GetCaster():AddAbility("monkey_king_tree_dance")
        self.main_ability:SetHidden(true)
	end
    if self.main_ability then
		self.main_ability:SetLevel(self:GetLevel())
        self.main_ability:OnSpellStart()
    end
end