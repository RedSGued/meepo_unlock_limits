LinkLuaModifier( "modifier_techies_land_mines_lua", "heroes/techies/techies_land_mines_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_techies_land_mines_lua_30lvl", "heroes/techies/techies_land_mines_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_techies_land_mines_lua_debuff", "heroes/techies/techies_land_mines_lua", LUA_MODIFIER_MOTION_NONE)

techies_land_mines_lua = class({})

function techies_land_mines_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "techies_land_mines_30lvl"
    end
    return "techies_land_mines"
end

function techies_land_mines_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.techies_suicide_30lvl and hUpgradeAbility:GetAbilityName() == "techies_suicide" and hUpgradeAbility:bIsUpgraded() then
		self.techies_suicide_30lvl = true
		local abi = self:GetCaster():AddAbility("techies_suicide_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("techies_suicide", "techies_suicide_30lvl", false, true)
	end
	if not self.techies_sticky_bomb_30lvl and hUpgradeAbility:GetAbilityName() == "techies_sticky_bomb" and hUpgradeAbility:bIsUpgraded() then
		self.techies_sticky_bomb_30lvl = true
		local abi = self:GetCaster():FindAbilityByName("techies_atomic_bomb")
        send_max_level_event("techies_atomic_bomb", self:GetCaster(), "atomic")
        if abi then
            abi:SetHidden(false)
            abi:SetLevel(1)
        end
	end
end

function techies_land_mines_lua:OnUpgrade()
    if not self.item_created and self:bIsUpgraded() and self:GetCaster():GetUnitName() == "npc_dota_hero_techies" then
        Timers:CreateTimer(FrameTime(),function()
            self.item_created = self:GetCaster():FindItemInInventoryAndBackpack("item_remote_mine_control_lua") ~= nil
            if self.item_created then
                return
            end
            for i=0,8 do
                local item = self:GetCaster():GetItemInSlot(i)
                if not item then
                    local item = self:GetCaster():AddItemByName("item_remote_mine_control_lua")
                    -- item:SetDroppable(false)
                    self.item_created = true
                    break
                end
            end
            if not self.item_created then
                local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
                CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message="#dota_hud_error_cant_pick_up_item"})
                return 2
            end
        end)
    end
end

function techies_land_mines_lua:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_land_mine.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf", context)
end

function techies_land_mines_lua:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function techies_land_mines_lua:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function techies_land_mines_lua:CastFilterResultLocation(point)
    if IsServer() then
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), point, nil, self:GetSpecialValueFor("placement_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_ALL, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
        for _,unit in pairs(units) do
            if unit and unit:GetUnitName() == "npc_dota_techies_land_mine" and unit:GetOwner() == self:GetCaster() then
                return UF_FAIL_CUSTOM
            end
        end
    end
    return UF_SUCCESS
end

function techies_land_mines_lua:GetCustomCastErrorLocation(self, location)
    return "#dota_hud_error_cant_place_near_mine"
end

function techies_land_mines_lua:OnAbilityPhaseStart()
    local fountains = Entities:FindAllByClassname("ent_dota_fountain")
    local pos = self:GetCursorPosition()
    for _,f in pairs(fountains) do
        if (pos - f:GetAbsOrigin()):Length2D() < 1200 then
            local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
            CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = "#dota_hud_error_cant_minig_on_base"})
            return false
        end
    end
    if GridNav:IsBlocked(pos) or not GridNav:IsTraversable(pos) then
        local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
        CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = "#dota_hud_error_cant_minig_near_clif"})
        return false
    end
    return true
end

function techies_land_mines_lua:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    if point == self:GetCaster():GetAbsOrigin() then
        point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector()
    end
    self:CreateMine(point)
    if self:bIsUpgraded() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_techies_land_mines_lua_30lvl", {})
        self:GetCaster():CalculateStatBonus(true)
    end
end

function techies_land_mines_lua:CreateMine(point)
    self:GetCaster():EmitSound("Hero_Techies.RemoteMine.Plant")
    local mine = CreateUnitByName("npc_dota_techies_land_mine", point, true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
    mine:SetOwner(self:GetCaster())
    mine:AddNewModifier(self:GetCaster(), self, "modifier_techies_land_mines_lua", {})
    -- mine:AddNewModifier(self:GetCaster(), self, "modifier_kill", {duration = 120})
    return mine
end

modifier_techies_land_mines_lua = class({})
function modifier_techies_land_mines_lua:IsPurgable() return false end
function modifier_techies_land_mines_lua:IsPurgeException() return false end
function modifier_techies_land_mines_lua:IsHidden() return true end
function modifier_techies_land_mines_lua:OnCreated()
    self.delay_mine = self:GetAbility():GetSpecialValueFor("proximity_threshold")
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.activation_delay = self:GetAbility():GetSpecialValueFor("activation_delay")
    self.placement_radius = self:GetAbility():GetSpecialValueFor("placement_radius")
    self.outer_damage = self:GetAbility():GetSpecialValueFor("outer_damage") / 100
    self.min_distance = self:GetAbility():GetSpecialValueFor("min_distance")
    self.burn_duration = self:GetAbility():GetSpecialValueFor("burn_duration")
    self.sound = true
    self.damage_timer = 0
    self.locked_units = 
    {
        ["npc_dota_unit_twin_gate"] = true,
        ["npc_dota_mango_tree"] = true,
        ["npc_dota_lantern"] = true,
        ["npc_dota_watch_tower"] = true,
        ["npc_dota_courier"] = true,
    }
    if not IsServer() then return end
    --------------------------------------------------------------------
    -- local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_land_mine.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    -- ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    -- ParticleManager:SetParticleControl(particle, 2, Vector(0,0,0))
    -- ParticleManager:SetParticleControl(particle, 3, self:GetParent():GetAbsOrigin())
    -- self:AddParticle(particle, false, false, -1, false, false)
    --------------------------------------------------------------------
    self:GetParent():SetBaseMoveSpeed(0)
    self:GetParent():SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
    self:StartIntervalThink(FrameTime())
end

function modifier_techies_land_mines_lua:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetParent():IsAlive() then return end
    if self:GetElapsedTime() < self.activation_delay then return end
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false )
    for i=#enemies, 1, -1 do
        if enemies[i] and (enemies[i]:IsBuilding() or self.locked_units[enemies[i]:GetUnitName()]) then
            table.remove(enemies, i)
        end
    end
    if #enemies <= 0 then
        self.damage_timer = 0
        self.sound = true
        return
    end
    if self.sound then
        self.sound = false
        self:GetParent():EmitSound("Hero_Techies.RemoteMine.Priming")
    end
    for _, hero in pairs(enemies) do
        self:GetParent():AddNewModifier(hero, self:GetAbility(), "modifier_truesight", {duration = FrameTime()+FrameTime()})
    end
    if #enemies > 0 then
        self.damage_timer = self.damage_timer + FrameTime()
    end
    if self.damage_timer >= self.delay_mine then
        self:Explosion()
    end
