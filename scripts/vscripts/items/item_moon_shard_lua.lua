item_moon_shard_lua = class({})

function item_moon_shard_lua:GetIntrinsicModifierName()
	return "modifier_item_moon_shard_lua"
end

function item_moon_shard_lua:OnSpellStart()
	local mod = self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_item_moon_shard_consumed_lua", {})
	mod:SetStackCount(mod:GetStackCount() + self:GetCurrentCharges())
	EmitSoundOnClient("DOTA_Item.MoonShard.Consume", self:GetCaster():GetPlayerOwner())
	UTIL_Remove(self)
end

modifier_item_moon_shard_lua = class({})

LinkLuaModifier("modifier_item_moon_shard_lua", "items/item_moon_shard_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_moon_shard_consumed_lua", "items/item_moon_shard_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_moon_shard_lua:IsHidden()
	return true
end

function modifier_item_moon_shard_lua:IsDebuff()
	return false
end

function modifier_item_moon_shard_lua:IsPurgable()
	return false
end

function modifier_item_moon_shard_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_moon_shard_lua:IsStunDebuff()
	return false
end

function modifier_item_moon_shard_lua:RemoveOnDeath()
	return false
end

function modifier_item_moon_shard_lua:DestroyOnExpire()
	return false
end

function modifier_item_moon_shard_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BONUS_NIGHT_VISION
	}
end

function modifier_item_moon_shard_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
end

function modifier_item_moon_shard_lua:GetBonusNightVision()
	return self:GetAbility():GetSpecialValueFor("bonus_night_vision")
end

modifier_item_moon_shard_consumed_lua = class({})

function modifier_item_moon_shard_consumed_lua:GetTexture()
	return "item_moon_shard"
end

function modifier_item_moon_shard_consumed_lua:IsHidden()
	return false
end

function modifier_item_moon_shard_consumed_lua:IsDebuff()
	return false
end

function modifier_item_moon_shard_consumed_lua:IsPurgable()
	return false
end

function modifier_item_moon_shard_consumed_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_moon_shard_consumed_lua:IsStunDebuff()
	return false
end

function modifier_item_moon_shard_consumed_lua:RemoveOnDeath()
	return false
end

function modifier_item_moon_shard_consumed_lua:DestroyOnExpire()
	return false
end

-- function modifier_item_moon_shard_consumed_lua:OnCreated()
-- 	if not IsServer() then
-- 		return
-- 	end
-- 	self:SetStackCount(1)
-- end

-- function modifier_item_moon_shard_consumed_lua:OnRefresh()
-- 	if not IsServer() then
-- 		return
-- 	end
-- 	self:IncrementStackCount()
-- end

function modifier_item_moon_shard_consumed_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BONUS_NIGHT_VISION
	}
end

function modifier_item_moon_shard_consumed_lua:GetModifierAttackSpeedBonus_Constant()
	return 60 * self:GetStackCount()
end

function modifier_item_moon_shard_consumed_lua:GetBonusNightVision()
	return 25 * self:GetStackCount()
end
