item_bloodstone_lua = class({})

function item_bloodstone_lua:OnSpellStart()
	if self:GetCaster():HasModifier("modifier_item_bloodstone_lua_active_cooldown") then return end
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_bloodstone_lua_active", {duration = self:GetSpecialValueFor("buff_duration")})
	self:GetCaster():Purge(false, true, false, false, false)
end

function item_bloodstone_lua:GetIntrinsicModifierName()
	return "modifier_item_bloodstone_lua"
end

LinkLuaModifier("modifier_item_bloodstone_lua", "items/item_bloodstone_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_bloodstone_lua_active", "items/item_bloodstone_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_bloodstone_lua_active_cooldown", "items/item_bloodstone_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_bloodstone_lua_aura", "items/item_bloodstone_lua.lua", LUA_MODIFIER_MOTION_NONE)

modifier_item_bloodstone_lua = class({})
function modifier_item_bloodstone_lua:IsHidden() return true end
function modifier_item_bloodstone_lua:IsDebuff() return false end
function modifier_item_bloodstone_lua:IsPurgable() return false end
function modifier_item_bloodstone_lua:IsPurgeException() return false end
function modifier_item_bloodstone_lua:IsStunDebuff() return false end
function modifier_item_bloodstone_lua:RemoveOnDeath() return false end
function modifier_item_bloodstone_lua:DestroyOnExpire() return false end

function modifier_item_bloodstone_lua:OnCreated()
	self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
	self.bonus_mp_regen = self:GetAbility():GetSpecialValueFor("bonus_mp_regen")
	self.bonus_hp_regen = self:GetAbility():GetSpecialValueFor("bonus_hp_regen")
	self.bonus_intellect = self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.spell_lifesteal = self:GetAbility():GetSpecialValueFor("spell_lifesteal") / 100
	self.lifesteal_while_active = self:GetAbility():GetSpecialValueFor("spell_lifesteal_while_active") / 100
	if not IsServer() then return end
end

function modifier_item_bloodstone_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_item_bloodstone_lua:GetModifierHealthBonus()
	return self.bonus_health
end

function modifier_item_bloodstone_lua:GetModifierManaBonus()
	return self.bonus_mana 
end

function modifier_item_bloodstone_lua:GetModifierConstantManaRegen()
	return self.bonus_mp_regen
end

function modifier_item_bloodstone_lua:GetModifierConstantHealthRegen()
	return self.bonus_hp_regen
end

function modifier_item_bloodstone_lua:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_bloodstone_lua:IsAura()
	return true
end

function modifier_item_bloodstone_lua:GetModifierAura()
	return "modifier_item_bloodstone_lua_aura"
end

function modifier_item_bloodstone_lua:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_bloodstone_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_bloodstone_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_bloodstone_lua:GetAuraSearchFlags()
	return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_item_bloodstone_lua:CustomOnTakeDamage(data)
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

	if self:GetParent():HasModifier("modifier_item_bloodstone_lua_active") then
		lifesteal = self.lifesteal_while_active
	end

	local heal = data.damage * lifesteal

	self:GetParent():Heal(heal, self:GetAbility())

	if self:GetParent():HasModifier("modifier_item_bloodstone_lua_active") then
		SendOverheadEventMessage(self:GetParent(), 10, self:GetParent(), heal, nil)
	end

	local particle = ParticleManager:CreateParticle( "particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
	ParticleManager:ReleaseParticleIndex( particle )
end

modifier_item_bloodstone_lua_active = class({})
function modifier_item_bloodstone_lua_active:IsHidden() return false end
function modifier_item_bloodstone_lua_active:IsDebuff() return false end
function modifier_item_bloodstone_lua_active:IsPurgable() return false end
function modifier_item_bloodstone_lua_active:IsPurgeException() return false end
function modifier_item_bloodstone_lua_active:IsStunDebuff() return false end
function modifier_item_bloodstone_lua_active:RemoveOnDeath() return true end
function modifier_item_bloodstone_lua_active:DestroyOnExpire() return true end

function modifier_item_bloodstone_lua_active:OnCreated()
	if not IsServer() then return end
	local particle = ParticleManager:CreateParticle("particles/items_fx/bloodstone_heal.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(particle, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(particle, 6, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	self:AddParticle(particle, false, false, -1, false, false)
end

modifier_item_bloodstone_lua_active_cooldown = class({})
function modifier_item_bloodstone_lua_active_cooldown:IsHidden() return false end
function modifier_item_bloodstone_lua_active_cooldown:IsDebuff() return false end
function modifier_item_bloodstone_lua_active_cooldown:IsPurgable() return false end
function modifier_item_bloodstone_lua_active_cooldown:IsPurgeException() return false end
function modifier_item_bloodstone_lua_active_cooldown:IsStunDebuff() return false end
function modifier_item_bloodstone_lua_active_cooldown:RemoveOnDeath() return false end
function modifier_item_bloodstone_lua_active_cooldown:DestroyOnExpire() return true end

modifier_item_bloodstone_lua_aura = class({})
function modifier_item_bloodstone_lua_aura:IsHidden() return true end
function modifier_item_bloodstone_lua_aura:IsDebuff() return true end
function modifier_item_bloodstone_lua_aura:IsPurgable() return false end
function modifier_item_bloodstone_lua_aura:IsPurgeException() return false end
function modifier_item_bloodstone_lua_aura:IsStunDebuff() return false end
function modifier_item_bloodstone_lua_aura:RemoveOnDeath() return true end
function modifier_item_bloodstone_lua_aura:DestroyOnExpire() return true end

function modifier_item_bloodstone_lua_aura:DeclareFunctions()
	return { MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE }
end

function modifier_item_bloodstone_lua_aura:GetModifierIncomingDamage_Percentage()
	return self:GetAbility():GetSpecialValueFor("aura_spell_vulnerability")
end

function modifier_item_bloodstone_lua_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

function modifier_item_bloodstone_lua_aura:GetModifierIncomingDamage_Percentage()
	return self.vulnerability
end