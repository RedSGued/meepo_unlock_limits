anessix_gift_swap = class({})

function anessix_gift_swap:OnSpellStart()
    self:GetCaster():FindModifierByName("modifier_anessix_gift"):IncrementStackCount()
end

anessix_gift = class({})

function anessix_gift:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/anessix/anessix_martyrs_boon.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/anessix/anessix_martyrs_boon.vpcf', context )
end

function anessix_gift:OnUpgrade()
    local abi = self:GetCaster():FindAbilityByName("anessix_gift_swap")
    if abi then
        abi:SetLevel(1)
    end
end

function anessix_gift:GetCastPoint()
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 1 then
        return 0
    elseif stack == 2 then
        return 0
    elseif stack == 3 then
        return 0.4
    end
    return 0.4
end

function anessix_gift:GetBehavior()
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 1 then
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
    elseif stack == 2 then
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
    elseif stack == 3 then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET
    end
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET
end

function anessix_gift:GetAOERadius()
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 1 then
        return self:GetSpecialValueFor("range")
    elseif stack == 2 then
        return self:GetSpecialValueFor("range")
    elseif stack == 3 then
        return 0
    end
    return 0
end

function anessix_gift:GetAbilityTextureName()
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 1 then
        return "anessix_gift1"
    elseif stack == 2 then
        return "anessix_gift2"
    elseif stack == 3 then
        return "anessix_gift3"
    end
    return "anessix_gift1"
end

function anessix_gift:GetHealthCost(ilevel)
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 1 or stack == 2 then
        return self:GetCaster():GetMaxHealth() * self:GetSpecialValueFor("damage_self") / 100
    end
    return 0
end

function anessix_gift:GetManaCost(iLevel)
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 3 then
        return self:GetCaster():GetMaxMana() * self:GetSpecialValueFor("damage_self") / 100
    end
    return 0
end

function anessix_gift:GetCastAnimation()
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 1 then
        return ACT_DOTA_CAST_ABILITY_3
    elseif stack == 2 then
        return ACT_DOTA_CAST_ABILITY_3
    elseif stack == 3 then
        return ACT_DOTA_CAST_ABILITY_5
    end
end

function anessix_gift:OnSpellStart()
    local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
    if stack == 1 then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_gift_cast", {duration = 0.7})
        -- self:HealHealth()
    elseif stack == 2 then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_gift_cast", {duration = 0.7})
        -- self:HealMana()
    elseif stack == 3 then
        self:HealSelf()
    end
end

function anessix_gift:HealHealth()
    local dispell = self:GetSpecialValueFor("dispell")
    EmitSoundOn("Underlord_Anessix.PurePain.Target", self:GetCaster())
    local duration = self:GetSpecialValueFor("duration_regen")
    local heal = self:GetSpecialValueFor("instant_regen") + self:GetHealthCost(-1)
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), nil, self:GetCastRange(self:GetCaster():GetAbsOrigin(), nil), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,ally in pairs(units) do
        if ally ~= self:GetCaster() then
	        SendOverheadEventMessage( nil, OVERHEAD_ALERT_HEAL , ally, heal, ally:GetPlayerOwner() )
            ally:HealWithParams(heal, self, false, true, self:GetCaster(), false)
            ally:AddNewModifier(self:GetCaster(), self, "modifier_anessix_gift_regen_health", {duration = duration})
            if dispell == 1 then
                ally:Purge(false, true, false, true, true)
            end
        end
    end
end

function anessix_gift:HealMana()
    local dispell = self:GetSpecialValueFor("dispell")
    EmitSoundOn("Underlord_Anessix.PurePain.Target", self:GetCaster())
    local duration = self:GetSpecialValueFor("duration_regen")
    local heal = self:GetSpecialValueFor("instant_regen") + self:GetHealthCost(-1)
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), nil, self:GetCastRange(self:GetCaster():GetAbsOrigin(), nil), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,ally in pairs(units) do
        if ally ~= self:GetCaster() then
            SendOverheadEventMessage( nil, OVERHEAD_ALERT_MANA_ADD, ally, heal, ally:GetPlayerOwner() )
            ally:GiveMana(heal)
            ally:AddNewModifier(self:GetCaster(), self, "modifier_anessix_gift_regen_mana", {duration = duration})
        end
        if dispell == 1 then
            ally:Purge(false, true, false, true, true)
        end
    end
end

