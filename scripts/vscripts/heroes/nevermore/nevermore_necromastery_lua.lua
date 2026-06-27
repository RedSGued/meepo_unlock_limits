LinkLuaModifier("modifier_nevermore_necromastery_lua", "heroes/nevermore/nevermore_necromastery_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_nevermore_necromastery_lua_bonus_souls", "heroes/nevermore/nevermore_necromastery_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_nevermore_necromastery_lua_orb", "heroes/nevermore/nevermore_necromastery_lua", LUA_MODIFIER_MOTION_NONE)

nevermore_necromastery_lua = class({})	

function nevermore_necromastery_lua:Precache(context)
    PrecacheResource( "particle", "particles/units/heroes/hero_nevermore/nevermore_souls_hero_effect.vpcf", context )
end

function nevermore_necromastery_lua:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function nevermore_necromastery_lua:GetIntrinsicModifierName()
	return "modifier_nevermore_necromastery_lua"
end

modifier_nevermore_necromastery_lua = class({})

function modifier_nevermore_necromastery_lua:RemoveOnDeath() return false end
function modifier_nevermore_necromastery_lua:IsHidden() return false end
function modifier_nevermore_necromastery_lua:IsPurgable() return false end
function modifier_nevermore_necromastery_lua:IsDebuff() return false end
function modifier_nevermore_necromastery_lua:DestroyOnExpire() return false end

function modifier_nevermore_necromastery_lua:OnCreated()
	self.necromastery_damage_per_soul = self:GetAbility():GetSpecialValueFor("necromastery_damage_per_soul")
	self.max_soul_increase_on_hero_kill = self:GetAbility():GetSpecialValueFor("max_soul_increase_on_hero_kill")
	self.necromastery_max_souls_main = self:GetAbility():GetSpecialValueFor("necromastery_max_souls")
	self.necromastery_max_souls = self:GetAbility():GetSpecialValueFor("necromastery_max_souls")
	local abi = self:GetCaster():FindAbilityByName("nevermore_frenzy_lua")
	if abi and abi:bIsUpgraded() then
		self.necromastery_max_souls = 9999
	end
	if not IsServer() then return end
	self.kills = 0
end

function modifier_nevermore_necromastery_lua:OnRefresh()
	self:OnCreated()
end

function modifier_nevermore_necromastery_lua:DeclareFunctions()
	return
	{
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		-- MODIFIER_EVENT_ON_DEATH,
	}
end

function modifier_nevermore_necromastery_lua:GetModifierPreAttack_BonusDamage(data)
	if data and data.target and data.target:IsBuilding() then
		return math.min(self:GetStackCount(), self.necromastery_max_souls_main) * self.necromastery_damage_per_soul
	end
	return self.necromastery_damage_per_soul * self:GetStackCount() 
end

function modifier_nevermore_necromastery_lua:CustomOnDeath(params)
	if not IsServer() then return end
	if params.attacker ~= self:GetParent() and params.unit == self:GetParent() and self:GetParent():IsRealHero() then
		-- Здесь будет выпуск душ при смерти
		self.kills = 0
		self:SetStackCount(min(self:GetStackCount() * self:GetAbility():GetSpecialValueFor("necromastery_soul_release"), self.necromastery_max_souls))
		
		local nevermore_requiem_lua = self:GetParent():FindAbilityByName("nevermore_requiem_lua")
		if nevermore_requiem_lua and nevermore_requiem_lua:GetLevel() >= 1 then
			nevermore_requiem_lua:OnSpellStart(true)
		end
		return
	end
	if params.attacker ~= self:GetParent() then return end
	if params.unit == self:GetParent() then return end
	if params.unit:IsIllusion() then return end
	if params.unit:IsTempestDouble() then return end
	if params.unit:IsBuilding() then return end
	if params.unit:IsReincarnating() then return end
	if params.unit:IsRealHero() and self.max_soul_increase_on_hero_kill > 0 then
		self.kills = self.kills + 1
	end
	if params.unit:IsRealHero() then
		self:AddNewSoul(self:GetAbility():GetSpecialValueFor("souls_per_hero_kill"))
	else
		self:AddNewSoul(1)
	end
end

function modifier_nevermore_necromastery_lua:AddNewSoul(count)
	if not IsServer() then return end
	local frenzy = 0
	if self:GetParent():HasModifier("modifier_nevermore_frenzy_lua") then
		local frenzy_abi = self:GetParent():FindAbilityByName("nevermore_frenzy_lua")
		if frenzy_abi then
			frenzy = frenzy_abi:GetSpecialValueFor("max_soul_increase")
		end
	end
	local maximum = self.necromastery_max_souls + self.kills + frenzy
	if self:GetStackCount() < maximum then
		if self:GetStackCount() + count > maximum then
			self:SetStackCount(maximum)
		else
			self:SetStackCount(self:GetStackCount() + count)
		end
	end
end