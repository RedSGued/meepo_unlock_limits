item_butterfly_sange_and_yasha_mage_slayer = class({})

function item_butterfly_sange_and_yasha_mage_slayer:GetIntrinsicModifierName()
    return "modifier_item_butterfly_sange_and_yasha_mage_slayer"
end

function item_butterfly_sange_and_yasha_mage_slayer:OnSpellStart()
	if not self:GetCaster():HasModifier("modifier_item_butterfly_sange_and_yasha_mage_slayer_active") then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_butterfly_sange_and_yasha_mage_slayer_active", {duration = self:GetSpecialValueFor("active_duration")})
	end
end

function item_butterfly_sange_and_yasha_mage_slayer:IsRefreshable()
	return false
end

function item_butterfly_sange_and_yasha_mage_slayer:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_butterfly_sange_and_yasha_mage_slayer = class({})

LinkLuaModifier("modifier_item_butterfly_sange_and_yasha_mage_slayer", "items/item_butterfly_sange_and_yasha_mage_slayer.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff", "items/item_butterfly_sange_and_yasha_mage_slayer.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_butterfly_sange_and_yasha_mage_slayer_active", "items/item_butterfly_sange_and_yasha_mage_slayer.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_butterfly_sange_and_yasha_mage_slayer:IsHidden()
    return true
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:IsDebuff()
    return false
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:IsPurgable()
    return false
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_butterfly_sange_and_yasha_mage_slayer:IsStunDebuff()
    return false
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:RemoveOnDeath()
    return false
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:DestroyOnExpire()
    return false
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:OnCreated()
	self.resist = self:GetAbility():GetSpecialValueFor("status_resistance")
	self.hp_regen_amp = self:GetAbility():GetSpecialValueFor("hp_regen_amp")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bonus_agility = self:GetAbility():GetSpecialValueFor("bonus_agility")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.movement_speed_percent_bonus = self:GetAbility():GetSpecialValueFor("movement_speed_percent_bonus")
	
	self.bonus_evasion = self:GetAbility():GetSpecialValueFor("bonus_evasion")
	self.bonus_attack_speed_pct = self:GetAbility():GetSpecialValueFor("bonus_attack_speed_pct")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.base_attack_speed = GetUnitKeyValuesByName(self:GetParent():GetUnitName())["BaseAttackSpeed"]

	self.bonus_mana_regen = self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
	self.bonus_magical_armor = self:GetAbility():GetSpecialValueFor("bonus_magical_armor")
	self.bonus_intellect = self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.bonus_mana_regen = self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
    if not IsServer() then
		return
	end
    self.lock = true
    if self:GetParent():GetStatusResistance() > 0.7 then
        self:SetStackCount(0)
    else
        self:SetStackCount(self.resist)
    end
    self.lock = false
    self:StartIntervalThink(1)
	--add slow res due to unworking property
    self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_vindicators_axe", {})
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:OnIntervalThink()
    if not IsServer() then
        return
    end
    self.lock = true
    if self:GetParent():GetStatusResistance() > 0.7 then
        self:SetStackCount(0)
    else
        self:SetStackCount(self.resist)
    end
    self.lock = false
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:OnDestroy()
	if not IsServer() then
		return
	end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,

		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,

		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,

		MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierHPRegenAmplify_Percentage()
    return self.hp_regen_amp
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierBonusStats_Strength()
    return self.bonus_strength
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierBonusStats_Agility()
	return self.bonus_agility
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed + self.bonus_attack_speed_pct / 100 * (self.base_attack_speed + self:GetParent():GetAgility())
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierMoveSpeedBonus_Percentage()
	return self.movement_speed_percent_bonus
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierStatusResistanceStacking()
    if self.lock then return 0 end
    return self:GetStackCount()
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierEvasion_Constant()
	return self.bonus_evasion
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierConstantManaRegen()
	return self.bonus_mana_regen
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierMagicalResistanceBonus()
	return self.bonus_magical_armor
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer:CustomOnAttackLanded(data)
	if data.attacker ~= self:GetParent() then return end
	if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
	if data.attacker:IsOther() or data.attacker:IsBuilding() then return end

	data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff", {duration = self.duration * (1 - data.target:GetStatusResistance())})
end

modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff = class({})
function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:IsHidden() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:IsDebuff() return true end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:IsPurgable() return true end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:IsPurgeException() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:IsStunDebuff() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:RemoveOnDeath() return true end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:DestroyOnExpire() return true end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:OnCreated()
	self.spell_amp_debuff = self:GetAbility():GetSpecialValueFor("spell_amp_debuff") * -1
	if not IsServer() then return end
	self.dps = self:GetAbility():GetSpecialValueFor("dps")
	self:StartIntervalThink(0.5)
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:OnIntervalThink()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.dps * 0.5,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self:GetAbility()
	})
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:GetModifierSpellAmplify_Percentage()
	return self.spell_amp_debuff
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:GetEffectName()
	return "particles/items3_fx/mage_slayer_debuff.vpcf"
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_debuff:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

modifier_item_butterfly_sange_and_yasha_mage_slayer_active = class({})
function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:IsHidden() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:IsDebuff() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:IsPurgable() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:IsPurgeException() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:IsStunDebuff() return false end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:RemoveOnDeath() return true end
function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:DestroyOnExpire() return true end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:OnCreated()
	if not IsServer() then return end
	self.resist_active = self:GetAbility():GetSpecialValueFor("resist_active")
	self.active_cooldown_proc = self:GetAbility():GetSpecialValueFor("active_cooldown_proc")
	self.active_cooldown = self:GetAbility():GetSpecialValueFor("active_cooldown")
    self:GetCaster():EmitSound("DOTA_Item.Pipe.Activate")

	-- local target = self:GetParent()
	-- local radius = target:GetModelRadius() * 2
	-- local nfx = ParticleManager:CreateParticle("particles/items/item_butterfly_sange_and_yasha_mage_slayer/item_butterfly_sange_and_yasha_mage_slayer.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
	-- ParticleManager:SetParticleControlEnt(nfx, 0, target, PATTACH_ABSORIGIN_FOLLOW, "", Vector(0,0,0), true)
	-- ParticleManager:SetParticleControlEnt(nfx, 1, target, PATTACH_OVERHEAD_FOLLOW, "", Vector(0,0,0), true)
	-- ParticleManager:SetParticleControl(nfx, 2, Vector(radius, 0, 0))

	local pcf = ParticleManager:CreateParticle("particles/econ/items/faceless_void/faceless_void_arcana/faceless_void_arcana_mask_of_madness.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack", Vector(0,0,0), true)

	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:OnDestroy()
	if not IsServer() then return end
	if self.proc then
		self:GetAbility():StartCooldown(self.active_cooldown_proc)
	else
		self:GetAbility():StartCooldown(self.active_cooldown)
	end
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:OnTooltip()
	return 100
end

function modifier_item_butterfly_sange_and_yasha_mage_slayer_active:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if data.inflictor and data.damage_type == DAMAGE_TYPE_MAGICAL then
			self.proc = true
		end
	end
end