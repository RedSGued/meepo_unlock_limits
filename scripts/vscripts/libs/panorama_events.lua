function MeepoBossMode:InitPanoramaListeners()
    CustomGameEventManager:RegisterListener("event_craft_successfull", Dynamic_Wrap(greater_recipe, "CraftItem"))
    CustomGameEventManager:RegisterListener("win_condition_predict", Dynamic_Wrap(web_server, "win_condition_predict"))
    CustomGameEventManager:RegisterListener("shop_manager_send_item_consume", Dynamic_Wrap(self, "shop_manager_send_item_consume"))
    CustomGameEventManager:RegisterListener("shopkeeper_ultimate_take_item", Dynamic_Wrap(self, "shopkeeper_ultimate_take_item"))
    CustomGameEventManager:RegisterListener("shopkeeper_shard_buy_item", Dynamic_Wrap(self, "shopkeeper_shard_buy_item"))
    CustomGameEventManager:RegisterListener("recipe_item_right_click", Dynamic_Wrap(self, "recipe_item_right_click"))
end

function MeepoBossMode:InitNetTables()
    CustomNetTables:SetTableValue("dota_no_limit", "upgrade_levels", ABILITIES_LIST_LEVELS_INFO)
    CustomNetTables:SetTableValue("dota_no_limit", "heroes_list", HEROES_HAS_LEVELS_UPGRADE)
    CustomNetTables:SetTableValue("dota_no_limit", "ability_exception", ABILITIES_EXCEPTION)
    CustomNetTables:SetTableValue("dota_no_limit", "ability_no_notify", ABILITIES_NO_NOTIFY)
    CustomNetTables:SetTableValue("dota_no_limit", "special_upgrade_flags", ABILITIES_SPECIAL_UPGRADE_FLAGS)
    CustomNetTables:SetTableValue("dota_no_limit", "item_recipes", greater_recipe.RECIPES)
    CustomNetTables:SetTableValue("dota_no_limit", "ability_cooldown_after_duration", ability_cooldown_after_duration)

    --поскольку эта таблица содержит функции для правильной обработке в панораме ее нужно пересохранить
    local tmp = table.deepcopy(ability_value_limits)
    for k,v in pairs(tmp) do
        tmp[k] = v
        for k1,_ in pairs(v) do
            if type(tmp[k][k1][1]) == "table" then
                tmp[k][k1][1][1] = tostring(tmp[k][k1][1][1])
                tmp[k][k1][1][2] = tostring(tmp[k][k1][1][2])
            else
                tmp[k][k1][1] = tostring(tmp[k][k1][1])
            end
            if tmp[k][k1][2] == math.min then
                tmp[k][k1][2] = "min"
            elseif tmp[k][k1][2] == math.max then
                tmp[k][k1][2] = "max"
            else
                tmp[k][k1][2] = tmp[k][k1][3]
                tmp[k][k1][3] = nil
            end
        end
    end

    CustomNetTables:SetTableValue("dota_no_limit", "ability_limits", tmp)

    MeepoBossMode.ITEMS_NAMES = {}
    MeepoBossMode.ITEMS_COST = {}

    local items = LoadKeyValues("scripts/npc/items.txt")
    local npc_ability_ids = LoadKeyValues("scripts/npc/npc_ability_ids.txt")

    for item_name, item_id in pairs(npc_ability_ids.ItemAbilities.Locked) do
        MeepoBossMode.ITEMS_NAMES[tostring(item_id)] = item_name
    end

    for name_item, info in pairs(items) do
        if info and type(info) == "table" then
            MeepoBossMode.ITEMS_COST[name_item] = tonumber(info["ItemCost"])
        end
    end

    CustomNetTables:SetTableValue("shop_keeper_items", "items_cost", MeepoBossMode.ITEMS_COST)
end

