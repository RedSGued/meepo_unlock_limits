function MeepoBossMode:InitFilters()
    MeepoBossMode.OrdersModifiers = {}
    GameRules:GetGameModeEntity():SetExecuteOrderFilter( Dynamic_Wrap( self, "ExecuteOrderFilter" ), self )
    GameRules:GetGameModeEntity():SetModifyGoldFilter(Dynamic_Wrap(self, "ModifyGoldFilter"), self)
    GameRules:GetGameModeEntity():SetModifyExperienceFilter(Dynamic_Wrap(self, "ModifyExperienceFilter"), self)
    GameRules:GetGameModeEntity():SetItemAddedToInventoryFilter(Dynamic_Wrap(self, "ItemAddedFilter"), self)
    GameRules:GetGameModeEntity():SetTrackingProjectileFilter( Dynamic_Wrap( self, "FilterTrackingProjectile" ), self )
    GameRules:GetGameModeEntity():SetModifierGainedFilter(Dynamic_Wrap(self, "ModifierGainedFilter"), self)
end

function MeepoBossMode:AddedOrdersModifier(mod)
    table.insert(MeepoBossMode.OrdersModifiers, mod)
end

function MeepoBossMode:ExecuteOrderFilter(filterTable)
    VectorTarget:OrderFilter(filterTable)
    if not filterTable.units["0"] then return true end
    local unit = EntIndexToHScript(filterTable.units["0"])
    if not unit then return true end
    
    local units_list = filterTable.units
    for _, unit_in_list_index in pairs(units_list) do
        local unit_in_list = EntIndexToHScript(unit_in_list_index)
        if unit_in_list and unit_in_list:HasModifier("modifier_no_limit_respawn_invulnerability") then
            local order_type = filterTable.order_type
            if order_type ~= DOTA_UNIT_ORDER_PURCHASE_ITEM and 
            order_type ~= DOTA_UNIT_ORDER_SELL_ITEM and 
            order_type ~= DOTA_UNIT_ORDER_DISASSEMBLE_ITEM and
            order_type ~= DOTA_UNIT_ORDER_SET_ITEM_COMBINE_LOCK and
            order_type ~= DOTA_UNIT_ORDER_DROP_ITEM and
            order_type ~= DOTA_UNIT_ORDER_DROP_ITEM_AT_FOUNTAIN and
            order_type ~= DOTA_UNIT_ORDER_PICKUP_ITEM and
            order_type ~= DOTA_UNIT_ORDER_TAKE_ITEM_FROM_NEUTRAL_ITEM_STASH then
                unit_in_list:RemoveModifierByName("modifier_no_limit_respawn_invulnerability")
            end
        end
    end
    
    local target = nil
    local ability_order = filterTable.entindex_ability and EntIndexToHScript(filterTable.entindex_ability) or nil

    if filterTable.entindex_target then
        target = EntIndexToHScript(filterTable.entindex_target)
        if target and target:GetName() == "" then
            target = nil
        end
    end

    if filterTable.order_type == DOTA_UNIT_ORDER_SET_ITEM_MARK_FOR_SELL then
        filterTable.order_type = DOTA_UNIT_ORDER_SELL_ITEM
    end

    local ok, error = pcall(function()
        for _, mod in pairs(MeepoBossMode.OrdersModifiers) do
            if mod and not mod:IsNull() then
                mod:OnOrder({unit = unit, new_pos = Vector(filterTable.position_x, filterTable.position_y, filterTable.position_z), target = target, order_type = filterTable.order_type, ability = ability_order})
            end
        end
    end)

    if filterTable.entindex_ability then
        if target then
            if target.GetUnitName and target:GetUnitName() == "npc_dota_custom_twin_gate" then
                filterTable.entindex_ability = unit:FindAbilityByName("custom_twin_gate_portal_warp"):GetEntityIndex()
                return true
            end
        end
        local ability = EntIndexToHScript(filterTable.entindex_ability)
        if ability then
            if ability.GetAbilityName and ability:GetAbilityName() == "item_refresher_lua" and filterTable.order_type == DOTA_UNIT_ORDER_DISASSEMBLE_ITEM then
                PlayerResource:SendCustomError(unit:GetPlayerOwnerID(), "dota_hud_error_cant_disassemble_item")
                return false
            elseif filterTable.order_type == DOTA_UNIT_ORDER_CAST_TOGGLE_ALT then
                FireGameEvent("event_toggle_alt_cast", 
                {
                    ent_index = ability:GetEntityIndex(),
                    is_alted = not ability.alt_casted
                })
                ability.alt_casted = not ability.alt_casted
            elseif filterTable.order_type == DOTA_UNIT_ORDER_CAST_TARGET then
                local target_flags = ability:GetAbilityTargetFlags()
                local is_tree = bit.band(target_flags, DOTA_UNIT_TARGET_TREE)
                if target and target:GetUnitName() == "npc_dota_techies_atomic_bomb" then
                    return false
                end
                if target and target:GetUnitName() == "npc_map_edge_boss" then
                    if ability:GetAbilityName() == "doom_bringer_devour" or ability:GetAbilityName() == "night_stalker_hunter_in_the_night" or ability:GetAbilityName() == "snapfire_gobble_up" then
                        return false
                    end
                end
                if unit:IsClone() and ability:GetAbilityName() == "item_moon_shard_lua" then
                    return false
                end
                if ability:GetAbilityName() == "item_moon_shard_lua" and ability.is_stolen then
                    PlayerResource:SendCustomError(unit:GetPlayerOwnerID(), "dota_hud_error_cant_cast_on_other")
                    return false
                end
            elseif filterTable.order_type == DOTA_UNIT_ORDER_DISASSEMBLE_ITEM then
                if ability.is_stolen then 
                    PlayerResource:SendCustomError(unit:GetPlayerOwnerID(), "dota_hud_error_cant_disassemble_item")
                    return false 
                end
            elseif filterTable.order_type == DOTA_UNIT_ORDER_SET_ITEM_COMBINE_LOCK then
                if ability.is_stolen then 
                    PlayerResource:SendCustomError(unit:GetPlayerOwnerID(), "dota_hud_error_unit_command_restricted")
                    return false 
                end
            end
        end
    end

    if unit and unit:HasModifier("modifier_spirit_breaker_charge_of_darkness_lua") then
        local validMoveOrders =
        {
            [DOTA_UNIT_ORDER_ATTACK_TARGET] = true,
            [DOTA_UNIT_ORDER_MOVE_TO_TARGET] = true,
            [DOTA_UNIT_ORDER_MOVE_TO_POSITION] = true,
            [DOTA_UNIT_ORDER_ATTACK_MOVE] = true,
            [DOTA_UNIT_ORDER_PICKUP_ITEM] = true,
            [DOTA_UNIT_ORDER_PICKUP_RUNE] = true,
            [DOTA_UNIT_ORDER_MOVE_TO_DIRECTION] = true,
        }
        if validMoveOrders[filterTable.order_type] then
            local charge_modifier = unit:FindModifierByName("modifier_spirit_breaker_charge_of_darkness_lua")
            if charge_modifier then
                charge_modifier:OnOrderCustom(Vector(filterTable.position_x, filterTable.position_y, filterTable.position_z), target)
            end
            return false
        end
    end

    if unit and unit:HasModifier("modifier_life_stealer_infest_lua_order_lock") then
        local except_orders =
        {
          [DOTA_UNIT_ORDER_DROP_ITEM] = true,
          [DOTA_UNIT_ORDER_GIVE_ITEM] = true,
          [DOTA_UNIT_ORDER_PICKUP_ITEM] = true,
          [DOTA_UNIT_ORDER_PURCHASE_ITEM] = true,
          [DOTA_UNIT_ORDER_SELL_ITEM] = true,
          [DOTA_UNIT_ORDER_DISASSEMBLE_ITEM] = true,
          [DOTA_UNIT_ORDER_SET_ITEM_COMBINE_LOCK] = true,
          [DOTA_UNIT_ORDER_DROP_ITEM_AT_FOUNTAIN] = true,
          [DOTA_UNIT_ORDER_TAKE_ITEM_FROM_NEUTRAL_ITEM_STASH] = true,
          [DOTA_UNIT_ORDER_CONSUME_ITEM] = true,
        }
        if except_orders[filterTable.order_type] then
            return false
        end
    end

    if unit.HasModifier and unit:HasModifier("modifier_arc_warden_spark_passive") then 
        unit:FindModifierByName("modifier_arc_warden_spark_passive"):OnOrder({
            order_type = filterTable.order_type,
            new_pos = Vector(filterTable.position_x, filterTable.position_y, filterTable.position_z),
            target = target,
        })
        return false
    end

    if unit.HasModifier and unit:HasModifier("modifier_earthshaker_burrow") then 
        return unit:FindModifierByName("modifier_earthshaker_burrow"):OnOrder({
            order_type = filterTable.order_type,
            new_pos = Vector(filterTable.position_x, filterTable.position_y, filterTable.position_z),
            target = target,
        })
    end
    
    if unit.HasModifier and unit:HasModifier("modifier_nevermore_passive_death_waiter_active") then 
        unit:FindModifierByName("modifier_nevermore_passive_death_waiter_active"):OnOrder({
            order_type = filterTable.order_type,
            new_pos = Vector(filterTable.position_x, filterTable.position_y, filterTable.position_z),
            target = target,
        })
        return false
    end

    if unit:IsCourier() then
        unit = PlayerResource:GetSelectedHeroEntity(filterTable.issuer_player_id_const)
    end

    if unit and unit.HasModifier and unit:HasModifier("modifier_arc_warden_change_team_control") then
        local except_orders =
        {
          [DOTA_UNIT_ORDER_PURCHASE_ITEM] = true,
          [DOTA_UNIT_ORDER_SELL_ITEM] = true,
        }
        if except_orders[filterTable.order_type] then
            local player = PlayerResource:GetPlayer(unit:GetPlayerOwnerID())
            CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = "#dota_hud_error_arc_change_team"})
            return false
        end
        local ability = EntIndexToHScript(filterTable.entindex_ability)
        if filterTable.order_type == DOTA_UNIT_ORDER_CAST_POSITION and (ability:GetAbilityName() == "item_ward_observer" or ability:GetAbilityName() == "item_ward_dispenser") then
            local player = PlayerResource:GetPlayer(unit:GetPlayerOwnerID())
            CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = "#dota_hud_error_arc_change_team"})
            return false
        end
    end

    if unit and unit.HasModifier and unit:HasModifier("modifier_jull_punchtron_pull_cast_ability") then
        return false
    end

    return true
