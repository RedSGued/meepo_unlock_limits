if _G.OrbController and _G.OrbController.orbs ~= nil then
    OrbController:RemoveAllOrbs()
end

_G.OrbController = class({})
_G.OrbController.orbs = {}
_G.OrbController.orbs_remenant = {}
_G.OrbController.orb_counter = 0
_G.OrbController.caster = _G.OrbController.caster or nil

_G.OrbController.orb_to_spell_name = 
{
    ["invoker_cold_snap_lua"] = {"modifier_invoker_quas_lua","modifier_invoker_quas_lua","modifier_invoker_quas_lua"},
    ["invoker_emp_lua"] = {"modifier_invoker_wex_lua","modifier_invoker_wex_lua","modifier_invoker_wex_lua"},
    ["invoker_sun_strike_lua"] = {"modifier_invoker_exort_lua","modifier_invoker_exort_lua","modifier_invoker_exort_lua"},
    ["invoker_ghost_walk_lua"] = {"modifier_invoker_quas_lua","modifier_invoker_quas_lua","modifier_invoker_wex_lua"},
    ["invoker_tornado_lua"] = {"modifier_invoker_wex_lua","modifier_invoker_wex_lua","modifier_invoker_quas_lua"},
    ["invoker_alacrity_lua"] = {"modifier_invoker_wex_lua","modifier_invoker_wex_lua","modifier_invoker_exort_lua"},
    ["invoker_chaos_meteor_lua"] = {"modifier_invoker_exort_lua","modifier_invoker_exort_lua","modifier_invoker_wex_lua"},
    ["invoker_forge_spirit_lua"] = {"modifier_invoker_exort_lua","modifier_invoker_exort_lua","modifier_invoker_quas_lua"},
    ["invoker_ice_wall_lua"] = {"modifier_invoker_quas_lua","modifier_invoker_quas_lua","modifier_invoker_exort_lua"},
    ["invoker_deafening_blast_lua"] = {"modifier_invoker_quas_lua","modifier_invoker_wex_lua","modifier_invoker_exort_lua"},
    ["invoker_nature_wall_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_nature_lua","modifier_invoker_nature_lua"},
    ["invoker_comet_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_nature_lua","modifier_invoker_wex_lua"},
    ["invoker_fireshtorm_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_nature_lua","modifier_invoker_exort_lua"},
    ["invoker_nature_shield_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_nature_lua","modifier_invoker_quas_lua"},
    ["invoker_pit_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_exort_lua","modifier_invoker_exort_lua"},
    ["invoker_heallig_tree_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_quas_lua","modifier_invoker_quas_lua"},
    ["invoker_heavy_wind_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_wex_lua","modifier_invoker_wex_lua"},
    ["invoker_remenant_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_chaos_lua","modifier_invoker_chaos_lua"},
    ["invoker_ball_light_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_chaos_lua","modifier_invoker_wex_lua"},
    ["invoker_flame_guard_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_chaos_lua","modifier_invoker_exort_lua"},
    ["invoker_frost_era_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_chaos_lua","modifier_invoker_quas_lua"},
    ["invoker_frost_blast_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_quas_lua","modifier_invoker_quas_lua"},
    ["invoker_chaos_explotion_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_exort_lua","modifier_invoker_exort_lua"},
    ["invoker_surge_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_wex_lua","modifier_invoker_wex_lua"},
    ["invoker_storm_wind_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_quas_lua","modifier_invoker_wex_lua"},
    ["invoker_tower_forge_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_quas_lua","modifier_invoker_exort_lua"},
    ["invoker_black_hole_lua"] = {"modifier_invoker_chaos_lua","modifier_invoker_wex_lua","modifier_invoker_exort_lua"},
    ["invoker_purge_heal_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_quas_lua","modifier_invoker_wex_lua"},
    ["invoker_sprout_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_quas_lua","modifier_invoker_exort_lua"},
    ["invoker_target_root_lua"] = {"modifier_invoker_nature_lua","modifier_invoker_wex_lua","modifier_invoker_exort_lua"},
}

