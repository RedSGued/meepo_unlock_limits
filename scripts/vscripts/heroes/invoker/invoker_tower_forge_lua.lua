LinkLuaModifier("modifier_invoker_tower_forge_lua", "heroes/invoker/invoker_tower_forge_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_tower_forge_melting_strike_debuff_lua", "heroes/invoker/invoker_tower_forge_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_tower_forge_lua()
    if self.tower_forge and not self.tower_forge:IsNull() then
        self.tower_forge:ForceKill(false)
    end
    local kv = OrbController:GetAbilityKV("invoker_tower_forge_lua")

    self.tower_forge = CreateUnitByName("npc_dota_invoker_forged_spirit", self:GetCursorPosition(), true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
    self.tower_forge:SetModelScale(2)
    self.tower_forge:SetHealthBarOffsetOverride(self.tower_forge:GetBaseHealthBarOffset() + 150)
    self.tower_forge:SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
    self.tower_forge:AddNewModifier(self:GetCaster(), self, "modifier_invoker_tower_forge_lua", kv)
    -- self.tower_forge:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)
    self.tower_forge:SetBaseDamageMax(kv.spirit_damage)
    self.tower_forge:SetBaseDamageMin(kv.spirit_damage)
    self.tower_forge:SetMaxMana(kv.spirit_mana)
    self.tower_forge:SetMana(kv.spirit_mana)
    self.tower_forge:SetPhysicalArmorBaseValue(kv.spirit_armor)
    self.tower_forge:SetBaseMaxHealth(kv.spirit_hp)
    self.tower_forge:SetMaxHealth(kv.spirit_hp)
    self.tower_forge:SetHealth(kv.spirit_hp)
    self.tower_forge:SetDayTimeVisionRange(kv.spirit_attack_range)
    self.tower_forge:SetNightTimeVisionRange(kv.spirit_attack_range)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_tower_forge_lua_cast_cd", {duration = kv.AbilityCooldown})
    EmitSoundOn("Hero_Invoker.ForgeSpirit", self.tower_forge)
end

function invoker_invoke_lua:invoker_tower_forge_lua_remenant()
    if self.tower_forge_remenant and not self.tower_forge_remenant:IsNull() then
        self.tower_forge_remenant:ForceKill(false)
    end
    local kv = OrbController:GetAbilityKV("invoker_tower_forge_lua")

    self.tower_forge_remenant = CreateUnitByName("npc_dota_invoker_forged_spirit", self:GetCursorPosition(), true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
    self.tower_forge_remenant:SetModelScale(2)
    self.tower_forge_remenant:SetHealthBarOffsetOverride(self.tower_forge_remenant:GetBaseHealthBarOffset() + 150)
    self.tower_forge_remenant:SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
    self.tower_forge_remenant:AddNewModifier(self:GetCaster(), self, "modifier_invoker_tower_forge_lua", kv)
    -- self.tower_forge_remenant:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)
    self.tower_forge_remenant:SetBaseDamageMax(kv.spirit_damage)
    self.tower_forge_remenant:SetBaseDamageMin(kv.spirit_damage)
    self.tower_forge_remenant:SetMaxMana(kv.spirit_mana)
    self.tower_forge_remenant:SetMana(kv.spirit_mana)
    self.tower_forge_remenant:SetPhysicalArmorBaseValue(kv.spirit_armor)
    self.tower_forge_remenant:SetBaseMaxHealth(kv.spirit_hp)
    self.tower_forge_remenant:SetMaxHealth(kv.spirit_hp)
    self.tower_forge_remenant:SetHealth(kv.spirit_hp)
    self.tower_forge_remenant:SetDayTimeVisionRange(kv.spirit_attack_range)
    self.tower_forge_remenant:SetNightTimeVisionRange(kv.spirit_attack_range)
    EmitSoundOn("Hero_Invoker.ForgeSpirit", self.tower_forge)
end

modifier_invoker_tower_forge_lua = class({})
--Classifications template
function modifier_invoker_tower_forge_lua:IsHidden()
    return true
end

function modifier_invoker_tower_forge_lua:IsDebuff()
    return false
end

function modifier_invoker_tower_forge_lua:IsPurgable()
    return false
end

function modifier_invoker_tower_forge_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_tower_forge_lua:IsStunDebuff()
    return false
end

function modifier_invoker_tower_forge_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_tower_forge_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_tower_forge_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.spirit_attack_range = kv.spirit_attack_range
    self:SetDuration(kv.spirit_duration, true)
    self.armor_per_attack = kv.armor_per_attack
    local abi = self:GetParent():FindAbilityByName("invoker_tower_forge_lua_melting_strike")
    if abi then
        abi:SetLevel(OrbController:GetOrbLevel("modifier_invoker_quas_lua"))
    end
    self.attack_target = nil
    self:StartIntervalThink(0.1)
end

function modifier_invoker_tower_forge_lua:OnIntervalThink()
    if self.attack_target ~= nil and self.attack_target:IsAlive() and (self.attack_target:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D() < self:GetParent():Script_GetAttackRange() then
        self:GetParent():MoveToTargetToAttack(self.attack_target)
        return
    end
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self:GetParent():Script_GetAttackRange(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_ALL, 0, FIND_ANY_ORDER, false)
    if #units > 0 then
        self.attack_target = units[1]
        self:GetParent():MoveToTargetToAttack(self.attack_target)
    end
end

function modifier_invoker_tower_forge_lua:OnDestroy()
    if not IsServer() then
        return
    end
    if self:GetAbility().tower_forge == self:GetParent() then
        self:GetAbility().tower_forge = nil
    else
        self:GetAbility().tower_forge_remenant = nil
    end
    self:GetParent():Kill(nil, nil)
end

function modifier_invoker_tower_forge_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_LIFETIME_FRACTION,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_invoker_tower_forge_lua:GetModifierAttackRangeBonus()
    return self.spirit_attack_range
end

function modifier_invoker_tower_forge_lua:GetUnitLifetimeFraction()
    return ( ( self:GetDieTime() - GameRules:GetGameTime() ) / self:GetDuration() )
end

function modifier_invoker_tower_forge_lua:CustomOnAttackLanded(keys)
    if keys.attacker == self:GetParent() and not keys.target:IsBuilding() then
        local mod = keys.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_tower_forge_melting_strike_debuff_lua", {duration = 5, armor_per_attack = self.armor_per_attack})
    end
end

function modifier_invoker_tower_forge_lua:CheckState()
    return {
        -- [MODIFIER_STATE_UNSELECTABLE] = true
    }
end

modifier_invoker_tower_forge_melting_strike_debuff_lua = class({})
--Classifications template
function modifier_invoker_tower_forge_melting_strike_debuff_lua:GetTexture()
    return "forged_spirit_melting_strike"
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:IsHidden()
    return false
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:IsDebuff()
    return true
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:IsPurgable()
    return true
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_tower_forge_melting_strike_debuff_lua:IsStunDebuff()
    return false
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:OnCreated(kv)
    self.armor_per_attack = 0
    if not IsServer() then
        return
    end
    self.armor_per_attack = kv.armor_per_attack
    self:SetStackCount(1)
    self:SetHasCustomTransmitterData( true )
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:OnRefresh(kv)
    if not IsServer() then
        return
    end
    if self:GetStackCount() < 20 then
        self:IncrementStackCount()
    end
    self.armor_per_attack = kv.armor_per_attack
    self:SendBuffRefreshToClients()
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:GetModifierPhysicalArmorBonus()
    return self.armor_per_attack * -self:GetStackCount()
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:AddCustomTransmitterData()
    return {
        armor_per_attack = self.armor_per_attack,
    }
end

function modifier_invoker_tower_forge_melting_strike_debuff_lua:HandleCustomTransmitterData( data )
    self.armor_per_attack = data.armor_per_attack
end
