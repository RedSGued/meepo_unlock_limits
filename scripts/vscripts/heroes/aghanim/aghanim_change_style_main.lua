LinkLuaModifier("modifier_aghanim_change_style_random_time", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aghanim_change_style_main_statue", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aghanim_change_style_main_statue_clock", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_VERTICAL)
LinkLuaModifier("modifier_aghanim_change_style_main_disabled", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aghanim_change_style_main_hero", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aghanim_change_style_main_mad", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aghanim_change_style_main_bath", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aghanim_change_style_main_mech", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aghanim_change_style_main_smith", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_remove_aghanim_styles_add", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_knockback_lua_aghanim", "heroes/aghanim/aghanim_blink_cast", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_aghanim_invul_scepter", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_remove_aghanim_styles_add", "heroes/aghanim/aghanim_change_style_main", LUA_MODIFIER_MOTION_NONE)

local function GetChooseTime(ability, caster)
    local choose_time = ability:GetSpecialValueFor("choose_time")
    return choose_time
end

local function PlayStyleSwapEffects(caster, source, target)
    local sunder_particle = ParticleManager:CreateParticle("particles/econ/items/terrorblade/terrorblade_back_ti8/terrorblade_sunder_ti8.vpcf", PATTACH_ABSORIGIN_FOLLOW, source)
    ParticleManager:SetParticleControlEnt(sunder_particle, 1, source, PATTACH_POINT_FOLLOW, "attach_hitloc", source:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(sunder_particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(sunder_particle, 2, source:GetAbsOrigin())
    ParticleManager:SetParticleControl(sunder_particle, 15, Vector(0, 152, 255))
    ParticleManager:SetParticleControl(sunder_particle, 16, Vector(1, 0, 0))
    ParticleManager:ReleaseParticleIndex(sunder_particle)
    source:EmitSound("Hero_Terrorblade.Sunder.Cast")
    target:EmitSound("Hero_Terrorblade.Sunder.Target")
end

local function SelectStyle(ability, style_name, statue_key)
    local caster = ability:GetCaster()
    local main_modifier = caster:FindModifierByName("modifier_aghanim_change_style_main_hero")
    local source = caster
    local target = caster

    if main_modifier then
        source = main_modifier.clock or caster
        target = main_modifier[statue_key] or caster
    end

    PlayStyleSwapEffects(caster, source, target)

    Timers:CreateTimer(0.1, function()
        if main_modifier and not main_modifier:IsNull() then
            main_modifier.choose = style_name
        end
        caster:RemoveModifierByName("modifier_aghanim_change_style_main_hero")
    end)
end

aghanim_change_style_main = class({})

function aghanim_change_style_main:Precache(context)
    PrecacheResource( "particle", "particles/vip_gold.vpcf", context )
    PrecacheResource( "particle", "particles/econ/events/ti8/ti8_hero_effect.vpcf", context )
    PrecacheResource( "particle", "particles/tempest_spawn.vpcf", context )
    PrecacheResource( "particle", "particles/voi_aghanim.vpcf", context )
    PrecacheResource( "particle", "particles/econ/events/ti7/ti7_hero_effect.vpcf", context )
    PrecacheResource( "particle", "particles/tempest_spawn.vpcf", context )
    PrecacheResource( "particle", "particles/voi_aghanim.vpcf", context )
    PrecacheResource( "particle", "particles/econ/events/fall_2021/fall_2021_emblem_game_effect.vpcf", context )
    PrecacheResource( "particle", "particles/tempest_spawn.vpcf", context )
    PrecacheResource( "particle", "particles/voi_aghanim.vpcf", context )
    PrecacheResource( "particle", "particles/econ/events/fall_2022/player/fall_2022_emblem_effect_player_base.vpcf", context )
    PrecacheResource( "particle", "particles/tempest_spawn.vpcf", context )
    PrecacheResource( "particle", "particles/voi_aghanim.vpcf", context )
    PrecacheResource( "particle", "particles/econ/items/terrorblade/terrorblade_back_ti8/terrorblade_sunder_ti8.vpcf", context )
    PrecacheResource( "particle", "particles/econ/events/spring_2021/maelstrom_spring_2021.vpcf", context )
    PrecacheResource( "particle", "particles/status_fx/status_effect_terrorblade_reflection.vpcf", context )
    PrecacheResource( "particle", "particles/aghs_invul.vpcf", context )
    PrecacheResource( "model", "models/props_gameplay/aghs21_device/aghs21_device.vmdl", context )
    PrecacheResource( "model", "models/aghanim/aghanim_mad.vmdl", context )
    PrecacheResource( "model", "models/aghanim/aghanim_bath.vmdl", context )
    PrecacheResource( "model", "models/aghanim/aghanim_mech.vmdl", context )
    PrecacheResource( "model", "models/aghanim/aghanim_smith.vmdl", context )
    PrecacheResource( "soundfile", "soundevents/custom_sounds.vsndevts", context )
    PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_dragon_knight.vsndevts", context )
    PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_terrorblade.vsndevts", context )
    PrecacheResource( "soundfile", "soundevents/game_sounds_items.vsndevts", context )

    PrecacheUnitByNameSync("npc_dota_aghanim_icon", context, nil)
    PrecacheUnitByNameSync("npc_dota_unit_statue_aghs21_device", context, nil)
    PrecacheUnitByNameSync("npc_dota_unit_statue_aghanim_mad", context, nil)
    PrecacheUnitByNameSync("npc_dota_unit_statue_aghanim_bath", context, nil)
    PrecacheUnitByNameSync("npc_dota_unit_statue_aghanim_mech", context, nil)
    PrecacheUnitByNameSync("npc_dota_unit_statue_aghanim_smith", context, nil)
end

function aghanim_change_style_main:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_6)
    if self:GetCaster():HasScepter() then
        self:GetCaster():Heal(self:GetCaster():GetMaxHealth(), self)
        self:GetCaster():Interrupt()
        self:GetCaster():RemoveModifierByName("modifier_aghanim_ray")
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_change_style_main_hero", {duration = GetChooseTime(self, self:GetCaster())})
    else
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_change_style_random_time", {duration = self:GetSpecialValueFor("start_time")})
    end
end

modifier_aghanim_change_style_random_time = class({})

function modifier_aghanim_change_style_random_time:IsHidden() return true end
function modifier_aghanim_change_style_random_time:IsPurgable() return false end
function modifier_aghanim_change_style_random_time:IsPurgeException() return false end

function modifier_aghanim_change_style_random_time:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/vip_gold.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, true)
    self:GetParent():EmitSound("Birzha.UltAghs")
    self:GetAbility():SetActivated(false)
end

function modifier_aghanim_change_style_random_time:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("Birzha.UltAghs")
    self:GetAbility():SetActivated(true)
    if self:GetCaster():IsAlive() then
        self:GetCaster():Heal(self:GetCaster():GetMaxHealth(), self:GetAbility())
        self:GetCaster():Interrupt()
        self:GetCaster():RemoveModifierByName("modifier_aghanim_ray")
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_hero", {duration = GetChooseTime(self:GetAbility(), self:GetCaster())})
    end
end

modifier_aghanim_change_style_main_hero = class({})
function modifier_aghanim_change_style_main_hero:GetTexture() return "aghanim_style_main" end
function modifier_aghanim_change_style_main_hero:IsPurgable() return false end
function modifier_aghanim_change_style_main_hero:IsHidden() return false end
function modifier_aghanim_change_style_main_hero:IsPurgeException() return false end

function modifier_aghanim_change_style_main_hero:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_aghanim_change_style_main_hero:OnCreated()
    if not IsServer() then return end
    self.hero_time = self:GetAbility():GetSpecialValueFor("hero_time")
    self:GetCaster():RemoveModifierByName("modifier_aghanim_blink_attack")
    local aghanim_change_style_mad = self:GetCaster():FindAbilityByName("aghanim_change_style_mad")
    if aghanim_change_style_mad then
        aghanim_change_style_mad:SetLevel(1)
        aghanim_change_style_mad:StartCooldown(0.5)
    end
    local aghanim_change_style_bath = self:GetCaster():FindAbilityByName("aghanim_change_style_bath")
    if aghanim_change_style_bath then
        aghanim_change_style_bath:SetLevel(1)
        aghanim_change_style_bath:StartCooldown(0.5)
    end
    local aghanim_change_style_mech = self:GetCaster():FindAbilityByName("aghanim_change_style_mech")
    if aghanim_change_style_mech then
        aghanim_change_style_mech:SetLevel(1)
        aghanim_change_style_mech:StartCooldown(0.5)
    end
    local aghanim_change_style_smith = self:GetCaster():FindAbilityByName("aghanim_change_style_smith")
    if aghanim_change_style_smith then
        aghanim_change_style_smith:SetLevel(1)
        aghanim_change_style_smith:StartCooldown(0.5)
    end

    self:GetCaster():SwapAbilities("aghanim_ability_shard", "aghanim_change_style_mad", false, true)
    self:GetCaster():SwapAbilities("aghanim_blink_cast", "aghanim_change_style_bath", false, true)
    self:GetCaster():SwapAbilities("aghanim_ray", "aghanim_change_style_mech", false, true)
    self:GetCaster():SwapAbilities("aghanim_change_style_main", "aghanim_change_style_smith", false, true)

    if self:GetCaster().use == nil then
        self:GetCaster().use = {}
    end

    if self:GetCaster().use["mad"] ~= nil and self:GetCaster().use["bath"] ~= nil and self:GetCaster().use["mech"] ~= nil and self:GetCaster().use["smith"] ~= nil then
        self:GetCaster().use = {}
        if aghanim_change_style_mad then
            aghanim_change_style_mad:SetActivated(true)
        end
        if aghanim_change_style_bath then
            aghanim_change_style_bath:SetActivated(true)
        end
        if aghanim_change_style_mech then
            aghanim_change_style_mech:SetActivated(true)
        end
        if aghanim_change_style_smith then
            aghanim_change_style_smith:SetActivated(true)
        end
    end

    self:GetCaster():EmitSound("Birzha.UltArca")
    self:GetCaster():AddNoDraw()

    GridNav:DestroyTreesAroundPoint(self:GetCaster():GetAbsOrigin(), 600, true)

    local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), self:GetCaster(), 600, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
    for _,enemy in pairs( enemies ) do
        if enemy ~= nil and enemy ~= self:GetCaster() then
            local direciton = (enemy:GetAbsOrigin() - self:GetCaster():GetAbsOrigin())
            local dlina = direciton:Length2D()
            direciton.z = 0
            direciton = direciton:Normalized()
            local knockback = enemy:AddNewModifier(self:GetCaster(),self, "modifier_generic_knockback_lua_aghanim", {direction_x = direciton.x, direction_y = direciton.y, height = 50, distance = (600 - dlina) + 100, duration = 0.25})
            local callback = function( bInterrupted )
                FindClearSpaceForUnit( enemy, enemy:GetAbsOrigin(), true )
            end
        end
    end

    self.clock = CreateUnitByName("npc_dota_unit_statue_aghs21_device", self:GetCaster():GetAbsOrigin(), false, nil, nil, self:GetCaster():GetTeamNumber())
    if self.clock then
        self.clock:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_statue_clock", {})
    end

    Timers:CreateTimer(0.1, function()
        self.mad = CreateUnitByName("npc_dota_unit_statue_aghanim_mad", self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 250, false, nil, nil, self:GetCaster():GetTeamNumber())
        if self.mad then
            self.mad:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_statue", {})
            local particle1 = ParticleManager:CreateParticle("particles/econ/events/ti8/ti8_hero_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mad)
            ParticleManager:SetParticleControl(particle1, 0, self.mad:GetAbsOrigin())
            self:AddParticle(particle1, false, false, -1, false, false)
            local particle = ParticleManager:CreateParticle("particles/tempest_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mad)
            ParticleManager:SetParticleControl(particle, 0, self.mad:GetAbsOrigin())
            self.nFXIndex1 = ParticleManager:CreateParticle( "particles/voi_aghanim.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mad )
            self:AddParticle(self.nFXIndex1, false, false, -1, false, false)
            if not self:GetCaster():HasScepter() then
                if self:GetCaster().use["mad"] ~= nil then
                    self.mad:SetRenderColor(0, 0, 0)
                    self.mad:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_disabled", {})
                    aghanim_change_style_mad:SetActivated(false)
                end
            end
        end
    end)

    Timers:CreateTimer(0.2, function()
        self.bath = CreateUnitByName("npc_dota_unit_statue_aghanim_bath", self:GetCaster():GetAbsOrigin() + (self:GetCaster():GetForwardVector() * -1) * 250, false, nil, nil, self:GetCaster():GetTeamNumber())
        if self.bath then
            self.bath:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_statue", {})
            local particle2 = ParticleManager:CreateParticle("particles/econ/events/ti7/ti7_hero_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.bath)
            ParticleManager:SetParticleControl(particle2, 0, self.bath:GetAbsOrigin())
            self:AddParticle(particle2, false, false, -1, false, false)
            local particle = ParticleManager:CreateParticle("particles/tempest_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.bath)
            ParticleManager:SetParticleControl(particle, 0, self.bath:GetAbsOrigin())
            self.nFXIndex2 = ParticleManager:CreateParticle( "particles/voi_aghanim.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.bath )
            self:AddParticle(self.nFXIndex2, false, false, -1, false, false)
            if not self:GetCaster():HasScepter() then
                if self:GetCaster().use["bath"] ~= nil then
                    self.bath:SetRenderColor(0, 0, 0)
                    self.bath:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_disabled", {})
                    aghanim_change_style_bath:SetActivated(false)
                end
            end
        end  
    end)

    Timers:CreateTimer(0.3, function()
        self.mech = CreateUnitByName("npc_dota_unit_statue_aghanim_mech", self:GetCaster():GetAbsOrigin() + self:GetCaster():GetRightVector() * 250, false, nil, nil, self:GetCaster():GetTeamNumber())
        if self.mech then
            self.mech:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_statue", {})
            local particle3 = ParticleManager:CreateParticle("particles/econ/events/fall_2021/fall_2021_emblem_game_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mech)
            ParticleManager:SetParticleControl(particle3, 0, self.mech:GetAbsOrigin())
            self:AddParticle(particle3, false, false, -1, false, false)
            local particle = ParticleManager:CreateParticle("particles/tempest_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mech)
            ParticleManager:SetParticleControl(particle, 0, self.mech:GetAbsOrigin())
            self.nFXIndex3 = ParticleManager:CreateParticle( "particles/voi_aghanim.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mech )
            self:AddParticle(self.nFXIndex3, false, false, -1, false, false)
            if not self:GetCaster():HasScepter() then
                if self:GetCaster().use["mech"] ~= nil then
                    self.mech:SetRenderColor(0, 0, 0)
                    self.mech:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_disabled", {})
                    aghanim_change_style_mech:SetActivated(false)
                end
            end
        end  
    end)

    Timers:CreateTimer(0.4, function()
        self.smith = CreateUnitByName("npc_dota_unit_statue_aghanim_smith", self:GetCaster():GetAbsOrigin() + self:GetCaster():GetLeftVector() * 250, false, nil, nil, self:GetCaster():GetTeamNumber())
        if self.smith then
            self.smith:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_statue", {})
            local particle4 = ParticleManager:CreateParticle("particles/econ/events/fall_2022/player/fall_2022_emblem_effect_player_base.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.smith)
            ParticleManager:SetParticleControl(particle4, 0, self.smith:GetAbsOrigin())
            self:AddParticle(particle4, false, false, -1, false, false)
            local particle = ParticleManager:CreateParticle("particles/tempest_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.smith)
            ParticleManager:SetParticleControl(particle, 0, self.smith:GetAbsOrigin())
            self.nFXIndex4 = ParticleManager:CreateParticle( "particles/voi_aghanim.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.smith )
            self:AddParticle(self.nFXIndex4, false, false, -1, false, false)
            if not self:GetCaster():HasScepter() then
                if self:GetCaster().use["smith"] ~= nil then
                    self.smith:SetRenderColor(0, 0, 0)
                    self.smith:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_disabled", {})
                    aghanim_change_style_smith:SetActivated(false)
                end
            end
        end
    end)

    self.parent = self:GetParent()
    self.zero = Vector(0,0,0)
    self.revolution = 6
    self.rotate_radius = 250
    self.interval = 0.03
    self.base_facing = Vector(0,1,0)
    self.relative_pos = Vector( -self.rotate_radius, 0, 100 )
    self.rotate_delta = 360/self.revolution * self.interval
    self.position1 = self.parent:GetOrigin() + self.relative_pos
    self.position2 = self.parent:GetOrigin() + self.relative_pos
    self.position3 = self.parent:GetOrigin() + self.relative_pos
    self.position4 = self.parent:GetOrigin() + self.relative_pos
    self.z_height = 50
    self.lift_animation = 10
    self.fall_animation = 10
    self.current_time = 0
    self.change = true
    self.rotation1 = 0
    self.rotation2 = 90
    self.rotation3 = 180
    self.rotation4 = 270
    self.backtrack = 0
    self.mael_cooldown = 0

    self:StartIntervalThink(FrameTime())
end

function modifier_aghanim_change_style_main_hero:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():RemoveNoDraw()

    if self.nFXIndex1 then
        ParticleManager:DestroyParticle(self.nFXIndex1, true)
    end
    if self.nFXIndex2 then
        ParticleManager:DestroyParticle(self.nFXIndex2, true)
    end
    if self.nFXIndex3 then
        ParticleManager:DestroyParticle(self.nFXIndex3, true)
    end
    if self.nFXIndex4 then
        ParticleManager:DestroyParticle(self.nFXIndex4, true)
    end

    if self.choose == nil then
        self:GetCaster():SwapAbilities("aghanim_change_style_mad", "aghanim_ability_shard", false, true)
        self:GetCaster():SwapAbilities("aghanim_change_style_bath", "aghanim_blink_cast", false, true)
        self:GetCaster():SwapAbilities("aghanim_change_style_mech", "aghanim_ray", false, true)
        self:GetCaster():SwapAbilities("aghanim_change_style_smith", "aghanim_change_style_main", false, true)

        local sunder_particle_2 = ParticleManager:CreateParticle("particles/econ/items/terrorblade/terrorblade_back_ti8/terrorblade_sunder_ti8.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
        ParticleManager:SetParticleControlEnt(sunder_particle_2, 1, self.clock, PATTACH_POINT_FOLLOW, "attach_hitloc", self.clock:GetAbsOrigin(), true)
        ParticleManager:SetParticleControlEnt(sunder_particle_2, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
        ParticleManager:SetParticleControl(sunder_particle_2, 2, self.clock:GetAbsOrigin())
        ParticleManager:SetParticleControl(sunder_particle_2, 15, Vector(0,152,255))
        ParticleManager:SetParticleControl(sunder_particle_2, 16, Vector(1,0,0))
        ParticleManager:ReleaseParticleIndex(sunder_particle_2)

        self.clock:EmitSound("Hero_Terrorblade.Sunder.Cast")
        self:GetParent():EmitSound("Hero_Terrorblade.Sunder.Target")
    else
        self:GetCaster():SwapAbilities("aghanim_change_style_mad", "aghanim_ability_shard", false, true)
        self:GetCaster():SwapAbilities("aghanim_change_style_bath", "aghanim_blink_cast", false, true)
        self:GetCaster():SwapAbilities("aghanim_change_style_mech", "aghanim_ray", false, true)
        self:GetCaster():SwapAbilities("aghanim_change_style_smith", "aghanim_change_style_main", false, true)
    end

    if self.choose == "mad" then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_mad", {duration = self.hero_time})
        self:GetCaster().use["mad"] = true
        self:GetCaster():SetAbsOrigin(self.mad:GetAbsOrigin())
        FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), true)
    end

    if self.choose == "bath" then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_bath", {duration = self.hero_time})
        self:GetCaster().use["bath"] = true
        self:GetCaster():SetAbsOrigin(self.bath:GetAbsOrigin())
        FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), true)
    end

    if self.choose == "mech" then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_mech", {duration = self.hero_time})
        self:GetCaster().use["mech"] = true
        self:GetCaster():SetAbsOrigin(self.mech:GetAbsOrigin())
        FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), true)
    end

    if self.choose == "smith" then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_change_style_main_smith", {duration = self.hero_time})
        self:GetCaster().use["smith"] = true
        self:GetCaster():SetAbsOrigin(self.smith:GetAbsOrigin())
        FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), true)
    end

    if self.mad then
        UTIL_Remove(self.mad)
    end

    if self.bath then
        UTIL_Remove(self.bath)
    end

    if self.mech then
        UTIL_Remove(self.mech)
    end

    if self.smith then
        UTIL_Remove(self.smith)
    end

    if self.clock then
        UTIL_Remove(self.clock)
    end
end

function modifier_aghanim_change_style_main_hero:OnIntervalThink()
    self.rotation1 = self.rotation1 - self.rotate_delta
    self.rotation2 = self.rotation2 - self.rotate_delta
    self.rotation3 = self.rotation3 - self.rotate_delta
    self.rotation4 = self.rotation4 - self.rotate_delta
    local origin = self.parent:GetOrigin()
    self.position1 = RotatePosition( origin, QAngle( 0, -self.rotation1, 0 ), origin + self.relative_pos )
    self.position2 = RotatePosition( origin, QAngle( 0, -self.rotation2, 0 ), origin + self.relative_pos )
    self.position3 = RotatePosition( origin, QAngle( 0, -self.rotation3, 0 ), origin + self.relative_pos )
    self.position4 = RotatePosition( origin, QAngle( 0, -self.rotation4, 0 ), origin + self.relative_pos )
    if self.change then
        self.current_time = self.current_time + FrameTime()
        if RollPercentage(10) then
            if self.mael_cooldown <= 0 then
                self:StartMaelstrom()
                self.mael_cooldown = 5
            end
        end
    else
        self.current_time = self.current_time - FrameTime()
        if RollPercentage(10) then
            if self.mael_cooldown <= 0 then
                self:StartMaelstrom()
                self.mael_cooldown = 5
            end
        end
    end
    if self.mael_cooldown > 0 then
        self.mael_cooldown = self.mael_cooldown - FrameTime()
    end
    if self.current_time >= 1  then
        self.change = false
    elseif self.current_time <= 0 then
        self.change = true
    end
    local max_height = 100
    if self.change  then
        self.z_height = self.z_height + ((FrameTime() / self.lift_animation) * max_height)
        if self.z_height > 100 then self.z_height = 100 end
        if self.mad then
            self.mad:SetAbsOrigin(GetGroundPosition(self.position1, self.mad) + Vector(0,0,self.z_height) )
        end
        if self.bath then
            self.bath:SetAbsOrigin(GetGroundPosition(self.position2, self.bath) + Vector(0,0,self.z_height) )
        end
        if self.mech then
            self.mech:SetAbsOrigin(GetGroundPosition(self.position3, self.mech) + Vector(0,0,self.z_height) )
        end
        if self.smith then
            self.smith:SetAbsOrigin(GetGroundPosition(self.position4, self.smith) + Vector(0,0,self.z_height) )
        end
    else
        self.z_height = self.z_height - ((FrameTime() / self.fall_animation) * max_height)
        if self.z_height < 50 then self.z_height = 50 end
        if self.mad then
            self.mad:SetAbsOrigin(GetGroundPosition(self.position1, self.mad) + Vector(0,0,self.z_height) )
        end
        if self.bath then
            self.bath:SetAbsOrigin(GetGroundPosition(self.position2, self.bath) + Vector(0,0,self.z_height) )
        end
        if self.mech then
            self.mech:SetAbsOrigin(GetGroundPosition(self.position3, self.mech) + Vector(0,0,self.z_height) )
        end
        if self.smith then
            self.smith:SetAbsOrigin(GetGroundPosition(self.position4, self.smith) + Vector(0,0,self.z_height) )
        end
    end
    if self.mad then
        local dir1 = self.clock:GetAbsOrigin() - self.mad:GetAbsOrigin()
        dir1.z = 0
        dir1 = dir1:Normalized()
        self.mad:SetForwardVector( dir1 )
    end
    if self.bath then
        local dir2 = self.clock:GetAbsOrigin() - self.bath:GetAbsOrigin()
        dir2.z = 0
        dir2 = dir2:Normalized()
        self.bath:SetForwardVector( dir2 )
    end
    if self.mech then
        local dir3 = self.clock:GetAbsOrigin() - self.mech:GetAbsOrigin()
        dir3.z = 0
        dir3 = dir3:Normalized()
        self.mech:SetForwardVector( dir3 )
    end
    if self.smith then
        local dir4 = self.clock:GetAbsOrigin() - self.smith:GetAbsOrigin()
        dir4.z = 0
        dir4 = dir4:Normalized()
        self.smith:SetForwardVector( dir4 )
    end
end

function modifier_aghanim_change_style_main_hero:StartMaelstrom()
    if not IsServer() then return end
    Timers:CreateTimer(FrameTime() * 2, function()
        if self and self.mad and not self.mad:IsNull() then
            local particle = ParticleManager:CreateParticle("particles/econ/events/spring_2021/maelstrom_spring_2021.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mad)
            ParticleManager:SetParticleControlEnt(particle, 0, self.mad, PATTACH_POINT_FOLLOW, "attach_hitloc", self.mad:GetAbsOrigin(), true)
            ParticleManager:SetParticleControlEnt(particle, 1, self.bath, PATTACH_POINT_FOLLOW, "attach_hitloc", self.bath:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(particle)
            self.mad:EmitSound("Item.Maelstrom.Chain_Lightning.Jump")
        end
    end)
    Timers:CreateTimer(FrameTime() * 6, function()
        if self and self.bath and not self.bath:IsNull() then
            local particle = ParticleManager:CreateParticle("particles/econ/events/spring_2021/maelstrom_spring_2021.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.bath)
            ParticleManager:SetParticleControlEnt(particle, 0, self.bath, PATTACH_POINT_FOLLOW, "attach_hitloc", self.bath:GetAbsOrigin(), true)
            ParticleManager:SetParticleControlEnt(particle, 1, self.mech, PATTACH_POINT_FOLLOW, "attach_hitloc", self.mech:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(particle)
            self.bath:EmitSound("Item.Maelstrom.Chain_Lightning.Jump")
        end
    end)
    Timers:CreateTimer(FrameTime() * 10, function()
        if self and self.mech and not self.mech:IsNull() then
            local particle = ParticleManager:CreateParticle("particles/econ/events/spring_2021/maelstrom_spring_2021.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.mech)
            ParticleManager:SetParticleControlEnt(particle, 0, self.mech, PATTACH_POINT_FOLLOW, "attach_hitloc", self.mech:GetAbsOrigin(), true)
            ParticleManager:SetParticleControlEnt(particle, 1, self.smith, PATTACH_POINT_FOLLOW, "attach_hitloc", self.smith:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(particle)
            self.mech:EmitSound("Item.Maelstrom.Chain_Lightning.Jump")
        end
    end)
    Timers:CreateTimer(FrameTime() * 14, function()
        if self and self.smith and not self.smith:IsNull() then
            local particle = ParticleManager:CreateParticle("particles/econ/events/spring_2021/maelstrom_spring_2021.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.smith)
            ParticleManager:SetParticleControlEnt(particle, 0, self.smith, PATTACH_POINT_FOLLOW, "attach_hitloc", self.smith:GetAbsOrigin(), true)
            ParticleManager:SetParticleControlEnt(particle, 1, self.mad, PATTACH_POINT_FOLLOW, "attach_hitloc", self.mad:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(particle)
            self.smith:EmitSound("Item.Maelstrom.Chain_Lightning.Jump")
        end
    end)
end

modifier_aghanim_change_style_main_statue = class({})
function modifier_aghanim_change_style_main_statue:IsPurgable() return false end
function modifier_aghanim_change_style_main_statue:IsHidden() return true end
function modifier_aghanim_change_style_main_statue:IsPurgeException() return false end

function modifier_aghanim_change_style_main_statue:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

modifier_aghanim_change_style_main_statue_clock = class({})

function modifier_aghanim_change_style_main_statue_clock:IsPurgable() return false end
function modifier_aghanim_change_style_main_statue_clock:IsHidden() return true end
function modifier_aghanim_change_style_main_statue_clock:IsPurgeException() return false end

function modifier_aghanim_change_style_main_statue_clock:CheckState()
    return 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_aghanim_change_style_main_statue_clock:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION_RATE,
        MODIFIER_PROPERTY_MODEL_SCALE,
    }
end

function modifier_aghanim_change_style_main_statue_clock:GetModifierModelChange()
    return "models/props_gameplay/aghs21_device/aghs21_device.vmdl"
end

function modifier_aghanim_change_style_main_statue_clock:GetOverrideAnimation()
    return ACT_DOTA_IDLE
end

function modifier_aghanim_change_style_main_statue_clock:GetOverrideAnimationRate()
    return 10
end

function modifier_aghanim_change_style_main_statue_clock:OnCreated( params )
    if IsServer() then
        local caster = self:GetCaster()
        local ability = self:GetAbility()
        self.parent = self:GetParent()
        self.z_height = 150
        self.duration = params.duration
        self.lift_animation = 5
        self.fall_animation = 5
        self.current_time = 0
        self.change = true
        self.frametime = FrameTime()
        self:StartIntervalThink(FrameTime())
        self:GetParent():SetAbsOrigin(GetGroundPosition(self:GetParent():GetAbsOrigin(), self:GetParent()) + Vector(0,0,150))
    end
end

function modifier_aghanim_change_style_main_statue_clock:OnIntervalThink()
    if IsServer() then
        self:VerticalMotion(self.parent, self.frametime)
    end
end

function modifier_aghanim_change_style_main_statue_clock:VerticalMotion(unit, dt)
    if IsServer() then
        if self.change then
            self.current_time = self.current_time + dt
        else
            self.current_time = self.current_time - dt
        end
        if self.current_time >= 1  then
            self.change = false
        elseif self.current_time <= 0 then
            self.change = true
        end
        local max_height = 250
        if self.change  then
            self.z_height = self.z_height + ((dt / self.lift_animation) * max_height)
            if self.z_height > 250 then self.z_height = 250 end
            unit:SetAbsOrigin(GetGroundPosition(unit:GetAbsOrigin(), unit) + Vector(0,0,self.z_height))
        else
            self.z_height = self.z_height - ((dt / self.fall_animation) * max_height)
            if self.z_height < 150 then self.z_height = 150 end
            unit:SetAbsOrigin(GetGroundPosition(unit:GetAbsOrigin(), unit) + Vector(0,0,self.z_height))
        end
    end
end

modifier_aghanim_change_style_main_disabled = class({})
function modifier_aghanim_change_style_main_disabled:IsPurgable() return false end
function modifier_aghanim_change_style_main_disabled:IsHidden() return true end
function modifier_aghanim_change_style_main_disabled:IsPurgeException() return false end
function modifier_aghanim_change_style_main_disabled:GetStatusEffectName()
    return "particles/status_fx/status_effect_terrorblade_reflection.vpcf"
end
function modifier_aghanim_change_style_main_disabled:StatusEffectPriority()
    return 10
end

aghanim_change_style_mad = class({})

function aghanim_change_style_mad:GetBehavior()
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_HIDDEN + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
end

function aghanim_change_style_mad:OnSpellStart()
    SelectStyle(self, "mad", "mad")
end

aghanim_change_style_bath = class({})

function aghanim_change_style_bath:GetBehavior()
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_HIDDEN + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
end

function aghanim_change_style_bath:OnSpellStart()
    SelectStyle(self, "bath", "bath")
end

aghanim_change_style_mech = class({})

function aghanim_change_style_mech:GetBehavior()
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_HIDDEN + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
end

function aghanim_change_style_mech:OnSpellStart()
    SelectStyle(self, "mech", "mech")
end

aghanim_change_style_smith = class({})

function aghanim_change_style_smith:GetBehavior()
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_HIDDEN + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
end

function aghanim_change_style_smith:OnSpellStart()
    SelectStyle(self, "smith", "smith")
end

modifier_aghanim_change_style_main_mad = class({})
function modifier_aghanim_change_style_main_mad:GetTexture() return "aghanim_style_mad" end
function modifier_aghanim_change_style_main_mad:IsPurgable() return false end
function modifier_aghanim_change_style_main_mad:IsPurgeException() return false end
function modifier_aghanim_change_style_main_mad:DestroyOnExpire() return not self:GetParent():HasModifier("modifier_aghanim_mad_chains_cast") end

function modifier_aghanim_change_style_main_mad:OnCreated()
    if not IsServer() then return end
    self.abilities_list = 
    {
        {"aghanim_ability_shard", "aghanim_mad_wrench", true},
        {"aghanim_blink_cast", "aghanim_mad_siled", true},
        {"aghanim_ray", "aghanim_chain", true},
        {"aghanim_blink_attack", "aghanim_mad_wrench_buff", false},
        {"aghanim_change_style_main", "aghanim_mad_chains", true},
    }
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[1])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[2])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[1], ability_data[2], false, ability_data[3])
        end
    end
end

function modifier_aghanim_change_style_main_mad:OnDestroy()
    if not IsServer() then return end
    self:GetParent():Interrupt()
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[2])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[1])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[2], ability_data[1], false, ability_data[3])
        end
    end
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_invul_scepter", {duration = 1.5})
    end
end

function modifier_aghanim_change_style_main_mad:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
    }
end

function modifier_aghanim_change_style_main_mad:GetModifierModelChange()
    return "models/aghanim/aghanim_mad.vmdl"
end

function modifier_aghanim_change_style_main_mad:GetModifierPercentageCooldown()
    local cooldown_reduction = self:GetAbility():GetSpecialValueFor("cooldown_reduction")
    if cooldown_reduction > 0 then
        return cooldown_reduction
    end
end

modifier_aghanim_change_style_main_bath = class({})
function modifier_aghanim_change_style_main_bath:GetTexture() return "aghanim_style_bath" end
function modifier_aghanim_change_style_main_bath:IsPurgable() return false end
function modifier_aghanim_change_style_main_bath:IsPurgeException() return false end
function modifier_aghanim_change_style_main_bath:DestroyOnExpire() return not self:GetParent():HasModifier("modifier_morphling_boss_tidal_wave_buff") end

function modifier_aghanim_change_style_main_bath:OnCreated()
    if not IsServer() then return end
    self.abilities_list = 
    {
        {"aghanim_ability_shard", "aghanim_bath_bubble", true},
        {"aghanim_blink_cast", "aghanim_puddle", true},
        {"aghanim_ray", "aghanim_water_ray", true},
        {"aghanim_blink_attack", "aghanim_water_ray_stop", false},
        {"aghanim_ray_stop", "aghanim_bath_bubble_lop", false},
        {"aghanim_change_style_main", "aghanim_waves_storm", true},
    }
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[1])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[2])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[1], ability_data[2], false, ability_data[3])
        end
    end
end

function modifier_aghanim_change_style_main_bath:OnDestroy()
    if not IsServer() then return end
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[2])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[1])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[2], ability_data[1], false, ability_data[3])
        end
    end
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_invul_scepter", {duration = 1.5})
    end
