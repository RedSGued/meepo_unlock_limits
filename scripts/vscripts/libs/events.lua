function MeepoBossMode:InitGameEvents()
    ListenToGameEvent("player_connect_full", Dynamic_Wrap(self, "OnConnectFull"), self )
    ListenToGameEvent("npc_spawned", Dynamic_Wrap(self, "OnUnitSpawned"), self)
    ListenToGameEvent("player_reconnected", Dynamic_Wrap(self, "OnPlayerReconnect"), self)
    ListenToGameEvent("game_rules_state_change", Dynamic_Wrap( self, "OnGameRulesStateChange" ), self )
    ListenToGameEvent("entity_killed", Dynamic_Wrap( self, "OnEntityKilled" ), self )
    ListenToGameEvent("player_chat", Dynamic_Wrap( self, "OnChat" ), self )
    ListenToGameEvent("dota_hero_inventory_item_change", Dynamic_Wrap( self, "OnHeroInventoryItemChange" ), self )
    ListenToGameEvent("player_orders_processed", Dynamic_Wrap(self, "OnPlayerOrdersProcessed"), self)
    ListenToGameEvent("dota_player_gained_level", function(data) 
        local hero = PlayerResource:GetSelectedHeroEntity( data.player_id )
        if hero:GetUnitName() == "npc_dota_hero_invoker" then return end
        local level = hero:GetLevel()
        if level == 15 or level == 16 or level == 17 or level == 19 or level == 20 or level == 21 or level == 22 then
            hero:SetAbilityPoints(hero:GetAbilityPoints() + 1)
        end
    end, nil)
    CustomGameEventManager:RegisterListener('nolimit_ability_upgraded', function(...) return self:UpgradeAbility( ... ) end)
end

function MeepoBossMode:UpgradeAbility(_, event)
    local entity = PlayerResource:GetSelectedHeroEntity(event.PlayerID)
    local ability_handle = EntIndexToHScript(event.abi_entindex)
    if ability_handle then
        local ability_name = ability_handle:GetAbilityName()
        local ability_owner = ability_handle:GetCaster()
        local ability_points = ability_owner:GetAbilityPoints()
        local ability_current_level = ability_handle:GetLevel()
        local ability_max_level = ability_handle:GetMaxLevel()
        if (not PlayerResource:IsFakeClient(ability_owner:GetPlayerOwnerID()) and not ability_owner:HasOwnerAbandoned() and (ability_owner:GetPlayerOwnerID() ~= event.PlayerID) and not PlayerResource:IsHeroSharedWithPlayerID(ability_owner:GetPlayerOwnerID(), event.PlayerID)) then
            return
        end
        local behavior = tonumber(tostring(ability_handle:GetBehavior()))
        if ability_points <= 0 or bit.band(behavior, DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE) ~= 0 or ability_handle:GetMaxLevel() == 1 or ability_handle:IsStolen() or ability_owner:GetReplicatingOtherHero() then
            return
        end
        if (ability_name == "meepo_30_level_tracker" or ability_name == "venomancer_plague_ward" or ability_name == "visage_summon_familiars" or ability_name == "lone_druid_spirit_bear" or ability_name == "brewmaster_primal_split") and ability_current_level >= ability_max_level then
            return
        end
        ability_owner:UpgradeAbility(ability_handle)
    end
end

function MeepoBossMode:InitItemCleaner()
    local marked_for_delete = false
    Timers:CreateTimer(10, function()
        if not marked_for_delete and GameRules:NumDroppedItems() > 50 then
            marked_for_delete = true
            send_nolimit_notification("#remove_dropped_items")
            Timers:CreateTimer(60, function()	
                local items_on_the_ground = Entities:FindAllByClassname("dota_item_drop")
                for _,container in ipairs(items_on_the_ground) do
                    if container and not container:IsNull() then
                        local item = container:GetContainedItem()
                        if item and item:GetAbilityName() ~= "item_time_rune" and item:GetAbilityName() ~= "item_spell_rune" then
                            UTIL_RemoveImmediate(item)
                            UTIL_RemoveImmediate(container)
                        end
                    end
                end
                marked_for_delete = false
            end)
        elseif GameRules:NumDroppedItems() > 100 then
            send_nolimit_notification("#remove_dropped_items_immidiate")
            Timers:CreateTimer(10, function()	
                local items_on_the_ground = Entities:FindAllByClassname("dota_item_drop")
                for _,container in ipairs(items_on_the_ground) do
                    if container and not container:IsNull() then
                        local item = container:GetContainedItem()
                        if item and item:GetAbilityName() ~= "item_time_rune" and item:GetAbilityName() ~= "item_spell_rune" then
                            UTIL_RemoveImmediate(item)
                            UTIL_RemoveImmediate(container)
                        end
                    end
                end
                marked_for_delete = false
            end)
            return 15
        end
        return 10
    end)
