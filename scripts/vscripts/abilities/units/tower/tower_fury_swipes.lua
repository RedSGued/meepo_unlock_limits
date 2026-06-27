LinkLuaModifier("modifier_tower_fury_swipes", "abilities/units/tower/tower_fury_swipes.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_tower_fury_swipes_debuff", "abilities/units/tower/tower_fury_swipes.lua", LUA_MODIFIER_MOTION_NONE)

tower_fury_swipes = class({})

function tower_fury_swipes:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function tower_fury_swipes:GetIntrinsicModifierName()
	return "modifier_tower_fury_swipes"
end

modifier_tower_fury_swipes = class({})
function modifier_tower_fury_swipes:IsHidden() return true end
function modifier_tower_fury_swipes:IsDebuff() return false end
function modifier_tower_fury_swipes:IsPurgable() return false end
function modifier_tower_fury_swipes:IsPurgeException() return false end
function modifier_tower_fury_swipes:IsStunDebuff() return false end
function modifier_tower_fury_swipes:RemoveOnDeath() return false end
function modifier_tower_fury_swipes:DestroyOnExpire() return false end

function modifier_tower_fury_swipes:OnCreated()
	if not IsServer() then return end
	self.flags = 0
	if string.find(self:GetParent():GetUnitName(), "dota_fountain") then
		self.flags = DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS
	end
end

function modifier_tower_fury_swipes:DeclareFunctions()
	return 
    {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
	}
end

function modifier_tower_fury_swipes:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if GameRules:GetDOTATime(false, false) < (600 - 180) then return end
		local mod = data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_tower_fury_swipes_debuff", {duration = 15})
		if mod then
			ApplyDamage({ victim = data.target, attacker = data.attacker, damage = self:GetAbility():GetSpecialValueFor("damage") * mod:GetStackCount(), damage_type = DAMAGE_TYPE_PURE, damage_flags = 0, ability = self:GetAbility()})
		end
	end
end

function modifier_tower_fury_swipes:GetModifierOverrideAbilitySpecial(data)
	if data.ability == self:GetAbility() then return 1 end
	return 0
end

function modifier_tower_fury_swipes:GetModifierOverrideAbilitySpecialValue(data)
	if data.ability == self:GetAbility() then
		if data.ability_special_value == "damage" then
			if GameRules:GetDOTATime(false, false) < (600 - 180) then return 1 end
			return math.floor(math.min(1.4 * ((GameRules:GetDOTATime(false, false) - (600 - 180)) / 60), 5000))
		end
	end
end

modifier_tower_fury_swipes_debuff = class({})
function modifier_tower_fury_swipes_debuff:IsHidden() return false end
function modifier_tower_fury_swipes_debuff:IsDebuff() return true end
function modifier_tower_fury_swipes_debuff:IsPurgable() return false end
function modifier_tower_fury_swipes_debuff:IsPurgeException() return false end
function modifier_tower_fury_swipes_debuff:IsStunDebuff() return false end
function modifier_tower_fury_swipes_debuff:RemoveOnDeath() return true end
function modifier_tower_fury_swipes_debuff:DestroyOnExpire() return true end

function modifier_tower_fury_swipes_debuff:OnCreated()
	if not IsServer() then return end
	self:SetStackCount(1)
end

function modifier_tower_fury_swipes_debuff:OnRefresh()
	if not IsServer() then return end
	self:IncrementStackCount()
end