function anessix_gift:HealSelf()
    local dispell = self:GetSpecialValueFor("dispell")
    if dispell == 1 then
        self:GetCaster():Purge(false, true, false, true, true)
    end
    EmitSoundOn("Underlord_Anessix.PurePain.Cast", self:GetCaster())
    local duration = self:GetSpecialValueFor("duration_regen")
    local heal = self:GetSpecialValueFor("instant_regen") + self:GetManaCost(-1)
    SendOverheadEventMessage( self:GetCaster():GetPlayerOwner(), OVERHEAD_ALERT_HEAL, self:GetCaster(), heal, self:GetCaster():GetPlayerOwner() )
    self:GetCaster():HealWithParams(heal, self, false, true, self:GetCaster(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_gift_regen_health", {duration = duration})
end

function anessix_gift:GetIntrinsicModifierName()
    return "modifier_anessix_gift"
end

LinkLuaModifier( "modifier_anessix_gift_cast", "heroes/anessix/anessix_gift", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_anessix_gift", "heroes/anessix/anessix_gift", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_anessix_gift_regen_health", "heroes/anessix/anessix_gift", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_anessix_gift_regen_mana", "heroes/anessix/anessix_gift", LUA_MODIFIER_MOTION_NONE )

modifier_anessix_gift = class({})
--Classifications template
function modifier_anessix_gift:IsHidden()
    return true
end

function modifier_anessix_gift:IsDebuff()
    return false
end

function modifier_anessix_gift:IsPurgable()
    return false
end

function modifier_anessix_gift:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_gift:IsStunDebuff()
    return false
end

function modifier_anessix_gift:RemoveOnDeath()
    return false
end

function modifier_anessix_gift:DestroyOnExpire()
    return false
end

function modifier_anessix_gift:OnCreated()
    if not IsServer() then
        return
    end
    self:SetStackCount(1)
end

function modifier_anessix_gift:OnStackCountChanged(iStackCount)
    if self:GetStackCount() == 4 then
        self:SetStackCount(1)
    end
end













modifier_anessix_gift_regen_health = class({})
--Classifications template
function modifier_anessix_gift_regen_health:GetTexture()
    return "anessix_transfusion_psd"
end

function modifier_anessix_gift_regen_health:IsHidden()
    return false
end

function modifier_anessix_gift_regen_health:IsDebuff()
    return false
end

function modifier_anessix_gift_regen_health:IsPurgable()
    return true
end

function modifier_anessix_gift_regen_health:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_gift_regen_health:IsStunDebuff()
    return false
end

function modifier_anessix_gift_regen_health:RemoveOnDeath()
    return true
end

function modifier_anessix_gift_regen_health:DestroyOnExpire()
    return true
end

function modifier_anessix_gift_regen_health:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_anessix_gift_regen_health:OnCreated()
    self.regen = self:GetAbility():GetSpecialValueFor("regen_on_time")
    if not IsServer() then
        return
    end
    local pcf = ParticleManager:CreateParticle("particles/underlords/anessix/anessix_martyrs_boon.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(pcf, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(pcf, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_anessix_gift_regen_health:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
    }
end

function modifier_anessix_gift_regen_health:GetModifierConstantHealthRegen()
    return self.regen
end

modifier_anessix_gift_regen_mana = class({})
--Classifications template
function modifier_anessix_gift_regen_mana:GetTexture()
    return "anessix_pain_again_psd"
end

function modifier_anessix_gift_regen_mana:IsHidden()
    return false
end

function modifier_anessix_gift_regen_mana:IsDebuff()
    return false
end

function modifier_anessix_gift_regen_mana:IsPurgable()
    return true
end

function modifier_anessix_gift_regen_mana:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_gift_regen_mana:IsStunDebuff()
    return false
end

function modifier_anessix_gift_regen_mana:RemoveOnDeath()
    return true
end

function modifier_anessix_gift_regen_mana:DestroyOnExpire()
    return true
end

function modifier_anessix_gift_regen_mana:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_anessix_gift_regen_mana:OnCreated()
    self.regen = self:GetAbility():GetSpecialValueFor("regen_on_time")
    if not IsServer() then
        return
    end
    local pcf = ParticleManager:CreateParticle("particles/underlords/anessix/anessix_martyrs_boon.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(pcf, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(pcf, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_anessix_gift_regen_mana:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_anessix_gift_regen_mana:GetModifierConstantManaRegen()
    return self.regen
end

modifier_anessix_gift_cast = class({})
--Classifications template
function modifier_anessix_gift_cast:IsHidden()
    return true
end

function modifier_anessix_gift_cast:IsDebuff()
    return false
end

function modifier_anessix_gift_cast:IsPurgable()
    return false
end

function modifier_anessix_gift_cast:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_gift_cast:IsStunDebuff()
    return false
end

function modifier_anessix_gift_cast:RemoveOnDeath()
    return true
end

function modifier_anessix_gift_cast:DestroyOnExpire()
    return true
end

function modifier_anessix_gift_cast:OnCreated()
    self.heal = true
    if not IsServer() then
        return
    end
    MeepoBossMode:AddedOrdersModifier(self)
end

function modifier_anessix_gift_cast:OnDestroy()
    if not IsServer() then
        return
    end
    if self.heal then
        local stack = self:GetCaster():GetModifierStackCount("modifier_anessix_gift", self:GetCaster())
        if stack == 1 then
            self:GetAbility():HealHealth()
        elseif stack == 2 then
            self:GetAbility():HealMana()
        elseif stack == 3 then
            self:GetAbility():HealSelf()
        end
    end
end

function modifier_anessix_gift_cast:OnOrder()
    self.heal = false
    self:Destroy()
end