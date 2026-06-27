require("configs/abilities_info")

function CDOTA_PlayerResource:SendCustomError(player_id, message)
    local player = PlayerResource:GetPlayer(player_id)
    if string.sub(message, 1) ~= "#" then
        message = "#" .. message
    end
    CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = message})
end

function CDOTA_BaseNPC_Hero:GetTotalGold()
	local mod = self:FindModifierByName("modifier_gold_bank")
	if mod and mod.gold then
		totalgold = mod.gold + self:GetGold()
	else
		totalgold = self:GetGold()
	end
	return totalgold
end

function CDOTA_BaseNPC:IsOutsideTheMap(pos)
    if not pos then
        pos = self:GetAbsOrigin()
    end
    local flag = false
    if pos.x > map_edge.EdgeLengh then
        flag = true
        pos.x = map_edge.EdgeLengh
    end
    if pos.y > map_edge.EdgeLengh then
        flag = true
        pos.y = map_edge.EdgeLengh
    end
    if pos.z > 10000 then
        flag = true
        pos.z = 0
    end
    if pos.x < -map_edge.EdgeLengh then
        flag = true
        pos.x = -map_edge.EdgeLengh
    end
    if pos.y < -map_edge.EdgeLengh then
        flag = true
        pos.y = -map_edge.EdgeLengh
    end
    if pos.z < -10000 then
        flag = true
        pos.z = 0
    end
    return flag, pos
end

function CDOTABaseAbility:ToggleAltCast()
    ExecuteOrderFromTable({
        UnitIndex = self:GetCaster():GetEntityIndex(),
        OrderType = DOTA_UNIT_ORDER_CAST_TOGGLE_ALT,
        AbilityIndex = self:GetEntityIndex()
    })
end

function CDOTABaseAbility:GetAltCastState()
    return self.alt_casted or false
end

function CDOTA_BaseNPC:FindItemInInventoryAndBackpack(item_name)
    if map_edge.IsStashUnlocked then
        for i=DOTA_ITEM_STASH_MIN, DOTA_ITEM_STASH_MAX do
            local item = self:GetItemInSlot(i)
            if item and item:GetAbilityName() == item_name then
                return item
            end
        end
    end
    for i=0, 8 do
        local item = self:GetItemInSlot(i)
        if item and item:GetAbilityName() == item_name then
            return item
        end
    end
    local item = self:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
    if item and item:GetAbilityName() == item_name then
        return item
    end
    return nil
end

function CDOTA_BaseNPC:GetCountItemsInInventoryAndBackpack(hItem, item_name)
    if not hItem and not item_name then return 0 end
    if not item_name then
        item_name = hItem:GetAbilityName()
    end
    local c = 0
    if map_edge.IsStashUnlocked then
        for i=DOTA_ITEM_STASH_MIN, DOTA_ITEM_STASH_MAX do
            local item = self:GetItemInSlot(i)
            if item and item:GetAbilityName() == item_name then
                c = c + 1
            end
        end
    end
    for i=0, 8 do
        local item = self:GetItemInSlot(i)
        if item and item:GetAbilityName() == item_name then
            c = c + 1
        end
    end
    local item = self:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
    if item and item:GetAbilityName() == item_name then
        c = c + 1
    end
    return c
end

function CDOTA_BaseNPC:GetAllItemsInInventoryAndBackpack(item_name)
    if not item_name then return {} end
    local t = {}
    for i=DOTA_ITEM_STASH_MIN, DOTA_ITEM_STASH_MAX do
        local item = self:GetItemInSlot(i)
        if item and item:GetAbilityName() == item_name then
            table.insert(t, item)
        end
    end
    for i=0, 8 do
        local item = self:GetItemInSlot(i)
        if item and item:GetAbilityName() == item_name then
            table.insert(t, item)
        end
    end
    local item = self:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
    if item and item:GetAbilityName() == item_name then
        table.insert(t, item)
    end
    return t
end

function CDOTA_BaseNPC:HasShard()
    return self:HasModifier("modifier_item_aghanims_shard")
end

CDOTA_BaseNPC.aoe_increase_constant = 0
CDOTA_BaseNPC.aoe_increase_percentage = 1