end

function modifier_aghanim_change_style_main_bath:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
    }
end

function modifier_aghanim_change_style_main_bath:GetModifierModelChange()
    return "models/aghanim/aghanim_bath.vmdl"
end

function modifier_aghanim_change_style_main_bath:GetModifierPercentageCooldown()
    local cooldown_reduction = self:GetAbility():GetSpecialValueFor("cooldown_reduction")
    if cooldown_reduction > 0 then
        return cooldown_reduction
    end
end

modifier_aghanim_change_style_main_mech = class({})
function modifier_aghanim_change_style_main_mech:GetTexture() return "aghanim_style_mech" end
function modifier_aghanim_change_style_main_mech:IsPurgable() return false end
function modifier_aghanim_change_style_main_mech:IsPurgeException() return false end
function modifier_aghanim_change_style_main_mech:DestroyOnExpire() return not self:GetParent():HasModifier("modifier_aghanim_mech_attack_cast") end

function modifier_aghanim_change_style_main_mech:OnCreated()
    if not IsServer() then return end
    self.abilities_list = 
    {
        {"aghanim_ability_shard", "aghanim_mech_sword", true},
        {"aghanim_blink_cast", "aghanim_mech_force", true},
        {"aghanim_ray", "aghanim_mech_shield", true},
        {"aghanim_change_style_main", "aghanim_mech_attack", true},
    }
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[1])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[2])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[1], ability_data[2], false, ability_data[3])
        end
    end
    self:GetCaster():SetAttackCapability(DOTA_UNIT_CAP_MELEE_ATTACK)