function OrbController:AddOrb(ability)
    self.orb_counter = self.orb_counter + 1
    local r = RandomInt(1, 2)
    local attach = "attach_attack"
    local caster = ability:GetCaster()
    if r == 1 then
        caster:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
        attach = attach .. 1
    else
        caster:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
        attach = attach .. 2
    end
    local orb_name = ability:GetOrbModifier()
    local mod = caster:AddNewModifier( caster, ability, orb_name, {} )
    table.insert( self.orbs, mod )
    if not self:CheckBreakOrbs(mod, self.orbs, true) and #self.orbs > 3 then
        local old_orb = table.remove( self.orbs, 1 )
        if old_orb ~= nil and not old_orb:IsNull() then
            old_orb:Destroy()
        end
    end
    if #self.orbs == 3 then
        caster:FindModifierByName("modifier_invoker_invoke_lua_behaivor"):ForceRefresh()
    else
        caster:FindModifierByName("modifier_invoker_invoke_lua_texture"):SetStackCount(0)
    end
    if _G.remenant then
        self:AddOrb_remenant(ability)
    end
end

function OrbController:AddOrb_remenant(ability)
    self.orb_counter = self.orb_counter + 1
    local r = RandomInt(1, 2)
    local attach = "attach_attack"
    local caster = _G.remenant
    if r == 1 then
        caster:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
        attach = attach .. 1
    else
        caster:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
        attach = attach .. 2
    end
    local orb_name = ability:GetOrbModifier()
    local mod = caster:AddNewModifier( caster, ability, orb_name, {} )
    table.insert( self.orbs_remenant, mod )
    if not self:CheckBreakOrbs(mod, self.orbs_remenant, false) and #self.orbs_remenant > 3 then
        local old_orb = table.remove( self.orbs_remenant, 1 )
        if old_orb ~= nil and not old_orb:IsNull() then
            old_orb:Destroy()
        end
    end
end

function OrbController:CheckBreakOrbs(current_orb, orb_tbl, IsMainHero)
    local ability_current = current_orb:GetAbility()
    local caster = current_orb:GetCaster()
    local has_nature_orb = false
    local has_chaos_orb = false
    local t = {}
    for _,orb in pairs(orb_tbl) do
        if orb ~= nil then
            local orb_name = orb:GetName()
            if orb_name == "modifier_invoker_nature_lua" then
                has_nature_orb = true
            end
            if orb_name == "modifier_invoker_chaos_lua" then
                has_chaos_orb = true
            end
        end
    end
    if has_nature_orb and has_chaos_orb then
        -- self:RemoveAllOrbs()
        for i,orb in pairs(orb_tbl) do
            local orb_name = orb:GetName()
            if (orb_name == "modifier_invoker_nature_lua" or orb_name == "modifier_invoker_chaos_lua") then
                orb:Destroy()
                self.orb_counter = self.orb_counter - 1
            else
                table.insert(t,orb:GetAbility())
                orb:Destroy()
                self.orb_counter = self.orb_counter - 1
            end
        end
        orb_tbl = {}
        for i,ability in pairs(t) do
            local orb_name = ability:GetOrbModifier()
            self.orb_counter = self.orb_counter + 1
            local mod = caster:AddNewModifier( caster, ability, orb_name, {} )
            table.insert( orb_tbl, mod )
        end
        if current_orb ~= nil then
            local orb_name = ability_current:GetOrbModifier()
            self.orb_counter = self.orb_counter + 1
            local mod = caster:AddNewModifier( caster, ability_current, orb_name, {} )
            table.insert( orb_tbl, mod )
        end
        if IsMainHero then
            self.orbs = orb_tbl
        else
            self.orbs_remenant = orb_tbl
        end
        return true
    end
    return false
