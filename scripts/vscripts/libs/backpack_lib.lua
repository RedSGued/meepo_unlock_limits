if not backpack_lib then
    backpack_lib = class({})
    backpack_lib.PLAYERS_BACKPACK = {}
    backpack_lib.BLOCKED_ITEMS_TO_BACKPACK = 
    {
        ["item_armlet"] = true,
        ["item_ward_observer"] = true,
        ["item_ward_sentry"] = true,
        ["item_ward_dispenser"] = true,
        ["item_hand_of_midas"] = true,
        ["item_hand_of_midas_custom"] = true,
        ["item_infused_raindrop"] = true,
        ["item_witch_blade"] = true,
        ["item_aeon_disk"] = true,
        ["item_tpscroll"] = true,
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
        ["item_sphere"] = true,
        ["item_greater_crit_lua"] = true,
        ["item_lesser_crit_lua"] = true,
        ["item_echo_sabre"] = true,
        ["item_gem"] = true,
        ["item_basher_lua"] = true,
        ["item_basher_bloodthorn_monkey_king_bar"] = true,
        ["item_moon_shard_lua"] = true,
        ["item_greater_recipe"] = true,
        ["item_radiance_lua"] = true,
        ["item_madstone_bundle"] = true,
        ["item_aegis"] = true,
    }
end

function backpack_lib:Init()
    CustomGameEventManager:RegisterListener( "event_take_item_from_backpack", Dynamic_Wrap(backpack_lib, "TakeItemBackpack"))
    CustomGameEventManager:RegisterListener( "event_send_item_to_backpack", Dynamic_Wrap(backpack_lib, "SendItemBackpack"))
end

function backpack_lib:InitBackPackHero(hero, slot_number)
    local player_id = hero:GetPlayerOwnerID()
    local player = PlayerResource:GetPlayer(player_id)
    backpack_lib.PLAYERS_BACKPACK[player_id] = backpack_lib.PLAYERS_BACKPACK[player_id] or {}
    for backpack_slot = 1, 6 do
        if slot_number >= backpack_slot then
            backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot] = backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot] or {}
        else
            if backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot] then
                local item = backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot].item_original
                if item then
                    for _, modifier in pairs(hero:FindAllModifiers()) do
                        if modifier and modifier:GetAbility() == item then
                            modifier:Destroy()
                        end
                    end
                    if backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot]["item_modifier"] and IsValidCustom(backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot]["item_modifier"]) then
                        backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot]["item_modifier"]:Destroy()
                    end
                    hero.networth_backpack = (hero.networth_backpack or 0) - item:GetCost()
                    hero:ModifyGold(item:GetCost(), true, 0)
                    if IsValidCustom(item) then
                        UTIL_Remove(item)
                    end
                end
            end
            backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot] = nil
        end
    end
    backpack_lib:UpdateBackpackID(player_id)
    CustomGameEventManager:Send_ServerToPlayer(player, "init_update_backpack", {slot_number = slot_number} )
end

function backpack_lib:UpdateBackpackID(player_id)
    CustomNetTables:SetTableValue("backpack_info", tostring(player_id), backpack_lib.PLAYERS_BACKPACK[player_id])
end

function backpack_lib:SendItemBackpack(data)
    local player_id = data.PlayerID
	
	-- Защита от подмены PlayerID
    -- if not player_id or not PlayerResource:IsValidPlayerID(player_id) then return end
	
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
	
    -- Проверяем, что рюкзак инициализирован и герой имеет к нему доступ
    if not backpack_lib:HasBackpackAccess(hero, player_id) then
        return
    end
    
    -- Проверяем, инициализирован ли рюкзак у этого игрока
    if not backpack_lib.PLAYERS_BACKPACK[player_id] then
        return
    end
    
    local item_index = data.item_index
    local backpack_slot = data.backpack_slot
	
    -- Проверяем, существует ли слот
    if not backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot] then
        return
    end
    
    local item_obj = EntIndexToHScript(item_index)
    if item_obj == nil then return end
    local item_dota_slot = item_obj:GetItemSlot()
    local player_item_in_slot = hero:GetItemInSlot(item_dota_slot)
    if player_item_in_slot == nil then return end
    if player_item_in_slot ~= item_obj then return end
    if backpack_lib.BLOCKED_ITEMS_TO_BACKPACK[item_obj:GetName()] then return end
    local get_item_in_backpack = backpack_lib:FindItemInBackpack(backpack_slot, player_id)
    local save_data = nil
    if get_item_in_backpack ~= nil then
        save_data = table.deepcopy(get_item_in_backpack)
    end
    backpack_lib:ForcePlayerAddItemBackpack(hero, player_id, backpack_slot, item_obj)
    if save_data then
        backpack_lib:ForcePlayerTakeItemFromBackpack(hero, player_id, backpack_slot, item_dota_slot, save_data)
    end
end

