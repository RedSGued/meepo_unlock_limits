LinkLuaModifier( "modifier_enigma_malefice_lua", "heroes/enigma/enigma_malefice_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_enigma_malefice_lua_effect", "heroes/enigma/enigma_malefice_lua.lua", LUA_MODIFIER_MOTION_NONE )

enigma_malefice_lua = class({})

function enigma_malefice_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "enigma_malefice_30lvl"
	end
	return "enigma_malefice"
end

function enigma_malefice_lua:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	
	caster:EmitSound( "Hero_Enigma.Malefice" )
	if target:TriggerSpellAbsorb(self) then return end
	target:AddNewModifier(caster, self, "modifier_enigma_malefice_lua_effect", {duration = 1})
	
	if self:bIsUpgraded() then
		local mod = self:GetCaster():FindModifierByName("modifier_enigma_malefice_lua")
		if mod then
			mod:IncrementStackCount()
		end
	end
end

function enigma_malefice_lua:GetIntrinsicModifierName()
	return "modifier_enigma_malefice_lua"
end

modifier_enigma_malefice_lua = class({})
--Classifications template
function modifier_enigma_malefice_lua:IsHidden()
	return self:GetStackCount() == 0
end

function modifier_enigma_malefice_lua:IsDebuff()
	return false
end

function modifier_enigma_malefice_lua:IsPurgable()
	return false
end

function modifier_enigma_malefice_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_enigma_malefice_lua:IsStunDebuff()
	return false
end

function modifier_enigma_malefice_lua:RemoveOnDeath()
	return false
end

function modifier_enigma_malefice_lua:DestroyOnExpire()
	return false
end

function modifier_enigma_malefice_lua:OnCreated()
	if not IsServer() then
		return
	end
	self:SetStackCount(0)
end

modifier_enigma_malefice_lua_effect = class({})

function modifier_enigma_malefice_lua_effect:OnCreated()
	self.damage = self:GetAbility():GetSpecialValueFor("damage")
	local total_instances = (self:GetAbility():GetSpecialValueFor("stun_instances") + self:GetCaster():GetModifierStackCount("modifier_enigma_malefice_lua", self:GetCaster()))
	self.duration = self:GetAbility():GetSpecialValueFor("tick_rate") * total_instances
	self.tick = self:GetAbility():GetSpecialValueFor("tick_rate")
	self.stun = self:GetAbility():GetSpecialValueFor("stun_duration")
	if IsServer() then
		self.enigma_demonic_conversion_lua = self:GetCaster():FindAbilityByName("enigma_demonic_conversion_lua")
		self:SetDuration(self.duration, true)
		self:Malefice()
		self:StartIntervalThink( self.tick )
	end
end

function modifier_enigma_malefice_lua_effect:OnRefresh()
	self.damage = self:GetAbility():GetSpecialValueFor("damage")
	local total_instances = (self:GetAbility():GetSpecialValueFor("stun_instances") + self:GetCaster():GetModifierStackCount("modifier_enigma_malefice_lua", self:GetCaster()))
	self.duration = self:GetAbility():GetSpecialValueFor("tick_rate") * total_instances
	self.tick = self:GetAbility():GetSpecialValueFor("tick_rate")
	self.stun = self:GetAbility():GetSpecialValueFor("stun_duration")
	if IsServer() then
		self.enigma_demonic_conversion_lua = self:GetCaster():FindAbilityByName("enigma_demonic_conversion_lua")
		self:SetDuration(self.duration, true)
		self:Malefice()
		self:StartIntervalThink( self.tick )
	end
end

function modifier_enigma_malefice_lua_effect:OnIntervalThink()
	self:Malefice()
end

function modifier_enigma_malefice_lua_effect:OnDestroy()
	if IsServer() then self:Malefice() end
end

function modifier_enigma_malefice_lua_effect:Malefice()
	local caster = self:GetCaster()
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	local position = parent:GetAbsOrigin()
	parent:EmitSound("Hero_Enigma.MaleficeTick")

	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self:GetAbility()
	})
	self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self.stun * (1 - self:GetParent():GetStatusResistance())})
	if self:GetCaster():HasShard() and self.enigma_demonic_conversion_lua:GetLevel() > 0 then
		self.enigma_demonic_conversion_lua:CreateEidolon(position, 1, false)
	end
end

function modifier_enigma_malefice_lua_effect:GetEffectName()
	return "particles/units/heroes/hero_enigma/enigma_malefice.vpcf"
end

function modifier_enigma_malefice_lua_effect:GetStatusEffectName()
	return "particles/status_fx/status_effect_enigma_malefice.vpcf"
end

function modifier_enigma_malefice_lua_effect:StatusEffectPriority()
	return 1
end