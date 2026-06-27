modifier_invoker_forge_spirit_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_forge_spirit_lua_cast_cd", "heroes/invoker/invoker_forge_spirit_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_forged_spirit_stats_lua", "heroes/invoker/invoker_forge_spirit_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_forged_spirit_melting_strike_debuff_lua", "heroes/invoker/invoker_forge_spirit_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_forge_spirit_lua(position)
    local kv = OrbController:GetAbilityKV("invoker_forge_spirit_lua")
    if position then
        local unit = CreateUnitByName("npc_dota_invoker_forged_spirit", position, true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
        unit:AddNewModifier(self:GetCaster(), self, "modifier_forged_spirit_stats_lua", kv)
        unit:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)
        unit:SetBaseDamageMax(kv.spirit_damage)
        unit:SetBaseDamageMin(kv.spirit_damage)
        unit:SetMaxMana(kv.spirit_mana)
        unit:SetMana(kv.spirit_mana)
        unit:SetPhysicalArmorBaseValue(kv.spirit_armor)
        unit:SetBaseMaxHealth(kv.spirit_hp)
        unit:SetMaxHealth(kv.spirit_hp)
        unit:SetHealth(kv.spirit_hp)
        return
    end
    for unit,_ in pairs(self.forges) do
        if self.forges[unit] then
            if not unit:IsNull() and unit:IsAlive() then
                unit:ForceKill(false)
            end
        end
    end
    local count = 1
    if OrbController:GetOrbLevel("modifier_invoker_quas_lua") >= 4 and OrbController:GetOrbLevel("modifier_invoker_exort_lua") >= 4 then
        count = 2
    end
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_forge_spirit_lua_cast_cd")
    if #custom_cd > 0 then
        kv.spirit_damage = 20
        kv.spirit_hp = 100
    end
    for i=1,count do
        local unit = CreateUnitByName("npc_dota_invoker_forged_spirit", self:GetCaster():GetAbsOrigin(), true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
        unit:AddNewModifier(self:GetCaster(), self, "modifier_forged_spirit_stats_lua", kv)
        unit:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)
        unit:SetBaseDamageMax(kv.spirit_damage)
        unit:SetBaseDamageMin(kv.spirit_damage)
        unit:SetMaxMana(kv.spirit_mana)
        unit:SetMana(kv.spirit_mana)
        unit:SetPhysicalArmorBaseValue(kv.spirit_armor)
        unit:SetBaseMaxHealth(kv.spirit_hp)
        unit:SetMaxHealth(kv.spirit_hp)
        unit:SetHealth(kv.spirit_hp)
        self.forges[unit] = true
    end
    EmitSoundOn("Hero_Invoker.ForgeSpirit", self:GetCaster())
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_forge_spirit_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_forge_spirit_lua_remenant()
    for unit,_ in pairs(self.forges_remenant) do
        if self.forges_remenant[unit] then
            if not unit:IsNull() and unit:IsAlive() then
                unit:ForceKill(false)
            end
        end
    end
    local kv = OrbController:GetAbilityKV("invoker_forge_spirit_lua")
    local count = 1
    if kv.extra_spirit_count_quas == kv.extra_spirit_count_exort and kv.extra_spirit_count_exort ~= 0 then
        count = 2
    end
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_forge_spirit_lua_cast_cd")
    if #custom_cd > 0 then
        kv.spirit_damage = 20
        kv.spirit_hp = 100
    end
    for i=1,count do
        local unit = CreateUnitByName("npc_dota_invoker_forged_spirit", self.remenant:GetAbsOrigin(), true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
        unit:AddNewModifier(self:GetCaster(), self, "modifier_forged_spirit_stats_lua", kv)
        unit:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)
        unit:SetBaseDamageMax(kv.spirit_damage)
        unit:SetBaseDamageMin(kv.spirit_damage)
        unit:SetMaxMana(kv.spirit_mana)
        unit:SetMana(kv.spirit_mana)
        unit:SetPhysicalArmorBaseValue(kv.spirit_armor)
        unit:SetBaseMaxHealth(kv.spirit_hp)
        unit:SetMaxHealth(kv.spirit_hp)
        unit:SetHealth(kv.spirit_hp)
        self.forges_remenant[unit] = true
    end
    EmitSoundOn("Hero_Invoker.ForgeSpirit", self.remenant)
end