end

function MeepoBossMode:ModifyGoldFilter(data)
    if data.reason_const == DOTA_ModifyGold_AbandonedRedistribute then return false end
    local state = GameRules:State_Get()
    if state < DOTA_GAMERULES_STATE_PRE_GAME then return true end
	local hero = PlayerResource:GetSelectedHeroEntity( data.player_id_const )
    local name = hero:GetUnitName()
    if name == "npc_dota_hero_techies" and hero:HasModifier("modifier_techies_explode_exp") then
        if data.reason_const == 12 then
            data.gold = math.floor(data.gold * 0.2)
        end
    end
    if data.reason_const == DOTA_ModifyGold_WardKill then
        if _G.last_protected_ward_killed_gold then
            _G.last_protected_ward_killed_gold = nil
            return false
        end
    end
    if hero and hero:GetUnitName() == "npc_dota_hero_shopkeeper" and data.reason_const == DOTA_ModifyGold_GameTick then
        return false
    end
    if data.gold > 0 and data.reason_const ~= DOTA_ModifyGold_SellItem then
        data.gold = data.gold * math.max(math.floor(GameRules:GetDOTATime(false, false) / (600 - 180)) * 2, 1)
    end
	local modifier_gold_bank = hero:FindModifierByName("modifier_gold_bank")
	local gold = hero:GetTotalGold()
    if data.gold > 0 then
        new_gold = gold + data.gold
        modifier_gold_bank:UpdateGold(math.max(new_gold - 99999, 0))
    else
        local tmp = modifier_gold_bank.gold + data.gold
        if tmp >= 0 then
            modifier_gold_bank:UpdateGold(tmp)
            data.gold = 0
        else
            modifier_gold_bank:UpdateGold(0)
            data.gold = tmp
        end
    end
    return true
