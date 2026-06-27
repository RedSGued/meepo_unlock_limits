modifier_spirit_breaker_charge_of_darkness_lua_bonus = class({})

function modifier_spirit_breaker_charge_of_darkness_lua_bonus:OnCreated( kv )
	self.parent = self:GetParent()
	self.bonus_ms = self:GetAbility():GetSpecialValueFor( "movement_speed" )
end

function modifier_spirit_breaker_charge_of_darkness_lua_bonus:DeclareFunctions()
	local funcs = 
    {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
	}
	return funcs
end

function modifier_spirit_breaker_charge_of_darkness_lua_bonus:GetModifierMoveSpeedBonus_Constant()
	return self.bonus_ms
end

function modifier_spirit_breaker_charge_of_darkness_lua_bonus:GetModifierIgnoreMovespeedLimit()
	return 1
end