end

function modifier_aghanim_change_style_main_mech:OnDestroy()
    if not IsServer() then return end
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[2])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[1])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[2], ability_data[1], false, ability_data[3])
        end
    end
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_invul_scepter", {duration = 1.5})
    end
end

function modifier_aghanim_change_style_main_mech:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
    }
end

function modifier_aghanim_change_style_main_mech:GetModifierModelChange()
    return "models/aghanim/aghanim_mech.vmdl"
end

function modifier_aghanim_change_style_main_mech:GetModifierAttackRangeBonus()
    return -450
end

function modifier_aghanim_change_style_main_mech:GetAttackSound()
    return "Hero_DragonKnight.Attack"
end

function modifier_aghanim_change_style_main_mech:GetModifierPercentageCooldown()
    local cooldown_reduction = self:GetAbility():GetSpecialValueFor("cooldown_reduction")
    if cooldown_reduction > 0 then
        return cooldown_reduction
    end
end

modifier_aghanim_change_style_main_smith = class({})
function modifier_aghanim_change_style_main_smith:GetTexture() return "aghanim_style_smith" end
function modifier_aghanim_change_style_main_smith:IsPurgable() return false end
function modifier_aghanim_change_style_main_smith:IsPurgeException() return false end
function modifier_aghanim_change_style_main_smith:DestroyOnExpire() return not self:GetParent():HasModifier("modifier_aghanim_smith_bomb_cast") end