end

function modifier_techies_land_mines_lua:Explosion(twice_radius)
    if not IsServer() then return end
    if twice_radius then
        self.radius = self.radius * 2
        self.min_distance = self.min_distance * 2
    end
    self:GetParent():EmitSound("Hero_Techies.StickyBomb.Detonate")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 2, Vector(self.radius, 1, 1))
    ParticleManager:ReleaseParticleIndex(particle)
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_ANY_ORDER, false)
    for _,enemy in pairs(enemies) do
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_techies_land_mines_lua_debuff", {duration = self.burn_duration * (1-enemy:GetStatusResistance())})
        local damage = self:GetDamageMine(enemy)
        ApplyDamage({ victim = enemy, attacker = self:GetParent(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
    end
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), self.radius, 1, false)
    self:GetParent():ForceKill(false)
    self:Destroy()
end

function modifier_techies_land_mines_lua:OnDestroy()
    if not IsServer() then return end
    if self:bIsUpgraded() then
        local mod = self:GetCaster():FindModifierByName("modifier_techies_land_mines_lua_30lvl")
        if mod then
            mod:DecrementStackCount()
        end
        self:GetCaster():CalculateStatBonus(true)
    end
end

function modifier_techies_land_mines_lua:GetDamageMine(target)
    local damage = self.damage
    local length = (self:GetParent():GetAbsOrigin() - target:GetAbsOrigin()):Length2D()
    local max_distance = self.radius
    if length <= self.min_distance then
        return damage
    elseif length >= max_distance then
        return damage / 100 * self.outer_damage
    else
        return damage * ((max_distance - length) / (max_distance - self.min_distance) * self.outer_damage + self.outer_damage)
    end
end

function modifier_techies_land_mines_lua:CheckState()
    local state = 
    {
        [MODIFIER_STATE_INVISIBLE] = self:GetElapsedTime() >= self.activation_delay,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_ROOTED] = true,
    }
    return state
end

function modifier_techies_land_mines_lua:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
    }
end

function modifier_techies_land_mines_lua:GetAbsoluteNoDamageMagical(params)
    if params.damage_category == DOTA_DAMAGE_CATEGORY_ATTACK then return end
    return 1
end

function modifier_techies_land_mines_lua:GetAbsoluteNoDamagePure(params)
    if params.damage_category == DOTA_DAMAGE_CATEGORY_ATTACK then return end
    return 1
end

function modifier_techies_land_mines_lua:GetAbsoluteNoDamagePhysical(params)
    if params.damage_category == DOTA_DAMAGE_CATEGORY_ATTACK then return end
    return 1
end

modifier_techies_land_mines_lua_debuff = class({})

function modifier_techies_land_mines_lua_debuff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_techies_land_mines_lua_debuff:OnCreated()
    self.mres_reduction = self:GetAbility():GetSpecialValueFor("mres_reduction") * -1
end

function modifier_techies_land_mines_lua_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end

function modifier_techies_land_mines_lua_debuff:GetModifierMagicalResistanceBonus()
    return self.mres_reduction
end

function modifier_techies_land_mines_lua_debuff:GetEffectName()
    return "particles/items2_fx/veil_of_discord_debuff.vpcf"
end

modifier_techies_land_mines_lua_30lvl = class({})
function modifier_techies_land_mines_lua_30lvl:IsHidden() return false end
function modifier_techies_land_mines_lua_30lvl:IsDebuff() return false end
function modifier_techies_land_mines_lua_30lvl:IsPurgable() return false end
function modifier_techies_land_mines_lua_30lvl:IsPurgeException() return false end
function modifier_techies_land_mines_lua_30lvl:IsStunDebuff() return false end
function modifier_techies_land_mines_lua_30lvl:RemoveOnDeath() return false end
function modifier_techies_land_mines_lua_30lvl:DestroyOnExpire() return false end
function modifier_techies_land_mines_lua_30lvl:OnCreated()
    if not IsServer() then return end
    self:SetStackCount(1)
end
function modifier_techies_land_mines_lua_30lvl:OnRefresh()
    if not IsServer() then return end
    self:IncrementStackCount()
end
function modifier_techies_land_mines_lua_30lvl:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_BONUS
    }
end
function modifier_techies_land_mines_lua_30lvl:GetModifierHealthBonus()
    return self:GetStackCount() * 200
end