end

function OrbController:RemoveAllOrbs()
    for _,orb in pairs(self.orbs) do
        orb:Destroy()
    end
    self.orbs = {}
end

function OrbController:GetSpellName()
    if #self.orbs < 3 then
        return nil
    end
    for spell_name,orbs_names in pairs(self.orb_to_spell_name) do
        local t = table.shallowcopy(orbs_names)
        for i=1,3 do
            if self.orbs[i] ~= nil then
                if table.has_value(t, self.orbs[i]:GetName()) then
                    t = table.pop_back_item(t,self.orbs[i]:GetName())
                end
            end
        end
        if #t == 0 then
            return spell_name
        end
    end
    return nil
end

function OrbController:LoadAbilities()
    self.orb_abilities = {}
    for ability_name,_ in pairs(self.orb_to_spell_name) do
        if ability_name ~= "" then
            local kv = GetAbilityKeyValuesByName(ability_name)
            if kv ~= nil then
                self.orb_abilities[ability_name] = kv.AbilityValues
                self.orb_abilities[ability_name].AbilityCooldown = kv.AbilityCooldown or 30
            end
        end
    end
end

function OrbController:GetAbilityKV(ability_name)
    local t = {}
    for name, value in pairs(self.orb_abilities[ability_name]) do
        if type(value) == "table" then
            local pass = true
            if value.linked_orb ~= nil then
                local string_to_table = string.split(value.value, " ")
                if not string_to_table[2] then 
                    t[name] = tonumber(string_to_table[1])
                else
                    local diff = tonumber(string_to_table[2]) - tonumber(string_to_table[1])
                    t[name] = diff * (OrbController:GetOrbLevel(value.linked_orb) - 1) + tonumber(string_to_table[1]) or tonumber(string_to_table[1])
                end
                pass = false
            end
            if value.affected_by_aoe_increase ~= nil then
                local count = self:GetAOE_Invoker()
                if count > 0 then
                    if t[name] then
                        t[name] = t[name] + count
                    else
                        local string_to_table = string.split(value.value, " ")
                        t[name] = tonumber(string_to_table[1]) + count
                    end
                else
                    local string_to_table = string.split(value.value, " ")
                    t[name] = tonumber(string_to_table[1])
                end
                pass = false
            end
            if pass then
                t[name] = tonumber(value.value)
            end
        else
            t[name] = tonumber(value)
        end
    end

    --invoker_quas_focus
    if _G.OrbController.caster:GetHeroFacetID() == 3 then
        if ability_name == "invoker_cold_snap_lua" then
            local lvl = OrbController:GetOrbLevel("modifier_invoker_quas_lua")
            local string_to_table = string.split(self.orb_abilities[ability_name].freeze_heal.special_bonus_facet_invoker_quas_focus, " ")
            t["freeze_heal"] = tonumber(string_to_table[lvl])
        end
        if ability_name == "invoker_ghost_walk_lua" then
            local lvl = OrbController:GetOrbLevel("modifier_invoker_quas_lua")
            t["ally_cast_area_of_effect"] = _G.OrbController.caster:HasScepter() and (600 + self:GetAOE_Invoker()) or 0
        end
        if ability_name == "invoker_ice_wall_lua" then
            local lvl = OrbController:GetOrbLevel("modifier_invoker_quas_lua")
            t["num_wall_elements"] = t["num_wall_elements"] + (_G.OrbController.caster:HasShard() and 2 or 0)
            t["bonus_wall_radius"] = _G.OrbController.caster:HasShard() and 40 or 0
            t["root_duration"] = _G.OrbController.caster:HasShard() and 1.5 or 0
        end
    end

    --invoker_wex_focus
    if _G.OrbController.caster:GetHeroFacetID() == 4 then
        if ability_name == "invoker_emp_lua" then
            t["damage_per_mana_pct"] = t["damage_per_mana_pct"] + (_G.OrbController.caster:HasShard() and 30 or 0)
            t["drag_speed"] = (_G.OrbController.caster:HasShard() and 150 or 0)
        end
        if ability_name == "invoker_alacrity_lua" then
            local lvl = OrbController:GetOrbLevel("modifier_invoker_wex_lua")
            local string_to_table = string.split(self.orb_abilities[ability_name].bonus_attack_range.special_bonus_facet_invoker_wex_focus, " ")
            t["bonus_attack_range"] = string_to_table[lvl]
        end
    end

    --invoker_exort_focus
    if _G.OrbController.caster:GetHeroFacetID() == 5 then
        if ability_name == "invoker_chaos_meteor_lua" then
            local lvl = OrbController:GetOrbLevel("quaslevel")
            t["area_of_effect"] = t["area_of_effect"] + 30
            t["travel_distance"] = t["travel_distance"] + 200
        end
    end
    return t