modifier_forged_spirit_stats_lua = class({})
--Classifications template
function modifier_forged_spirit_stats_lua:IsHidden()
    return true
end

function modifier_forged_spirit_stats_lua:IsDebuff()
    return false
end

function modifier_forged_spirit_stats_lua:IsPurgable()
    return false
end

function modifier_forged_spirit_stats_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_forged_spirit_stats_lua:IsStunDebuff()
    return false
end

function modifier_forged_spirit_stats_lua:RemoveOnDeath()
    return true
end

function modifier_forged_spirit_stats_lua:DestroyOnExpire()
    return true
end

function modifier_forged_spirit_stats_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.spirit_attack_range = kv.spirit_attack_range
    self:SetDuration(kv.spirit_duration, true)
    self.tbl = {
        [20] = 1,
        [30] = 2,
        [40] = 3,
        [50] = 4,
        [60] = 5,
        [70] = 6,
        [80] = 7,
        [90] = 8
    }
    self.armor_per_attack = kv.armor_per_attack
    local abi = self:GetParent():FindAbilityByName("forged_spirit_melting_strike")
    if abi then
        abi:SetLevel((kv.spirit_duration - 10) / 10)
    end
end

function modifier_forged_spirit_stats_lua:OnDestroy()
    if not IsServer() then
        return
    end
    self:GetAbility().forges[self:GetParent()] = nil 
    self:GetParent():Kill(nil, nil)
end

function modifier_forged_spirit_stats_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_LIFETIME_FRACTION,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_forged_spirit_stats_lua:GetModifierAttackRangeBonus()
    return self.spirit_attack_range
end

function modifier_forged_spirit_stats_lua:GetUnitLifetimeFraction()
    return ( ( self:GetDieTime() - GameRules:GetGameTime() ) / self:GetDuration() )
end

function modifier_forged_spirit_stats_lua:CustomOnAttackLanded(keys)
    if keys.attacker == self:GetParent() and not keys.target:IsBuilding() then
        local mod = keys.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_forged_spirit_melting_strike_debuff_lua", {duration = 5, armor_per_attack = self.armor_per_attack})
    end
end

function modifier_forged_spirit_stats_lua:GetModifierAttackSpeedBonus_Constant()
    return self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_ice_wall_dps"):GetLevel() > 0 and 50 or 0
end

modifier_forged_spirit_melting_strike_debuff_lua = class({})
--Classifications template
function modifier_forged_spirit_melting_strike_debuff_lua:GetTexture()
    return "forged_spirit_melting_strike"
end

function modifier_forged_spirit_melting_strike_debuff_lua:IsHidden()
    return false
end

function modifier_forged_spirit_melting_strike_debuff_lua:IsDebuff()
    return true
end

function modifier_forged_spirit_melting_strike_debuff_lua:IsPurgable()
    return true
end

function modifier_forged_spirit_melting_strike_debuff_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_forged_spirit_melting_strike_debuff_lua:IsStunDebuff()
    return false
end

function modifier_forged_spirit_melting_strike_debuff_lua:RemoveOnDeath()
    return true
end

function modifier_forged_spirit_melting_strike_debuff_lua:DestroyOnExpire()
    return true
end

function modifier_forged_spirit_melting_strike_debuff_lua:OnCreated(kv)
    self.armor_per_attack = 0
    if not IsServer() then
        return
    end
    self.armor_per_attack = kv.armor_per_attack
    self:SetStackCount(1)
    self:SetHasCustomTransmitterData( true )
end

function modifier_forged_spirit_melting_strike_debuff_lua:OnRefresh(kv)
    if not IsServer() then
        return
    end
    if self:GetStackCount() < 20 then
        self:IncrementStackCount()
    end
    self.armor_per_attack = kv.armor_per_attack
    self:SendBuffRefreshToClients()
end

function modifier_forged_spirit_melting_strike_debuff_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_forged_spirit_melting_strike_debuff_lua:GetModifierPhysicalArmorBonus()
    return self.armor_per_attack * -self:GetStackCount()
end

function modifier_forged_spirit_melting_strike_debuff_lua:AddCustomTransmitterData()
    return {
        armor_per_attack = self.armor_per_attack,
    }
end

function modifier_forged_spirit_melting_strike_debuff_lua:HandleCustomTransmitterData( data )
    self.armor_per_attack = data.armor_per_attack
end
