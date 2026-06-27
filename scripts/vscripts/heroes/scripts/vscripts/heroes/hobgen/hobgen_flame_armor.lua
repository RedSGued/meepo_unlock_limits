hobgen_flame_armor = class({})

LinkLuaModifier("modifier_hobgen_flame_armor", "heroes/hobgen/hobgen_flame_armor", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hobgen_flame_armor_fire", "heroes/hobgen/hobgen_flame_armor", LUA_MODIFIER_MOTION_NONE)

function hobgen_flame_armor:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_molten_armor.vpcf', context )
end

function hobgen_flame_armor:GetIntrinsicModifierName()
    return "modifier_hobgen_flame_armor"
end

modifier_hobgen_flame_armor = class({})
--Classifications template
function modifier_hobgen_flame_armor:IsHidden()
    return self:GetStackCount() == 0
end

function modifier_hobgen_flame_armor:IsDebuff()
    return false
end

function modifier_hobgen_flame_armor:IsPurgable()
    return false
end

function modifier_hobgen_flame_armor:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_flame_armor:IsStunDebuff()
    return false
end

function modifier_hobgen_flame_armor:RemoveOnDeath()
    return false
end

function modifier_hobgen_flame_armor:DestroyOnExpire()
    return false
end

function modifier_hobgen_flame_armor:OnCreated()
    self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
    self.burned_targets = {}
    self.burned_targets_counter = 0
    self.killed_counter = 0
    self:SetHasCustomTransmitterData( true )
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_hobgen_flame_armor:OnRefresh()
    self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
end

function modifier_hobgen_flame_armor:OnIntervalThink()
    self.burned_targets_counter = table.count(self.burned_targets)
    self:SetStackCount(self.killed_counter + self.burned_targets_counter)
    self:SendBuffRefreshToClients()
end

function modifier_hobgen_flame_armor:AddCustomTransmitterData()
    return {
        burned_targets_counter = self.burned_targets_counter,
        killed_counter = self.killed_counter,
    }
end

function modifier_hobgen_flame_armor:HandleCustomTransmitterData( data )
    self.burned_targets_counter = data.burned_targets_counter
    self.killed_counter = data.killed_counter
end

function modifier_hobgen_flame_armor:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_hobgen_flame_armor:OnDeath(data)
    if data.attacker == self:GetParent() then
        if self.burned_targets[data.unit] and data.unit:IsRealHero() then
            self.killed_counter = self.killed_counter + 1
        end
    end
end

function modifier_hobgen_flame_armor:OnAttackLanded(data)
    if data.target == self:GetParent() then
        if data.attacker:IsBuilding() then return end
        data.attacker:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hobgen_flame_armor_fire", {duration = self.duration * (1 - data.attacker:GetStatusResistance())})
    end
end

function modifier_hobgen_flame_armor:GetModifierPhysicalArmorBonus()
    return self.bonus_armor * (self.killed_counter + self.burned_targets_counter)
end

modifier_hobgen_flame_armor_fire = class({})
--Classifications template
function modifier_hobgen_flame_armor_fire:IsHidden()
    return false
end

function modifier_hobgen_flame_armor_fire:IsDebuff()
    return true
end

function modifier_hobgen_flame_armor_fire:IsPurgable()
    return true
end

function modifier_hobgen_flame_armor_fire:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_flame_armor_fire:IsStunDebuff()
    return false
end

function modifier_hobgen_flame_armor_fire:RemoveOnDeath()
    return true
end

function modifier_hobgen_flame_armor_fire:DestroyOnExpire()
    return true
end

function modifier_hobgen_flame_armor_fire:OnCreated()
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.slow_as = self:GetAbility():GetSpecialValueFor("slow_as")
    if not IsServer() then
        return
    end
    EmitSoundOn("Underlord_Hobgen.LetsGoCrazy.Crate", self:GetParent())
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        -- mod:IncrementStackCount()
        mod.burned_targets[self:GetParent()] = true
    end
    self:StartIntervalThink(1)
end

function modifier_hobgen_flame_armor_fire:OnDestroy()
    if not IsServer() then
        return
    end
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        -- mod:DecrementStackCount()
        mod.burned_targets[self:GetParent()] = nil
    end
end

function modifier_hobgen_flame_armor_fire:OnIntervalThink()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage + self:GetParent():GetHealth() * 0.01,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

function modifier_hobgen_flame_armor_fire:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_hobgen_flame_armor_fire:GetModifierAttackSpeedBonus_Constant()
    return -self.slow_as
end

function modifier_hobgen_flame_armor_fire:OnTooltip()
    return self.damage
end

function modifier_hobgen_flame_armor_fire:GetEffectName()
    return "particles/underlords/hobgen/hobgen_molten_armor.vpcf"
end

function modifier_hobgen_flame_armor_fire:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end