function modifier_aghanim_change_style_main_smith:OnCreated()
    if not IsServer() then return end
    self.abilities_list = 
    {
        {"aghanim_ability_shard", "aghanim_smith_mech", true},
        {"aghanim_blink_cast", "aghanim_smith_jetpack", true},
        {"aghanim_ray", "aghanim_smith_crange", true},
        {"aghanim_change_style_main", "aghanim_smith_bomb", true},
    }
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[1])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[2])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[1], ability_data[2], false, ability_data[3])
        end
    end
end

function modifier_aghanim_change_style_main_smith:OnDestroy()
    if not IsServer() then return end
    for _, ability_data in pairs(self.abilities_list) do
        local first_ability = self:GetParent():FindAbilityByName(ability_data[2])
        local second_ability = self:GetParent():FindAbilityByName(ability_data[1])
        if first_ability and second_ability then
            second_ability:SetLevel(first_ability:GetLevel())
            self:GetCaster():SwapAbilities(ability_data[2], ability_data[1], false, ability_data[3])
        end
    end
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_invul_scepter", {duration = 1.5})
    end
end

function modifier_aghanim_change_style_main_smith:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
    }
end

function modifier_aghanim_change_style_main_smith:GetModifierModelChange()
    return "models/aghanim/aghanim_smith.vmdl"
