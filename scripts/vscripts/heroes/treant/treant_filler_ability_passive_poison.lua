LinkLuaModifier("modifier_treant_filler_ability_passive_poison", "heroes/treant/treant_filler_ability_passive_poison", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_filler_ability_passive_poison_debuff", "heroes/treant/treant_filler_ability_passive_poison", LUA_MODIFIER_MOTION_NONE)

treant_filler_ability_passive_poison = class({})

function treant_filler_ability_passive_poison:GetIntrinsicModifierName()
    return "modifier_treant_filler_ability_passive_poison"
end

modifier_treant_filler_ability_passive_poison = class({})
function modifier_treant_filler_ability_passive_poison:IsPurgable() return false end
function modifier_treant_filler_ability_passive_poison:IsHidden() return true end
function modifier_treant_filler_ability_passive_poison:IsPurgeException() return false end
function modifier_treant_filler_ability_passive_poison:RemoveOnDeath() return false end
function modifier_treant_filler_ability_passive_poison:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end
function modifier_treant_filler_ability_passive_poison:CustomOnAttackLanded(params)
    if params.attacker ~= self:GetParent() then return end
    if params.target:IsBuilding() then return end
    params.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_treant_filler_ability_passive_poison_debuff", {duration = self:GetAbility():GetSpecialValueFor("duration"), attacker = params.attacker:entindex()})
end

modifier_treant_filler_ability_passive_poison_debuff = class({})
function modifier_treant_filler_ability_passive_poison_debuff:IsPurgable() return false end
function modifier_treant_filler_ability_passive_poison_debuff:IsPurgeException() return false end

function modifier_treant_filler_ability_passive_poison_debuff:OnCreated(params)
    self.pure_damage = self:GetAbility():GetSpecialValueFor("pure_damage")
    self.magical_damage = self:GetAbility():GetSpecialValueFor("magical_damage")
    if not IsServer() then return end
    self:SetStackCount(1)
    self.attackers_table = {}
    self.attackers_table[params.attacker] = true
    self:StartIntervalThink(1-FrameTime())
end

function modifier_treant_filler_ability_passive_poison_debuff:OnRefresh(params)
    if not IsServer() then return end
    if not self.attackers_table[params.attacker] then
        self:IncrementStackCount()
        self.attackers_table[params.attacker] = true
    end
end

function modifier_treant_filler_ability_passive_poison_debuff:OnIntervalThink()
    if not IsServer() then return end
    local pure_damage = self:GetParent():GetMaxHealth() / 100 * (self.pure_damage * self:GetStackCount())
    local magical_damage = self.magical_damage * self:GetStackCount()
    ApplyDamage({ victim = self:GetParent(), attacker = self:GetCaster(), damage = pure_damage, damage_type = DAMAGE_TYPE_PURE, ability = self:GetAbility()})
    ApplyDamage({ victim = self:GetParent(), attacker = self:GetCaster(), damage = magical_damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
end

function modifier_treant_filler_ability_passive_poison_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_treant_filler_ability_passive_poison_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self:GetStackCount() * self:GetAbility():GetSpecialValueFor("slow")
end

function modifier_treant_filler_ability_passive_poison_debuff:GetEffectName()
	return "particles/units/heroes/hero_venomancer/venomancer_poison_debuff.vpcf"
end

function modifier_treant_filler_ability_passive_poison_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_treant_filler_ability_passive_poison_debuff:GetStatusEffectName()
	return "particles/status_fx/status_effect_poison_venomancer.vpcf"
end

function modifier_treant_filler_ability_passive_poison_debuff:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end