function MeepoBossMode:shop_manager_send_item_consume(data)
    if data.PlayerID == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(data.PlayerID)
    if hero and hero:IsAlive() then
        local useleess_item = 
        {
            ["item_shopkeeper_aegis"] = true,
            ["item_shopkeeper_cyclone"] = true,
            ["item_shopkeeper_cheese"] = true,
            ["item_shopkeeper_octarine_core"] = true,
            ["item_shopkeeper_sheepstick"] = true,
            ["item_shopkeeper_force_staff"] = true,
            ["item_shopkeeper_krekker"] = true,
            ["item_aegis"] = true,
            ["item_cheese"] = true,
            ["item_rapier"] = true,
            ["item_faerie_fire"] = true,
            ["item_infused_raindrop"] = true,
            ["item_clarity"] = true,
            ["item_enchanted_mango"] = true,
            ["item_famango"] = true,
            ["item_great_famango"] = true,
            ["item_greater_famango"] = true,
            ["item_blood_grenade"] = true,
            ["item_royale_with_cheese"] = true,
            ["item_flask"] = true,
            ["item_dust"] = true,
            ["item_bottle"] = true,
            ["item_ward_observer"] = true,
            ["item_ward_sentry"] = true,
            ["item_tango"] = true,
            ["item_tango_single"] = true,
            ["item_tpscroll"] = true,
            ["item_hand_of_midas"] = true,
            ["item_refresher_shard"] = true,
            ["item_smoke_of_deceit"] = true,
            ["item_ultimate_scepter"] = true,
            ["item_gem"] = true,
        }
        local modifier_shopkeeper_ability_scepter = hero:FindModifierByName("modifier_shopkeeper_ability_scepter")
        if modifier_shopkeeper_ability_scepter then
            if hero.consume_items and #hero.consume_items >= 3 then return end
            local slot = data.slot
            local item = hero:GetItemInSlot(slot)
            if item and not item:IsNull() then
                if useleess_item[item:GetName()] then
                    modifier_shopkeeper_ability_scepter:Destroy()
                    return
                end
            end
            if item and not item:IsNull() then
                local intrinsic_name = item:GetIntrinsicModifierName()
                hero:TakeItem(item)
                hero:EmitSound("Item.MoonShard.Consume")
                Timers:CreateTimer(1, function()
                    if hero and not hero:IsAlive() then return 1 end
                    hero:AddNewModifier(hero, item, intrinsic_name, {})
                end)
            end
            if modifier_shopkeeper_ability_scepter then
                if item and not item:IsNull() then
                    modifier_shopkeeper_ability_scepter.active = true
                    modifier_shopkeeper_ability_scepter.item_icon = item:GetName()
                end
                modifier_shopkeeper_ability_scepter:Destroy()
            end
        end
    end
end
function MeepoBossMode:shopkeeper_ultimate_take_item(data)
    if data.PlayerID == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(data.PlayerID)
    if hero and hero:IsAlive() then
        local item_slot = tonumber(data.item_slot)
        local item_slot_free = false
        for i=0, 5 do
            local item = hero:GetItemInSlot(i)
            if not item then
                item_slot_free = true
                break
            end
        end
        local modifier_shopkeeper_ability_4_choose = hero:FindModifierByName("modifier_shopkeeper_ability_4_choose")
        if modifier_shopkeeper_ability_4_choose then
            if not item_slot then return end
            local item_name = modifier_shopkeeper_ability_4_choose:GetServerSelectedItem(item_slot)
            if not item_name then return end
            if not item_slot_free then
                modifier_shopkeeper_ability_4_choose:Destroy()
                return
            end
            modifier_shopkeeper_ability_4_choose.use = true
            modifier_shopkeeper_ability_4_choose:Destroy()
            local shopkeeper_ability_4 = hero:FindAbilityByName("shopkeeper_ability_4")
            if shopkeeper_ability_4 then
                local duration = shopkeeper_ability_4:GetSpecialValueFor("duration")
                if IsInToolsMode() then
                    duration = 3
                end
                hero:AddNewModifier(hero, shopkeeper_ability_4, "modifier_shopkeeper_ability_4", {duration = duration, item_name = item_name})
            end
        end
    end
end

MeepoBossMode.shopkeeper_items_list_to_buy =
{
    ["item_tpscroll"] = true,
    ["item_clarity"] = true,
    ["item_faerie_fire"] = true,
    ["item_smoke_of_deceit"] = true,
    ["item_ward_observer"] = true,
    ["item_ward_sentry"] = true,
    ["item_enchanted_mango"] = true,
    ["item_flask"] = true,
    ["item_tango"] = true,
    ["item_blood_grenade"] = true,
    ["item_dust"] = true,
    ["item_bottle"] = true,
    ["item_aghanims_shard"] = true,
    ["item_greater_recipe"] = true,
    ["item_branches"] = true,
    ["item_gauntlets"] = true,
    ["item_slippers"] = true,
    ["item_mantle"] = true,
    ["item_circlet"] = true,
    ["item_belt_of_strength"] = true,
    ["item_boots_of_elves"] = true,
    ["item_robe"] = true,
    ["item_crown"] = true,
    ["item_ogre_axe"] = true,
    ["item_blade_of_alacrity"] = true,
    ["item_staff_of_wizardry"] = true,
    ["item_diadem"] = true,
    ["item_quelling_blade_lua"] = true,
    ["item_ring_of_protection"] = true,
    ["item_infused_raindrop"] = true,
    ["item_orb_of_venom"] = true,
    ["item_blight_stone_lua"] = true,
    ["item_blades_of_attack"] = true,
    ["item_gloves"] = true,
    ["item_chainmail"] = true,
    ["item_quarterstaff"] = true,
    ["item_helm_of_iron_will"] = true,
    ["item_broadsword"] = true,
    ["item_blitz_knuckles"] = true,
    ["item_javelin"] = true,
    ["item_claymore"] = true,
    ["item_mithril_hammer"] = true,
    ["item_ring_of_regen"] = true,
    ["item_sobi_mask"] = true,
    ["item_magic_stick"] = true,
    ["item_fluffy_hat"] = true,
    ["item_wind_lace"] = true,
    ["item_cloak"] = true,
    ["item_boots"] = true,
    ["item_gem"] = true,
    ["item_lifesteal"] = true,
    ["item_voodoo_mask"] = true,
    ["item_shadow_amulet"] = true,
    ["item_ghost"] = true,
    ["item_blink"] = true,
    ["item_ring_of_health"] = true,
    ["item_void_stone"] = true,
    ["item_ring_of_tarrasque"] = true,
    ["item_tiara_of_selemene"] = true,
    ["item_cornucopia"] = true,
    ["item_energy_booster"] = true,
    ["item_vitality_booster"] = true,
    ["item_point_booster"] = true,
    ["item_talisman_of_evasion"] = true,
    ["item_platemail"] = true,
    ["item_hyperstone"] = true,
    ["item_ultimate_orb"] = true,
    ["item_demon_edge"] = true,
    ["item_mystic_staff"] = true,
    ["item_reaver"] = true,
    ["item_eagle"] = true,
    ["item_relic"] = true,
}