end

function MeepoBossMode:OnConnectFull(data)
    local player_index = EntIndexToHScript( data.index )
    if player_index == nil then return end
    web_server:RegisterPlayer(data.PlayerID)
    ban_lib:CheckPlayer(data.PlayerID)
end

function MeepoBossMode:OnPlayerReconnect(data)
    local player = PlayerResource:GetPlayer(data.index)
    local hHero = PlayerResource:GetSelectedHeroEntity(data.index)
    if hHero:GetTeamNumber() == DOTA_TEAM_BADGUYS then
        table.insert(MeepoBossMode.dire_table, hHero)
    elseif hHero:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        table.insert(MeepoBossMode.radiant_table, hHero)
    end
    if hHero:GetUnitName() == "npc_dota_hero_invoker" then
        local ability = hHero:FindAbilityByName("invoker_invoke_lua")
        local player = PlayerResource:GetPlayer(hHero:GetPlayerOwnerID())
        if ability and ability.is_upgraded then
            CustomGameEventManager:Send_ServerToPlayer(player, "invoker_max_level", {})
        end
    end
    CustomGameEventManager:Send_ServerToPlayer(player, "player_reconnected", {player_id = data.index})
    web_server:SendPlayerData(data.index)
end

function MeepoBossMode:OnEntityKilled( data )
    if not data.entindex_killed or not data.entindex_attacker then return end
	local killedUnit = EntIndexToHScript( data.entindex_killed )
	local killerEntity = EntIndexToHScript( data.entindex_attacker )
    if (killedUnit:GetUnitName() == "npc_dota_observer_wards" or killedUnit:GetUnitName() == "npc_dota_sentry_wards")
        and killedUnit:HasModifier("modifier_arc_warden_ward_protection") then
        _G.last_protected_ward_killed_gold = true
        _G.last_protected_ward_killed_xp = true
    end
    if killedUnit:IsClone() then
        killedUnit = killedUnit:GetCloneSource()
    end
    if killedUnit:IsRealHero() then
        if killedUnit:GetTimeUntilRespawn() > 60 or (killedUnit:GetLevel() > 18 and not killedUnit:IsReincarnating()) then
            if killedUnit:GetClassname() ~= "npc_dota_lone_druid_bear" then
                killedUnit:SetTimeUntilRespawn(60)
            end
        end
    end
end

function MeepoBossMode:OnPlayerOrdersProcessed(data)
    local player = PlayerResource:GetPlayer(data.player_id)
    if not player then return end
    local hero = player:GetAssignedHero()
    if not hero then return end
    
    if hero:HasModifier("modifier_no_limit_respawn_invulnerability") then
        local order_type = data.order_type
        if order_type ~= DOTA_UNIT_ORDER_PURCHASE_ITEM and 
           order_type ~= DOTA_UNIT_ORDER_SELL_ITEM and 
           order_type ~= DOTA_UNIT_ORDER_PICKUP_RUNE then
            hero:RemoveModifierByName("modifier_no_limit_respawn_invulnerability")
        end
    end
end

