LinkLuaModifier( "modifier_techies_atomic_bomb", "heroes/techies/techies_atomic_bomb.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_techise_atomic_bomb_explotion", "heroes/techies/techies_atomic_bomb.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_effecs_check_cd", "heroes/techies/techies_atomic_bomb.lua", LUA_MODIFIER_MOTION_NONE )

techies_atomic_bomb = class({})

function techies_atomic_bomb:Precache(context)
	PrecacheModel("models/bomb/bomb_geometry.vmdl", context)
end

function techies_atomic_bomb:IsStealable()
	return false
end

function techies_atomic_bomb:GetCooldown(iLevel)
	return self.BaseClass.GetCooldown(self, iLevel) / self:GetCaster():GetCooldownReduction()
end

function techies_atomic_bomb:GetAOERadius()
    return 300
end

function techies_atomic_bomb:GetCastRange(vLocation, hTarget)
    return 300
end

function techies_atomic_bomb:IsRefreshable()
    return false
end

function techies_atomic_bomb:OnAbilityPhaseStart()
    local message = nil
    if not IsServer() then
        return
    end
    if self:GetCaster():GetUnitName() ~= "npc_dota_hero_techies" then return end
    if PlayerResource:GetConnectionState(self:GetCaster():GetPlayerID()) ~= DOTA_CONNECTION_STATE_CONNECTED then
        return false
    end
    local cursor_position = self:GetCursorPosition()
    if (cursor_position - Vector(-7044, -6566, 0)):Length2D() < 4100 then
        message = "#dota_hud_error_cant_minig_on_base"
    end
    if (cursor_position - Vector(7044, 6566, 0)):Length2D() < 4100 then
        message = "#dota_hud_error_cant_minig_on_base"
    end
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), cursor_position, nil, 1000, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
    if #units > 0 then
        message = "#dota_hud_error_cant_minig_near_tower"
    end
    for i=1,12 do
        local v = RotatePosition(Vector(0, 0, 0), QAngle(0, 30*i, 0), Vector(200,0,0))
        local pos = cursor_position + v
        if GridNav:IsBlocked(pos) or not GridNav:IsTraversable(pos) then
            message = "#dota_hud_error_cant_minig_near_clif"
        end
    end
    local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
    if player and message then
        CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message=message})
        return false
    end
    return true
end

function techies_atomic_bomb:OnSpellStart()
    self.thinter = CreateModifierThinker(self:GetCaster(), self, "modifier_effecs_check_cd", {}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    EmitSoundOn("OrbOfTheUntold_Idle_Loop", self.thinter)
    self.particle = ParticleManager:CreateParticle("amir4an/particles/props/energy_cast/energy_cast.vpcf", PATTACH_POINT, self.thinter)
    ParticleManager:SetParticleControl(self.particle, 20, Vector(10, 0, 0))
    self.pfx = ParticleManager:CreateParticle("amir4an/particles/props/energy_collect/energy_collect.vpcf", PATTACH_POINT, self.thinter)
    ParticleManager:SetParticleControl(self.pfx, 20, Vector(10, 0, 0))
    self:RefundManaCost()
end

function techies_atomic_bomb:OnChannelFinish(bInterrupted)
    if not bInterrupted then
        CustomGameEventManager:Send_ServerToAllClients("event_no_limit_notifications", {ability_name = self:GetAbilityName(), text = "dota_atomic_planted"} )
        self.unit = CreateUnitByName("npc_dota_techies_atomic_bomb", self:GetCursorPosition(), true, nil, nil, self:GetCaster():GetTeamNumber())
        self.unit:SetHealthBarOffsetOverride(300)
        self.unit:SetOwner(self:GetCaster())
        local direcrion = self:GetCaster():GetAbsOrigin() - self:GetCursorPosition()
        direcrion = direcrion:Normalized()
        self.unit:SetForwardVector(Vector(0,-1,0))
        StopSoundOn("OrbOfTheUntold_Idle_Loop", self.thinter)
        self:SetActivated(false)
        EmitSoundOn("bomb_has_been_planted", self.unit)
        self.unit:AddNewModifier(self:GetCaster(), self, "modifier_techies_atomic_bomb", {duration = 120, pips_count = 7})
        self.trees = GridNav:GetAllTreesAroundPoint(self:GetCursorPosition(), 300, true)
        for _,tree in pairs(self.trees) do
            tree:CutDownRegrowAfter(120, self:GetCaster():GetTeamNumber())
        end
        ParticleManager:DestroyParticle(self.particle, true)
        ParticleManager:ReleaseParticleIndex(self.particle)
        ParticleManager:DestroyParticle(self.pfx, true)
        ParticleManager:ReleaseParticleIndex(self.pfx)
        self:UseResources(true, false, false, false)
        EmitSoundOn("techies_tech_rare_01", self:GetCaster())
    else
        self:EndCooldown()
        UTIL_Remove(self.unit)
        StopSoundOn("OrbOfTheUntold_Idle_Loop", self.thinter)
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
    end
end

function techies_atomic_bomb:Explode()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_techies_explode_exp", {duration = 65})
    self.unit:AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {})
    GameRules:ExecuteTeamPing(self:GetCaster():GetTeamNumber(), self.unit:GetAbsOrigin().x, self.unit:GetAbsOrigin().y, nil, 0)
    local count = 6
    Timers:CreateTimer(0.03,function()
        count = count - 1
        if count <= -1 then
            self.unit:AddNewModifier(self:GetCaster(), self, "modifier_techise_atomic_bomb_explotion", {})
        else
            EmitSoundOn("c4_beep1", self.unit)
            GameRules:SendCustomMessage("Время до активации: <font color='#ff004c'>" .. count .. "</font>", 0, 0)
            return 1
        end
    end)
