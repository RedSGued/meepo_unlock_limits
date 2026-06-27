-- Base gravity
LinkLuaModifier("modifier_generic_knockback_lua", "modifiers/modifier_generic_knockback_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_generic_ring_lua", "modifiers/modifier_generic_ring_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_generic_arc_lua", "modifiers/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)

-- Hero Handlers
LinkLuaModifier("modifier_no_limit_hero_handler", "modifiers/modifier_no_limit_hero_handler", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gold_bank", "modifiers/modifier_gold_bank", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits", "modifiers/modifier_unlock_limits", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_invoker_spesial", "modifiers/modifier_unlock_limits_invoker_spesial", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_kunkka_special", "modifiers/modifier_unlock_limits_kunkka_special", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_creep", "modifiers/modifier_unlock_limits_creep", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_druid_special", "modifiers/modifier_unlock_limits_druid_special", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_druid_special_roar_cooldown", "modifiers/modifier_unlock_limits_druid_special_roar_cooldown", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_druid_special_aura", "modifiers/modifier_unlock_limits_druid_special", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_druid_special_bear_in_form", "modifiers/modifier_unlock_limits_druid_special_bear_in_form", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_unlock_limits_druid_special_bear_in_form_buff", "modifiers/modifier_unlock_limits_druid_special_bear_in_form", LUA_MODIFIER_MOTION_NONE)

-- Buildings
LinkLuaModifier("modifier_tower_resist_all", "modifiers/modifier_tower_resist_all", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_fort_fix_crush", "modifiers/modifier_fort_fix_crush", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ban_permanent", "modifiers/modifier_ban_permanent", LUA_MODIFIER_MOTION_NONE)

-- Utils
LinkLuaModifier("modifier_pips", "modifiers/modifier_pips", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_npc_dota_hero_oracle_fix", "modifiers/modifier_npc_dota_hero_oracle_fix", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_npc_dota_hero_dazzle_fix", "modifiers/modifier_npc_dota_hero_dazzle_fix", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_npc_dota_hero_dark_willow_fix", "modifiers/modifier_npc_dota_hero_dark_willow_fix", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_npc_dota_hero_slark_fix", "modifiers/modifier_npc_dota_hero_slark_fix", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_npc_dota_hero_omniknight_fix", "modifiers/modifier_npc_dota_hero_omniknight_fix", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bonus_exp", "modifiers/modifier_bonus_exp", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_event_listener", "modifiers/modifier_event_listener", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_npc_no_limit_pet", "modifiers/modifier_npc_no_limit_pet", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_no_limit_fountain_effect", "modifiers/modifier_no_limit_fountain_effect", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_minimap_dummy", "modifiers/modifier_minimap_dummy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_shard_cooldown_waiter", "heroes/treant/modifier_treant_shard_cooldown", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_leech_attack_waiter", "heroes/treant/modifier_treant_leech_attack", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_true_sight", "modifiers/modifier_custom_true_sight", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_silencer_disable_chat", "heroes/silencer/silencer_disable_chat/modifier_silencer_disable_chat", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_no_limit_items_change", "modifiers/modifier_no_limit_items_change", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_no_limit_respawn_invulnerability", "modifiers/modifier_no_limit_respawn_invulnerability", LUA_MODIFIER_MOTION_NONE)

require("utils/abilities_kv")
require("utils/table")
require("modifiers/modifier_unlock_limits")

-- Only Client
if IsServer() then return end
require("utils/class_extend_client")

SendToConsole("dota_player_teleport_requires_halt " .. Convars:GetInt("dota_player_teleport_requires_halt"))

ListenToGameEvent('nolimit_execute_close', function(...)
    SendToConsole("-dota_ability_execute")
end, nil)

ListenToGameEvent("event_toggle_alt_cast", function(event)
    local ability = EntIndexToHScript(event.ent_index)
    if ability then
        ability.alt_casted = event.is_alted == 1
    end
end,nil)

ListenToGameEvent("event_update_aoe_increase", function(event)
    local ent_index = event.ent_index
    local aoe_increase_constant = event.aoe_increase_constant
    local aoe_increase_percentage = event.aoe_increase_percentage
    local hEntity = EntIndexToHScript(ent_index)
    if hEntity then
        hEntity.aoe_increase_constant = aoe_increase_constant
        hEntity.aoe_increase_percentage = aoe_increase_percentage
    end
end,nil)