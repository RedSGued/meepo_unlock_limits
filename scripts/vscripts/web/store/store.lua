require("web/store/store_data")

if no_limit_store == nil then
    no_limit_store = class({})
end

function no_limit_store:InitStore()
    CustomGameEventManager:RegisterListener( "no_limit_store_buy_item", Dynamic_Wrap(no_limit_store, "no_limit_store_buy_item"))
    CustomGameEventManager:RegisterListener( "no_limit_store_set_high_five", Dynamic_Wrap(no_limit_store, "no_limit_store_set_high_five"))
    CustomGameEventManager:RegisterListener( "no_limit_store_set_pet", Dynamic_Wrap(no_limit_store, "no_limit_store_set_pet"))
    CustomGameEventManager:RegisterListener( "no_limit_store_set_attack_effect", Dynamic_Wrap(no_limit_store, "no_limit_store_set_attack_effect"))
    CustomGameEventManager:RegisterListener( "no_limit_store_set_emblem", Dynamic_Wrap(no_limit_store, "no_limit_store_set_emblem"))
    CustomGameEventManager:RegisterListener( "no_limit_store_set_fountain_effect", Dynamic_Wrap(no_limit_store, "no_limit_store_set_fountain_effect"))
    CustomGameEventManager:RegisterListener( "no_limit_store_tip_player", Dynamic_Wrap(no_limit_store, "no_limit_store_tip_player"))
    CustomGameEventManager:RegisterListener( "no_limit_shop_promocode_activate", Dynamic_Wrap(no_limit_store, "no_limit_shop_promocode_activate"))
    CustomGameEventManager:RegisterListener( "no_limit_store_set_item_hero", Dynamic_Wrap(no_limit_store, "no_limit_store_set_item_hero"))
end

