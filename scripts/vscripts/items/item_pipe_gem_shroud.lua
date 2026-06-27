item_pipe_gem_shroud = class({})

function item_pipe_gem_shroud:GetIntrinsicModifierName()
	return "modifier_item_pipe_gem_shroud"
end

function item_pipe_gem_shroud:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_pipe_gem_shroud_gem", {duration = self:GetSpecialValueFor("barrier_duration")})
    self:GetCaster():EmitSound("DOTA_Item.Pipe.Activate")
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("barrier_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self, "modifier_item_pipe_gem_shroud_barrier", {duration = self:GetSpecialValueFor("barrier_duration")})
    end
end

function item_pipe_gem_shroud:IsRefreshable()
	return false
end

function item_pipe_gem_shroud:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_pipe_gem_shroud = class({})

LinkLuaModifier("modifier_item_pipe_gem_shroud", "items/item_pipe_gem_shroud.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_pipe_gem_shroud_effect", "items/item_pipe_gem_shroud.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_pipe_gem_shroud_aura", "items/item_pipe_gem_shroud.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_pipe_gem_shroud_gem", "items/item_pipe_gem_shroud.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_pipe_gem_shroud_barrier", "items/item_pipe_gem_shroud.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_pipe_gem_shroud:IsHidden()
	return true
end

function modifier_item_pipe_gem_shroud:IsDebuff()
	return false
end

function modifier_item_pipe_gem_shroud:IsPurgable()
	return false
end

function modifier_item_pipe_gem_shroud:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_pipe_gem_shroud:IsStunDebuff()
	return false
end

function modifier_item_pipe_gem_shroud:RemoveOnDeath()
	return false
end

function modifier_item_pipe_gem_shroud:DestroyOnExpire()
	return false
end

function modifier_item_pipe_gem_shroud:OnCreated()
	self.magic_resistance = 80
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.health_regen = self:GetAbility():GetSpecialValueFor("health_regen")
	if not IsServer() then
		return
	end
	self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_pipe_gem_shroud_effect", {})
	-- self.gem_mod = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_pipe_gem_shroud_gem", {})
end

function modifier_item_pipe_gem_shroud:OnDestroy()
	if not IsServer() then return end
	if self.gem_mod then
		self.gem_mod:Destroy()
	end
end

function modifier_item_pipe_gem_shroud:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,

		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT

	}
end

function modifier_item_pipe_gem_shroud:GetModifierMagicalResistanceBonus()
	return self.magic_resistance
end

function modifier_item_pipe_gem_shroud:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

function modifier_item_pipe_gem_shroud:GetModifierHealthBonus()
	return self.bonus_health
end

function modifier_item_pipe_gem_shroud:GetModifierConstantHealthRegen()
    return self.health_regen
end

modifier_item_pipe_gem_shroud_effect = class({})
--Classifications template
function modifier_item_pipe_gem_shroud_effect:IsHidden()
	return self:GetStackCount() == 0
end

function modifier_item_pipe_gem_shroud_effect:IsDebuff()
	return false
end

function modifier_item_pipe_gem_shroud_effect:IsPurgable()
	return false
end

function modifier_item_pipe_gem_shroud_effect:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_pipe_gem_shroud_effect:IsStunDebuff()
	return false
end

function modifier_item_pipe_gem_shroud_effect:RemoveOnDeath()
	return false
end

function modifier_item_pipe_gem_shroud_effect:DestroyOnExpire()
	return false
end

function modifier_item_pipe_gem_shroud_effect:OnCreated()
	if not IsServer() then
		return
	end
	self:SetStackCount(0)
	self.stack_threshold = self:GetAbility():GetSpecialValueFor("stack_threshold")
	self.stack_duration = self:GetAbility():GetSpecialValueFor("stack_duration")
	self.stack_resist = self:GetAbility():GetSpecialValueFor("stack_resist")
	self.mana_restore_pct = self:GetAbility():GetSpecialValueFor("mana_restore_pct")
	self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
	self.damage = 0
	self.stack_table = {}
	self:OnIntervalThink()
	self:StartIntervalThink(FrameTime())
end

function modifier_item_pipe_gem_shroud_effect:OnIntervalThink()
	while self.stack_table[1] and (self.stack_table[1] + self.stack_duration) <= GameRules:GetDOTATime(false, false) do
		table.remove(self.stack_table, 1)
		if #self.stack_table < (self.max_stacks * self.shrouds_count) then
			self:SetStackCount(math.min(#self.stack_table, self.max_stacks * self.shrouds_count))
		end
	end
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c >= 1 then
        self.shrouds_count = c
    else
        self:Destroy()
    end
end

function modifier_item_pipe_gem_shroud_effect:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
	}
end

function modifier_item_pipe_gem_shroud_effect:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if data.damage_type == DAMAGE_TYPE_MAGICAL then
			self.damage = self.damage + data.original_damage
			self:GetParent():GiveMana(data.original_damage * self.mana_restore_pct * 0.01)
			while self.damage > self.stack_threshold do
				table.insert(self.stack_table, GameRules:GetDOTATime(false, false))
				self:SetStackCount(math.min(#self.stack_table, self.max_stacks * self.shrouds_count))
				self.damage = self.damage - self.stack_threshold
			end
		end
	end
end

function modifier_item_pipe_gem_shroud_effect:GetModifierMagicalResistanceBonus()
	return self:GetAbility():GetSpecialValueFor("stack_resist") * self:GetStackCount()
end







--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_pipe_gem_shroud:IsAura()
    return not self:GetParent():IsIllusion()
end

function modifier_item_pipe_gem_shroud:GetModifierAura()
    return "modifier_item_pipe_gem_shroud_aura"
end

function modifier_item_pipe_gem_shroud:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_pipe_gem_shroud:GetAuraDuration()
    return 0.5
end

function modifier_item_pipe_gem_shroud:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_pipe_gem_shroud:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_pipe_gem_shroud:GetAuraSearchFlags()
    return 0
end

modifier_item_pipe_gem_shroud_aura = class({})
--Classifications template
function modifier_item_pipe_gem_shroud_aura:IsHidden()
    return false
end

function modifier_item_pipe_gem_shroud_aura:IsDebuff()
    return false
end

function modifier_item_pipe_gem_shroud_aura:IsPurgable()
    return false
end

function modifier_item_pipe_gem_shroud_aura:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_pipe_gem_shroud_aura:IsStunDebuff()
    return false
end

function modifier_item_pipe_gem_shroud_aura:RemoveOnDeath()
    return true
end

function modifier_item_pipe_gem_shroud_aura:DestroyOnExpire()
    return true
end

function modifier_item_pipe_gem_shroud_aura:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_pipe_gem_shroud_aura:OnCreated()
	self.aura_health_regen = self:GetAbility():GetSpecialValueFor("aura_health_regen")
	self.magic_resistance_aura = self:GetAbility():GetSpecialValueFor("magic_resistance_aura")
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_pipe_gem_shroud_aura:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_pipe_gem_shroud_aura:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_item_pipe_gem_shroud_aura:GetModifierConstantHealthRegen()
    return self.magic_resistance_aura * math.max(self:GetStackCount(), 1)
end

function modifier_item_pipe_gem_shroud_aura:GetModifierMagicalResistanceBonus()
    return self.magic_resistance_aura * math.max(self:GetStackCount(), 1)
end

modifier_item_pipe_gem_shroud_gem = class({})

function modifier_item_pipe_gem_shroud_gem:IsHidden()
	return false
end

function modifier_item_pipe_gem_shroud_gem:IsPurgable()
	return false
end

function modifier_item_pipe_gem_shroud_gem:RemoveOnDeath()
	return false
end

function modifier_item_pipe_gem_shroud_gem:GetTexture()
    return "item_gem"
end

function modifier_item_pipe_gem_shroud_gem:IsAura()
    return true
end

function modifier_item_pipe_gem_shroud_gem:GetAuraRadius()
    return 1200
end

function modifier_item_pipe_gem_shroud_gem:GetModifierAura()
    return "modifier_truesight"
end
   
function modifier_item_pipe_gem_shroud_gem:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_pipe_gem_shroud_gem:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

function modifier_item_pipe_gem_shroud_gem:GetAuraSearchType()
    return DOTA_UNIT_TARGET_ALL
end

function modifier_item_pipe_gem_shroud_gem:GetAuraDuration()
    return 0.1
end

modifier_item_pipe_gem_shroud_barrier = class({})
--Classifications template
function modifier_item_pipe_gem_shroud_barrier:IsHidden()
    return false
end

function modifier_item_pipe_gem_shroud_barrier:IsDebuff()
    return false
end

function modifier_item_pipe_gem_shroud_barrier:IsPurgable()
    return true
end

function modifier_item_pipe_gem_shroud_barrier:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_pipe_gem_shroud_barrier:IsStunDebuff()
    return false
end

function modifier_item_pipe_gem_shroud_barrier:RemoveOnDeath()
    return true
end

function modifier_item_pipe_gem_shroud_barrier:DestroyOnExpire()
    return true
end

function modifier_item_pipe_gem_shroud_barrier:OnCreated()
    if not IsServer() then
        return
    end
    self.barrier_max = self:GetAbility():GetSpecialValueFor("barrier_block")
    self.barrier_block = self:GetAbility():GetSpecialValueFor("barrier_block")
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
end

function modifier_item_pipe_gem_shroud_barrier:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_item_pipe_gem_shroud_barrier:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_item_pipe_gem_shroud_barrier:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_pipe_gem_shroud_barrier:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_SPELL_DAMAGE_CONSTANT
	}
end

function modifier_item_pipe_gem_shroud_barrier:GetModifierIncomingSpellDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
	if keys.damage_type == DAMAGE_TYPE_MAGICAL then
		if keys.original_damage >= self.barrier_block then
			self:Destroy()
            return self.barrier_block * (-1)
		else
			self.barrier_block = self.barrier_block - keys.original_damage
            self:SendBuffRefreshToClients()
			return keys.original_damage * (-1)
		end
	end
end