item_disperser_desolator_lesser_crit = class({})

function item_disperser_desolator_lesser_crit:GetIntrinsicModifierName()
    return "modifier_item_disperser_desolator_lesser_crit"
end

function item_disperser_desolator_lesser_crit:OnSpellStart()
    EmitSoundOn("Item.Disperser.Cast", self:GetCaster())
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_disperser_movespeed_buff", {duration = self:GetSpecialValueFor("enemy_effect_duration")})
    if self:GetCursorTarget():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
        self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_item_disperser_desolator_lesser_crit_active", {duration = self:GetSpecialValueFor("enemy_effect_duration") * (1 - self:GetCursorTarget():GetStatusResistance())})
        self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_item_diffusal_blade_slow", {duration = self:GetSpecialValueFor("enemy_effect_duration") * (1 - self:GetCursorTarget():GetStatusResistance())})
    else
        self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_disperser_movespeed_buff", {duration = self:GetSpecialValueFor("enemy_effect_duration")})
    end
end

function item_disperser_desolator_lesser_crit:IsRefreshable()
	return false
end

function item_disperser_desolator_lesser_crit:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_disperser_desolator_lesser_crit = class({})

LinkLuaModifier("modifier_item_disperser_desolator_lesser_crit", "items/item_disperser_desolator_lesser_crit.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_disperser_desolator_lesser_crit_active", "items/item_disperser_desolator_lesser_crit.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_disperser_desolator_lesser_crit_curruption", "items/item_disperser_desolator_lesser_crit.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_disperser_desolator_lesser_crit:IsHidden()
    return true
end

function modifier_item_disperser_desolator_lesser_crit:IsDebuff()
    return false
end

function modifier_item_disperser_desolator_lesser_crit:IsPurgable()
    return false
end

function modifier_item_disperser_desolator_lesser_crit:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_disperser_desolator_lesser_crit:IsStunDebuff()
    return false
end

function modifier_item_disperser_desolator_lesser_crit:RemoveOnDeath()
    return false
end

function modifier_item_disperser_desolator_lesser_crit:DestroyOnExpire()
    return false
end

function modifier_item_disperser_desolator_lesser_crit:OnCreated()
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_agility = self:GetAbility():GetSpecialValueFor("bonus_agility")
	self.bonus_intellect = self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.crit_multiplier = self:GetAbility():GetSpecialValueFor("crit_multiplier")
	if self:GetParent():IsIllusion() then
		self.mana_burn = self:GetAbility():GetSpecialValueFor("feedback_mana_burn_illusion_melee")
	else
		self.mana_burn = self:GetAbility():GetSpecialValueFor("feedback_mana_burn")
	end
end

function modifier_item_disperser_desolator_lesser_crit:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_PROJECTILE_NAME,

		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,

		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE
    }
end

function modifier_item_disperser_desolator_lesser_crit:GetModifierProjectileName()
    return "particles/items_fx/desolator_projectile.vpcf"
end

function modifier_item_disperser_desolator_lesser_crit:GetModifierPreAttack_BonusDamage()
    return self.bonus_damage + self:GetAbility():GetCurrentAbilityCharges()
end

function modifier_item_disperser_desolator_lesser_crit:CustomOnAttackLanded(data)
    if data.attacker == self:GetParent() then
        local mod
        local apply = true
        local mod_s = data.target:FindAllModifiersByName("modifier_item_disperser_desolator_lesser_crit_curruption")
        for _,v in pairs(mod_s) do
            if v:GetAbility() == self:GetAbility() then
                apply = false
                mod = v
                break
            end
        end
        if apply then
            data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_disperser_desolator_lesser_crit_curruption", {duration = self:GetAbility():GetSpecialValueFor("corruption_duration")})
        else
            mod:SetDuration(self:GetAbility():GetSpecialValueFor("corruption_duration"), true)
        end
    end
end

function modifier_item_disperser_desolator_lesser_crit:GetModifierBonusStats_Agility()
    return self.bonus_agility
end

function modifier_item_disperser_desolator_lesser_crit:GetModifierBonusStats_Agility()
    return self.bonus_agility
end

function modifier_item_disperser_desolator_lesser_crit:GetModifierProcAttack_BonusDamage_Physical(data)
	if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
	if data.attacker:IsOther() or data.attacker:IsBuilding() then return end

    if not data.target:IsDebuffImmune() and data.target.Script_ReduceMana then
        local real_burn = data.target:Script_ReduceMana( self.mana_burn, self:GetAbility() )
        return real_burn
    end
end

function modifier_item_disperser_desolator_lesser_crit:GetModifierPreAttack_CriticalStrike(keys)
	if (keys.target and not keys.target:IsOther() and not keys.target:IsBuilding() and keys.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber()) and RollPseudoRandomPercentage(self:GetAbility():GetSpecialValueFor("crit_chance"), DOTA_PSEUDO_RANDOM_ITEM_LESSERCRIT, self:GetParent()) then
		return self.crit_multiplier
	end
end

modifier_item_disperser_desolator_lesser_crit_curruption = class({})
--Classifications template
function modifier_item_disperser_desolator_lesser_crit_curruption:IsHidden()
    return false
end

function modifier_item_disperser_desolator_lesser_crit_curruption:IsDebuff()
    return true
end

function modifier_item_disperser_desolator_lesser_crit_curruption:IsPurgable()
    return true
end

function modifier_item_disperser_desolator_lesser_crit_curruption:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_disperser_desolator_lesser_crit_curruption:IsStunDebuff()
    return false
end

function modifier_item_disperser_desolator_lesser_crit_curruption:RemoveOnDeath()
    return true
end

function modifier_item_disperser_desolator_lesser_crit_curruption:DestroyOnExpire()
    return true
end

function modifier_item_disperser_desolator_lesser_crit_curruption:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_disperser_desolator_lesser_crit_curruption:OnDestroy()
    if IsServer() then
        if self:GetParent():IsRealHero() and not self:GetParent():IsAlive() then
            self:GetAbility():SetCurrentCharges(self:GetAbility():GetCurrentAbilityCharges() + 2)
        end
    end
end

function modifier_item_disperser_desolator_lesser_crit_curruption:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_disperser_desolator_lesser_crit_curruption:GetModifierPhysicalArmorBonus()
    return self:GetAbility():GetSpecialValueFor("corruption_armor")
end

modifier_item_disperser_desolator_lesser_crit_active = class({})
function modifier_item_disperser_desolator_lesser_crit_active:IsHidden() return false end
function modifier_item_disperser_desolator_lesser_crit_active:IsDebuff() return true end
function modifier_item_disperser_desolator_lesser_crit_active:IsPurgable() return true end
function modifier_item_disperser_desolator_lesser_crit_active:IsPurgeException() return false end
function modifier_item_disperser_desolator_lesser_crit_active:IsStunDebuff() return false end
function modifier_item_disperser_desolator_lesser_crit_active:RemoveOnDeath() return true end
function modifier_item_disperser_desolator_lesser_crit_active:DestroyOnExpire() return true end

function modifier_item_disperser_desolator_lesser_crit_active:OnCreated()
    if not IsServer() then return end
    EmitSoundOn("Hero_Pangolier.HeartPiercer", self:GetParent())
    EmitSoundOn("Item.Disperser.Target.Enemy", self:GetParent())
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_heartpiercer_debuff.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_item_disperser_desolator_lesser_crit_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_IGNORE_PHYSICAL_ARMOR     
    }
end

function modifier_item_disperser_desolator_lesser_crit_active:GetModifierIgnorePhysicalArmor()
    return 1
end