LinkLuaModifier( "modifier_pangolier_lucky_shot_lua", "heroes/pangolier/pangolier_lucky_shot_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pangolier_lucky_shot_lua_debuff", "heroes/pangolier/pangolier_lucky_shot_lua.lua", LUA_MODIFIER_MOTION_NONE )

pangolier_lucky_shot_lua = class({})

function pangolier_lucky_shot_lua:GetIntrinsicModifierName()
	return "modifier_pangolier_lucky_shot_lua"
end

modifier_pangolier_lucky_shot_lua = class({})
function modifier_pangolier_lucky_shot_lua:IsHidden() return true end
function modifier_pangolier_lucky_shot_lua:IsDebuff() return false end
function modifier_pangolier_lucky_shot_lua:IsPurgable() return false end
function modifier_pangolier_lucky_shot_lua:IsPurgeException() return false end
function modifier_pangolier_lucky_shot_lua:IsStunDebuff() return false end
function modifier_pangolier_lucky_shot_lua:RemoveOnDeath() return false end
function modifier_pangolier_lucky_shot_lua:DestroyOnExpire() return false end

function modifier_pangolier_lucky_shot_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_pangolier_lucky_shot_lua:CustomOnTakeDamage(data)
	if data.attacker == self:GetParent() then
		if self:GetParent():PassivesDisabled() then return end
		if data.unit:IsBuilding() then return end
		if not data.inflictor or data.inflictor:IsItem() then return end
		if RollPseudoRandomPercentage(self:GetAbility():GetSpecialValueFor("chance_pct"), DOTA_PSEUDO_RANDOM_ARMADILLO_HEARTPIERCER , self:GetCaster()) then
			data.unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_pangolier_lucky_shot_lua_debuff", {duration = self:GetAbility():GetSpecialValueFor('duration')})
		end
	end
end

modifier_pangolier_lucky_shot_lua_debuff = class({})
function modifier_pangolier_lucky_shot_lua_debuff:IsHidden() return false end
function modifier_pangolier_lucky_shot_lua_debuff:IsDebuff() return true end
function modifier_pangolier_lucky_shot_lua_debuff:IsPurgable() return true end
function modifier_pangolier_lucky_shot_lua_debuff:IsPurgeException() return false end
function modifier_pangolier_lucky_shot_lua_debuff:IsStunDebuff() return false end
function modifier_pangolier_lucky_shot_lua_debuff:RemoveOnDeath() return true end
function modifier_pangolier_lucky_shot_lua_debuff:DestroyOnExpire() return true end

function modifier_pangolier_lucky_shot_lua_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_pangolier_lucky_shot_lua_debuff:GetModifierPhysicalArmorBonus()
	return -self:GetAbility():GetSpecialValueFor("armor")
end

function modifier_pangolier_lucky_shot_lua_debuff:GetModifierAttackSpeedBonus_Constant()
	return -self:GetAbility():GetSpecialValueFor("attack_slow")
end

function modifier_pangolier_lucky_shot_lua_debuff:GetEffectName()
	return "particles/units/heroes/hero_pangolier/pangolier_luckyshot_disarm_debuff.vpcf"
end

function modifier_pangolier_lucky_shot_lua_debuff:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end