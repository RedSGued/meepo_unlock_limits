LinkLuaModifier("modifier_storm_spirit_galvanized_lua", "heroes/storm_spirit/storm_spirit_galvanized_lua/storm_spirit_galvanized_lua", 0)

storm_spirit_galvanized_lua = storm_spirit_galvanized_lua or class({})

function storm_spirit_galvanized_lua:GetIntrinsicModifierName()
    return "modifier_storm_spirit_galvanized_lua"
end

modifier_storm_spirit_galvanized_lua = modifier_storm_spirit_galvanized_lua or class({})
function modifier_storm_spirit_galvanized_lua:IsPurgable() return false end
function modifier_storm_spirit_galvanized_lua:IsPurgeException() return false end
function modifier_storm_spirit_galvanized_lua:RemoveOnDeath() return false end
function modifier_storm_spirit_galvanized_lua:IsHidden() return false end

function modifier_storm_spirit_galvanized_lua:OnCreated(data)
    local ability = self:GetAbility()
    self.mp_per_charge = ability:GetSpecialValueFor("mp_per_kill")
    self.perma_mp_per_charge = ability:GetSpecialValueFor("perma_mp_per_kill")
    self.charges_per_ult = ability:GetSpecialValueFor("charges_per_ult")
    self.charges_per_death = ability:GetSpecialValueFor("charges_per_death")
    
    self.perma_mana = 0
    self.mana = 0
    self.assists = 0
    if not IsServer() then return end
    self:SetStackCount(0)
end

function modifier_storm_spirit_galvanized_lua:UltimateUpgrade()
    for i=1, self.charges_per_ult do
        self:IncrementStackCount()
    end
end

function modifier_storm_spirit_galvanized_lua:OnStackCountChanged(stackCount)
    local cur_stacks = self:GetStackCount()
    local delta = cur_stacks - stackCount
    if cur_stacks > stackCount then
        self.perma_mana = self.perma_mana + self.perma_mp_per_charge * delta
        self.mana = self.mana + self.mp_per_charge * delta
    elseif cur_stacks < stackCount then
        self.mana = self.mana + self.mp_per_charge * delta
    end
end

function modifier_storm_spirit_galvanized_lua:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
    }
end


function modifier_storm_spirit_galvanized_lua:GetModifierConstantManaRegen()
    return self.perma_mana + self.mana
end

function modifier_storm_spirit_galvanized_lua:CustomOnDeath(event)
    local unit = event.unit
    local attacker = event.attacker
    local parent = self:GetParent()
    if unit == parent then
        for i=1, self.charges_per_death do
            self:DecrementStackCount()
        end
    end
    if parent:PassivesDisabled() then return end
    if attacker == parent and unit:IsRealHero() then
        self:IncrementStackCount()
    end 
    local cur_assists = parent:GetAssists()
    if cur_assists > self.assists then
        self.assists = cur_assists
        self:IncrementStackCount()
    end
end