function MeepoBossMode:shopkeeper_shard_buy_item(data)
    if data.PlayerID == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(data.PlayerID)
    if hero then
        local shopkeeper_ability_shard = hero:FindAbilityByName("shopkeeper_ability_shard")
        if shopkeeper_ability_shard then
            if not shopkeeper_ability_shard:HasActiveBuySession() then return end
            local item_name = MeepoBossMode.ITEMS_NAMES[tostring(data.item_id)]
            if not MeepoBossMode.shopkeeper_items_list_to_buy[item_name] then return end
            
            local has_refresher = false
            if item_name == "item_refresher" or item_name == "item_refresher_lua" then
                for i = 0, 8 do
                    local item = hero:GetItemInSlot(i)
                    if item and item:GetName() == item_name then
                        has_refresher = true
                        break
                    end
                end
            end
            
            local item_cost = tonumber(MeepoBossMode.ITEMS_COST[item_name])
            if item_cost ~= nil and item_cost ~= 0 then
                item_cost = item_cost - (item_cost / 100 * shopkeeper_ability_shard:GetSpecialValueFor("sale"))
            end
            if hero:GetGold() < item_cost then
                CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(hero:GetPlayerOwnerID()), "CreateIngameErrorMessage", {message = "Не хватает золота"})
                return
            end
            if not shopkeeper_ability_shard:ConsumeBuySession() then
                return
            end
            local purch_item = CreateItem(item_name, hero, hero)
            if purch_item then
                if has_refresher then
                    purch_item:StartCooldown(purch_item:GetCooldown())
                end
                purch_item:SetPurchaseTime(0)
                purch_item:SetSellable(false)
                hero:AddItem(purch_item)
                hero:SpendGold(item_cost, DOTA_ModifyGold_PurchaseItem)
            end
            shopkeeper_ability_shard:UseResources(false, false, false, true)
        end
    end
end

function MeepoBossMode:recipe_item_right_click(data)
    local iPlayerID = data.PlayerID
    local item_result = data.item_result
    local hHero = PlayerResource:GetSelectedHeroEntity(iPlayerID)

    if IsInToolsMode() then
        hHero:AddItemByName(item_result)
        return
    end
    
    local has_recipe = false
    local recipe_item = hHero:FindItemInInventoryAndBackpack("item_greater_recipe")
    local recipe_stock = GameRules:GetItemStockCount(PlayerResource:GetTeam(iPlayerID), "item_greater_recipe", iPlayerID)
    local item_components = table.shallowcopy(greater_recipe.RECIPES[item_result])
    local require_gold_for_items = recipe_item ~= nil and 0 or GetItemCost("item_greater_recipe")
    local item_list_to_remove = {}

    if not recipe_item or not (recipe_stock > 0) then
        PlayerResource:SendCustomError(hHero:GetPlayerOwnerID(), "dota_hud_error_recipe_not_available")
        return
    end

    for k,item_name in pairs(item_components) do
        local all_items = hHero:GetAllItemsInInventoryAndBackpack(item_name)
        local item
        for _,item2 in pairs(all_items) do
            if not item_list_to_remove[item2] then
                item = item2
            end
        end

        if not item then
            require_gold_for_items = require_gold_for_items + GetItemCost(item_name)
        else
            item_list_to_remove[item] = true
        end
    end

    if not (require_gold_for_items < hHero:GetTotalGold()) then
        PlayerResource:SendCustomError(hHero:GetPlayerOwnerID(), "dota_hud_error_not_enough_gold")
        return
    end

    if recipe_item ~= nil then
        hHero:RemoveItem(recipe_item)
    else
        GameRules:SetItemStockCount(recipe_stock - 1, PlayerResource:GetTeam(iPlayerID), "item_greater_recipe", iPlayerID)
    end

    for item,_ in pairs(item_list_to_remove) do
        UTIL_Remove(item)
    end
    hHero:ModifyGoldFiltered(-require_gold_for_items, false, DOTA_ModifyGold_PurchaseItem)

    EmitSoundOn("item_craft_loop", hHero)
    Timers:CreateTimer(0.5,function() 
        StopSoundOn("item_craft_loop", hHero)
        EmitSoundOn("item_craft_confirm", hHero)
        hHero:AddItemByName(item_result)
    end)
end