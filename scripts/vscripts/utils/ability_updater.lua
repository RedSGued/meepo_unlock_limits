if not MeepoAbilityUpdater then
    MeepoAbilityUpdater = {}
end

function MeepoAbilityUpdater:Init()
    ListenToGameEvent('dota_player_learned_ability', Dynamic_Wrap(self, 'OnPlayerLearnedAbility'), self)
    self.functions = 
    {
        ["npc_dota_hero_lone_druid"] = Dynamic_Wrap(self, 'LoneDruidUpdater'),
        ["npc_dota_hero_kunkka"] = Dynamic_Wrap(self, 'KunkkaUpdater'),
        ["npc_dota_hero_treant"] = Dynamic_Wrap(self, 'TreantUpdater'),
        ["npc_dota_hero_silencer"] = Dynamic_Wrap(self, 'SilencerUpdater'),
        ["npc_dota_hero_earthshaker"] = Dynamic_Wrap(self, 'EarthshakerUpdater'),
    }
end

function MeepoAbilityUpdater:OnPlayerLearnedAbility(data)
    local PlayerID = data.PlayerID
    local ability_name = data.abilityname
    local hero = PlayerResource:GetSelectedHeroEntity(PlayerID)
    if hero and hero:IsRealHero() and HEROES_HAS_LEVELS_UPGRADE[hero:GetUnitName()] then
        local ability = hero:FindAbilityByName(ability_name)
        if ability and ability:GetLevel() == ability:GetUpgradeLevel() then
            if not ABILITIES_EXCEPTION[ability:GetAbilityName()] then
                send_max_level_event(ability_name, hero, nil)
            end
            if ability and ability:GetAbilityName() == "alchemist_corrosive_weaponry" then
                backpack_lib:InitBackPackHero(hero, 6)
            end
            local func = self.functions[hero:GetUnitName()]
            if func then
                func(self, hero, ability)
            end
        end
    end
end

function MeepoAbilityUpdater:LoneDruidUpdater(hero, ability)
    if ability and ability:GetAbilityName() == "lone_druid_spirit_bear" then
        local ability_new = hero:AddAbility(ability:GetName().."_30lvl")
        if ability_new then
            ability_new:SetLevel(ability:GetLevel())
            ability_new:StartCooldown(ability:GetCooldownTimeRemaining())
            hero:SwapAbilities(ability:GetName(), ability:GetName().."_30lvl", false, true)
        end
    end
    if ability and ability:GetAbilityName() == "lone_druid_spirit_link" then
        local ability_new = hero:AddAbility(ability:GetName().."_30lvl")
        if ability_new then
            ability_new:SetLevel(ability:GetLevel())
            ability_new:StartCooldown(ability:GetCooldownTimeRemaining())
            hero:SwapAbilities(ability:GetName(), ability:GetName().."_30lvl", false, true)
        end
    end
    if ability and ability:GetAbilityName() == "lone_druid_savage_roar" then
        local ability_new = hero:AddAbility(ability:GetName().."_30lvl")
        if ability_new then
            ability_new:SetLevel(ability:GetLevel())
            ability_new:StartCooldown(ability:GetCooldownTimeRemaining())
            hero:SwapAbilities(ability:GetName(), ability:GetName().."_30lvl", false, true)
        end
    end
    if ability and ability:GetAbilityName() == "lone_druid_true_form" then
        if not hero:FindAbilityByName("lone_druid_true_form_30lvl") then
            local ability_new = hero:AddAbility(ability:GetName().."_30lvl")
            if ability_new then
                ability_new:SetLevel(ability:GetLevel())
                ability_new:StartCooldown(ability:GetCooldownTimeRemaining())
                hero:SwapAbilities(ability:GetName(), ability:GetName().."_30lvl", false, true)
            end
        end
    end
    if ability and ability:GetAbilityName() == "lone_druid_true_form_30lvl" then
        local abi = hero:FindAbilityByName("lone_druid_true_form")
        if abi then
            abi:SetLevel(ability:GetLevel())
        end
    end
end

function MeepoAbilityUpdater:KunkkaUpdater(hero, ability)
    if ability and ability:GetAbilityName() == "kunkka_tidebringer" then
        local ability_new = hero:AddAbility(ability:GetName().."_30lvl")
        if ability_new then
            local toggle = ability:GetAutoCastState()
            ability_new:SetLevel(ability:GetLevel())
            ability_new:StartCooldown(ability:GetCooldownTimeRemaining())
            hero:SwapAbilities(ability:GetName(), ability:GetName().."_30lvl", false, true)
            ability:SetLevel(0)
            ability:SetActivated(false)
            if toggle then
                ability_new:ToggleAutoCast()
            end
        end
    end
    if ability and ability:GetAbilityName() == "kunkka_ghostship" then
        local ability_new = hero:AddAbility(ability:GetName().."_30lvl")
        if ability_new then
            ability_new:SetLevel(ability:GetLevel())
            ability_new:StartCooldown(ability:GetCooldownTimeRemaining())
            hero:SwapAbilities(ability:GetName(), ability:GetName().."_30lvl", false, true)
        end
    end
    if ability and ability:GetAbilityName() == "kunkka_torrent" then
        local ability_new = hero:AddAbility(ability:GetName().."_30lvl")
        if ability_new then
            ability_new:SetLevel(ability:GetLevel())
            ability_new:StartCooldown(ability:GetCooldownTimeRemaining())
            hero:SwapAbilities(ability:GetName(), ability:GetName().."_30lvl", false, true)
        end
    end
