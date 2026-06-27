if map_edge == nil then
    map_edge = class({})
    map_edge.EdgeExpandTimer = IsInToolsMode() and 3 or 5 * 60 + 90
    map_edge.TimeRuneFirstSpawn = IsInToolsMode() and 3 or 15 * 60
    map_edge.SpellRuneFirstSpawn = IsInToolsMode() and 3 or 6 * 60
    map_edge.BossRespawnTimer = IsInToolsMode() and 3 or 5 * 60
    map_edge.IsStashUnlocked = IsInToolsMode()
    map_edge.TimeRuneSpawnInterval = 5 * 60
    map_edge.SpellRuneSpawnInterval = 6 * 60
    map_edge.Unlocks = 
    {
        [DOTA_TEAM_BADGUYS] = false,
        [DOTA_TEAM_GOODGUYS] = false,
    }
    map_edge.EdgeLengh = 128 * 68
end

function map_edge:Init()
    if GetMapName() ~= "dota" then
        self.IsStashUnlocked = true
        return
    end
    ListenToGameEvent("game_rules_state_change", Dynamic_Wrap( self, "OnGameRulesStateChange" ), self )
end

function map_edge:OnGameRulesStateChange()
	local state = GameRules:State_Get()
    if state == DOTA_GAMERULES_STATE_PRE_GAME then
        local spawn_position_day = Entities:FindByName(nil, "map_edge_boss_position_day")
        local spawn_position_night = Entities:FindByName(nil, "map_edge_boss_position_night")
        if spawn_position_day and spawn_position_night then
            self.boss_spawn_position_day = GetGroundPosition(spawn_position_day:GetAbsOrigin(), nil)
            self.boss_spawn_position_night = GetGroundPosition(spawn_position_night:GetAbsOrigin(), nil)
        else
            print("boss positions not found")
        end
    
        local spawn_position_day = Entities:FindByName(nil, "map_edge_time_rune_position_day")
        local spawn_position_night = Entities:FindByName(nil, "map_edge_time_rune_position_night")
        if spawn_position_day and spawn_position_night then
            self.time_rune_position_day = spawn_position_day:GetAbsOrigin()
            self.time_rune_position_night = spawn_position_night:GetAbsOrigin()
        else
            print("rune positions not found")
        end
    
        local spawn_position_radiant = Entities:FindByName(nil, "map_edge_hg_locker_position_radiant")
        local spawn_position_dire = Entities:FindByName(nil, "map_edge_hg_locker_position_dire")
        if spawn_position_radiant and spawn_position_dire then
            self.hg_locker_position_radiant = spawn_position_radiant:GetAbsOrigin()
            self.hg_locker_position_dire = spawn_position_dire:GetAbsOrigin()
        else
            print("hg_locker positions not found")
        end

        local spawn_position1 = Entities:FindByName(nil, "map_edge_spell_rune_position1")
        local spawn_position2 = Entities:FindByName(nil, "map_edge_spell_rune_position2")
        if spawn_position1 and spawn_position2 then
            self.spell_rune_spawn_position1 = spawn_position1:GetAbsOrigin()
            self.spell_rune_spawn_position2 = spawn_position2:GetAbsOrigin()
        else
            print("spell_rune positions not found")
        end

        local spawn_position1 = Entities:FindByName(nil, "map_edge_bounty_rune_position1")
        local spawn_position2 = Entities:FindByName(nil, "map_edge_bounty_rune_position2")
        if spawn_position1 and spawn_position2 then
            self.bounty_rune_spawn_position1 = spawn_position1:GetAbsOrigin()
            self.bounty_rune_spawn_position2 = spawn_position2:GetAbsOrigin()
        else
            print("bounty positions not found")
        end

        self:CreateWorldEdge()
        self:SpawnHGBlocker()
        self:SpawnEdgeBoss()
    elseif state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        self:CreateTimeRuneTimer()
        self:CreateSpellRuneTimer()
        self:CreateBounyRuneTimer()
    end
end

