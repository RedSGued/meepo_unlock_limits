-- Если хочешь, чтоб было не больше, то используй math.min, если не меньше, то math.max
-- [1] - ограниченное значение
-- [2] - функция
-- [3]: - токен локализации для тултипа (только для кастомной функции) нужен для отображения в панораме
-- -- -- limit_after_max - значение после максимального меняется на [1] за уровень
-- -- -- return_unlimitet - возвращает значение без ограничения
-- -- -- change_start_with_step - возвращает значени ([1].start + [1].step * lvl)
-- -- -- value_changed_base_dota - значение не такое как в доте

_G.ability_value_limits = 
{
    ["weaver_the_swarm"] = {
        ["attack_rate"] = {0.3, math.max},
    },
    ["razor_eye_of_the_storm"] = {
        ["strike_interval"] = {0.3, math.max},
    },
    ["slark_barracuda"] = {
        ["bonus_movement_speed"] = {
            {start = 6, step = 6},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
        ["linger_duration"] = {5, math.min},
        ["bonus_regen"] = {130, math.min},
    },
    ["tiny_grow_lua"] = {
        ["move_speed"] = {200, math.min},
        ["attack_speed_reduction"] = {-60, math.min},
    },
     ["ancient_apparition_ice_blast"] = {
        ["frostbite_duration"] = {15, math.min},
        ["kill_pct"] = {50, math.min},
    },
    ["hoodwink_sharpshooter"] = {
        ["arrow_range"] = {2000, math.min},
        ["arrow_width"] = {2000, math.min},
    },
    ["tiny_grow_lua"] = {
        ["attack_speed_reduction"] = {-60, math.max},
    },
    ["meepo_divided_we_stand"] = {
        ["magic_resist"] = {50, math.min},
    },
    ["meepo_30_level_tracker"] = {
        ["magic_resist"] = {50, math.min},
    },
    ["skeleton_king_vampiric_spirit"] = {
        ["duration"] = {10, math.min},
    },
    ["undying_flesh_golem_lua"] = {
        ["movement_bonus"] = {200, math.min},
    },
    ["tiny_tree_grab_lua"] = {
        ["splash_pct"] = {100, math.min},
    },
    ["alchemist_chemical_rage_lua"] = {
        ["bonus_movespeed"] = {200, math.min},
    },
    ["tiny_toss_lua"] = {
        ["bonus_land_damage_pct"] = {35, math.min},
    },
    ["luna_lunar_orbit"] = {
        ["rotating_glaives_damage_reduction"] = {50, math.min},
    },
    ["lich_frost_shield"] = {
        ["damage_reduction"] = {60, math.min},
    },
    ["bristleback_bristleback_lua"] = {
        ["side_damage_reduction"] = {85, math.min},
        ["back_damage_reduction"] = {85, math.min},
        ["quill_release_threshold"] = {200, math.max},
    },
    ["ogre_magi_ignite_custom"] = {
        ["duration"] = {8, math.min},
    },
    ["tiny_tree_grab_lua"] = {
        ["bonus_damage_buildings"] = {60, math.min},
    },
    ["huskar_berserkers_blood_lua"] = {
        ["maximum_health_regen"] = {150, math.min},
    },
    ["shredder_reactive_armor"] = {
        ["stack_limit"] = {500, math.min},
    },
    ["faceless_void_time_zone_30lvl"] = {
        ["duration"] = {10, math.min},
    },
    ["faceless_void_chronosphere_30lvl"] = {
        ["duration"] = {10, math.min},
    },
    ["faceless_void_chronosphere"] = {
        ["duration"] = {10, math.min},
    },
    ["bristleback_warpath_lua"] = {
        ["max_stacks"] = {15, math.min},
        ["move_speed_per_stack"] = {20, math.min},
    },
    ["hobgen_flame"] = {
        ["damage_fire"] = {4, math.min},
    },
    ["faceless_void_distortion_field"] = {
        ["attack_projectile_slow"] = {95, math.min},
    },
    ["shopkeeper_ability_3"] = {
        ["duration"] = {5, math.min},
    },
    ["chaos_knight_phantasm"] = {
        ["images_count"] = {10, math.min},
    },
    ["axe_counter_helix_lua"] = {
        ["damage"] = {
            5,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["dragon_knight_dragon_blood"] = {
        ["bonus_aoe"] = {
            5,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["night_stalker_darkness"] = {
        ["bonus_damage"] = {
            5,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["sven_wrath_of_god"] = {
        ["bonus_damage_per_str"] = {1, math.min},
    },
    ["broodmother_spin_web"] = {
        ["AbilityCharges"] = {10, math.min},
        ["count"] = {9, math.min},
        ["degen"] = {90, math.min},
        ["bonus_movespeed"] = {100, math.min},
    },
    ["broodmother_insatiable_hunger"] = {
        ["bonus_damage"] = {
            5,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["broodmother_spawn_spiderlings"] = {
        ["count"] = {9, math.min},
    },
    ["drow_ranger_marksmanship"] = {
        ["chance"] = {40, math.min},
    },
    ["lone_druid_spirit_bear"] = {
        ["bear_armor"] = {
            0.25,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["bear_hp"] = {
            100,
            "limit_after_max", 
            "value_limit_after_max"
        },
        --ограничение в modifier_unlock_limits_druid_special и в npc_units_custom_main
        ["bear_movespeed"] = {450, math.min},
    },
    ["lone_druid_spirit_bear_30lvl"] = {
        ["bear_armor"] = {
            0.25,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["bear_hp"] = {
            100,
            "limit_after_max", 
            "value_limit_after_max"
        },
        --ограничение в modifier_unlock_limits_druid_special и в npc_units_custom_main
        ["bear_movespeed"] = {450, math.min},
    },
    ["medusa_split_shot_lua"] = {
        ["damage_modifier_tooltip"] = {
            5,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["leshrac_diabolic_edict"] = {
        ["damage"] = {
            2,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["shadow_demon_disseminate"] = {
        ["health_lost"] = {75, math.min},
    },
    ["enigma_splitting_image_lua"] = {
        ["damage_threshold"] = {
            0, 
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["magnataur_empower"] = {
        ["bonus_damage_pct"] = {
            2,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["cleave_damage_pct"] = {
            2,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["self_multiplier_bonus_max_stacks"] = {50, math.min},
    },
    ["marci_bodyguard"] = {
        ["bonus_damage"] = {200, math.min},
    },
    ["largo_frogstomp"] = {
        ["total_ticks"] = {7, math.min},
    },
    ["anessix_phantom_pain"] = {
        ["radius"] = {1500, math.min},
        ["damage_reduction"] = {-95, math.max},

    },
    ["spectre_haunt"] = {
        ["illusion_damage_incoming"] = {
            {start = 100, step = 10}, 
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["spectre_haunt_single"] = {
        ["illusion_damage_incoming"] = {
            {start = 100, step = 10}, 
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["techies_squees_scope"] = {
        ["attack_range_tooltip"] = {
            0, 
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["furion_spirit_of_the_forest"] = {
        ["radius"] = {
            10,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["radius_treant"] = {
            0, 
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["naga_siren_song_of_the_siren"] = {
        ["radius"] = {
            20,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["void_spirit_dissimilate_custom"] = {
        ["damage"] = {
            30,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["storm_spirit_ball_lightning_lua"] = {
        ["ability_damage"] = {
            0.5,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["AbilityDamage"] = {
            0.5,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["storm_spirit_electric_vortex_lua"] = {
        ["AbilityDuration"] = {
            0.2,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["phantom_lancer_doppelwalk"] = {
        ["illusion_extended_duration"] = {
            1,
            math.min,
        },
    },
    ["dragon_knight_elder_dragon_form"] = {
        ["ranged_splash_damage_pct"] = {
            1,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["model_scale"] = {
            1,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["ranged_splash_radius"] = {
            10,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["frost_bonus_movement_speed"] = {
            3,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["frost_bonus_attack_speed"] = {
            10,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["frost_duration"] = {
            0.5,
            "limit_after_max", 
            "value_limit_after_max"
        },
        ["bonus_movement_speed"] = {
            2.5,
            "limit_after_max",
            "value_limit_after_max"
        },
    },
    ["rubick_spell_steal"] = {
        ["stolen_spell_cooldown_percent"] = {
            50,
            math.min,
        },
    },

    --------------------------------------------------------------------------------------------------------------------------------
    ["spirit_breaker_greater_bash"] = {
        ["damage"] = {
            {start = 15, step = 2.5}, 
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["spirit_breaker_charge_of_darkness"] = {
        ["movement_speed"] = {
            {start = 250, step = 25},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["winter_wyvern_cold_embrace"] = {
        ["can_target_buildings"] = {
            0,
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["furion_wrath_of_nature"] = {
        ["AbilityManaCost"] = {
            {start = 120, step = 100},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["pangolier_swashbuckle"] = {
        ["range"] = {
            {start = 400, step = 50},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["tusk_walrus_punch"] = {
        ["bonus_damage"] = {
            {start = 50, step = 10},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
        ["crit_multiplier"] = {
            {start = 200, step = 25},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["life_stealer_infest"] = {
        ["bonus_movement_speed"] = {
            {start = 15, step = 1},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
        ["bonus_health"] = {
            {start = 400, step = 50},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["furion_wrath_of_nature"] = {
        ["AbilityCooldown"] = {
            0,
            "return_unlimitet", 
            "value_changed_base_dota"
        },
        ["damage_percent_add"] = {
            0,
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["undying_flesh_golem"] = {
        ["damage_amp"] = {
            0,
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["zuus_static_field"] = {
        ["damage_health_pct"] = {
            {start = 2, step = 0.2},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["zuus_thundergods_wrath"] = {
        ["damage"] = {
            {start = 300, step = 50},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
        ["grow_kill_amp"] = {
            0,
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["abyssal_underlord_atrophy_aura"] = {
        ["bonus_damage_duration"] = {
            {start = 30, step = 2},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
        ["cleave_distance_per_stack"] = {
            0,
            "return_unlimitet", 
            "value_changed_base_dota"
        },
    },
    ["kunkka_tidebringer"] = {
        ["cleave_distance"] = {
            {start = 650, step = 75},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["dark_seer_vacuum"] = {
        ["radius"] = {
            {start = 325, step = 75},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["sandking_sand_storm"] = {
        ["sand_storm_radius"] = {
            {start = 350, step = 25},
            "change_start_with_step", 
            "value_change_start_with_step"
        },
    },
    ["tiny_craggly_exterior"] = {
        ["damage_reduction_per_stack"] = {30, math.min},
    },
    ["phantom_lancer_doppelwalk"] = {
        ["illusion_extended_duration"] = {1, math.min},
    },
    ["nyx_assassin_vendetta"] = {
        ["bonus_damage"] = {
            25,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
    ["sniper_take_aim"] = {
        ["bonus_vision"] = {
            25,
            "limit_after_max", 
            "value_limit_after_max"
        },
    },
}

_G.ability_cooldown_after_duration = 
{
    ["abaddon_borrowed_time_lua"] = true,
    ["faceless_void_time_zone"] = true,
    ["faceless_void_chronosphere"] = true,
    ["faceless_void_time_zone_30lvl"] = true,
    ["faceless_void_chronosphere_30lvl"] = true,
    ["puck_phase_shift_lua"] = true,
    ["rattletrap_power_cogs_30lvl"] = true,
    ["rattletrap_battery_assault_30lvl"] = true,
    ["rattletrap_hookshot_30lvl"] = true,
    ["witch_doctor_death_ward_lua"] = true,
    ["oracle_false_promise"] = true,
    ["dazzle_shallow_grave"] = true,
    ["silencer_global_silence_lua"] = true,
    ["omniknight_guardian_angel"] = true,
}

_G.ability_special_changes = {}

for abi_name,tbl in pairs(_G.ability_value_limits) do
    for value_name,tbl1 in pairs(tbl) do
        if tbl1[3] == "value_change_start_with_step" then
            if not _G.ability_special_changes[abi_name] then
                _G.ability_special_changes[abi_name] = {}
            end
            _G.ability_special_changes[abi_name][value_name] = true
        end
    end
end