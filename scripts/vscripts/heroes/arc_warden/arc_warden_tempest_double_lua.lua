LinkLuaModifier("modifier_arc_warden_tempest_double_lua", "heroes/arc_warden/arc_warden_tempest_double_lua", LUA_MODIFIER_MOTION_NONE)

arc_warden_tempest_double_lua = class({})
arc_warden_tempest_double_lua.BLOCKED_ITEMS = 
{
    ["item_ward_observer"] = true,
    ["item_ward_sentry"] = true,
    ["item_ward_dispenser"] = true,
    ["item_infused_raindrop"] = true,
    ["item_smoke_of_deceit"] = true,
    ["item_clarity"] = true,
    ["item_enchanted_mango"] = true,
    ["item_flask"] = true,
    ["item_dust"] = true,
    ["item_famango"] = true,
    ["item_great_famango"] = true,
    ["item_greater_famango"] = true,
    ["item_tango"] = true,
    ["item_blood_grenade"] = true,
    ["item_gem"] = true,
    ["item_moon_shard_lua"] = true,
    ["item_greater_recipe"] = true,
    ["item_rapier"] = true,
}
function arc_warden_tempest_double_lua:OnUnStolen()
    local abi = self:GetCaster():FindAbilityByName("arc_warden_tempest_double")
    if abi then
        self:GetCaster():RemoveAbilityByHandle(abi)
    end
end

function arc_warden_tempest_double_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "arc_warden_tempest_double_30lvl"
	end
	return "arc_warden_tempest_double"
end

function arc_warden_tempest_double_lua:Spawn()
    self:GetCaster().GetTempest = function() return nil end
end

function arc_warden_tempest_double_lua:OnUpgrade()
	if self:GetUpgradeLevel() == self:GetLevel() and not self:GetCaster():IsTempestDouble() then 
        local abi = self:GetCaster():FindAbilityByName("arc_warden_tempest_absorb")
        if abi then
            abi:SetHidden(false)
            abi:SetLevel(1)
        end
	end
end

function arc_warden_tempest_double_lua:OnSpellStart(is_disabsorb, duration)
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not is_disabsorb then
        caster:EmitSound("Hero_ArcWarden.TempestDouble")
    end
    local ability = self
    if not caster or caster:IsNull() then return end
    if caster:IsTempestDouble() then return end
    local tempest = ability:GetHerotempest()
    if not tempest or tempest:IsNull() then return end
    if not tempest:IsAlive() then
        tempest:RespawnHero(false, false)
    end
    tempest:RemoveNoDraw()
    tempest:SetHealth(caster:GetHealth())
    tempest:SetMana(caster:GetMana())
    tempest:SetRenderColor(255, 255, 255)
    -- tempest:SetBaseAgility(caster:GetBaseAgility())
    -- tempest:SetBaseStrength(caster:GetBaseStrength())
    -- tempest:SetBaseIntellect(caster:GetBaseIntellect())
    tempest:Purge(true, true, false, true, true)
    tempest:SetAbilityPoints(0)
    tempest:SetHasInventory(false)
    tempest:SetCanSellItems(false)
    tempest:ChangeTeam(caster:GetTeam())
    tempest.owner = caster
    tempest:RemoveModifierByName("modifier_fountain_invulnerability")
    tempest:RemoveModifierByName("modifier_arc_warden_tempest_double")
    tempest:RemoveModifierByName("modifier_arc_warden_tempest_double_distance_penalty")
    if self:GetSpecialValueFor("has_debuff") > 0 then
        tempest:AddNewModifier(caster, self, "modifier_arc_warden_tempest_double", {})
    end
    -- tempest:AddNewModifier(caster, self, "modifier_arc_warden_tempest_double_distance_penalty", {})
    Timers:CreateTimer(FrameTime(), function()
        tempest:RemoveModifierByName("modifier_fountain_invulnerability")
    end)
    if not duration then
        duration = ability:GetSpecialValueFor("duration")
    end
    caster.tempest_double_tempest = tempest

    tempest:RemoveGesture(ACT_DOTA_DIE)

    FindClearSpaceForUnit(tempest, self:GetCursorPosition(), true)

    tempest:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
    tempest:AddNewModifier(caster, self, "modifier_arc_warden_tempest_double_lua", {})
    
    if not is_disabsorb then
        local rune_duration = self:GetSpecialValueFor("rune_duration")
        if rune_duration > 0 then
            if self:GetSpecialValueFor("invis_rune") > 0 then
                tempest:AddNewModifier(caster, self, "modifier_rune_invis", {duration = rune_duration})
            end
            if self:GetSpecialValueFor("arcane_rune") > 0 then
                tempest:AddNewModifier(caster, self, "modifier_rune_arcane", {duration = rune_duration})
            end
            if self:GetSpecialValueFor("haste_rune") > 0 then
                tempest:AddNewModifier(caster, self, "modifier_rune_haste", {duration = rune_duration})
            end
        end
    end

    local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_arc_warden/arc_warden_tempest_cast.vpcf", PATTACH_POINT_FOLLOW, caster )
    ParticleManager:SetParticleControl(particle, 0, caster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)

    local particle2 = ParticleManager:CreateParticle( "particles/units/heroes/hero_arc_warden/arc_warden_tempest_cast.vpcf", PATTACH_POINT_FOLLOW, tempest )
    ParticleManager:SetParticleControl(particle, 0, self:GetCursorPosition())
    ParticleManager:ReleaseParticleIndex(particle2)
    
    Timers:CreateTimer(FrameTime(), function()
        self:ManageItems(tempest)
        self:ManageBuffs(tempest) 
    end)

    local abi = caster:FindAbilityByName("arc_warden_tempest_absorb")
    if abi and self:bIsUpgraded() then
        abi:SetActivated(true)
    end