end

function OrbController:GetOrbLevel(orb_name)
    local orb_name_to_ability_name = 
    {
        ["modifier_invoker_exort_lua"] = "invoker_exort_lua",
        ["modifier_invoker_wex_lua"] = "invoker_wex_lua",
        ["modifier_invoker_quas_lua"] = "invoker_quas_lua",
        ["modifier_invoker_nature_lua"] = "invoker_nature_lua",
        ["modifier_invoker_chaos_lua"] = "invoker_chaos_lua",
    }
    local abi = self.caster:FindAbilityByName(orb_name_to_ability_name[orb_name])
    if abi then
        return abi:GetLevel()
    end
    return 1
end

function OrbController:GetAOE_Invoker()
    return self.caster:GetAOEIncrease_Constant() * self.caster:GetAOEIncrease_Percentage()
end

local behaivor_to_int = 
{
    ["DOTA_ABILITY_BEHAVIOR_HIDDEN"] = 1,
    ["DOTA_ABILITY_BEHAVIOR_PASSIVE"] = 2,
    ["DOTA_ABILITY_BEHAVIOR_NO_TARGET"] = 4,
    ["DOTA_ABILITY_BEHAVIOR_UNIT_TARGET"] = 8,
    ["DOTA_ABILITY_BEHAVIOR_POINT"] = 16,
    ["DOTA_ABILITY_BEHAVIOR_AOE"] = 32,
    ["DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE"] = 64,
    ["DOTA_ABILITY_BEHAVIOR_CHANNELLED"] = 128,
    ["DOTA_ABILITY_BEHAVIOR_ITEM"] = 256,
    ["DOTA_ABILITY_BEHAVIOR_TOGGLE"] = 512,
    ["DOTA_ABILITY_BEHAVIOR_DIRECTIONAL"] = 1024,
    ["DOTA_ABILITY_BEHAVIOR_IMMEDIATE"] = 2048,
    ["DOTA_ABILITY_BEHAVIOR_AUTOCAST"] = 4096,
    ["DOTA_ABILITY_BEHAVIOR_OPTIONAL_UNIT_TARGET"] = 8192,
    ["DOTA_ABILITY_BEHAVIOR_OPTIONAL_POINT"] = 16384,
    ["DOTA_ABILITY_BEHAVIOR_OPTIONAL_NO_TARGET"] = 32768,
    ["DOTA_ABILITY_BEHAVIOR_AURA"] = 65536,
    ["DOTA_ABILITY_BEHAVIOR_ATTACK"] = 131072,
    ["DOTA_ABILITY_BEHAVIOR_DONT_RESUME_MOVEMENT"] = 262144,
    ["DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES"] = 524288,
    ["DOTA_ABILITY_BEHAVIOR_UNRESTRICTED"] = 1048576,
    ["DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE"] = 2097152,
    ["DOTA_ABILITY_BEHAVIOR_IGNORE_CHANNEL"] = 4194304,
    ["DOTA_ABILITY_BEHAVIOR_DONT_CANCEL_MOVEMENT"] = 8388608,
    ["DOTA_ABILITY_BEHAVIOR_DONT_ALERT_TARGET"] = 16777216,
    ["DOTA_ABILITY_BEHAVIOR_DONT_RESUME_ATTACK"] = 33554432,
    ["DOTA_ABILITY_BEHAVIOR_NORMAL_WHEN_STOLEN"] = 67108864,
    ["DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING"] = 134217728,
    ["DOTA_ABILITY_BEHAVIOR_RUNE_TARGET"] = 268435456,
}