end

modifier_techies_atomic_bomb = class({})
--Classifications template
function modifier_techies_atomic_bomb:IsHidden()
    return true
end

function modifier_techies_atomic_bomb:IsDebuff()
    return false
end

function modifier_techies_atomic_bomb:IsPurgable()
    return false
end

function modifier_techies_atomic_bomb:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_techies_atomic_bomb:IsStunDebuff()
    return false
end

function modifier_techies_atomic_bomb:RemoveOnDeath()
    return true
end

function modifier_techies_atomic_bomb:DestroyOnExpire()
    return true
end

function modifier_techies_atomic_bomb:OnCreated(data)
    self.parent = self:GetParent()
    if not IsServer() then
        return
    end
    self:GetParent():SetNeverMoveToClearSpace(true)
    self.original_position = self:GetParent():GetAbsOrigin()
    self:SetStackCount(data.pips_count or 1)
    self.parent:SetMaxHealth(data.pips_count * 4)
    self.parent:SetBaseMaxHealth(data.pips_count * 4)
    self.parent:SetHealth(data.pips_count * 4)

    self.particle = ParticleManager:CreateParticle("amir4an/particles/props/energy_collect/energy_idle.vpcf", PATTACH_POINT, self.parent)
    ParticleManager:SetParticleControl(self.particle, 20, Vector(99999, 0, 0))
    self:StartIntervalThink(0.5)
end

function modifier_techies_atomic_bomb:OnIntervalThink()
    self:GetParent():SetAbsOrigin(self.original_position)
    CustomGameEventManager:Send_ServerToAllClients("techies_update_timer_mine", {duration = self:GetRemainingTime()} )
end

function modifier_techies_atomic_bomb:OnDestroy()
    if not IsServer() then
        return
    end
    if self:GetParent():IsAlive() then
        self:GetAbility():Explode()
    end
    self:GetAbility():SetActivated(true)
    self:GetAbility():UseResources(false, false, false, true)
    CustomGameEventManager:Send_ServerToAllClients("techies_update_timer_mine", {duration = 0} )
end

function modifier_techies_atomic_bomb:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_LIFETIME_FRACTION,
        MODIFIER_PROPERTY_HEALTHBAR_PIPS,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_DISABLE_HEALING,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
    }
end

function modifier_techies_atomic_bomb:CustomOnAttackLanded(data)
    if data.target == self:GetParent() then
        self:GetParent():ForcePlayActivityOnce(ACT_DOTA_CAST_ABILITY_2)
        local chealth = self.parent:GetHealth()
        local damage = data.attacker:IsHero() and 4 or 2
        if (chealth - damage) <= 0 then
            self.parent:ForceKill(false)
            Timers:CreateTimer(3,function()
                UTIL_Remove(self.parent)
            end)
        else
            self.parent:SetHealth(chealth - damage)
        end
    end
end

function modifier_techies_atomic_bomb:GetUnitLifetimeFraction()
    return ( ( self:GetDieTime() - GameRules:GetGameTime() ) / self:GetDuration() )
end

function modifier_techies_atomic_bomb:GetModifierHealthBarPips()
    return math.min( self:GetStackCount(), 20 )
end

function modifier_techies_atomic_bomb:GetAbsoluteNoDamagePhysical()
    return 1
end

function modifier_techies_atomic_bomb:GetAbsoluteNoDamageMagical()
    return 1
end

function modifier_techies_atomic_bomb:GetAbsoluteNoDamagePure()
    return 1
end

function modifier_techies_atomic_bomb:GetDisableHealing()
    return 1
end

modifier_effecs_check_cd = class({})
--Classifications template
function modifier_effecs_check_cd:IsHidden()
    return true
end

function modifier_effecs_check_cd:IsDebuff()
    return false
end

function modifier_effecs_check_cd:IsPurgable()
    return false