function MeepoBossMode:OnChat(data)
    if IsInToolsMode() then
        if data.text == "-w" then
            local hero = PlayerResource:GetSelectedHeroEntity(0)
        end
        if data.text == "-l" then
            local hero = PlayerResource:GetSelectedHeroEntity(0)
            MeepoBossMode:OnGameEnd(DOTA_TEAM_GOODGUYS, nil, data.attacker)
        end
        if data.text == "a" or data.text == "ф" then
            local hero = PlayerResource:GetSelectedHeroEntity(0)
            hero:SetAbilityPoints(30)
            for i=0,30 do
                hero:HeroLevelUp(false)
            end
        end
        if data.text == "souls" then
            local hero = PlayerResource:GetSelectedHeroEntity(0)
            local modifier_nevermore_necromastery_lua = hero:FindModifierByName("modifier_nevermore_necromastery_lua")
            if modifier_nevermore_necromastery_lua then
                modifier_nevermore_necromastery_lua:SetStackCount(99999)
            end
        end
        if data.text == "r" or data.text == "к" then
            local hero = PlayerResource:GetSelectedHeroEntity(0)
            PlayerResource:ReplaceHeroWithNoTransfer(0, hero:GetClassname(), 99999, 0)
        end
        if data.text == "-count" then
            GameRules:SendCustomMessage(tostring(PlayerResource:GetPlayerCount()), 0, 0)
        end
        if data.text == "d" then
            if GameRules:IsDaytime() then
                GameRules:SetTimeOfDay(0.75)
            else
                GameRules:SetTimeOfDay(0.25)
            end
        end
        if data.text == "-ability" then
            for i=0,10 do
                local hero = PlayerResource:GetSelectedHeroEntity(0)
                if hero and hero:IsRealHero() then
                    local ability = hero:GetAbilityByIndex(i)
                    if ability then
                        print(i, ability:GetName())
                    end
                end
            end
        end
    end
end

function MeepoBossMode:OnGameRulesStateChange(params)
	local state = GameRules:State_Get()
	if state == DOTA_GAMERULES_STATE_CUSTOM_GAME_SETUP then
        GameRules:LockCustomGameSetupTeamAssignment(true)
    end
    if state == DOTA_GAMERULES_STATE_HERO_SELECTION then
        web_server:EnablePublicServerData()
        if not IsInToolsMode() then
            MeepoBossMode:BlockHeroPick()
        end
	end
	if state == DOTA_GAMERULES_STATE_STRATEGY_TIME then
		for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
			if not PlayerResource:HasSelectedHero(iPlayerID) then
				local player = PlayerResource:GetPlayer(iPlayerID)
				if player then
					player:MakeRandomHeroSelection()
				end
			end
		end
	end
    if state == DOTA_GAMERULES_STATE_PRE_GAME then
        web_server:DisablePublicServerData()
        if GetMapName() == "dota" then
            local portal1 = Entities:FindByName(nil, "npc_dota_portal1")
            local portal2 = Entities:FindByName(nil, "npc_dota_portal2")
            if portal1 and portal2 then
                custom_twin_gate:AddPair(portal1, portal2)
            end

            local portal3 = Entities:FindByName(nil, "npc_dota_portal3")
            local portal4 = Entities:FindByName(nil, "npc_dota_portal4")
            if portal3 and portal4 then
                portal4:SetMaterialGroup("1")
                custom_twin_gate:AddPair(portal3, portal4)
            end
        end
        GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_BADGUYS, 6)
        GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_GOODGUYS, 6)
        for iPlayerID = 0, 10 do
            if PlayerResource:IsValidPlayer(iPlayerID) then
                PlayerResource:SetCustomBuybackCooldown(iPlayerID, 25)
            end
        end
        CreateModifierThinker(nil, nil, "modifier_event_listener", {}, Vector(), DOTA_TEAM_NEUTRALS, false)
        web_server:OpenDoubleTokenPanel()
    end
    if state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        CustomGameEventManager:Send_ServerToAllClients("close_win_predict", {})
        if not IsInToolsMode() then
            MeepoBossMode:InitExperienceBonus()
        end
        MeepoBossMode:InitTowers()
		GameRules:SetTimeOfDay(0.25)
        dummy_spawn:CreateDummyForTest()
	end
end

