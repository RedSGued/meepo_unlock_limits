item_blade_mail_radiance_aeon_disk = class({})

function item_blade_mail_radiance_aeon_disk:GetIntrinsicModifierName()
	return "modifier_item_blade_mail_radiance_aeon_disk"
end

function item_blade_mail_radiance_aeon_disk:GetCastRange()
	return 700
end

function item_blade_mail_radiance_aeon_disk:OnSpellStart()
    EmitSoundOn("DOTA_Item.BladeMail.Activate", self:GetCaster())
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_blade_mail_radiance_aeon_disk_active", {duration = self:GetSpecialValueFor("duration")})
end

function item_blade_mail_radiance_aeon_disk:IsRefreshable()
	return false
end

function item_blade_mail_radiance_aeon_disk:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_blade_mail_radiance_aeon_disk = class({})

LinkLuaModifier("modifier_item_blade_mail_radiance_aeon_disk", "items/item_blade_mail_radiance_aeon_disk.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_blade_mail_radiance_aeon_disk_cooldown", "items/item_blade_mail_radiance_aeon_disk.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_blade_mail_radiance_aeon_disk_active", "items/item_blade_mail_radiance_aeon_disk.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_blade_mail_radiance_aeon_disk_aura", "items/item_blade_mail_radiance_aeon_disk.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_blade_mail_radiance_aeon_disk_aura_damage", "items/item_blade_mail_radiance_aeon_disk.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_blade_mail_radiance_aeon_disk:IsHidden()
	return true
end

function modifier_item_blade_mail_radiance_aeon_disk:IsDebuff()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk:IsPurgable()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_blade_mail_radiance_aeon_disk:IsStunDebuff()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk:RemoveOnDeath()
	return true
end

function modifier_item_blade_mail_radiance_aeon_disk:DestroyOnExpire()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk:OnCreated()
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.passive_reflection_pct = self:GetAbility():GetSpecialValueFor("passive_reflection_pct") / 100
	self.passive_reflection_constant = self:GetAbility():GetSpecialValueFor("passive_reflection_constant")
	self.evasion = self:GetAbility():GetSpecialValueFor("evasion")
	self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
	self.health_threshold_pct = self:GetAbility():GetSpecialValueFor("health_threshold_pct") / 100
	self.max_level = self:GetAbility():GetSpecialValueFor("max_level")
	self.buff_duration = self:GetAbility():GetSpecialValueFor("buff_duration")
	if not IsServer() then
		return
	end
	self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_blade_mail_radiance_aeon_disk_aura", {})
	local pcf = ParticleManager:CreateParticle("particles/items2_fx/radiance_owner.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_item_blade_mail_radiance_aeon_disk:OnDestroy()
	if not IsServer() then
		return
	end
	for _, mod in pairs(self:GetCaster():FindAllModifiersByName("modifier_item_blade_mail_radiance_aeon_disk_aura")) do
		if mod:GetAbility() == self:GetAbility() then
			mod:Destroy()
		end
	end
end

function modifier_item_blade_mail_radiance_aeon_disk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,

		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_item_blade_mail_radiance_aeon_disk:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_blade_mail_radiance_aeon_disk:GetModifierEvasion_Constant()
	return self.evasion
end

function modifier_item_blade_mail_radiance_aeon_disk:GetModifierHealthBonus()
	return self.bonus_health
end

function modifier_item_blade_mail_radiance_aeon_disk:GetModifierManaBonus()
	return self.bonus_mana
end

function modifier_item_blade_mail_radiance_aeon_disk:CustomOnAttackLanded(data)
	if data.target ~= self:GetParent() then return end
	if data.attacker:IsBuilding() then return end
	if data.target:GetTeamNumber() == data.attacker:GetTeamNumber() then return end
	if data and FlagExist(data.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) then return end
	ApplyDamage({
		victim = data.attacker,
		attacker = data.target,
		damage = self.passive_reflection_constant + data.damage * self.passive_reflection_pct,
		damage_type = data.damage_type,
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION,
		ability = self:GetAbility()
	})
end

function modifier_item_blade_mail_radiance_aeon_disk:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if not self:GetParent():HasModifier("modifier_item_blade_mail_radiance_aeon_disk_cooldown") and (self:GetParent():GetHealth() - data.damage) < self:GetParent():GetMaxHealth() * self.health_threshold_pct then
			EmitSoundOn("DOTA_Item.ComboBreaker", self:GetParent())
			self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_aeon_disk_buff", {duration = self.buff_duration})
			self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_blade_mail_radiance_aeon_disk_cooldown", {duration = self:GetAbility():GetSpecialValueFor("cooldown_duration")})
			self:GetAbility():SetLevel(min(self:GetAbility():GetLevel() + 1, self.max_level))
		end
	end
end

modifier_item_blade_mail_radiance_aeon_disk_aura = class({})
--Classifications template
function modifier_item_blade_mail_radiance_aeon_disk_aura:IsHidden()
	return true
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:IsDebuff()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:IsPurgable()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_blade_mail_radiance_aeon_disk_aura:IsStunDebuff()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:RemoveOnDeath()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:DestroyOnExpire()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_blade_mail_radiance_aeon_disk_aura:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:GetModifierAura()
	return "modifier_item_blade_mail_radiance_aeon_disk_aura_damage"
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:GetAuraDuration()
	return 0.5
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_blade_mail_radiance_aeon_disk_aura:GetAuraSearchFlags()
	return 0
end

modifier_item_blade_mail_radiance_aeon_disk_aura_damage = class({})
--Classifications template
function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:IsHidden()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:IsDebuff()
	return true
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:IsPurgable()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:IsStunDebuff()
	return false
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:RemoveOnDeath()
	return true
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:DestroyOnExpire()
	return true
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:OnCreated()
	self.blind_pct = self:GetAbility():GetSpecialValueFor("blind_pct") * math.max(self:GetStackCount(), 1)
	if not IsServer() then
		return
	end
	if self:GetAuraOwner():IsIllusion() then
		self.damage = self:GetAbility():GetSpecialValueFor("aura_damage_illusions")
	else
		self.damage = self:GetAbility():GetSpecialValueFor("aura_damage")
	end
	if self:GetParent():IsIllusion() then
		self.damage = self.damage * 1.5
	end
	self.damage_table = {
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	}
	self:StartIntervalThink(1)
	Timers:CreateTimer(0.03,function()
		if self:IsNull() then
			return
		end
		local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
		if c > 1 then
			self:SetStackCount(c)
		else
			self:SetStackCount(0)
		end
		return FrameTime()
	end)
	self.pcf = ParticleManager:CreateParticle("particles/items2_fx/radiance.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetCaster():GetAbsOrigin())
	self:AddParticle(self.pcf, false, false, -1, false, false)
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:OnIntervalThink()
	self.damage_table.damage = self.damage * math.max(self:GetStackCount(), 1)
	ApplyDamage(self.damage_table)
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetCaster():GetAbsOrigin())
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
	}
end

function modifier_item_blade_mail_radiance_aeon_disk_aura_damage:GetModifierMiss_Percentage()
	return self.blind_pct
end

modifier_item_blade_mail_radiance_aeon_disk_active = class({})
function modifier_item_blade_mail_radiance_aeon_disk_active:IsHidden() return false end
function modifier_item_blade_mail_radiance_aeon_disk_active:IsDebuff() return false end
function modifier_item_blade_mail_radiance_aeon_disk_active:IsPurgable() return false end
function modifier_item_blade_mail_radiance_aeon_disk_active:IsPurgeException() return false end
function modifier_item_blade_mail_radiance_aeon_disk_active:IsStunDebuff() return false end
function modifier_item_blade_mail_radiance_aeon_disk_active:RemoveOnDeath() return true end
function modifier_item_blade_mail_radiance_aeon_disk_active:DestroyOnExpire() return true end

function modifier_item_blade_mail_radiance_aeon_disk_active:OnCreated()
	self.active_reflection_pct = self:GetAbility():GetSpecialValueFor("active_reflection_pct")/100
	if not IsServer() then return end
	local pcf = ParticleManager:CreateParticle("particles/items_fx/blademail.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_item_blade_mail_radiance_aeon_disk_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_item_blade_mail_radiance_aeon_disk_active:GetModifierIncomingDamage_Percentage(data)
	if data.target ~= self:GetParent() then return end
	if data.attacker:IsBuilding() then return end
	if data.target:GetTeamNumber() == data.attacker:GetTeamNumber() then return end
	if data and FlagExist(data.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) then return end
    EmitSoundOn("DOTA_Item.BladeMail.Damage", self:GetCaster())
	ApplyDamage({
		victim = data.attacker,
		attacker = data.target,
		damage = data.damage * self.active_reflection_pct,
		damage_type = data.damage_type,
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION,
		ability = self:GetAbility()
	})
	return -100
end

function modifier_item_blade_mail_radiance_aeon_disk_active:GetModifierDamageOutgoing_Percentage(data)
	if data and data.target and data.target:IsBuilding() then
		return -100
	end
end

modifier_item_blade_mail_radiance_aeon_disk_cooldown = class({})
function modifier_item_blade_mail_radiance_aeon_disk_cooldown:IsHidden() return false end
function modifier_item_blade_mail_radiance_aeon_disk_cooldown:IsDebuff() return false end
function modifier_item_blade_mail_radiance_aeon_disk_cooldown:IsPurgable() return false end
function modifier_item_blade_mail_radiance_aeon_disk_cooldown:IsPurgeException() return false end
function modifier_item_blade_mail_radiance_aeon_disk_cooldown:IsStunDebuff() return false end
function modifier_item_blade_mail_radiance_aeon_disk_cooldown:RemoveOnDeath() return false end
function modifier_item_blade_mail_radiance_aeon_disk_cooldown:DestroyOnExpire() return true end