end

function modifier_effecs_check_cd:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_effecs_check_cd:IsStunDebuff()
    return false
end

function modifier_effecs_check_cd:RemoveOnDeath()
    return true
end

function modifier_effecs_check_cd:DestroyOnExpire()
    return true
end

modifier_techise_atomic_bomb_explotion = class({})
--Classifications template
function modifier_techise_atomic_bomb_explotion:IsHidden()
    return true
end

function modifier_techise_atomic_bomb_explotion:IsDebuff()
    return false
end

function modifier_techise_atomic_bomb_explotion:IsPurgable()
    return false
end

function modifier_techise_atomic_bomb_explotion:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_techise_atomic_bomb_explotion:IsStunDebuff()
    return false
end

function modifier_techise_atomic_bomb_explotion:RemoveOnDeath()
    return false
end

function modifier_techise_atomic_bomb_explotion:DestroyOnExpire()
    return false
end

function modifier_techise_atomic_bomb_explotion:OnCreated()
    self.parent = self:GetParent()
    if not IsServer() then
        return
    end
    -- for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
    --     EmitSoundOnClient("Hero_Silencer.GlobalSilence.Effect", PlayerResource:GetPlayer(iPlayerID))
    -- end
    self:GetParent():EmitSound("explosion_")
    self.team = self.parent:GetTeamNumber()
    self.team_enemy = self.parent:GetTeamNumber()
    self.position = self.parent:GetAbsOrigin()
    self.current_radius = 800
    self.speed = self:GetAbility():GetSpecialValueFor("wave_speed")
    local mod = self:GetParent():FindModifierByName("modifier_techise_atomic_bomb")
    if mod then
        if not mod.fow then
            self.fow  = AddFOWViewer(GetEnemyTeam(self.team_enemy), self.position, 550, 90, false)
        end
    end
    local particle = ParticleManager:CreateParticle("amir4an/particles/props/bomb_mushroom/bomb_mushroom.vpcf", PATTACH_WORLDORIGIN, self.parent)
    ParticleManager:SetParticleControl(particle, 0, self.parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 3, Vector(75, -225, 375))
    ParticleManager:SetParticleControl(particle, 6, Vector(90, 0, 0))
    ParticleManager:SetParticleControl(particle, 7, Vector(0, self.speed, 208)) -- y - скорость расширения волны z - v-world size волны
    ParticleManager:SetParticleControl(particle, 8, Vector(10, 75, -158)) -- x - радиус, y - скорость подъема z - насколько ножку вниз опускаю
    ParticleManager:SetParticleControl(particle, 9, Vector(125, 150, 35)) -- x - радиус кольца дыма у ножки y - радиус спарайта дыма у ножки и на земле z - скорость расширения у топ ринга
    self.units_close = {}

    ParticleManager:SetParticleControl(particle, 51, Vector(self.speed, 0, 0))-- скорость волны
    self:StartIntervalThink(0.03)
end

function modifier_techise_atomic_bomb_explotion:OnIntervalThink()
    units_far = FindUnitsInRadius(self.team, self.position, nil, self.current_radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE,  FIND_CLOSEST, false)
    -- if (self.current_radius - 800) > 0 then
    --     units = FindUnitsInRadius(self.team, self.position, nil, self.current_radius - 800,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE,  FIND_CLOSEST, false)
    --     for _,v in pairs(units) do
    --         units_close[v] = true
    --     end
    -- end
    for _,u in pairs(units_far) do
        if not self.units_close[u] then
            if u:GetUnitName() ~= "npc_map_edge_boss" then
                if u:IsRealHero() or u:GetUnitName() == "npc_dota_roshan" then
                    EmitSoundOn("the_blast_wave_kills", u)
                    u:Kill(self:GetAbility(), self:GetCaster())
                    self.units_close[u] = true
                else
                    local exp = u:GetDeathXP() * 0.4
                    local gold = u:GetGoldBounty() * 0.3
                    self:GetCaster():AddExperience(exp, DOTA_ModifyXP_CreepKill, false, false)
                    self:GetCaster():ModifyGold(gold, true, DOTA_ModifyGold_CreepKill)
                    u:ForceKill(true)
                end
            end
        end
    end
    local trees = GridNav:GetAllTreesAroundPoint(self.position, self.current_radius * 0.8, true)
    for _,tree in pairs(trees) do
        tree:CutDownRegrowAfter(120, self.team)
    end
    self.current_radius = self.current_radius + self.speed * 0.03
    if self.current_radius > 30000 then
        self:Destroy()
    end
end

function modifier_techise_atomic_bomb_explotion:OnDestroy()
    if not IsServer() then
        return
    end
    EmitSoundOn("techies_tech_respawn_ssa_01", self:GetCaster())
    self:GetParent():ForceKill(false)
end
