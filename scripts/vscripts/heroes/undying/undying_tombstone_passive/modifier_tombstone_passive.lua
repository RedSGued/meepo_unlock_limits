LinkLuaModifier("modifier_zombie_ai", "heroes/undying/undying_tombstone_passive/modifier_tombstone_passive", 0)

modifier_tombstone_passive = modifier_tombstone_passive and modifier_tombstone_passive or class({})


function DeleteZombie(zombie)
    local owner = zombie:GetOwner()
    local mod = owner:FindModifierByName("modifier_tombstone_passive") 
    mod.zombies_count = max(mod.zombies_count - 1, 0) 
    zombie:ForceKill(false)
    Timers:CreateTimer(3, function()
        if zombie and not zombie:IsNull() then
            UTIL_Remove(zombie)
        end
    end)
end

function modifier_tombstone_passive:IsPurgable() return false end
function modifier_tombstone_passive:IsPurgeException() return false end
function modifier_tombstone_passive:RemoveOnDeath() return false end
function modifier_tombstone_passive:IsHidden() return true end

function modifier_tombstone_passive:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()

    self.zombies_count = 0
    self.spawn_radius = ability:GetSpecialValueFor("passive_radius")
    self:StartIntervalThink(0.01)

end

function modifier_tombstone_passive:CreateZombie(enemy)
    local origin = enemy:GetAbsOrigin()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local zombie_damage = ability:GetSpecialValueFor("zombie_damage_tooltip")
    local new_zombie = CreateUnitByName("npc_dota_unit_undying_zombie", origin, true, parent, parent, parent:GetTeamNumber())
    new_zombie:AddNewModifier(parent, ability, "modifier_zombie_ai", {spawn_radius = self.spawn_radius})
    new_zombie:GetAbilityByIndex(0):SetLevel(4)
    new_zombie:SetBaseDamageMin(zombie_damage-2)
    new_zombie:SetBaseDamageMax(zombie_damage)
    new_zombie.target = enemy
    new_zombie:SetForceAttackTarget(enemy)
    local warp = new_zombie:FindAbilityByName("twin_gate_portal_warp")
    if warp then UTIL_Remove(warp) end
    self.zombies_count = self.zombies_count + 1
end

function modifier_tombstone_passive:OnIntervalThink()
    if self.zombies_count >= 10 then return end
    local parent = self:GetParent()
    if not parent:IsAlive() then return end
    local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, self.spawn_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false 
    )

    for _, enemy in pairs(enemies) do
        if self.zombies_count >= 10 then return end
        self:CreateZombie(enemy)
    end
end

modifier_zombie_ai = modifier_zombie_ai and modifier_zombie_ai or class({})

function modifier_zombie_ai:IsPurgable() return false end
function modifier_zombie_ai:IsPurgeException() return false end
function modifier_zombie_ai:RemoveOnDeath() return true end
function modifier_zombie_ai:IsHidden() return true end

function modifier_zombie_ai:OnCreated(data)
    self.parent = self:GetParent()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
    self:SetStackCount(data.pips_count or 1)
    self.parent:SetMaxHealth(self:GetStackCount() * 4)
    self.parent:SetBaseMaxHealth(self:GetStackCount() * 4)
    self.parent:SetHealth(self:GetStackCount() * 4)
    self.spawn_radius = data.spawn_radius + 150
end

function modifier_zombie_ai:OnIntervalThink()
    local parent = self:GetParent()
    local owner = parent:GetOwner()
    local distance = (parent.target:GetAbsOrigin() - owner:GetAbsOrigin()):Length2D()

    if not owner:IsAlive() then
        DeleteZombie(parent)
    end

    if not parent.target:IsAlive() then
        DeleteZombie(parent)
    end

    if distance >= self.spawn_radius then
        DeleteZombie(parent)
    end
end

function modifier_zombie_ai:CheckState()
    return {
        [MODIFIER_STATE_MAGIC_IMMUNE] = true
    }
end

function modifier_zombie_ai:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTHBAR_PIPS,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_zombie_ai:GetModifierHealthBarPips()
    return math.min( self:GetStackCount(), 20 )
end

function modifier_zombie_ai:CustomOnAttackLanded(data)
    if data.target == self.parent then
        local chealth = self.parent:GetHealth()
        local damage = data.attacker:IsHero() and 4 or 2
        if (chealth - damage) <= 0 then
            DeleteZombie(self.parent)
        else
            self.parent:SetHealth(chealth - damage)
        end
    end
end

function modifier_zombie_ai:GetModifierIncomingDamage_Percentage()
    return -100
end
