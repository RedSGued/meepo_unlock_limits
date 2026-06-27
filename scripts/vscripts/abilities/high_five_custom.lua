require("web/store/store_data")

LinkLuaModifier("modifier_high_five_custom_thinker", "abilities/high_five_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_high_five_custom_buff", "abilities/high_five_custom", LUA_MODIFIER_MOTION_NONE)

high_five_custom = class({})
function high_five_custom:IsHiddenAbilityCastable() return true end
function high_five_custom:IsStealable() return false end
function high_five_custom:ProcsMagicStick() return false end

function high_five_custom:OnSpellStart()
    local caster = self:GetCaster()
    self:EndCooldown()
    if not caster:IsAlive() then return end
    if caster:HasModifier("modifier_high_five_custom_buff") then return end
    self:StartCooldown(60)
    caster:AddNewModifier(caster, self, "modifier_high_five_custom_buff", { duration = self:GetSpecialValueFor("request_duration") })
    caster:EmitSound("high_five.cast")

    if IsInToolsMode() then
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 2000, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
        for _,unit in pairs(units) do
            local high_five_custom = unit:FindAbilityByName("high_five_custom")
            if high_five_custom then
                unit:AddNewModifier(unit, high_five_custom, "modifier_high_five_custom_buff", {duration = 3})
            end
        end
    end
end

function high_five_custom:OnProjectileHit_ExtraData(hTarget, vLocation, table)
    local caster = self:GetCaster()
    if self.dummy and not self.dummy:IsNull() then 
        local abs = self.dummy:GetAbsOrigin()
        if table.main and table.main == 1 then 
            local particle = ParticleManager:CreateParticle(table.impact, PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(particle, 0, abs)
            ParticleManager:SetParticleControl(particle, 3, abs)
            ParticleManager:ReleaseParticleIndex(particle)
            EmitSoundOnLocationWithCaster(abs, "high_five.impact", self:GetCaster())
            self.dummy = nil
            UTIL_Remove(self.dummy)
        end
    end
end

modifier_high_five_custom_thinker = class({})
function modifier_high_five_custom_thinker:IsHidden() return true end
function modifier_high_five_custom_thinker:IsPurgable() return false end
function modifier_high_five_custom_thinker:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_high_five_custom_thinker:CheckState()
    return 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true
    }
end

modifier_high_five_custom_buff = class({})
function modifier_high_five_custom_buff:IsHidden() return true end
function modifier_high_five_custom_buff:IsPurgable() return false end
function modifier_high_five_custom_buff:IsPurgeException() return false end

function modifier_high_five_custom_buff:OnCreated(params)
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.finded = false
    self.acknowledge_range = self.ability:GetSpecialValueFor("acknowledge_range")
    self.high_five_speed = self.ability:GetSpecialValueFor("high_five_speed")
    self.acknowledged_cooldown = self.ability:GetSpecialValueFor("acknowledged_cooldown")
    if not IsServer() then return end
    self:StartIntervalThink(self.ability:GetSpecialValueFor("think_interval"))
    self.selected_id = 0
    local get_player_data = web_server.players_list[self.parent:GetPlayerOwnerID()]
    if get_player_data and get_player_data.high_five_item ~= nil then
        self.selected_id = get_player_data.high_five_item
    end
    local effect_high_five = HIGH_FIVE_DATA[self.selected_id]
    self.overhead_effect = effect_high_five[3]
    self.travel_effect = effect_high_five[2]
    self.impact_effect = effect_high_five[1]
    local high_five_overhead = ParticleManager:CreateParticle(self.overhead_effect, PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(high_five_overhead, false, false, -1, false, true)
end

function modifier_high_five_custom_buff:OnDestroy()
    if not IsServer() or self.finded then return end
    local towers = FindUnitsInRadius(self.parent:GetTeamNumber(), self.parent:GetAbsOrigin(), nil, self.acknowledge_range, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
    for _,tower in pairs(towers) do
        self:EndTarget(tower)
        return
    end
    self.parent:EmitSound("high_five.fail")
end

function modifier_high_five_custom_buff:OnIntervalThink()
    if not IsServer() then return end
    local units = FindUnitsInRadius(self.parent:GetTeamNumber(), self.parent:GetAbsOrigin(), nil, self.acknowledge_range, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
    for _,unit in pairs(units) do
        if unit:HasModifier(self:GetName()) and unit ~= self.parent then 
            self:EndTarget(unit)
            self:Destroy()
            return
        end
    end
end

function modifier_high_five_custom_buff:EndTarget(unit)
    if not IsServer() then return end 
    local unit_ability = unit:FindAbilityByName("high_five_custom")
    local unit_modifier = unit:FindModifierByName("modifier_high_five_custom_buff")
    local unit_origin = unit:GetAbsOrigin()
    local parent_origin = self.parent:GetAbsOrigin()
    local vec = (unit_origin - parent_origin)
    local length = vec:Length2D()
    local dir = vec:Normalized()
    local center = parent_origin + dir*(length/2)
    local dummy = self:CreateDummy(center)
    self.ability.dummy = dummy
    local vel = (center - parent_origin):Normalized()
    vel.z = 0
    local travel_effect = self.travel_effect
    local impact_effect = self.impact_effect
    local info = 
    {
        Source = self.parent,
        Ability = self.ability,
        vSpawnOrigin = parent_origin,
        EffectName = travel_effect,
        fStartRadius = 10,
        fEndRadius = 10,
        fDistance = length/2,
        vVelocity = vel * self.high_five_speed,
        ExtraData = {main = 1, impact = impact_effect}
    }
    ProjectileManager:CreateLinearProjectile(info)

    local new_vel = (center - unit_origin):Normalized()
    new_vel.z = 0
    if unit_modifier then
        travel_effect = unit_modifier.travel_effect
        impact_effect = unit_modifier.impact_effect
    end
    info.Source = unit
    info.EffectName = travel_effect
    info.vSpawnOrigin = unit_origin
    info.vVelocity = new_vel * self.high_five_speed
    info.ExtraData = {main = 0, impact = impact_effect}
    ProjectileManager:CreateLinearProjectile(info)
    self:EndSearch()
    if unit_modifier then 
        unit_modifier:EndSearch()
    end
end

function modifier_high_five_custom_buff:EndSearch()
    if not IsServer() then return end 
    self.finded = true
    self.ability:EndCooldown()
    self.ability:StartCooldown(self.acknowledged_cooldown)
    self:Destroy()
end

function modifier_high_five_custom_buff:CreateDummy(origin)
    if not IsServer() then return end
    local dummy = CreateUnitByName("npc_dota_companion",  origin,  false,  nil,  nil, DOTA_TEAM_NEUTRALS )
    dummy:AddNewModifier(dummy, nil, "modifier_high_five_custom_thinker", {})
    dummy:AddNewModifier(dummy, nil, "modifier_phased", {})
    return dummy
end