
item_assault_black_king_bar_platemail = class({})

function item_assault_black_king_bar_platemail:GetIntrinsicModifierName()
	return "modifier_item_assault_black_king_bar_platemail"
end

function item_assault_black_king_bar_platemail:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_assault_black_king_bar_platemail_immune_duration", {duration = self:GetSpecialValueFor("active_duration")})
end

modifier_item_assault_black_king_bar_platemail_immune_duration = class({})
function modifier_item_assault_black_king_bar_platemail_immune_duration:IsHidden() return true end
function modifier_item_assault_black_king_bar_platemail_immune_duration:IsPurgable() return false end
function modifier_item_assault_black_king_bar_platemail_immune_duration:IsPurgeException() return false end
function modifier_item_assault_black_king_bar_platemail_immune_duration:OnCreated()
    if not IsServer() then return end
    self:GetAbility().debuff_immune = true
end
function modifier_item_assault_black_king_bar_platemail_immune_duration:OnDestroy()
    if not IsServer() then return end
    self:GetAbility().debuff_immune = nil
end

modifier_item_assault_black_king_bar_platemail = class({})
LinkLuaModifier("modifier_item_assault_black_king_bar_platemail", "items/item_assault_black_king_bar_platemail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_black_king_bar_platemail_positive", "items/item_assault_black_king_bar_platemail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_black_king_bar_platemail_positive_aura", "items/item_assault_black_king_bar_platemail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_black_king_bar_platemail_negative_armor", "items/item_assault_black_king_bar_platemail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_black_king_bar_platemail_negative_armor_aura", "items/item_assault_black_king_bar_platemail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_black_king_bar_platemail_immune_duration", "items/item_assault_black_king_bar_platemail.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_modifier_item_assault_black_king_bar_platemail_immune", "items/item_assault_black_king_bar_platemail.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_assault_black_king_bar_platemail:IsHidden()
	return true
end

function modifier_item_assault_black_king_bar_platemail:IsDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail:IsPurgable()
	return false
end

function modifier_item_assault_black_king_bar_platemail:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_black_king_bar_platemail:IsStunDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail:RemoveOnDeath()
	return false
end

function modifier_item_assault_black_king_bar_platemail:DestroyOnExpire()
	return false
end

function modifier_item_assault_black_king_bar_platemail:OnCreated()
	if not IsServer() then
		return
	end
	self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.modifier_item_assault_black_king_bar_platemail_positive = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_assault_black_king_bar_platemail_positive", {})
	self.modifier_item_assault_black_king_bar_platemail_negative_armor = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_assault_black_king_bar_platemail_negative_armor", {})
end

function modifier_item_assault_black_king_bar_platemail:OnDestroy()
	if not IsServer() then
		return
	end
	self.modifier_item_assault_black_king_bar_platemail_positive:Destroy()
	self.modifier_item_assault_black_king_bar_platemail_negative_armor:Destroy()
end

function modifier_item_assault_black_king_bar_platemail:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,

		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS
	}
end

function modifier_item_assault_black_king_bar_platemail:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

function modifier_item_assault_black_king_bar_platemail:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_assault_black_king_bar_platemail:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_assault_black_king_bar_platemail:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

modifier_item_assault_black_king_bar_platemail_positive = class({})
--Classifications template
function modifier_item_assault_black_king_bar_platemail_positive:IsHidden()
	return true
end

function modifier_item_assault_black_king_bar_platemail_positive:IsDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive:IsPurgable()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_black_king_bar_platemail_positive:IsStunDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive:RemoveOnDeath()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive:DestroyOnExpire()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_assault_black_king_bar_platemail_positive:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_assault_black_king_bar_platemail_positive:GetModifierAura()
	return "modifier_item_assault_black_king_bar_platemail_positive_aura"
end

function modifier_item_assault_black_king_bar_platemail_positive:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_assault_black_king_bar_platemail_positive:GetAuraDuration()
	return 0.5
end

function modifier_item_assault_black_king_bar_platemail_positive:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_assault_black_king_bar_platemail_positive:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING
end

function modifier_item_assault_black_king_bar_platemail_positive:GetAuraSearchFlags()
	return 0
end

modifier_item_assault_black_king_bar_platemail_positive_aura = class({})
--Classifications template
function modifier_item_assault_black_king_bar_platemail_positive_aura:IsHidden()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:IsDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:IsPurgable()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_black_king_bar_platemail_positive_aura:IsStunDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:RemoveOnDeath()
	return true
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:DestroyOnExpire()
	return true
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
	if self:GetAbility().debuff_immune then
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_modifier_item_assault_black_king_bar_platemail_immune", {})
	end
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("aura_positive_armor") * math.max(self:GetStackCount(), 1)
end

function modifier_item_assault_black_king_bar_platemail_positive_aura:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("aura_attack_speed") * math.max(self:GetStackCount(), 1)
end

modifier_item_assault_black_king_bar_platemail_negative_armor = class({})
--Classifications template
function modifier_item_assault_black_king_bar_platemail_negative_armor:IsHidden()
	return true
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:IsDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:IsPurgable()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_black_king_bar_platemail_negative_armor:IsStunDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:RemoveOnDeath()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:DestroyOnExpire()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_assault_black_king_bar_platemail_negative_armor:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:GetModifierAura()
	return "modifier_item_assault_black_king_bar_platemail_negative_armor_aura"
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:GetAuraDuration()
	return 0.5
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING
end

function modifier_item_assault_black_king_bar_platemail_negative_armor:GetAuraSearchFlags()
	return 0
end

modifier_item_assault_black_king_bar_platemail_negative_armor_aura = class({})
--Classifications template
function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:IsHidden()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:IsDebuff()
	return true
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:IsPurgable()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:IsStunDebuff()
	return false
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:RemoveOnDeath()
	return true
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:DestroyOnExpire()
	return true
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

function modifier_item_assault_black_king_bar_platemail_negative_armor_aura:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("aura_negative_armor") * math.max(self:GetStackCount(), 1)
end

modifier_modifier_item_assault_black_king_bar_platemail_immune = class({})
--Classifications template
function modifier_modifier_item_assault_black_king_bar_platemail_immune:GetTexture()
	return 'modifier_magicimmune'
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:IsHidden()
	return false
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:IsDebuff()
	return false
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:IsPurgable()
	return false
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_modifier_item_assault_black_king_bar_platemail_immune:IsStunDebuff()
	return false
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:RemoveOnDeath()
	return false
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:DestroyOnExpire()
	return true
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:OnCreated()
	if not IsServer() then return end
	EmitSoundOn("DOTA_Item.BlackKingBar.Activate", self:GetParent())
	self:StartIntervalThink(0.2)
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:OnRefresh()
	self:StartIntervalThink(0.2)
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:OnIntervalThink()
	self:Destroy()
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:CheckState()
	return {
		[MODIFIER_STATE_DEBUFF_IMMUNE] = true,
	}
end

function modifier_modifier_item_assault_black_king_bar_platemail_immune:GetEffectName()
	return "particles/items5_fx/minotaur_horn.vpcf" --"particles/items_fx/black_king_bar_avatar.vpcf"
end