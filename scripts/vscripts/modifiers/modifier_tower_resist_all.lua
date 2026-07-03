modifier_tower_resist_all = class({})

function modifier_tower_resist_all:IsHidden() return true end
function modifier_tower_resist_all:IsDebuff() return false end
function modifier_tower_resist_all:IsPurgable() return false end
function modifier_tower_resist_all:IsPurgeException() return false end
function modifier_tower_resist_all:IsStunDebuff() return false end
function modifier_tower_resist_all:RemoveOnDeath() return false end
function modifier_tower_resist_all:DestroyOnExpire() return false end

function modifier_tower_resist_all:OnCreated()
    if not IsServer() then return end
    local unit = self:GetParent()
    self.resist_physical = 0
    self.resist_magical = 0
    self.team = unit:GetTeamNumber()
    self.regen = 0
    unit:RemoveAbility("backdoor_protection")
    unit:RemoveAbility("backdoor_protection_in_base")
if string.find(unit:GetUnitName(), "tower") then
        unit:AddAbility("tower_fury_swipes")
        unit:AddAbility("tower_slow")
        self.resist_magical = 75
        if string.find(unit:GetUnitName(), "tower1") then
            self.resist_physical = 50
        elseif string.find(unit:GetUnitName(), "tower2") then
            self.resist_physical = 70
        elseif string.find(unit:GetUnitName(), "tower3") then
            self.resist_physical = 75
            self.damage_locked = true
            self.tower3_magic_block = true
        elseif string.find(unit:GetUnitName(), "tower4") then
            self.resist_physical = 75
            self.regen = 8
        end       
    elseif string.find(unit:GetUnitName(), "range_rax") then
        self.resist_physical = 96
    elseif string.find(unit:GetUnitName(), "melee_rax") then
        self.resist_physical = 96
        self.regen = 8
    elseif string.find(unit:GetUnitName(), "fort") then
        self.resist_physical = 98
        unit:AddNewModifier(unit, unit:GetEmptyAbilityHandler(), "modifier_fort_fix_crush", {})
    elseif string.find(unit:GetUnitName(), "dota_fountain") then
        unit:AddAbility("tower_fury_swipes")
        unit:AddAbility("fountain_imba")
        unit:AddAbility("fountain_regeneration")
        self.resist_magical = 90
    end
    if self.regen > 0 then
        self:GetParent():SetBaseHealthRegen(self:GetParent():GetBaseHealthRegen() + self.regen)
    end
end

function modifier_tower_resist_all:CheckState()
    return { [MODIFIER_STATE_CANNOT_MISS] = true }
end

function modifier_tower_resist_all:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
    }
end

function modifier_tower_resist_all:GetAbsoluteNoDamagePhysical(params)
    if params.original_damage <= 0 then return 0 end
    if params.damage <= 0 then return 0 end
    if params.damage_type == DAMAGE_TYPE_PHYSICAL then
        if self:IsDamageLocked() then return 1 end
    end
    return 0
end

function modifier_tower_resist_all:GetAbsoluteNoDamageMagical(params)
    if params.original_damage <= 0 then return 0 end
    if params.damage <= 0 then return 0 end
    if params.damage_type == DAMAGE_TYPE_MAGICAL then
        if self:IsDamageLocked() then return 1 end
        if self.tower3_magic_block and map_edge and map_edge.Unlocks and not map_edge.Unlocks[self.team] then return 1 end
    end
    return 0
end

function modifier_tower_resist_all:GetAbsoluteNoDamagePure(params)
    if params.original_damage <= 0 then return 0 end
    if params.damage <= 0 then return 0 end
    if params.damage_type == DAMAGE_TYPE_PURE then
        if self:IsDamageLocked() then return 1 end
    end
    return 0
end


function modifier_tower_resist_all:IsDamageLocked()
    if self.damage_locked and map_edge and map_edge.Unlocks and not map_edge.Unlocks[self.team] then
        local particle = ParticleManager:CreateParticle("particles/building_locker/building_no_damagequill.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
        if self.team == DOTA_TEAM_GOODGUYS then
            if map_edge.hgLocker_radiant then
                ParticleManager:SetParticleControlEnt(particle, 1, map_edge.hgLocker_radiant, PATTACH_POINT_FOLLOW, "attach_hitloc", map_edge.hgLocker_radiant:GetAbsOrigin(), true)
            end
        else
            if map_edge.hgLocker_dire then
                ParticleManager:SetParticleControlEnt(particle, 1, map_edge.hgLocker_dire, PATTACH_POINT_FOLLOW, "attach_hitloc", map_edge.hgLocker_dire:GetAbsOrigin(), true)
            end
        end
        ParticleManager:SetParticleControl(particle, 2, Vector(25,0,0))
        ParticleManager:SetParticleShouldCheckFoW(particle, false)
        ParticleManager:ReleaseParticleIndex(particle)
        return true
    end
end

function modifier_tower_resist_all:GetModifierIncomingDamage_Percentage(data)
    if data.damage <= 0 then return 0 end
    if data.original_damage <= 0 then return 0 end
    if IsServer() then
        self:GetParent():RemoveModifierByName("modifier_backdoor_protection")
        self:GetParent():RemoveModifierByName("modifier_backdoor_protection_in_base")
        self:GetParent():RemoveModifierByName("modifier_backdoor_protection_active")
    end
    local resist
    if data.damage_type == DAMAGE_TYPE_PHYSICAL then
        resist = self.resist_physical
    elseif data.damage_type == DAMAGE_TYPE_MAGICAL then
        resist = self.resist_magical
    else
        resist = 0
    end
    if self:IsDamageLocked() then
        return -100
    end
    if data.attacker and data.attacker:GetUnitName() == "npc_dota_hero_shopkeeper" and self:IsDamageLocked() then
        return -100
    end
    if data.attacker and data.attacker:GetUnitName() == "npc_dota_hero_meepo" then
        return math.max(((100 - resist) * 0.85 + resist) * -1, -98)
    end
    if data.attacker and data.attacker:GetUnitName() == "npc_dota_hero_leshrac" then
        local leshrac_hero = PlayerResource:GetSelectedHeroEntity(data.attacker:GetPlayerOwnerID())
        if leshrac_hero and not leshrac_hero:IsAlive() then
            return -100
        end
    end
    if data.attacker and (data.attacker:HasModifier("modifier_invulnerable") or data.attacker:IsInvulnerable()) then
        if string.find(self:GetParent():GetUnitName(), "tower") then
            return -100
        end
    end

    return resist * -1
end

function modifier_tower_resist_all:CustomOnAttack(data)
    if data.attacker~=self:GetParent() then return end
    if data.no_attack_cooldown then return end
    if GameRules:GetDOTATime(false, false) < (600 - 180) then return end
    local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self:GetParent():Script_GetAttackRange() + 100, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    local c = 0
    for _, unit in pairs(units) do
        if unit ~= data.target then
            self:GetParent():PerformAttack(unit, true, true, true, true, true, false, false)
            c = c + 1
            if c == 2 then break end
        end
    end
end