end

function MeepoAbilityUpdater:TreantUpdater(hero, ability)
    local ability_name = ability:GetAbilityName()
    if ability and ability_name == "treant_natures_grasp" then
        local new_abi = hero:AddAbility("treant_boss_burrow")
        new_abi:SetLevel(1)
        hero:AddAbility("treant_boss_unburrow"):SetLevel(1)
        local abi = hero:FindAbilityByName("treant_natures_guise")
        send_max_level_event("treant_boss_burrow", hero, "treant_boss_burrow")
        hero:SwapAbilities("treant_natures_guise", "treant_boss_burrow", true, true)
        hero:SwapAbilities("treant_natures_guise", "treant_innate_attack_damage", false, true)
        hero:AddNewModifier(hero, abi, "modifier_treant_shard_cooldown_waiter", {})
    end
    if ability and ability_name == "treant_leech_seed" then
        hero:AddNewModifier(hero, hero:GetEmptyAbilityHandler(), "modifier_treant_leech_attack_waiter", {})
        local new_abi = hero:AddAbility("treant_leech_seed_30lvl")
        new_abi:SetLevel(ability:GetLevel())
        hero:SwapAbilities(ability_name.."_30lvl", ability_name, true, false)
    end
    if ability and ability_name == "treant_overgrowth" then
        local new_ability = hero:AddAbility('treant_long_root')
        new_ability:StartCooldown(ability:GetCooldownTimeRemaining())
        new_ability:SetLevel(ability:GetLevel())
        hero:SwapAbilities("treant_overgrowth", "treant_long_root", false, true)
    end
end

function MeepoAbilityUpdater:SilencerUpdater(hero, ability)
    local ability_name = ability:GetAbilityName()
    if ability and ability_name == "silencer_glaives_of_wisdom" then
        send_max_level_event("silencer_blink", hero, "antimage/immortal/antimage_blink")
        local new_ability = hero:AddAbility("silencer_glaives_of_wisdom_30lvl")
        new_ability:SetLevel(ability:GetLevel())
        hero:SwapAbilities(ability:GetAbilityName(), new_ability:GetAbilityName(), false, true)
        new_ability:StartCooldown(ability:GetCooldownTimeRemaining())
        local blink_ability = hero:FindAbilityByName("silencer_blink")
        blink_ability:SetHidden(false)
    end

    if ability and ability_name == "silencer_last_word" then
        local new_ability = hero:AddAbility("silencer_last_word_30lvl")
        new_ability:SetLevel(ability:GetLevel())
        hero:SwapAbilities(ability:GetAbilityName(), new_ability:GetAbilityName(), false, true)
        new_ability:StartCooldown(ability:GetCooldownTimeRemaining())
        
        hero:AddNewModifier(hero, new_ability, "modifier_silencer_disable_chat", {})
    end
end

function MeepoAbilityUpdater:EarthshakerUpdater(hero, ability)
    local ability_name = ability:GetAbilityName()
    if ability and ability_name == "earthshaker_fissure_custom" then
        local burrow = hero:FindAbilityByName("earthshaker_burrow")
        send_max_level_event("earthshaker_burrow", hero, "earthshaker_burrow")
        if burrow then
            burrow:SetHidden(false)
        end
    end
    if ability and ability_name == "earthshaker_enchant_totem" then
        local fist = hero:FindAbilityByName("earthshaker_fist")
        send_max_level_event("earthshaker_fist", hero, "earthshaker_fist")
        if fist then
            fist:SetHidden(false)
        end
    end
    if ability and ability_name == "earthshaker_aftershock" then
        local abi_new = hero:AddAbility("earthshaker_aftershock_lvl30")
        hero:SwapAbilities("earthshaker_aftershock_lvl30", "earthshaker_aftershock", true, false)
        abi_new:SetLevel(ability:GetLevel())
        local stone_shield = hero:FindAbilityByName("earthshaker_stone_shield")
        if stone_shield then
            stone_shield:SetLevel(1)
        end
    end
    if ability and ability_name == "earthshaker_echo_slam" then
        hero:SwapAbilities("change_ground", "earthshaker_echo_slam", true, false)
        local change_ground_abi = hero:FindAbilityByName("change_ground")
        change_ground_abi:SetLevel(ability:GetLevel())
    end
end