function no_limit_store:no_limit_store_buy_item(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local item_id = data.item_id
    if item_id == nil then return end
    local item_cost = ITEMS_DATA_COST[item_id]
    if item_cost == nil then return end
    if web_server.players_list[player_id] == nil then return end
    if web_server.players_list[player_id].player_coins < item_cost then return end
    web_server.players_list[player_id].player_coins = web_server.players_list[player_id].player_coins - item_cost
    table.insert(web_server.players_list[player_id].items_data, item_id)
    web_server:SendPlayerData(player_id)
    local post_data = 
    {
        player = 
        {
            {
                item_id = item_id,
                change_coins = -item_cost,
                steamid = web_server.players_list[player_id].steamid,
            }
        },
    }
    SendData(web_server.url .. '/dota_no_limit/player_buy_item.php', post_data, nil)
end

function no_limit_store:no_limit_store_set_high_five(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local item_id = data.item_id
    if item_id == nil then return end
    if web_server.players_list[player_id] == nil then return end
    if not no_limit_store:PlayerHasItem(player_id, item_id) then return end
    if web_server.players_list[player_id].high_five_item == item_id then
        web_server.players_list[player_id].high_five_item = 0
    else
        web_server.players_list[player_id].high_five_item = item_id
    end
    web_server:SendPlayerData(player_id)
end

function no_limit_store:no_limit_store_set_pet(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local item_id = data.item_id
    if item_id == nil then return end
    if web_server.players_list[player_id] == nil then return end
    if not no_limit_store:PlayerHasItem(player_id, item_id) then return end
    if web_server.players_list[player_id].selected_pet_item == item_id then
        web_server.players_list[player_id].selected_pet_item = 0
    else
        web_server.players_list[player_id].selected_pet_item = item_id
    end
    no_limit_store:UpdatePlayerPet(player_id)
    web_server:SendPlayerData(player_id)
end

function no_limit_store:no_limit_store_set_attack_effect(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local item_id = data.item_id
    if item_id == nil then return end
    if web_server.players_list[player_id] == nil then return end
    if not no_limit_store:PlayerHasItem(player_id, item_id) then return end
    if web_server.players_list[player_id].attack_effect_item == item_id then
        web_server.players_list[player_id].attack_effect_item = 0
    else
        web_server.players_list[player_id].attack_effect_item = item_id
    end
    no_limit_store:UpdateSetAttackEffect(player_id)
    web_server:SendPlayerData(player_id)
end

function no_limit_store:no_limit_store_set_emblem(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local item_id = data.item_id
    if item_id == nil then return end
    if web_server.players_list[player_id] == nil then return end
    if not no_limit_store:PlayerHasItem(player_id, item_id) then return end
    if web_server.players_list[player_id].emblem_item == item_id then
        web_server.players_list[player_id].emblem_item = 0
    else
        web_server.players_list[player_id].emblem_item = item_id
    end
    no_limit_store:UpdateEmblem(player_id)
    web_server:SendPlayerData(player_id)
end

function no_limit_store:UpdateEmblem(player_id, alt_unit)
    local player_id = player_id
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    if alt_unit and alt_unit:IsIllusion() then
        hero = alt_unit
    end
    if web_server.players_list[player_id] == nil then return end
    local emblem_effect = EMBLEMS_EFFECTS[web_server.players_list[player_id].emblem_item]
    if emblem_effect == nil then return end
    if web_server.players_list[player_id].emblem_item == 0 then
        if hero.particle_emblem ~= nil then
            ParticleManager:DestroyParticle(hero.particle_emblem, true)
            ParticleManager:ReleaseParticleIndex(hero.particle_emblem)
            hero.particle_emblem = nil
        end
    else
        if hero.particle_emblem ~= nil then
            ParticleManager:DestroyParticle(hero.particle_emblem, true)
            ParticleManager:ReleaseParticleIndex(hero.particle_emblem)
            hero.particle_emblem = nil
        end
        hero.particle_emblem = ParticleManager:CreateParticle(emblem_effect, PATTACH_ABSORIGIN_FOLLOW, hero)
        ParticleManager:SetParticleControl(hero.particle_emblem, 0, hero:GetAbsOrigin())
    end
end

function no_limit_store:UpdateSetAttackEffect(player_id, alt_unit)
    local player_id = player_id
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    if alt_unit and alt_unit:IsIllusion() then
        hero = alt_unit
    end
    if web_server.players_list[player_id] == nil then return end
    local attack_effect = ATTACK_EFFECTS[web_server.players_list[player_id].attack_effect_item]
    if attack_effect == nil then return end
    if hero.default_attack_effect == nil then
        hero.default_attack_effect = hero:GetRangedProjectileName()
    end
    if web_server.players_list[player_id].attack_effect_item == 0 then
        hero:SetRangedProjectileName(hero.default_attack_effect)
    else
        hero:SetRangedProjectileName(attack_effect)
    end
end

function no_limit_store:UpdatePlayerPet(player_id)
    local player_id = player_id
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    if web_server.players_list[player_id] == nil then return end
    local pet_info = PETS_DATA[web_server.players_list[player_id].selected_pet_item]
    if pet_info == nil then return end
    if web_server.players_list[player_id].selected_pet_item == 0 then
        local hero_pet = hero.unit_pet
        if hero_pet ~= nil then
            UTIL_Remove(hero_pet)
            hero.unit_pet = nil
        end
    else
        local hero_pet = hero.unit_pet
        if hero_pet == nil then
            hero.unit_pet = CreateUnitByName("npc_no_limit_pet", hero:GetAbsOrigin() + RandomVector(RandomFloat(0,100)), true, hero, nil, hero:GetTeamNumber())
            hero.unit_pet:SetOwner(hero)
            hero.unit_pet:AddNewModifier( hero.unit_pet, nil, "modifier_npc_no_limit_pet", {} )
        end
        hero.unit_pet:SetModel(pet_info[1])
        hero.unit_pet:SetOriginalModel(pet_info[1])
        hero.unit_pet:SetModelScale(pet_info[2] or 1)
    end
end

function no_limit_store:no_limit_store_set_fountain_effect(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local item_id = data.item_id
    if item_id == nil then return end
    if web_server.players_list[player_id] == nil then return end
    if not no_limit_store:PlayerHasItem(player_id, item_id) then return end
    if web_server.players_list[player_id].fountain_effect_item == item_id then
        web_server.players_list[player_id].fountain_effect_item = 0
    else
        web_server.players_list[player_id].fountain_effect_item = item_id
    end
    local modifier_no_limit_fountain_effect = hero:FindModifierByName("modifier_no_limit_fountain_effect")
    if modifier_no_limit_fountain_effect then
        modifier_no_limit_fountain_effect:UpdateParticle()
    end
    web_server:SendPlayerData(player_id)
end

function no_limit_store:PlayerHasItem(player_id, item_id)
    local player_info = web_server.players_list[player_id]
    if player_info then
        local player_shop_table_items = player_info.items_data
        for _, item_id_inventory in pairs(player_shop_table_items) do
            if tostring(item_id_inventory) == tostring(item_id) then
                return true
            end
        end
    end
	return false
end

function no_limit_store:no_limit_store_tip_player(data)
    local player_id = tonumber(data.PlayerID)
    local target_id = tonumber(data.target_id)
    if player_id == nil then return end
    if target_id == nil then return end
    if player_id == target_id then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local target_player = PlayerResource:GetPlayer(target_id)
    if target_player == nil then return end
    local target_hero = PlayerResource:GetSelectedHeroEntity(target_id)
    if target_hero == nil then return end
    local tip_table = CustomNetTables:GetTableValue("tip_table", tostring(player_id))
    if tip_table == nil or tonumber(tip_table.enable) ~= 1 then return end
    CustomGameEventManager:Send_ServerToAllClients("event_no_limit_create_tip_notification", {player_id_1 = player_id, player_id_2 = target_id})
    if web_server.players_list[target_id] then
        web_server.players_list[target_id].tip_for_game = web_server.players_list[target_id].tip_for_game + 1
    end
    CustomNetTables:SetTableValue("tip_table", tostring(player_id), {enable = 0})
    Timers:CreateTimer(10, function()
        CustomNetTables:SetTableValue("tip_table", tostring(player_id), {enable = 1})
    end)
end

function no_limit_store:no_limit_shop_promocode_activate(data)
    local promo_code = data.promo_name
    local id = data.PlayerID
    if web_server.players_list[id] == nil then return end
    local UsePromo = function(data, id)
        if data then
            no_limit_store:ActivatePromoCode(data, id)
        end
    end
    local post_data = 
    {
        promo_code = promo_code,
        steamid = web_server.players_list[id].steamid,
    }
    SendData(web_server.url .. '/dota_no_limit/player_send_promo_code.php', post_data, function(data) UsePromo(data, id) end)
end

function no_limit_store:ActivatePromoCode(data, id)
    if data then
        if tonumber(data.succes) == 1 then
            web_server.players_list[id].player_coins = web_server.players_list[id].player_coins + tonumber(data.coins)
            web_server.players_list[id].sub_time = web_server.players_list[id].sub_time + tonumber(data.sub_time)
            if data.item_id ~= 0 then
                table.insert(web_server.players_list[id].items_data, tonumber(data.item_id))
            end
            web_server:SendPlayerData(id)
        end
        local player_inf = PlayerResource:GetPlayer(id)
        if player_inf then
            if tonumber(data.succes) == 1 then
                CustomGameEventManager:Send_ServerToPlayer(player_inf, "event_promocode_updater", {})
            else
                CustomGameEventManager:Send_ServerToPlayer(player_inf, "event_promocode_updater", {error_name = tonumber(data.error)})
            end
        end
    end
end

function no_limit_store:no_limit_store_set_item_hero(data)
    local player_id = data.PlayerID
    if player_id == nil then return end
    local player = PlayerResource:GetPlayer(player_id)
    if player == nil then return end
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if hero == nil then return end
    local item_id = data.item_id
    if item_id == nil then return end
    if web_server.players_list[player_id] == nil then return end
    if not no_limit_store:PlayerHasItem(player_id, item_id) then return end
    if not no_limit_store:HasItemInActive(player_id, item_id) then
        table.insert(web_server.players_list[player_id].activate_items, item_id)
    else
        table.remove_item(web_server.players_list[player_id].activate_items, item_id)
    end
    no_limit_store:UpdateHeroesItems(player_id, hero)
    web_server:SendPlayerData(player_id)
end

function no_limit_store:HasItemInActive(player_id, item_id)
    for _, item in pairs(web_server.players_list[player_id].activate_items) do
        if item == item_id then
            return true
        end
    end
    return false
end

function no_limit_store:UpdateHeroesItems(player_id, hero)
    local is_item_change = false
    if hero:GetUnitName() == "npc_dota_hero_skeleton_king" then
        if no_limit_store:HasItemInActive(player_id, 74) then
            if hero.original_model == nil then
                hero.original_model = hero:GetModelName()
            end
            if hero.original_model_scale == nil then
                hero.original_model_scale = hero:GetModelScale()
            end
            hero:SetModel("models/wk/wk_sauron_fixed.vmdl")
            hero:SetOriginalModel("models/wk/wk_sauron_fixed.vmdl")
            is_item_change = true
        end
    end
    if hero:GetUnitName() == "npc_dota_hero_pudge" then
        if no_limit_store:HasItemInActive(player_id, 75) then
            if hero.original_model == nil then
                hero.original_model = hero:GetModelName()
            end
            if hero.original_model_scale == nil then
                hero.original_model_scale = hero:GetModelScale()
            end
            hero:SetModel("models/santa/santa.vmdl")
            hero:SetOriginalModel("models/santa/santa.vmdl")
            is_item_change = true
        end
    end
    if hero:GetUnitName() == "npc_dota_hero_antimage" then
        if no_limit_store:HasItemInActive(player_id, 76) then
            if hero.original_model == nil then
                hero.original_model = hero:GetModelName()
            end
            if hero.original_model_scale == nil then
                hero.original_model_scale = hero:GetModelScale()
            end
            hero:SetModel("models/antimage/fly_model/fly_am.vmdl")
            hero:SetOriginalModel("models/antimage/fly_model/fly_am.vmdl")
            is_item_change = true
        end
    end
    if hero:GetUnitName() == "npc_dota_hero_life_stealer" then
        if no_limit_store:HasItemInActive(player_id, 77) then
            if hero.original_model == nil then
                hero.original_model = hero:GetModelName()
            end
            if hero.original_model_scale == nil then
                hero.original_model_scale = hero:GetModelScale()
            end
            hero:SetModel("models/life/golum_geometry.vmdl")
            hero:SetOriginalModel("models/life/golum_geometry.vmdl")
            is_item_change = true
        end
    end
    local children = hero:GetChildren();
    for k,child in pairs(children) do
        if child:GetClassname() == "dota_item_wearable" then
            if is_item_change then
                hero:AddNewModifier(hero, hero:GetEmptyAbilityHandler(), "modifier_no_limit_items_change", {})
                if hero:GetUnitName() == "npc_dota_hero_pudge" then
                    local hHook = hero:GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
                    if hHook ~= child then
                        child:AddEffects(EF_NODRAW);
                    end
                else
                    child:AddEffects(EF_NODRAW);
                end
            else
                local modifier_no_limit_items_change = hero:FindModifierByName("modifier_no_limit_items_change")
                if modifier_no_limit_items_change then
                    modifier_no_limit_items_change:Destroy()
                end
                child:RemoveEffects(EF_NODRAW);
                if hero.original_model ~= nil then
                    hero:SetModel(hero.original_model)
                    hero:SetOriginalModel(hero.original_model)
                    hero:SetModelScale(hero.original_model_scale)
                end
            end
        end
    end
end