night_stalker_void_lua = class({})

function night_stalker_void_lua:Spawn()
	if not IsServer() then return end
	Timers:CreateTimer(FrameTime(),function()
		if not self.main_ability then
			self.main_ability = self:GetCaster():AddAbility("night_stalker_void")
			self.main_ability:SetHidden(true)
		end
	end)
end

function night_stalker_void_lua:GetBehavior()
	if not self.main_ability then
        self.main_ability = self:GetCaster():FindAbilityByName("night_stalker_void")
	end
    return self.main_ability:GetBehaviorInt()
end

function night_stalker_void_lua:GetAOERadius()
	return self:GetSpecialValueFor("cast_radius")
end

function night_stalker_void_lua:OnStolen(hSourceAbility)
    if hSourceAbility:GetAbilityName() == "night_stalker_void_lua" then
        self.main_ability = self:GetCaster():AddAbility("night_stalker_void")
        -- self.main_ability:SetHidden(true)
    end
end

function night_stalker_void_lua:OnUnStolen()
    if self.main_ability then
        self:GetCaster():RemoveAbilityByHandle(self.main_ability)
    end
end

function night_stalker_void_lua:OnUpgrade()
    if self.main_ability then
		self.main_ability:SetLevel(self:GetLevel())
    end
end

function night_stalker_void_lua:OnSpellStart()
	GameRules:SetTimeOfDay(0.75)
    if not IsServer() then return end
	if not self.main_ability then
    	self.main_ability = self:GetCaster():AddAbility("night_stalker_void")
        -- self.main_ability:SetHidden(true)
	end
    if self.main_ability then
		self.main_ability:SetLevel(self:GetLevel())
        self.main_ability:OnSpellStart()
    end
end