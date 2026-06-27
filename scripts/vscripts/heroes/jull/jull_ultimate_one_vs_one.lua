LinkLuaModifier("modifier_jull_ultimate_one_vs_one", "heroes/jull/jull_ultimate_one_vs_one", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_jull_ultimate_one_vs_one_buff", "heroes/jull/jull_ultimate_one_vs_one", LUA_MODIFIER_MOTION_NONE)

jull_ultimate_one_vs_one = class({})

function jull_ultimate_one_vs_one:GetIntrinsicModifierName()
    return "modifier_jull_ultimate_one_vs_one"
end

modifier_jull_ultimate_one_vs_one = class({})
function modifier_jull_ultimate_one_vs_one:IsHidden() return self:GetStackCount() == 0 end
function modifier_jull_ultimate_one_vs_one:IsPurgable() return false end
function modifier_jull_ultimate_one_vs_one:IsPurgeException() return false end
function modifier_jull_ultimate_one_vs_one:RemoveOnDeath() return false end

function modifier_jull_ultimate_one_vs_one:OnCreated()
    if not IsServer() then return end
    self.targets_attackers = {}
    self:SetStackCount(0)
    self:StartIntervalThink(0.1)
end

function modifier_jull_ultimate_one_vs_one:OnIntervalThink()
    if not IsServer() then return end
    self:SetStackCount(#self:GetCaster():FindAllModifiersByName("modifier_jull_ultimate_one_vs_one_buff"))
end

function modifier_jull_ultimate_one_vs_one:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_jull_ultimate_one_vs_one:GetModifierPhysicalArmorBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_armor") * self:GetStackCount()
end

function modifier_jull_ultimate_one_vs_one:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("bonus_health_regen") * self:GetStackCount()
end

function modifier_jull_ultimate_one_vs_one:GetModifierModelScale()
    return 4.5 * self:GetStackCount()
end

function modifier_jull_ultimate_one_vs_one:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.attacker == self:GetParent() then return end
    if not params.attacker:IsRealHero() then return end
    if params.attacker:GetTeamNumber() == self:GetCaster():GetTeamNumber() then return end
    if self.targets_attackers[params.attacker:entindex()] == nil then
        self.targets_attackers[params.attacker:entindex()] = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_jull_ultimate_one_vs_one_buff", {duration = self:GetAbility():GetSpecialValueFor("duration"), target = params.attacker:entindex()})
    else
        self.targets_attackers[params.attacker:entindex()]:SetDuration(self:GetAbility():GetSpecialValueFor("duration"), true)
    end
end

function modifier_jull_ultimate_one_vs_one:RemoveTargetFromTable(target)
    if not IsServer() then return end
    self.targets_attackers[target] = nil
end

modifier_jull_ultimate_one_vs_one_buff = class({})
function modifier_jull_ultimate_one_vs_one_buff:IsPurgable() return false end
function modifier_jull_ultimate_one_vs_one_buff:IsPurgeException() return false end
function modifier_jull_ultimate_one_vs_one_buff:IsHidden() return true end
function modifier_jull_ultimate_one_vs_one_buff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_jull_ultimate_one_vs_one_buff:OnCreated(params)
    if not IsServer() then return end
    self.entindex_target = params.target
end
function modifier_jull_ultimate_one_vs_one_buff:OnDestroy()
    if not IsServer() then return end
    local modifier_jull_ultimate_one_vs_one = self:GetCaster():FindModifierByName("modifier_jull_ultimate_one_vs_one")
    if modifier_jull_ultimate_one_vs_one then
        modifier_jull_ultimate_one_vs_one:RemoveTargetFromTable(self.entindex_target)
    end
end