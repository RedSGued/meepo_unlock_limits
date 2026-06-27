item_bloodstone_x3 = class({})

function item_bloodstone_x3:OnSpellStart()
	if self:GetCaster():HasModifier("modifier_item_bloodstone_x3_active_cooldown") then return end

	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_bloodstone_x3_active", {duration = self:GetSpecialValueFor("buff_duration")})
end

function item_bloodstone_x3:GetIntrinsicModifierName()
	return "modifier_item_bloodstone_x3"
end

function item_bloodstone_x3:IsRefreshable()
	return false
end

function item_bloodstone_x3:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

LinkLuaModifier("modifier_item_bloodstone_x3", "items/item_bloodstone_x3.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_bloodstone_x3_active", "items/item_bloodstone_x3.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_bloodstone_x3_active_cooldown", "items/item_bloodstone_x3.lua", LUA_MODIFIER_MOTION_NONE)

modifier_item_bloodstone_x3 = class({})
function modifier_item_bloodstone_x3:IsHidden() return true end
function modifier_item_bloodstone_x3:IsDebuff() return false end
function modifier_item_bloodstone_x3:IsPurgable() return false end
function modifier_item_bloodstone_x3:IsPurgeException() return false end
function modifier_item_bloodstone_x3:IsStunDebuff() return false end
function modifier_item_bloodstone_x3:RemoveOnDeath() return false end
function modifier_item_bloodstone_x3:DestroyOnExpire() return false end

function modifier_item_bloodstone_x3:OnCreated()
	self.bonus_aoe = self:GetAbility():GetSpecialValueFor("bonus_aoe")
	self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
	self.bonus_mp_regen = self:GetAbility():GetSpecialValueFor("bonus_mp_regen")
	self.lifesteal_multiplier = self:GetAbility():GetSpecialValueFor("lifesteal_multiplier")
	self.spell_lifesteal = self:GetAbility():GetSpecialValueFor("spell_lifesteal") / 100
	if not IsServer() then return end
end

function modifier_item_bloodstone_x3:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_item_bloodstone_x3:GetAOEIncrease_Constant()
	return self.bonus_aoe
end

function modifier_item_bloodstone_x3:GetModifierHealthBonus()
	return self.bonus_health
end

function modifier_item_bloodstone_x3:GetModifierManaBonus()
	return self.bonus_mana 
end

function modifier_item_bloodstone_x3:GetModifierConstantManaRegen()
	return self.bonus_mp_regen
end

function modifier_item_bloodstone_x3:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then return end
	if data.attacker ~= self:GetParent() then return end
	if data.inflictor == nil then return end
	if self:GetParent():IsIllusion() then return end
	if not data.unit then return end
	if bit.band(data.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then return end
	if data.unit:IsIllusion() then return end

	local lifesteal = self.spell_lifesteal

	if not data.unit:IsHero() then
		lifesteal = self.lifesteal_creep
	end


	if self:GetParent():HasModifier("modifier_item_bloodstone_x3_active") then
		lifesteal = lifesteal * self.lifesteal_multiplier	
	end

	local heal = data.damage * lifesteal


	self:GetParent():Heal(heal, self:GetAbility())


	if self:GetParent():HasModifier("modifier_item_bloodstone_x3_active") then
		SendOverheadEventMessage(self:GetParent(), 10, self:GetParent(), heal, nil)
	end


	local particle = ParticleManager:CreateParticle( "particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
	ParticleManager:ReleaseParticleIndex( particle )
end

modifier_item_bloodstone_x3_active = class({})
function modifier_item_bloodstone_x3_active:IsHidden() return false end
function modifier_item_bloodstone_x3_active:IsDebuff() return false end
function modifier_item_bloodstone_x3_active:IsPurgable() return false end
function modifier_item_bloodstone_x3_active:IsPurgeException() return false end
function modifier_item_bloodstone_x3_active:IsStunDebuff() return false end
function modifier_item_bloodstone_x3_active:RemoveOnDeath() return true end
function modifier_item_bloodstone_x3_active:DestroyOnExpire() return true end

function modifier_item_bloodstone_x3_active:OnCreated()
	if not IsServer() then return end
	local particle = ParticleManager:CreateParticle("particles/items_fx/bloodstone_heal.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(particle, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(particle, 6, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_item_bloodstone_x3_active:GetAOEIncrease_Percentage()
	return 100
end

modifier_item_bloodstone_x3_active_cooldown = class({})
function modifier_item_bloodstone_x3_active_cooldown:IsHidden() return false end
function modifier_item_bloodstone_x3_active_cooldown:IsDebuff() return false end
function modifier_item_bloodstone_x3_active_cooldown:IsPurgable() return false end
function modifier_item_bloodstone_x3_active_cooldown:IsPurgeException() return false end
function modifier_item_bloodstone_x3_active_cooldown:IsStunDebuff() return false end
function modifier_item_bloodstone_x3_active_cooldown:RemoveOnDeath() return false end
function modifier_item_bloodstone_x3_active_cooldown:DestroyOnExpire() return true end