end

function arc_warden_tempest_double_lua:GetHerotempest()
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    -- Создание или респавн клона
    if not self.tempest then
        if caster.tempest_double_tempest then
            self.tempest = caster.tempest_double_tempest
        else
            -- local tempest = CreateUnitByName( caster:GetUnitName(), caster:GetAbsOrigin(), true, caster, caster, caster:GetTeamNumber()  )
            local abi = caster:AddAbility("arc_warden_tempest_double")
            abi:OnSpellStart()
            local tempest
            -- Timers:CreateTimer(FrameTime(),function()
                local class_name = "npc_dota_hero_arc_warden"
                if self:IsStolen() then
                    class_name = "npc_dota_hero_rubick"
                end
                local find_tempest = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, FIND_ANY_ORDER, false )
                for _, unit in pairs(find_tempest) do
                    if unit and unit:GetClassname() == class_name and unit ~= caster then
                        tempest = unit
                        break
                    end
                end
                abi:SetHidden(true)
                abi:SetActivated(false)
                tempest:SetOwner(caster)
                tempest:AddNewModifier(caster, self, "modifier_arc_warden_tempest_double", {})
                local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_arc_warden/arc_warden_tempest_eyes.vpcf", PATTACH_ABSORIGIN, tempest )
                ParticleManager:SetParticleControlEnt(particle, 0, tempest, PATTACH_POINT_FOLLOW, "attach_head", tempest:GetAbsOrigin(), true)
                tempest.owner = caster
                tempest:SetUnitCanRespawn(true)
                tempest:SetRespawnsDisabled(true)
                tempest:RemoveModifierByName("modifier_fountain_invulnerability")
                tempest.IsRealHero = function() return true end
                tempest.IsMainHero = function() return false end
                tempest.IsTempestDouble = function() return true end
                tempest.GetOwnerEntity = function() return caster end
                caster.GetTempest = function() return tempest end
                tempest:SetControllableByPlayer(caster:GetPlayerOwnerID(), true)
                self.tempest = tempest

            -- end)
        end
    end
    return self.tempest
end

function arc_warden_tempest_double_lua:ManageItems(tempest)
    if not IsServer() then return end 
    if not tempest or tempest:IsNull() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    for i = 0 , 16 do
        local tempest_item = tempest:GetItemInSlot(i)
        if tempest_item then
            UTIL_Remove(tempest_item)
        end
    end
    -- Выдача предметов
    for itemSlot = 0,16 do
        local itemName = caster:GetItemInSlot(itemSlot)
        if itemName then 
            if not self.BLOCKED_ITEMS[itemName:GetName()] and itemName:IsPermanent() then
                local newItem = CreateItem(itemName:GetName(), nil, nil)
                tempest:AddItem(newItem)
                if itemName and itemName:GetCurrentCharges() > 0 and newItem and not newItem:IsNull() then
                    newItem:SetCurrentCharges(itemName:GetCurrentCharges())
                end
                if newItem and not newItem:IsNull() then
                    tempest:SwapItems(newItem:GetItemSlot(), itemSlot)
                end
                newItem:SetSellable(false)
                newItem:SetDroppable(false)
                newItem:SetShareability( ITEM_FULLY_SHAREABLE )
                newItem:SetPurchaser( nil )
            end
        end
    end

    local item_tpscroll = caster:FindItemInInventory("item_tpscroll_lua")
    if item_tpscroll then
        local newItem = CreateItem("item_tpscroll_lua", nil, nil)
        tempest:AddItem(newItem)
        if item_tpscroll and item_tpscroll:GetCurrentCharges() > 0 and newItem and not newItem:IsNull() then
            newItem:SetCurrentCharges(item_tpscroll:GetCurrentCharges())
        end
        newItem:SetSellable(false)
        newItem:SetDroppable(false)
        newItem:SetShareability( ITEM_FULLY_SHAREABLE )
        newItem:SetPurchaser( nil )
    end
