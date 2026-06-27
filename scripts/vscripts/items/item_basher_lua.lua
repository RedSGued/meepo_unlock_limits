item_basher_lua = class({})

function item_basher_lua:GetIntrinsicModifierName()
	return "modifier_item_basher_lua"
end

modifier_item_basher_lua = class({})

LinkLuaModifier("modifier_item_basher_lua", "items/item_basher_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_basher_lua:IsHidden()
	return true
end

function modifier_item_basher_lua:IsDebuff()
	return false
end

function modifier_item_basher_lua:IsPurgable()
	return false
end

function modifier_item_basher_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_basher_lua:IsStunDebuff()
	return false
end

function modifier_item_basher_lua:RemoveOnDeath()
	return false
end

function modifier_item_basher_lua:DestroyOnExpire()
	return false
end

function modifier_item_basher_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_basher_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_item_basher_lua:GetModifierPreAttack_BonusDamage()
	return self:GetAbility():GetSpecialValueFor("bonus_damage")
end
 
function modifier_item_basher_lua:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_strength")
end

function modifier_item_basher_lua:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if self:GetAbility():IsCooldownReady() then
			local chance = self:GetAbility():GetSpecialValueFor("bash_chance_melee")
			if data.attacker:IsRangedAttacker() then
				chance = self:GetAbility():GetSpecialValueFor("bash_chance_ranged")
			end
			if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_ITEM_BASHER, self:GetCaster()) then
				for i=0, 16 do
					local item = self:GetCaster():GetItemInSlot(i)
					if item and item:GetName() == "item_basher_lua" then
						item:UseResources(false, false, false, true)
						item:StartCooldown(item:GetCooldown(1))
					end
				end
				data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self:GetAbility():GetSpecialValueFor("bash_duration")})
				ApplyDamage({
					victim = data.target,
					attacker = data.attacker,
					damage = self:GetAbility():GetSpecialValueFor("bonus_chance_damage"),
					damage_type = DAMAGE_TYPE_MAGICAL,
					damage_flags = 0,
					ability = self:GetAbility()
				})
				EmitSoundOn("DOTA_Item.SkullBasher", data.target)
				SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, data.target, self:GetAbility():GetSpecialValueFor("bonus_chance_damage"), nil)
				self:GetAbility():UseResources(false, false, false, true)
				self:GetAbility():StartCooldown(self:GetAbility():GetCooldown(1))
			end
		end
	end
end