function backpack_lib:TakeItemBackpack(data)
    local player_id = data.PlayerID
	
	-- Защита от подмены PlayerID
    -- if not player_id or not PlayerResource:IsValidPlayerID(player_id) then return end
	
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
	
    -- Проверяем, что рюкзак инициализирован и герой имеет к нему доступ
    if not backpack_lib:HasBackpackAccess(hero, player_id) then
        return
    end
    
	
    -- Проверяем, инициализирован ли рюкзак у этого игрока
    if not backpack_lib.PLAYERS_BACKPACK[player_id] then
        return
    end
   
    local dota_slot = data.dota_slot
    local backpack_slot = data.backpack_slot
    local player_item_in_slot = hero:GetItemInSlot(dota_slot)
    if player_item_in_slot then
        if backpack_lib.BLOCKED_ITEMS_TO_BACKPACK[player_item_in_slot:GetName()] then return end
    end
    local get_item_in_backpack = backpack_lib:FindItemInBackpack(backpack_slot, player_id)
    if get_item_in_backpack == nil then return end
    local save_data = nil
    if player_item_in_slot then
        save_data = table.deepcopy(get_item_in_backpack)
    end
    if save_data and player_item_in_slot then
        backpack_lib:ForcePlayerAddItemBackpack(hero, player_id, backpack_slot, player_item_in_slot)
    end
    backpack_lib:ForcePlayerTakeItemFromBackpack(hero, player_id, backpack_slot, dota_slot, save_data)
end

function backpack_lib:HasBackpackAccess(hero, player_id)
    if not backpack_lib.PLAYERS_BACKPACK[player_id] then
        return false
    end
    
    -- Проверяем, что у героя есть способность, дающая доступ к рюкзаку
    if not hero:HasAbility("alchemist_corrosive_weaponry") then
        return false
    end
    
    return true
end

function backpack_lib:ForcePlayerAddItemBackpack(hero, player_id, current_slot, original_item)
    local free_slot = current_slot
    local player = PlayerResource:GetPlayer(player_id)
    if IsValidCustom(original_item) then
        local new_item = 
        {
            ["item_name"] = original_item:GetName(),
            ["charges"] = original_item:GetCurrentCharges(),
            ["charges_sub"] = original_item:GetSecondaryCharges(),
            ["item_original"] = original_item,
        }
        hero.networth_backpack = (hero.networth_backpack or 0) + original_item:GetCost()
        hero:TakeItem(original_item)
        if original_item:GetIntrinsicModifierName() ~= nil then
            local modifier_name_info = original_item:GetIntrinsicModifierName()
            local item_modifier = hero:AddNewModifier(hero, original_item, modifier_name_info, {})
            if item_modifier then
                new_item["item_modifier"] = item_modifier
            end
        end
        backpack_lib.PLAYERS_BACKPACK[player_id][current_slot] = new_item
        backpack_lib:UpdateBackpackID(player_id)
        return true
    end
end

function backpack_lib:ForcePlayerTakeItemFromBackpack(hero, player_id, backpack_slot, current_slot, save_data)
    local new_item_info = backpack_lib:FindItemInBackpack(backpack_slot, player_id)
    if save_data then
        new_item_info = save_data
    end
    if new_item_info and new_item_info["item_original"] and IsValidCustom(new_item_info["item_original"]) then
        local item_name = new_item_info["item_name"]
        for _, modifier in pairs(hero:FindAllModifiers()) do
            if modifier:GetAbility() then
                print(modifier:GetName(), modifier:GetAbility():GetAbilityName(), new_item_info["item_original"]:GetAbilityName())
            end
            if modifier and modifier:GetAbility() == new_item_info["item_original"] then
                modifier:Destroy()
            end
        end
        if new_item_info["item_modifier"] and IsValidCustom(new_item_info["item_modifier"]) then
            new_item_info["item_modifier"]:Destroy()
        end
        if new_item_info["item_original"] ~= nil then
            if not new_item_info["item_original"]:IsNull() then
                UTIL_Remove(new_item_info["item_original"])
            end
        end
        local item = CreateItem(item_name, hero, hero )
        if item then
            hero:AddItem(item)
            hero.networth_backpack = (hero.networth_backpack or 0) - item:GetCost()
            if item and IsValidCustom(item) then
                item:SetPurchaseTime(0)
                item:SetCurrentCharges( tonumber(new_item_info["charges"]))
                item:SetSecondaryCharges( tonumber(new_item_info["charges_sub"]))
                hero:SwapItems(item:GetItemSlot(), current_slot)
            end
        end
        if not save_data then
            backpack_lib.PLAYERS_BACKPACK[player_id][backpack_slot] = {}
        end
    end
    backpack_lib:UpdateBackpackID(player_id)
end

function backpack_lib:FindItemInBackpack(slot, id)
    if backpack_lib.PLAYERS_BACKPACK[id] and backpack_lib.PLAYERS_BACKPACK[id][slot] and backpack_lib.PLAYERS_BACKPACK[id][slot]["item_name"] ~= nil then
        return backpack_lib.PLAYERS_BACKPACK[id][slot]
    end
end

backpack_lib:Init()