
LinkLuaModifier("modifier_aghanim_smith_crange", "heroes/aghanim/aghanim_smith_crange", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_smith_crange_aura", "heroes/aghanim/aghanim_smith_crange", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier("modifier_aghanim_smith_crange_buff", "heroes/aghanim/aghanim_smith_crange", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_smith_crange_buff_aura", "heroes/aghanim/aghanim_smith_crange", LUA_MODIFIER_MOTION_NONE )

aghanim_smith_crange = class({})

function aghanim_smith_crange:Precache(context)
    PrecacheResource("particle", "particles/aghanim_cooldown.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_wisp/wisp_overcharge.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_smith_crange:GetIntrinsicModifierName()
    return "modifier_aghanim_smith_crange"
end

function aghanim_smith_crange:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():EmitSound("Birzha.TinkerPortal")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_smith_crange_buff", {})
end

function aghanim_smith_crange:OnChannelFinish(bInterrupted)
    if not IsServer() then return end
    self:GetCaster():RemoveModifierByName("modifier_aghanim_smith_crange_buff")
end

modifier_aghanim_smith_crange = class({})

function modifier_aghanim_smith_crange:IsHidden() return true end

function modifier_aghanim_smith_crange:IsAura()
    return true
end

function modifier_aghanim_smith_crange:GetModifierAura()
    return "modifier_aghanim_smith_crange_aura"
end

function modifier_aghanim_smith_crange:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_aghanim_smith_crange:GetAuraDuration()
    return 0
end

function modifier_aghanim_smith_crange:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_aghanim_smith_crange:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO
end

function modifier_aghanim_smith_crange:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_aghanim_smith_crange_aura = class({})

function modifier_aghanim_smith_crange_aura:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING
    }
end

function modifier_aghanim_smith_crange_aura:GetModifierCastRangeBonusStacking()
    return self:GetAbility():GetSpecialValueFor("cast_range")
end

function modifier_aghanim_smith_crange_aura:GetTexture() return "aghanim_crange" end


modifier_aghanim_smith_crange_buff = class({})

function modifier_aghanim_smith_crange_buff:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/aghanim_cooldown.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(self:GetAbility():GetSpecialValueFor("radius"), self:GetAbility():GetSpecialValueFor("radius"), self:GetAbility():GetSpecialValueFor("radius")))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_aghanim_smith_crange_buff:IsHidden() return true end

function modifier_aghanim_smith_crange_buff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
    }
end

function modifier_aghanim_smith_crange_buff:GetOverrideAnimation()
    return ACT_DOTA_CHANNEL_ABILITY_3
end

function modifier_aghanim_smith_crange_buff:IsAura()
    return true
end

function modifier_aghanim_smith_crange_buff:GetModifierAura()
    return "modifier_aghanim_smith_crange_buff_aura"
end

function modifier_aghanim_smith_crange_buff:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("radius")
end

function modifier_aghanim_smith_crange_buff:GetAuraDuration()
    return 0
end

function modifier_aghanim_smith_crange_buff:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_aghanim_smith_crange_buff:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO
end

function modifier_aghanim_smith_crange_buff:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_aghanim_smith_crange_buff_aura = class({})

function modifier_aghanim_smith_crange_buff_aura:GetTexture() return "aghanim_crange" end

function modifier_aghanim_smith_crange_buff_aura:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
    self.part = ParticleManager:CreateParticle( "particles/units/heroes/hero_wisp/wisp_overcharge.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControlEnt( self.part, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true )
    self:AddParticle(self.part, false, false, -1, false, false)
end

function modifier_aghanim_smith_crange_buff_aura:OnIntervalThink()
    if not IsServer() then return end
    for i = 0, self:GetParent():GetAbilityCount()-1 do
        local hAbility = self:GetParent():GetAbilityByIndex(i)
        if hAbility and hAbility.GetCooldownTimeRemaining then
            local flRemaining = hAbility:GetCooldownTimeRemaining()
            if 0.3 < flRemaining then
                if hAbility and hAbility:GetAbilityName() ~= "aghanim_smith_crange" then
                    hAbility:EndCooldown()
                    hAbility:StartCooldown(flRemaining-0.3)
                end
            end
        end
    end
    for i = 0, 6 do
        local hAbility = self:GetParent():GetItemInSlot(i)
        if hAbility and hAbility.GetCooldownTimeRemaining then
            local flRemaining = hAbility:GetCooldownTimeRemaining()
            if 0.3 < flRemaining then
                if hAbility and hAbility:GetAbilityName() ~= "aghanim_smith_crange" then
                    hAbility:EndCooldown()
                    hAbility:StartCooldown(flRemaining-0.3)
                end
            end
        end
    end
end

function modifier_aghanim_smith_crange_buff_aura:OnDestroy()
    if not IsServer() then return end
    if self.part then
        ParticleManager:DestroyParticle(self.part, true)
    end
end