function map_edge:CreateWorldEdge()
    self.hFowBlockerRegion = GameRules:GetGameModeEntity():AllocateFowBlockerRegion( -16384, -16384, 16384, 16384, 128 ) 
    self:ChangeEdgeBlocker(false)

    local map_edge_particle = ParticleManager:CreateParticle("particles/squid_game/amir4anmods_squid_game_barrier_ambient.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(map_edge_particle, 0, Vector(0,0,128*2))
    ParticleManager:SetParticleControl(map_edge_particle, 14, Vector(-self.EdgeLengh,self.EdgeLengh,0))
    ParticleManager:SetParticleControl(map_edge_particle, 15, Vector(-self.EdgeLengh,-self.EdgeLengh,0))
    ParticleManager:SetParticleControl(map_edge_particle, 16, Vector(self.EdgeLengh,-self.EdgeLengh,0))
    ParticleManager:SetParticleControl(map_edge_particle, 17, Vector(self.EdgeLengh,self.EdgeLengh,0))
    ParticleManager:SetParticleControl(map_edge_particle, 18, Vector(-self.EdgeLengh,self.EdgeLengh,0))
    ParticleManager:SetParticleAlwaysSimulate(map_edge_particle)
    ParticleManager:SetParticleShouldCheckFoW(map_edge_particle, false)

    Timers:CreateTimer(self.EdgeExpandTimer,function()
        send_nolimit_notification("#edge_expanded_text_main")
        self:ChangeEdgeBlocker(true)
        if map_edge_particle then
            ParticleManager:DestroyParticle(map_edge_particle, true)
            ParticleManager:ReleaseParticleIndex(map_edge_particle)
        end
        self.EdgeLengh = 128 * 126
    end)
end

function map_edge:CreateTimeRuneTimer()
    if self.time_rune_position_day and self.time_rune_position_night then

        local time_since_last_spawn = self.TimeRuneSpawnInterval + 1
        local rune
        local item

        Timers:CreateTimer(self.TimeRuneFirstSpawn,function()
            if (not rune or rune:IsNull()) and (not item or item:IsNull()) then
                if (time_since_last_spawn > self.TimeRuneSpawnInterval) and not map_edge.is_time_rune_active then
                    time_since_last_spawn = 0
                    if GameRules:IsDaytime() then
                        rune = CreateItem("item_time_rune", nil, nil)
                        item = CreateItemOnPositionForLaunch(self.time_rune_position_day, rune)
                        item:SetAbsOrigin(self.time_rune_position_day)
                        Timers:CreateTimer(0.1,function()
                            CreateMinimapIcon(item, "item_time_rune", self.time_rune_position_day)
                        end)
                    else
                        rune = CreateItem("item_time_rune", nil, nil)
                        item = CreateItemOnPositionForLaunch(self.time_rune_position_night, rune)
                        item:SetAbsOrigin(self.time_rune_position_night)
                        Timers:CreateTimer(0.1,function()
                            CreateMinimapIcon(item, "item_time_rune", self.time_rune_position_night)
                        end)
                    end

                    send_nolimit_notification("#edge_expanded_text_rune_time")

                    Timers:CreateTimer(3,function()  
                        GameRules:ExecuteTeamPing(DOTA_TEAM_GOODGUYS, -2365, -14829, nil, 0)--1
                        GameRules:ExecuteTeamPing(DOTA_TEAM_GOODGUYS, 2051, 15130, nil, 0)--1
                        GameRules:ExecuteTeamPing(DOTA_TEAM_BADGUYS, -2365, -14829, nil, 0)
                        GameRules:ExecuteTeamPing(DOTA_TEAM_BADGUYS, 2051, 15130, nil, 0)
                    end)
                end
                time_since_last_spawn = time_since_last_spawn + FrameTime()
            end
            return FrameTime()
        end)
    end
end

function map_edge:ChangeEdgeBlocker(visible)
    local edge_expand = self.EdgeLengh + 150

	self.hFowBlockerRegion:AddRectangularOutlineBlocker(Vector(-edge_expand,edge_expand,0), Vector(-edge_expand,-edge_expand,0), visible)
	self.hFowBlockerRegion:AddRectangularOutlineBlocker(Vector(-edge_expand,-edge_expand,0), Vector(edge_expand,-edge_expand,0), visible)
	self.hFowBlockerRegion:AddRectangularOutlineBlocker(Vector(edge_expand,-edge_expand,0), Vector(edge_expand,edge_expand,0), visible)
	self.hFowBlockerRegion:AddRectangularOutlineBlocker(Vector(edge_expand,edge_expand,0), Vector(-edge_expand,edge_expand,0), visible)

    -- if visible then
    --     print("old_removed", visible)
    --     local oldBounds = Entities:FindByClassname(nil, "world_bounds")
    --     if oldBounds then 
    --         print("old_removed", visible)
    --         oldBounds:RemoveSelf()
    --     end

    --     SpawnEntityFromTableSynchronous("world_bounds", {Min = Vector(-128*128,-128*128,0), Max = Vector(128*128,128*128,0)})
    -- else
    --     print("old_removed", visible)
    --     local oldBounds = Entities:FindByClassname(nil, "world_bounds")
    --     if oldBounds then 
    --         print("old_removed", visible)
    --         oldBounds:RemoveSelf()
    --     end
    --     SpawnEntityFromTableSynchronous("world_bounds", {Min = Vector(-128*68,-128*68,0), Max = Vector(128*68,128*68,128*10)})
    -- end
end

function map_edge:SpawnEdgeBoss()
    if self.boss_spawn_position_day and self.boss_spawn_position_night then

        if GameRules:IsDaytime() then
            self.MapEdgeBoss = CreateUnitByName("npc_map_edge_boss", self.boss_spawn_position_day, false, nil, nil, DOTA_TEAM_NEUTRALS)
            Timers:CreateTimer(0.2,function()
                self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_GROUND)
                self.MapEdgeBoss:FaceTowards(self.MapEdgeBoss:GetAbsOrigin() + Vector(-1,0,0))
                self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
                self.MapEdgeBoss.last_position = "day" 
                -- self.MapEdgeBoss:SetForwardVector(Vector(-1,0,0))
            end)
        else
            self.MapEdgeBoss = CreateUnitByName("npc_map_edge_boss", self.boss_spawn_position_night, false, nil, nil, DOTA_TEAM_NEUTRALS)
            Timers:CreateTimer(0.2,function()
                self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_GROUND)
                self.MapEdgeBoss:FaceTowards(self.MapEdgeBoss:GetAbsOrigin() + Vector(1,0,0))
                self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
                self.MapEdgeBoss.last_position = "night"
                -- self.MapEdgeBoss:SetForwardVector(Vector(1,0,0))
            end)
        end
        self.MapEdgeBoss:SetNeverMoveToClearSpace(true)
        self.MapEdgeBoss.last_take_damage = 0
        
        Timers:CreateTimer(FrameTime(),function()
            if not self.MapEdgeBoss or self.MapEdgeBoss:IsNull() or not self.MapEdgeBoss:IsAlive() then
                return
            end
            if GameRules:IsDaytime() then
                if self.MapEdgeBoss.last_position ~= "day" then
                    if self.MapEdgeBoss.last_take_damage + 15 < GameRules:GetGameTime() then
                        self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_GROUND)
                        self.MapEdgeBoss:FaceTowards(self.MapEdgeBoss:GetAbsOrigin() + Vector(1,0,0))
                        self.MapEdgeBoss:SetAbsOrigin(self.boss_spawn_position_day)
                        self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
                        self.MapEdgeBoss.last_position = "day"
                        self.MapEdgeBoss.stage_changed = false
                        self.MapEdgeBoss:SetHealth(self.MapEdgeBoss:GetMaxHealth())
                        local mod = self.MapEdgeBoss:FindModifierByName("modifier_ability_map_edge_boss_change_stage")
                        if mod then
                            mod:OnDestroy()
                            mod:OnCreated()
                        end
                    end
                end
            else
                if self.MapEdgeBoss.last_position ~= "night" then
                    if self.MapEdgeBoss.last_take_damage + 15 < GameRules:GetGameTime() then
                        self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_GROUND)
                        self.MapEdgeBoss:SetAbsOrigin(self.boss_spawn_position_night)
                        self.MapEdgeBoss:FaceTowards(self.MapEdgeBoss:GetAbsOrigin() + Vector(-1,0,0))
                        self.MapEdgeBoss:SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
                        self.MapEdgeBoss.last_position = "night"
                        self.MapEdgeBoss.stage_changed = false
                        self.MapEdgeBoss:SetHealth(self.MapEdgeBoss:GetMaxHealth())
                        local mod = self.MapEdgeBoss:FindModifierByName("modifier_ability_map_edge_boss_change_stage")
                        if mod then
                            mod:OnDestroy()
                            mod:OnCreated()
                        end
                    end
                end
            end
            return 1
        end)
    end
