greater_recipe = greater_recipe or class({})

greater_recipe.RECIPES = 
{
    ["item_greater_cuirass"] = {"item_assault_lua", "item_crimson_guard", "item_heart_lua"},
    ["item_skadi_nullifier_moon"] = {"item_moon_shard_lua", "item_nullifier", "item_skadi_lua"},
    ["item_satanic_heart_sange"] = {"item_heart_lua", "item_sange_lua", "item_satanic"},
    ["item_sange_and_yasha_and_kaya_x2"] = {"item_kaya_and_sange_lua", "item_sange_and_yasha_lua", "item_yasha_and_kaya_lua"},
    ["item_radiance_vessel_shivas"] = {"item_radiance_lua", "item_shivas_guard", "item_spirit_vessel"},
    ["item_pipe_gem_shroud"] = {"item_eternal_shroud_lua", "item_gem", "item_pipe_lua"},
    ["item_octarine_core_x3"] = {"item_octarine_core_lua", "item_octarine_core_lua", "item_octarine_core_lua"},
    ["item_octarine_refresher_linken"] = {"item_octarine_core_lua", "item_refresher_lua", "item_sphere"},
    ["item_butterfly_sange_and_yasha_mage_slayer"] = {"item_butterfly_lua", "item_mage_slayer", "item_sange_and_yasha_lua"},
    ["item_disperser_desolator_lesser_crit"] = {"item_desolator_lua", "item_disperser", "item_lesser_crit_lua"},
    ["item_greater_crit_gungir_kaya"] = {"item_greater_crit_lua", "item_gungir_lua", "item_kaya_lua"},
    ["item_mask_of_madness_lesser_crit_satanic"] = {"item_lesser_crit_lua", "item_mask_of_madness", "item_satanic"},
    ["item_maelstrom_gungir_monkey_king_bar"] = {"item_gungir_lua", "item_maelstrom", "item_monkey_king_bar"},
    ["item_blade_mail_radiance_aeon_disk"] = {"item_aeon_disk", "item_blade_mail", "item_radiance_lua"},
    ["item_basher_bloodthorn_monkey_king_bar"] = {"item_basher_lua", "item_bloodthorn", "item_monkey_king_bar"},
    ["item_bloodstone_x3"] = {"item_bloodstone_lua", "item_bloodstone_lua", "item_bloodstone_lua"},
    ["item_travel_boots_boots_of_bearing_guardian_greaves"] = {"item_boots_of_bearing_lua", "item_guardian_greaves_lua", "item_travel_boots_2"},
    ["item_assault_black_king_bar_platemail"] = {"item_assault_lua", "item_black_king_bar", "item_platemail"},
}

function greater_recipe:CraftItem(event)
    local player_id = event.PlayerID
    local item_result = event.item_result
    local crafter_index = event.crafter_index
    local expected_recipe = greater_recipe.RECIPES[item_result]
    if not expected_recipe then return end
    local items_used = event.items_used
    if type(items_used) ~= "table" then return end
    local hEntity = EntIndexToHScript(crafter_index)
    if not hEntity or hEntity:IsNull() then return end
    if hEntity:GetPlayerOwnerID() ~= player_id then return end
    local greater_recipe_item = hEntity:FindItemInInventory("item_greater_recipe")
    if not greater_recipe_item then return end
    local items = {}
    local item_names = {}
    local item_indexes = {}
    local inventory_items = {}
    for slot = 0, 16 do
        local inventory_item = hEntity:GetItemInSlot(slot)
        if inventory_item and not inventory_item:IsNull() then
            inventory_items[inventory_item:GetEntityIndex()] = inventory_item
        end
    end
    for i, item_index in pairs(items_used) do
        if item_indexes[item_index] then
            return
        end
        local item = inventory_items[item_index]
        if not item or item:GetContainer() ~= nil then
            return
        end
        local item_name = item:GetName()
        item_indexes[item_index] = true
        table.insert(items, item)
        table.insert(item_names, item_name)
    end
    if #items ~= #expected_recipe then return end
    table.sort(item_names)
    local flag = true
    for i, item_name in ipairs(item_names) do
        if item_name ~= expected_recipe[i] then
            flag = false
            break
        end
    end
    if not flag then return end
    for _, item in pairs(items) do
        if item:GetCaster() ~= hEntity then
            return
        end
        local container = item:GetContainer()
        if container ~= nil then
            UTIL_Remove(container)
        end
        hEntity:RemoveItem(item)
    end
    hEntity:RemoveItem(greater_recipe_item)
    hEntity:AddItemByName(item_result)
end