end

function MeepoBossMode:ModifyExperienceFilter(data)
    if _G.last_protected_ward_killed_xp then
        _G.last_protected_ward_killed_xp = nil
        return false
    end
	local hHero
    if data.player_id_const then
        hHero = PlayerResource:GetSelectedHeroEntity( data.player_id_const )
    end
    local name = hHero.GetUnitName and hHero:GetUnitName() or ""
	if name == "npc_dota_hero_techies" and hHero:HasModifier("modifier_techies_explode_exp") then
		if event.reason_const == 1 then
			event.experience = math.floor(event.experience * 0.2)
		end
	end
    if hHero.exp_bonus then
        return true
    end
    data.experience = get_exp_multiplier(GameRules:GetDOTATime(false, false), data.player_id_const) * data.experience
    return true
end

function MeepoBossMode:ItemAddedFilter( keys )
	local unit = EntIndexToHScript(keys.inventory_parent_entindex_const)
	if unit == nil then return true end
	local item = EntIndexToHScript(keys.item_entindex_const)
	if item == nil then return true end
	if not item or item:IsNull() then return true end
	if not unit then return true end
	if unit:IsNull() then return true end
	if unit and unit:IsHero() and PlayerResource:IsFakeClient(unit:GetPlayerID()) then return true end
    if item and item.is_recipe_backpack ~= nil then
        if not unit:GetItemInSlot(0) then
            keys.suggested_slot = 0
        elseif not  unit:GetItemInSlot(1) then
            keys.suggested_slot = 1
        elseif not unit:GetItemInSlot(2) then
            keys.suggested_slot = 2
        elseif not unit:GetItemInSlot(3) then
            keys.suggested_slot = 3
        elseif not unit:GetItemInSlot(4) then
            keys.suggested_slot = 4
        elseif not unit:GetItemInSlot(5) then
            keys.suggested_slot = 5
        end
        item.is_recipe_backpack = false
    end
	return true
