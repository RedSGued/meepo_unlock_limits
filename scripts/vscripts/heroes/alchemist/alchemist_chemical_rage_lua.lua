alchemist_chemical_rage_lua = class({})

function alchemist_chemical_rage_lua:Spawn()
	if not IsServer() then return end
	Timers:CreateTimer(1,function()
		local abi = self:GetCaster():AddAbility("alchemist_chemical_rage")
		if abi then
			abi:SetHidden(true)
			abi:SetLevel(1)
		end
	end)
end

function alchemist_chemical_rage_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_PASSIVE
	end
	return DOTA_ABILITY_BEHAVIOR_NO_TARGET
end

function alchemist_chemical_rage_lua:GetManaCost(iLevel)
	if self:bIsUpgraded() then
		return 0
	end
	return self.BaseClass.GetManaCost(self, iLevel)
end

function alchemist_chemical_rage_lua:OnSpellStart()
	print(self:GetCaster():FindAbilityByName("alchemist_chemical_rage")~=nil)
	-- self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_alchemist_chemical_rage_lua", {duration = self:GetSpecialValueFor("duration")})
	self:GetCaster():Purge( false, true, false, false, false )
	local transformation_time = self:GetSpecialValueFor("transformation_time")
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_alchemist_chemical_rage_transform", {duration = transformation_time})
	EmitSoundOn("Hero_Alchemist.ChemicalRage.Cast", self:GetCaster())
end

function alchemist_chemical_rage_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "alchemist_chemical_rage_30lvl"
    end
    return "alchemist_chemical_rage"
end

function alchemist_chemical_rage_lua:GetIntrinsicModifierName()
	if self:bIsUpgraded() then
		return "modifier_alchemist_chemical_rage_lua"
	end
end

function alchemist_chemical_rage_lua:OnUpgrade()
	if self:bIsUpgraded() then
		self:GetCaster():RemoveModifierByName("modifier_alchemist_chemical_rage_lua")
		self:RefreshIntrinsicModifier()
	end
end

LinkLuaModifier("modifier_alchemist_chemical_rage_lua", "heroes/alchemist/alchemist_chemical_rage_lua", LUA_MODIFIER_MOTION_NONE)

modifier_alchemist_chemical_rage_lua = class({})
--Classifications template
function modifier_alchemist_chemical_rage_lua:IsHidden()
	return false
end

function modifier_alchemist_chemical_rage_lua:IsDebuff()
	return false
end

function modifier_alchemist_chemical_rage_lua:IsPurgable()
	return false
end

function modifier_alchemist_chemical_rage_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_alchemist_chemical_rage_lua:IsStunDebuff()
	return false
end

function modifier_alchemist_chemical_rage_lua:RemoveOnDeath()
	return self:GetAbility():bIsUpgraded()
end

function modifier_alchemist_chemical_rage_lua:DestroyOnExpire()
	return true
end

function modifier_alchemist_chemical_rage_lua:OnCreated()
	if not IsServer() then
		return
	end
	ProjectileManager:ProjectileDodge( self:GetParent() )
	self:GetParent():Purge( false, true, false, false, false )

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_alchemist/alchemist_chemical_rage.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
	self:AddParticle(effect_cast,false, false, -1, false, false)
	EmitSoundOn( "Hero_Alchemist.ChemicalRage", self:GetParent() )

	-- local transformation_time = self:GetAbility():GetSpecialValueFor("transformation_time")
	-- self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_alchemist_chemical_rage_transform", {duration = transformation_time})

	self:GetParent():StartGesture(ACT_DOTA_ALCHEMIST_CHEMICAL_RAGE_START)
end

function modifier_alchemist_chemical_rage_lua:OnRefresh()
	if not IsServer() then
		return
	end
	ProjectileManager:ProjectileDodge( self:GetParent() )
	self:GetParent():Purge( false, true, false, false, false )
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_alchemist/alchemist_chemical_rage.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
	self:AddParticle(effect_cast,false, false, -1, false, false)
	EmitSoundOn( "Hero_Alchemist.ChemicalRage", self:GetParent() )

	-- local transformation_time = self:GetAbility():GetSpecialValueFor("transformation_time")
	-- self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_alchemist_chemical_rage_transform", {duration = transformation_time})

	self:GetParent():StartGesture(ACT_DOTA_ALCHEMIST_CHEMICAL_RAGE_START)
end

function modifier_alchemist_chemical_rage_lua:OnDestroy()
	if not IsServer() then
		return
	end
	self:GetParent():FadeGesture(ACT_DOTA_ALCHEMIST_CHEMICAL_RAGE_START)
	self:GetParent():StartGesture(ACT_DOTA_ALCHEMIST_CHEMICAL_RAGE_END)
end

function modifier_alchemist_chemical_rage_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS
	}
end

function modifier_alchemist_chemical_rage_lua:GetModifierBaseAttackTimeConstant()
	return self:GetAbility():GetSpecialValueFor("base_attack_time")
end

function modifier_alchemist_chemical_rage_lua:GetModifierConstantHealthRegen()
	return self:GetAbility():GetSpecialValueFor("bonus_health_regen")
end

function modifier_alchemist_chemical_rage_lua:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_movespeed")
end

function modifier_alchemist_chemical_rage_lua:GetActivityTranslationModifiers()
	return "chemical_rage"
end

function modifier_alchemist_chemical_rage_lua:GetHeroEffectName()
	return "particles/units/heroes/hero_alchemist/alchemist_chemical_rage_hero_effect.vpcf"
end