end

function map_edge:SpawnHGBlocker()
    self.hgLocker_radiant = CreateUnitByName("npc_hg_locker", self.hg_locker_position_radiant, false, nil, nil, DOTA_TEAM_GOODGUYS)
    self.hgLocker_dire = CreateUnitByName("npc_hg_locker", self.hg_locker_position_dire, false, nil, nil, DOTA_TEAM_BADGUYS)
    self.hgLocker_dire:SetRenderColor(217, 129, 157)
    Timers:CreateTimer(FrameTime(),function()
		self.hgLocker_radiant:RemoveModifierByName("modifier_invulnerable")
		self.hgLocker_dire:RemoveModifierByName("modifier_invulnerable")
	end)
end

function map_edge:CreateSpellRuneTimer()
    if self.spell_rune_spawn_position1 and self.spell_rune_spawn_position2 then

        local time_since_last_spawn1 = self.SpellRuneSpawnInterval + 1
        local rune1
        local item1

        Timers:CreateTimer(self.SpellRuneFirstSpawn,function()
            if (not rune1 or rune1:IsNull()) and (not item1 or item1:IsNull()) then
                if (time_since_last_spawn1 > self.SpellRuneSpawnInterval) then
                    time_since_last_spawn1 = 0
                    rune1 = CreateItem("item_spell_rune", nil, nil)
                    item1 = CreateItemOnPositionForLaunch(self.spell_rune_spawn_position1, rune1)
                    item1:SetAbsOrigin(self.spell_rune_spawn_position1)

                    send_nolimit_notification("#edge_expanded_text_rune_spell")

                    Timers:CreateTimer(0.1,function()
                        CreateMinimapIcon(item1, "item_spell_rune", self.spell_rune_spawn_position1)
                    end)

                    Timers:CreateTimer(3,function()  
                        GameRules:ExecuteTeamPing(DOTA_TEAM_BADGUYS, 12934, -834, nil, 0)
                        GameRules:ExecuteTeamPing(DOTA_TEAM_BADGUYS, -12927, 608, nil, 0)
                        GameRules:ExecuteTeamPing(DOTA_TEAM_GOODGUYS, 12934, -834, nil, 0)
                        GameRules:ExecuteTeamPing(DOTA_TEAM_GOODGUYS, -12927, 608, nil, 0)
                    end)
                end
                time_since_last_spawn1 = time_since_last_spawn1 + FrameTime()
            end
            return FrameTime()
        end)

        local time_since_last_spawn2 = self.SpellRuneSpawnInterval + 1
        local rune2
        local item2

        Timers:CreateTimer(self.SpellRuneFirstSpawn,function()
            if (not rune2 or rune2:IsNull()) and (not item2 or item2:IsNull()) then
                if (time_since_last_spawn2 > self.SpellRuneSpawnInterval) then
                    time_since_last_spawn2 = 0
                    rune2 = CreateItem("item_spell_rune", nil, nil)
                    item2 = CreateItemOnPositionForLaunch(self.spell_rune_spawn_position2, rune2)
                    item2:SetAbsOrigin(self.spell_rune_spawn_position2)
                    Timers:CreateTimer(0.1,function()
                        CreateMinimapIcon(item2, "item_spell_rune", self.spell_rune_spawn_position2)
                    end)
                end


                time_since_last_spawn2 = time_since_last_spawn2 + FrameTime()
            end
            return FrameTime()
        end)
    end
end

function map_edge:CreateBounyRuneTimer()
    if self.bounty_rune_spawn_position1 and self.bounty_rune_spawn_position2 then
        Timers:CreateTimer(FrameTime(),function()
            CreateRune(self.bounty_rune_spawn_position1, DOTA_RUNE_BOUNTY)
            CreateRune(self.bounty_rune_spawn_position2, DOTA_RUNE_BOUNTY)
            return 4 * 60
        end)
    end
end

function CreateMinimapIcon(linked_entity, minimap_name, position)
    local unit = CreateUnitByName("npc_minimap_" .. minimap_name .. "_icon", position, false, nil, nil, DOTA_TEAM_NEUTRALS)
    unit:AddNewModifier(unit, nil, "modifier_minimap_dummy", {index = linked_entity:entindex()})
    unit:SetAbsOrigin(position)
end