end

function MeepoBossMode:FilterTrackingProjectile(params)
    local hVictim = EntIndexToHScript( params["entindex_target_const"] )
    local hAttacker = EntIndexToHScript( params["entindex_source_const"] )
    if ( hVictim == nil or hAttacker == nil ) then
        return true
    end
    local has_wall = false
    local wall_ent = nil
    local ability = nil
	if hVictim.GetUnitName and hVictim:GetUnitName() == "npc_nature_wall_dummy" then
		local direction = (hAttacker:GetAbsOrigin() - hVictim:GetAbsOrigin()):Normalized()
		local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_shield_of_mars.vpcf", PATTACH_WORLDORIGIN, hVictim)
		ParticleManager:SetParticleControl(pcf, 0, hVictim:GetAbsOrigin() + Vector(0, 0, 100))
		ParticleManager:SetParticleControlForward(pcf, 0, direction)
		ParticleManager:ReleaseParticleIndex(pcf)
		return
	end
    local find_wall_yasuo = FindUnitsInLine( hAttacker:GetTeamNumber(), hAttacker:GetAbsOrigin(), hVictim:GetAbsOrigin(), nil, 50, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_ALL, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD )
	for _, wall in pairs(find_wall_yasuo) do
        if wall and wall:GetUnitName() == "npc_nature_wall_dummy" then
			local mod = wall:FindModifierByName("modifier_npc_nature_wall_lua_thinker")
			if mod:GetRemainingTime() > 0.5 then
				if (wall_ent == nil and ability == nil) or ((wall_ent:GetAbsOrigin() - hAttacker:GetAbsOrigin()):Length2D() < (wall:GetAbsOrigin() - hAttacker:GetAbsOrigin()):Length2D()) then
					has_wall = true
					wall_ent = wall
					ability = mod:GetAbility()
					break
				end
			end
		end
    end
    if has_wall and hAttacker.wall_attacked == nil and params.is_attack == 1 then
        local info = 
        {
            Target = wall_ent,
            Source = hAttacker,
            EffectName = hAttacker:GetRangedProjectileName(),
            iMoveSpeed = hAttacker:GetProjectileSpeed(),
            bDodgeable = false,
            vSourceLoc = hAttacker:GetAbsOrigin(),
            bIsAttack = true,
        }
        hAttacker.wall_attacked = true
        ProjectileManager:CreateTrackingProjectile(info)
        hAttacker.wall_attacked = nil
        return false
    end
    return true
end

function MeepoBossMode:ModifierGainedFilter(params)
    local modifier = params.name_const
    local hero = params.entindex_parent_const and EntIndexToHScript(params.entindex_parent_const)
    local caster = params.entindex_caster_const and EntIndexToHScript(params.entindex_caster_const)
    if hero == nil then return true end
    if modifier == nil then return true end
    
    if modifier == "modifier_fountain_invulnerability" then
        return false
    end
    
    local modifiers_list = hero:FindAllModifiers()
    if #modifiers_list >= 500 then
        return false
    end
    return true
end

function get_exp_multiplier(time_in_seconds, iPlayerID)
    local time_in_minutes = time_in_seconds / 60
    if time_in_minutes > 30 then
        return 10
    end
    if time_in_minutes < 10 then
        return 1
    end
    local low_level = {}
    local team = PlayerResource:GetTeam(iPlayerID)
    for ID=0, PlayerResource:GetPlayerCount()-1 do
        if PlayerResource:GetTeam(ID) == team then
            table.insert( low_level, { iPlayerID = ID, level = PlayerResource:GetLevel(ID)} )
        end
    end
    table.sort( low_level, function( a, b ) return a.level > b.level end  )
    if low_level[#low_level].iPlayerID == iPlayerID then
        if time_in_minutes < 20 then
            return 6
        elseif time_in_minutes < 30 then
            return 10
        end
    elseif low_level[#low_level-1].iPlayerID == iPlayerID then
        if time_in_minutes < 20 then
            return 4
        elseif time_in_minutes < 30 then
            return 8
        end
    elseif low_level[#low_level-2].iPlayerID == iPlayerID then
        if time_in_minutes < 20 then
            return 4
        elseif time_in_minutes < 30 then
            return 8
        end
    end
    if time_in_minutes < 20 then
        return 2
    elseif time_in_minutes < 30 then
        return 6
    end
end