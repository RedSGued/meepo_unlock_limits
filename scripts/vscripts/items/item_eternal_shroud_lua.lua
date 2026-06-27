item_eternal_shroud_lua = class({})

function item_eternal_shroud_lua:GetIntrinsicModifierName()
	return "modifier_item_eternal_shroud_lua"
end

modifier_item_eternal_shroud_lua = class({})

LinkLuaModifier("modifier_item_eternal_shroud_lua", "items/item_eternal_shroud_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_eternal_shroud_lua_effect", "items/item_eternal_shroud_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_eternal_shroud_lua:IsHidden()
	return true
end

function modifier_item_eternal_shroud_lua:IsDebuff()
	return false
end

function modifier_item_eternal_shroud_lua:IsPurgable()
	return false
end

function modifier_item_eternal_shroud_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_eternal_shroud_lua:IsStunDebuff()
	return false
end

function modifier_item_eternal_shroud_lua:RemoveOnDeath()
	return false
end

function modifier_item_eternal_shroud_lua:DestroyOnExpire()
	return false
end

function modifier_item_eternal_shroud_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_eternal_shroud_lua:OnCreated()
	if not IsServer() then
		return
	end
	self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_eternal_shroud_lua_effect", {})
end

function modifier_item_eternal_shroud_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS
	}
end

function modifier_item_eternal_shroud_lua:GetModifierMagicalResistanceBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_spell_resist")
end

function modifier_item_eternal_shroud_lua:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_strength")
end

function modifier_item_eternal_shroud_lua:GetModifierHealthBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_health")
end

modifier_item_eternal_shroud_lua_effect = class({})
--Classifications template
function modifier_item_eternal_shroud_lua_effect:IsHidden()
	return self:GetStackCount() == 0
end

function modifier_item_eternal_shroud_lua_effect:IsDebuff()
	return false
end

function modifier_item_eternal_shroud_lua_effect:IsPurgable()
	return false
end

function modifier_item_eternal_shroud_lua_effect:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_eternal_shroud_lua_effect:IsStunDebuff()
	return false
end

function modifier_item_eternal_shroud_lua_effect:RemoveOnDeath()
	return false
end

function modifier_item_eternal_shroud_lua_effect:DestroyOnExpire()
	return false
end

function modifier_item_eternal_shroud_lua_effect:OnCreated()
	if not IsServer() then
		return
	end
	self:SetStackCount(0)
	self.stack_threshold = self:GetAbility():GetSpecialValueFor("stack_threshold")
	self.stack_duration = self:GetAbility():GetSpecialValueFor("stack_duration")
	self.stack_resist = self:GetAbility():GetSpecialValueFor("stack_resist")
	self.mana_restore_pct = self:GetAbility():GetSpecialValueFor("mana_restore_pct")
	self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
	self.damage = 0
	self.stack_table = {}
	self:OnIntervalThink()
	self:StartIntervalThink(FrameTime())
end

function modifier_item_eternal_shroud_lua_effect:OnIntervalThink()
	while self.stack_table[1] and (self.stack_table[1] + self.stack_duration) <= GameRules:GetDOTATime(false, false) do
		table.remove(self.stack_table, 1)
		if #self.stack_table < (self.max_stacks * self.shrouds_count) then
			self:SetStackCount(math.min(#self.stack_table, self.max_stacks * self.shrouds_count))
		end
	end
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c >= 1 then
        self.shrouds_count = c
    else
        self:Destroy()
    end
end

function modifier_item_eternal_shroud_lua_effect:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
	}
end

function modifier_item_eternal_shroud_lua_effect:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if data.damage_type == DAMAGE_TYPE_MAGICAL then
			self.damage = self.damage + data.original_damage
			self:GetParent():GiveMana(data.original_damage * self.mana_restore_pct * 0.01)
			while self.damage > self.stack_threshold do
				table.insert(self.stack_table, GameRules:GetDOTATime(false, false))
				self:SetStackCount(math.min(#self.stack_table, self.max_stacks * self.shrouds_count))
				self.damage = self.damage - self.stack_threshold
			end
		end
	end
end

function modifier_item_eternal_shroud_lua_effect:GetModifierMagicalResistanceBonus()
	return self:GetAbility():GetSpecialValueFor("stack_resist") * self:GetStackCount()
end