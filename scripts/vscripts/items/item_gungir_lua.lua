LinkLuaModifier( "modifier_item_gungir_lua", "items/item_gungir_lua.lua", LUA_MODIFIER_MOTION_NONE )

item_gungir_lua = class({})

function item_gungir_lua:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function item_gungir_lua:OnSpellStart()
    local radius = self:GetSpecialValueFor("radius")
    local pos = self:GetCursorPosition()
    local info = {
        Target = target,
        Source = self:GetCaster(),
        Ability = self,
        EffectName = "particles/items3_fx/gleipnir_projectile.vpcf",
        iMoveSpeed = 1900,
        vSourceLoc= self:GetCaster():GetAbsOrigin(),
        bDodgeable = true
    }
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), pos, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, 0, FIND_ANY_ORDER, false)
	for _,enemy in pairs(enemies) do
        info.Target = enemy
        ProjectileManager:CreateTrackingProjectile(info)
	end	
    self:GetCaster():EmitSound("Item.Gleipnir.Cast")
end

function item_gungir_lua:OnProjectileHit(target, vLocation)
    if target == nil then return end
    local duration = self:GetSpecialValueFor("duration")
    target:EmitSound("Item.Gleipnir.Target")
	target:AddNewModifier(self:GetCaster(), self, "modifier_gungnir_debuff", {duration = duration})
end

function item_gungir_lua:GetIntrinsicModifierName()
	return "modifier_item_gungir_lua"
end

modifier_item_gungir_lua = class({})
function modifier_item_gungir_lua:IsHidden() return true end
function modifier_item_gungir_lua:IsDebuff() return false end
function modifier_item_gungir_lua:IsPurgable() return false end
function modifier_item_gungir_lua:IsPurgeException() return false end
function modifier_item_gungir_lua:IsStunDebuff() return false end
function modifier_item_gungir_lua:RemoveOnDeath() return false end
function modifier_item_gungir_lua:DestroyOnExpire() return false end

function modifier_item_gungir_lua:OnCreated()
	self.bonus_aoe = self:GetAbility():GetSpecialValueFor("bonus_aoe")
	self.bonus_hp = self:GetAbility():GetSpecialValueFor("bonus_hp")
	self.bonus_intellect = self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
end

function modifier_item_gungir_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS
	}
end

function modifier_item_gungir_lua:GetAOEIncrease_Constant()
	return self.bonus_aoe * self:GetParent():GetCountItemsInInventoryAndBackpack(self:GetAbility())
end

function modifier_item_gungir_lua:GetModifierHealthBonus()
	return self.bonus_hp
end

function modifier_item_gungir_lua:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_gungir_lua:GetModifierManaBonus()
	return self.bonus_mana
end