end

function modifier_aghanim_change_style_main_smith:GetModifierPercentageCooldown()
    local cooldown_reduction = self:GetAbility():GetSpecialValueFor("cooldown_reduction")
    if cooldown_reduction > 0 then
        return cooldown_reduction
    end
end

modifier_aghanim_invul_scepter = class({})

function modifier_aghanim_invul_scepter:IsPurgable() return false end
function modifier_aghanim_invul_scepter:IsPurgeException() return false end
function modifier_aghanim_invul_scepter:GetTexture() return "aghanim_style_main" end

function modifier_aghanim_invul_scepter:CheckState()
    return 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
    }
end

function modifier_aghanim_invul_scepter:GetStatusEffectName() return "particles/aghs_invul.vpcf" end
function modifier_aghanim_invul_scepter:StatusEffectPriority() return 10 end

modifier_remove_aghanim_styles_add = class({})

function modifier_remove_aghanim_styles_add:IsHidden() return true end
function modifier_remove_aghanim_styles_add:IsPurgable() return false end
function modifier_remove_aghanim_styles_add:IsPurgeException() return false end
function modifier_remove_aghanim_styles_add:OnCreated()
    if not IsServer() then return end
    for i = 0, 5 do
        local ability = self:GetCaster():GetAbilityByIndex(i)
        if ability then
            ability:StartCooldown(1)
        end
    end  
end

function modifier_remove_aghanim_styles_add:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveModifierByName("modifier_aghanim_change_style_main_mad")
    self:GetParent():RemoveModifierByName("modifier_aghanim_change_style_main_bath")
    self:GetParent():RemoveModifierByName("modifier_aghanim_change_style_main_mech")
    self:GetParent():RemoveModifierByName("modifier_aghanim_change_style_main_smith") 
    local sunder_particle_2 = ParticleManager:CreateParticle("particles/econ/items/terrorblade/terrorblade_back_ti8/terrorblade_sunder_ti8.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt(sunder_particle_2, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(sunder_particle_2, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(sunder_particle_2, 2, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(sunder_particle_2, 15, Vector(0,152,255))
    ParticleManager:SetParticleControl(sunder_particle_2, 16, Vector(1,0,0))
    ParticleManager:ReleaseParticleIndex(sunder_particle_2)
    self:GetParent():EmitSound("Hero_Terrorblade.Sunder.Cast")
    self:GetParent():EmitSound("Hero_Terrorblade.Sunder.Target")

    if self:GetCaster():HasScepter() then
        self:GetCaster():Heal(self:GetCaster():GetMaxHealth(), nil)
    end
end