function CDOTA_BaseNPC:UpdateAOEIncrease()
    local percentage = 1
    local constant = 0
    for _, modifier in pairs(self:FindAllModifiers()) do
        if modifier.GetAOEIncrease_Percentage then
            percentage = percentage + modifier:GetAOEIncrease_Percentage() / 100
        end
        if modifier.GetAOEIncrease_Constant then
            constant = constant + modifier:GetAOEIncrease_Constant()
        end    
    end
    local ent_index = self:GetEntityIndex()
    self.aoe_increase_constant = constant
    self.aoe_increase_percentage = percentage
    FireGameEvent("event_update_aoe_increase", 
    {
        ent_index = ent_index,
        aoe_increase_constant = constant,
        aoe_increase_percentage = percentage,
    })
end

function CDOTA_BaseNPC:GetAOEIncrease_Constant()
    return self.aoe_increase_constant
end

function CDOTA_BaseNPC:GetAOEIncrease_Percentage()
    return self.aoe_increase_percentage
end

function CDOTABaseAbility:GetUpgradeLevel()
    return ABILITIES_LIST_LEVELS_INFO[self:GetAbilityName()] or 30
end

function CDOTABaseAbility:bIsUpgraded()
    return self:GetLevel() >= self:GetUpgradeLevel()
end

if not CDOTA_BaseNPC.oldSwapAbilities then
	CDOTA_BaseNPC.oldSwapAbilities = CDOTA_BaseNPC.SwapAbilities
end

function CDOTA_BaseNPC:SwapAbilities(pAbilityName1, pAbilityName2, bEnable1, bEnable2)
    local abi = self:FindAbilityByName(bEnable1 and pAbilityName2 or pAbilityName1)
    if abi then
        local abi_index = abi:GetAbilityIndex()
        CustomGameEventManager:Send_ServerToPlayer(self:GetPlayerOwner(), "AbilitySwapped", {ability_index = abi_index})
    else
        print("Странно, абилка не найдена?")
        print(bEnable1, pAbilityName2, pAbilityName1, bEnable1 and pAbilityName2 or pAbilityName1)
    end
    return self.oldSwapAbilities(self, pAbilityName1, pAbilityName2, bEnable1, bEnable2)
end

function FlagExist(a,b)
	local p,c,d=1,0,b
	while a>0 and b>0 do
		local ra,rb=a%2,b%2
		if ra+rb>1 then c=c+p end
		a,b,p=(a-ra)/2,(b-rb)/2,p*2
	end
	return c==d
end

function AddFunctionToSpawnedUnit(func)
    table.insert(MeepoBossMode.OnUnitSpawnCustomFunctions, func)
end

function CDOTA_BaseNPC:ShouldApplyLimitCreep()
    if not self or self:IsNull() then return end
    if self:IsHero() then return false end
    if self:IsCreep() or self:IsSummoned() then
        return true
    end
    local class_name = self:GetClassname() 
    if string.find( "brewmaster", class_name) then
        return true
    end
    if string.find( "npc_dota_shadowshaman_serpentward", class_name) then
        return true
    end
    return false
end

function CDOTA_BaseNPC:AddNewModifier_safe(hCaster, hAbility, pszScriptName, hModifierTable)
    Timers:CreateTimer(FrameTime(),function()
        if not self:IsAlive() then
            return FrameTime()
        end
        self:AddNewModifier(hCaster, hAbility, pszScriptName, hModifierTable)
    end)
end

function CDOTA_BaseNPC:GetEmptyAbilityHandler()
    local neutral_upgrade = self:FindAbilityByName("neutral_upgrade")
    if neutral_upgrade then
        return neutral_upgrade
    end
    local ability_no_limit_modifier_handler = self:FindAbilityByName("ability_no_limit_modifier_handler")
    if not ability_no_limit_modifier_handler then
        ability_no_limit_modifier_handler = self:AddAbility("ability_no_limit_modifier_handler")
        ability_no_limit_modifier_handler:SetLevel(1)
    end
    return ability_no_limit_modifier_handler
end

function IsValidCustom(...)
    for i = 1, select("#", ...) do
        local entity = select(i, ...)
        if not entity or not entity.IsNull or entity:IsNull() then
            return false
        end
    end
    return true
end

function EaseInCubic(from, to, t)
    to = to - from
    return to * t * t * t + from
end

function EaseOutCubic(from, to, t)
    t = t - 1
    to = to - from
    return to * (t * t * t + 1) + from
end