function MeepoBossMode:OnUnitSpawned(event)
    local spawnedUnit = EntIndexToHScript(event.entindex)
    if not spawnedUnit then return end
    if not spawnedUnit:IsRealHero() then
        Timers:CreateTimer(0.1,function()
            if not spawnedUnit or spawnedUnit:IsNull() then return end
            if spawnedUnit:ShouldApplyLimitCreep() then
                spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits_creep", {})
            end
            if spawnedUnit:GetUnitName() == "npc_dota_hero_vengefulspirit" and spawnedUnit:IsStrongIllusion() then
                spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits", {})
            end
        end)
    end
    if not spawnedUnit:IsNeutralUnitType() then
        local custom_twin_gate_portal_warp = spawnedUnit:AddAbility("custom_twin_gate_portal_warp")
        if custom_twin_gate_portal_warp then
            custom_twin_gate_portal_warp:SetLevel(1)
        end
    end

    if not spawnedUnit.bFirstSpawn and spawnedUnit:IsRealHero() then
        spawnedUnit.bFirstSpawn = true
		spawnedUnit:SetContextThink(DoUniqueString("UpdateAOEIncrease"), function(hEntity)
            hEntity:UpdateAOEIncrease()
            return 0.25
        end, 0.25)
        if spawnedUnit:GetClassname() == "npc_dota_lone_druid_bear" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits", {})
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits_creep", {})
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_no_limit_hero_handler", {})
            return
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_lone_druid" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits_druid_special", {})
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_oracle" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_npc_dota_hero_oracle_fix", {})
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_dazzle" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_npc_dota_hero_dazzle_fix", {})
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_slark" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_npc_dota_hero_slark_fix", {})
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_omniknight" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_npc_dota_hero_omniknight_fix", {})
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_dark_willow" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_npc_dota_hero_dark_willow_fix", {})
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_kunkka" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits_kunkka_special", {})
        end
        if spawnedUnit:GetUnitName() == "npc_dota_hero_invoker" then
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits_invoker_spesial", {})
        else
            spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_unlock_limits", {})
        end

        spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_gold_bank", {})
        spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_no_limit_hero_handler", {})

        local high_five_custom = spawnedUnit:FindAbilityByName("high_five_custom")
        if not high_five_custom then
            high_five_custom = spawnedUnit:AddAbility("high_five_custom")
            high_five_custom:SetLevel(1)
        end

        local shopkeeper_ability_2_cast = spawnedUnit:FindAbilityByName("shopkeeper_ability_2_cast")
        if not shopkeeper_ability_2_cast then
            shopkeeper_ability_2_cast = spawnedUnit:AddAbility("shopkeeper_ability_2_cast")
            shopkeeper_ability_2_cast:SetLevel(1)
        end
    end

    if spawnedUnit and spawnedUnit:IsHero() and not spawnedUnit.FirstInitStore then
        spawnedUnit.FirstInitStore = true
        no_limit_store:UpdateSetAttackEffect(spawnedUnit:GetPlayerOwnerID(), spawnedUnit)
        no_limit_store:UpdateEmblem(spawnedUnit:GetPlayerOwnerID(), spawnedUnit)
        no_limit_store:UpdateHeroesItems(spawnedUnit:GetPlayerOwnerID(), spawnedUnit)
        if spawnedUnit:IsRealHero() then
            no_limit_store:UpdatePlayerPet(spawnedUnit:GetPlayerOwnerID())
        end
        spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_no_limit_fountain_effect", {})
    end
    
    if spawnedUnit:IsRealHero() and spawnedUnit:IsAlive() then
        if event.is_respawn == 1 then
            if spawnedUnit:GetUnitName() ~= "npc_dota_hero_target_dummy" then
                spawnedUnit:AddNewModifier(spawnedUnit, spawnedUnit:GetEmptyAbilityHandler(), "modifier_no_limit_respawn_invulnerability", {})
            end
        end
        ban_lib:OnHeroSpawned(spawnedUnit)
    end

    for _,func in pairs(MeepoBossMode.OnUnitSpawnCustomFunctions) do
        func(spawnedUnit)
    end
end

function MeepoBossMode:OnHeroInventoryItemChange(event)
    local item = EntIndexToHScript(event.item_entindex)
    local hero = EntIndexToHScript(event.hero_entindex)
    for i=0, 20 do
        local item_handler = hero:GetItemInSlot(i)
        if item_handler then
            item_handler:SetPurchaseTime(99999)
        end
    end
    item:SetShareability(ITEM_FULLY_SHAREABLE)
end