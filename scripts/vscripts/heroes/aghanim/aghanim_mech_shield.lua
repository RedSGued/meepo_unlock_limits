
LinkLuaModifier("modifier_aghanim_mech_shield", "heroes/aghanim/aghanim_mech_shield", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_shield_buff", "heroes/aghanim/aghanim_mech_shield", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_shield_aura", "heroes/aghanim/aghanim_mech_shield", LUA_MODIFIER_MOTION_NONE )

aghanim_mech_shield = class({})

function aghanim_mech_shield:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_defense_matrix.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tinker.vsndevts", context)
end

function aghanim_mech_shield:GetIntrinsicModifierName()
    return "modifier_aghanim_mech_shield"
end

function aghanim_mech_shield:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():EmitSound("Hero_Tinker.GridEffect")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_mech_shield_buff", {duration = self:GetSpecialValueFor("duration")})
end

modifier_aghanim_mech_shield = class({})

function modifier_aghanim_mech_shield:IsHidden() return true end
function modifier_aghanim_mech_shield:IsPurgable() return false end
function modifier_aghanim_mech_shield:IsPurgeException() return false end

function modifier_aghanim_mech_shield:OnCreated()
    self.armor = self:GetAbility():GetSpecialValueFor("armor")
    self.health = self:GetAbility():GetSpecialValueFor("health")
    if not IsServer() then return end
    self:GetCaster():CalculateStatBonus(true)
    self:StartIntervalThink(FrameTime())
end

function modifier_aghanim_mech_shield:OnRefresh()
    self.armor = self:GetAbility():GetSpecialValueFor("armor")
    self.health = self:GetAbility():GetSpecialValueFor("health")
    if not IsServer() then return end
    self:GetCaster():CalculateStatBonus(true)
    self:StartIntervalThink(FrameTime())
end

function modifier_aghanim_mech_shield:OnIntervalThink()
    if not IsServer() then return end
    if self:GetAbility() == nil then
        self:Destroy()
    end
end

function modifier_aghanim_mech_shield:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
    }
end

function modifier_aghanim_mech_shield:GetModifierHealthBonus()
    return self.health
end

function modifier_aghanim_mech_shield:GetModifierPhysicalArmorBonus()
    return self.armor
end

modifier_aghanim_mech_shield_buff = class({})

function modifier_aghanim_mech_shield_buff:GetTexture() return "aghanim_shield" end

function modifier_aghanim_mech_shield_buff:OnCreated(params)
    self.damage_income = self:GetAbility():GetSpecialValueFor("damage_income") 
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed")
    if not IsServer() then return end
    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_tinker/tinker_defense_matrix.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(self.pfx, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(self.pfx, false, false, -1, false, false)
    self:SetHasCustomTransmitterData(true)
    self:StartIntervalThink(0.1)
end

function modifier_aghanim_mech_shield_buff:OnIntervalThink()
    if not IsServer() then return end
    self:SendBuffRefreshToClients()
end

function modifier_aghanim_mech_shield_buff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_aghanim_mech_shield_buff:GetModifierIncomingDamage_Percentage()
    return self.damage_income
end

function modifier_aghanim_mech_shield_buff:GetModifierAttackSpeedBonus_Constant()
    return self.attack_speed
end

modifier_aghanim_mech_shield_aura = class({})

function modifier_aghanim_mech_shield_aura:GetTexture() return "aghanim_shield" end

function modifier_aghanim_mech_shield_aura:OnCreated()
    if not IsServer() then return end
    self.armor_per_hero = 0
    self.magical_per_hero = 0
    self:SetHasCustomTransmitterData(true)
    self:StartIntervalThink(0.1)
end

function modifier_aghanim_mech_shield_aura:OnIntervalThink()
    if not IsServer() then return end
    if self:GetAuraOwner() then
        local modifier_aghanim_mech_shield_buff = self:GetAuraOwner():FindModifierByName("modifier_aghanim_mech_shield_buff")
        if modifier_aghanim_mech_shield_buff then
            self.armor_per_hero = modifier_aghanim_mech_shield_buff.armor_per_hero * 0.5
            self.magical_per_hero = modifier_aghanim_mech_shield_buff.magical_per_hero * 0.5
        end
    end
    self:SendBuffRefreshToClients()
end

function modifier_aghanim_mech_shield_aura:AddCustomTransmitterData()
    return 
    {
        magical_per_hero = self.magical_per_hero,
        armor_per_hero = self.armor_per_hero,
    }
end

function modifier_aghanim_mech_shield_aura:HandleCustomTransmitterData( data )
    self.magical_per_hero = data.magical_per_hero
    self.armor_per_hero = data.armor_per_hero
end

function modifier_aghanim_mech_shield_aura:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_aghanim_mech_shield_aura:GetModifierMagicalResistanceBonus()
    return self.magical_per_hero
end

function modifier_aghanim_mech_shield_aura:GetModifierIncomingDamage_Percentage(params)
    if params.damage_type == DAMAGE_TYPE_PHYSICAL then
        return -self.armor_per_hero
    end
end