function GetBehaviorFromString(s)
    local behavior_int = 0
    local behaivor_split = s
    if string.find(s, " | ") then
        s = string.gsub(s, "%s+", "")
        behaivor_split = string.split(s, "|")
        for _,v in pairs(behaivor_split) do
            if behaivor_to_int[v] ~= nil then
                behavior_int = behavior_int + behaivor_to_int[v]
            end
        end
    else
        behavior_int = behaivor_to_int[behaivor_split]
    end
    return behavior_int
end

local animation_to_int = 
{
    ["ACT_DOTA_CAST_COLD_SNAP"] = 1581,
    ["ACT_DOTA_CAST_GHOST_WALK"] = 1582,
    ["ACT_DOTA_CAST_TORNADO"] = 1583,
    ["ACT_DOTA_CAST_EMP"] = 1584,
    ["ACT_DOTA_CAST_ALACRITY"] = 1585,
    ["ACT_DOTA_CAST_CHAOS_METEOR"] = 1586,
    ["ACT_DOTA_CAST_SUN_STRIKE"] = 1587,
    ["ACT_DOTA_CAST_FORGE_SPIRIT"] = 1588,
    ["ACT_DOTA_CAST_ICE_WALL"] = 1589,
    ["ACT_DOTA_CAST_DEAFENING_BLAST"] = 1590,
}

function GetCastAnimationInt(s)
    if animation_to_int[s] ~= nil then
        return animation_to_int[s]
    end
    return animation_to_int["ACT_DOTA_CAST_COLD_SNAP"]
end

local texture_to_int = 
{
    ["invoker_cold_snap"] = 1,
    ["invoker_emp"] = 2,
    ["invoker_sun_strike"] = 3,
    ["invoker_ghost_walk"] = 4,
    ["invoker_tornado"] = 5,
    ["invoker_alacrity"] = 6,
    ["invoker_chaos_meteor"] = 7,
    ["invoker_forge_spirit"] = 8,
    ["invoker_ice_wall"] = 9,
    ["invoker_deafening_blast"] = 10,
    ["invoker_nature_wall_lua"] = 11,
    ["invoker_comet_lua"] = 12,
    ["invoker_fireshtorm_lua"] = 13,
    ["invoker_nature_shield_lua"] = 14,
    ["invoker_pit_lua"] = 15,
    ["invoker_heallig_tree_lua"] = 16,
    ["invoker_heavy_wind_lua"] = 17,
    ["invoker_remenant_lua"] = 18,
    ["invoker_ball_light_lua"] = 19,
    ["invoker_flame_guard_lua"] = 20,
    ["invoker_frost_era_lua"] = 21,
    ["invoker_frost_blast_lua"] = 22,
    ["invoker_chaos_explotion_lua"] = 23,
    ["invoker_surge_lua"] = 24,
    ["invoker_storm_wind_lua"] = 25,
    ["invoker_tower_forge_lua"] = 26,
    ["invoker_black_hole_lua"] = 27,
    ["invoker_purge_heal_lua"] = 28,
    ["invoker_sprout_lua"] = 29,
    ["invoker_target_root_lua"] = 30,
}

function TextureNameToInt(s)
    if texture_to_int[s] ~= nil then
        return texture_to_int[s]
    end
    return 0
end

OrbController:LoadAbilities()