end 

function arc_warden_tempest_double_lua:ManageBuffs(tempest) 
    if not IsServer() then return end 
    if not tempest or tempest:IsNull() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    while tempest:GetLevel() < caster:GetLevel() do
        tempest:HeroLevelUp( false )
    end

    for _,modifier in pairs(caster:FindAllModifiers()) do 
        if (modifier.StackOnIllusion ~= nil and modifier.StackOnIllusion == true) or modifier:GetName() == "modifier_item_ultimate_scepter_consumed"
        or modifier:GetName() == "modifier_item_aghanims_shard" or modifier:GetName() == "modifier_item_moon_shard_consumed_lua" then 
            local mod = tempest:FindModifierByName(modifier:GetName())
            local ability = modifier:GetAbility()
            local cast_ability = nil
            if ability and tempest:HasAbility(ability:GetName()) then 
                cast_ability = tempest:FindAbilityByName(ability:GetName())
            end
            if not mod then 
                mod = tempest:AddNewModifier(tempest, cast_ability, modifier:GetName(), {})
            end 
            if mod then 
                mod:SetStackCount(modifier:GetStackCount())
            end 
        end 
    end

    for i = 0, 9 do
        local ability = caster:GetAbilityByIndex(i)
        if ability then
            local tempest_ability = tempest:FindAbilityByName(ability:GetAbilityName())
            if tempest_ability then
                tempest_ability:SetLevel(ability:GetLevel())
                if ability:GetAbilityName() == "arc_warden_tempest_double_lua" or ability:GetAbilityName() == "arc_warden_change_team" then
                    tempest_ability:SetActivated(false)
                end
            end
        end
    end

    for i = 10, 24 do
        local ability = caster:GetAbilityByIndex(i)
        if ability and ability:IsTrained() then
            local tempest_ability = tempest:FindAbilityByName(ability:GetAbilityName())
            if tempest_ability then
                tempest:SetAbilityPoints(1)
                local newOrder = {
                    UnitIndex = tempest:GetEntityIndex(),
                    OrderType = DOTA_UNIT_ORDER_TRAIN_ABILITY,
                    AbilityIndex = tempest_ability:GetEntityIndex()
                }
                ExecuteOrderFromTable(newOrder)
            end
        end
    end
    tempest:SetAbilityPoints(0)

    if caster:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        tempest:SetRenderColor(0, 0, 190)
        local mod = tempest:FindModifierByName("modifier_arc_warden_change_team")
        if not mod then
            mod = tempest:AddNewModifier(tempest, self, "modifier_arc_warden_change_team", {})
        end
        mod:SetStackCount(DOTA_TEAM_BADGUYS)
    elseif caster:GetTeamNumber() == DOTA_TEAM_BADGUYS then
        local mod = tempest:FindModifierByName("modifier_arc_warden_change_team")
        if not mod then
            mod = tempest:AddNewModifier(tempest, self, "modifier_arc_warden_change_team", {})
        end
        mod:SetStackCount(DOTA_TEAM_GOODGUYS)

    else
        local mod = tempest:FindModifierByName("modifier_arc_warden_change_team")
        if not mod then
            mod = tempest:AddNewModifier(tempest, self, "modifier_arc_warden_change_team", {})
        end
        mod:SetStackCount(DOTA_TEAM_CUSTOM_1)
    end

    tempest:CalculateStatBonus(true)
end

modifier_arc_warden_tempest_double_lua = class({})
function modifier_arc_warden_tempest_double_lua:IsHidden() return true end
function modifier_arc_warden_tempest_double_lua:IsPurgable() return false end
function modifier_arc_warden_tempest_double_lua:OnCreated()
    local abi = self:GetCaster():FindAbilityByName("arc_warden_tempest_absorb")
    if abi then
        abi.tempest = self:GetParent()
    end
    self:GetParent().IsTempestDouble = function() return true end
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    if not IsServer() then return end
    self.bounty = ability:GetSpecialValueFor("bounty")
    self.parent = self:GetParent()
    self.caster = caster
    self.ability = ability
    -- local player = PlayerResource:GetPlayer(self:GetParent():GetPlayerOwnerID())
    -- if player then
    --     CustomGameEventManager:Send_ServerToPlayer(player, "update_tempest_entindex_js", {entindex = self:GetParent():entindex()} )
    -- end
end