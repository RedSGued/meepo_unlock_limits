item_ethereal_blade_lua = class({})

function item_ethereal_blade_lua:GetIntrinsicModifierName()
    return "modifier_item_ethereal_blade_lua"
end

function item_ethereal_blade_lua:OnSpellStart()
    local projectile = {
		Target 				= self:GetCursorTarget(),
		Source 				= self:GetCaster(),
		Ability 			= self,
		EffectName 			= "particles/items_fx/ethereal_blade.vpcf",
		iMoveSpeed			= self:GetSpecialValueFor("projectile_speed"),
		-- vSourceLoc 			= caster_location,
		bDrawsOnMinimap 	= false,
		bDodgeable 			= true,
		bIsAttack 			= false,
		bVisibleToEnemies 	= true,
		bReplaceExisting 	= false,
		flExpireTime 		= GameRules:GetGameTime() + 20,
		bProvidesVision 	= false,
	}	
	ProjectileManager:CreateTrackingProjectile(projectile)
end

function item_ethereal_blade_lua:OnProjectileHit(target, location)
	if not IsServer() then return end
	if target and not target:IsMagicImmune() then
		if target:TriggerSpellAbsorb(self) then return nil end
		-- target:EmitSound("DOTA_Item.EtherealBlade.Target")
			target:AddNewModifier(self:GetCaster(), self, "modifier_item_ethereal_blade_ethereal", {duration = self:GetSpecialValueFor("duration_ally") * (1 - target:GetStatusResistance())})
			target:AddNewModifier(self:GetCaster(), self, "modifier_item_ethereal_blade_slow", {duration = self:GetSpecialValueFor("duration_ally") * (1 - target:GetStatusResistance())})
        
		if target:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
            if target.GetPrimaryStatValue then
                ApplyDamage({
                    victim = target,
                    attacker = self:GetCaster(),
                    damage = target:GetPrimaryStatValue() * 1.5 + self:GetSpecialValueFor("blast_damage_base"),
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = 0,
                    ability = self
                })
            else
                ApplyDamage({
                    victim = target,
                    attacker = self:GetCaster(),
                    damage = self:GetSpecialValueFor("blast_damage_base"),
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = 0,
                    ability = self
                })
            end
        end
	end
end	

modifier_item_ethereal_blade_lua = class({})

LinkLuaModifier("modifier_item_ethereal_blade_lua", "items/item_ethereal_blade_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_ethereal_blade_lua:IsHidden()
    return true
end

function modifier_item_ethereal_blade_lua:IsDebuff()
    return false
end

function modifier_item_ethereal_blade_lua:IsPurgable()
    return false
end

function modifier_item_ethereal_blade_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_ethereal_blade_lua:IsStunDebuff()
    return false
end

function modifier_item_ethereal_blade_lua:RemoveOnDeath()
    return false
end

function modifier_item_ethereal_blade_lua:DestroyOnExpire()
    return false
end

function modifier_item_ethereal_blade_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_ethereal_blade_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_item_ethereal_blade_lua:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_strength")
end

function modifier_item_ethereal_blade_lua:GetModifierBonusStats_Agility()
	return self:GetAbility():GetSpecialValueFor("bonus_agility")
end

function modifier_item_ethereal_blade_lua:GetModifierBonusStats_Intellect()
	return self:GetAbility():GetSpecialValueFor("bonus_intellect")
end

function modifier_item_ethereal_blade_lua:GetModifierManaBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_mana")
end

function modifier_item_ethereal_blade_lua:GetModifierCastRangeBonusStacking()
    return self:GetAbility():GetSpecialValueFor("bonus_cast_range")
end

function modifier_item_ethereal_blade_lua:GetModifierConstantManaRegen()
    return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end