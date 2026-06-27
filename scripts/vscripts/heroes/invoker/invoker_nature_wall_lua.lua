modifier_invoker_nature_wall_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_nature_wall_lua_cast_cd", "heroes/invoker/invoker_nature_wall_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_npc_nature_wall_lua_thinker", "heroes/invoker/invoker_nature_wall_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_nature_wall_lua()
    local kv = OrbController:GetAbilityKV("invoker_nature_wall_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_nature_wall_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 1
    end
    if self.invoker_nature_wall_lua_units ~= nil and #self.invoker_nature_wall_lua_units > 0 then
        for _, unit in pairs(self.invoker_nature_wall_lua_units) do
            if not unit:IsNull() then
                local mod = unit:FindModifierByName("modifier_npc_nature_wall_lua_thinker")
                if mod then
                    mod:SetDuration(0.5, true)
                    mod:StartIntervalThink(-1)
                    mod:OnIntervalThink()
                end
            end
        end
    end
    self.invoker_nature_wall_lua_units = {}
    local direction = (self:GetCaster():GetAbsOrigin() - self:GetCursorPosition()):Normalized()
    local rotate_direction = RotatePosition(Vector(0,0,0), QAngle(0, 90, 0), direction)
    local center = self:GetCaster():GetAbsOrigin() + direction * kv.placement_front_range
    local start_rotate_point = center + rotate_direction * kv.placement_radius
    local rotate_direction = rotate_direction * kv.placement_radius
    for i=0,6 do
        local new_rotate_direction = RotatePosition(Vector(0, 0, 0), QAngle(0, 30 * i, 0), rotate_direction)
        local wall = CreateUnitByName("npc_nature_wall_dummy", center + new_rotate_direction, false, nil, nil, self:GetCaster():GetTeamNumber())
        wall:SetNeverMoveToClearSpace(true)
        wall:AddNewModifier(self:GetCaster(), self, "modifier_npc_nature_wall_lua_thinker", kv)
        table.insert(self.invoker_nature_wall_lua_units, wall)
    end
    EmitSoundOn("Hero_EarthShaker.Fissure.Cast", self:GetCaster())
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_nature_wall_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_nature_wall_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_nature_wall_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_nature_wall_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 1
    end

    if self.invoker_nature_wall_lua_units_remenant ~= nil and #self.invoker_nature_wall_lua_units_remenant > 0 then
        for _, unit in pairs(self.invoker_nature_wall_lua_units_remenant) do
            if not unit:IsNull() then
                local mod = unit:FindModifierByName("modifier_npc_nature_wall_lua_thinker")
                if mod then
                    mod:SetDuration(0.5, true)
                    mod:StartIntervalThink(-1)
                    mod:OnIntervalThink()
                end
            end
        end
    end
    self.invoker_nature_wall_lua_units_remenant = {}
    local direction = (self.remenant:GetAbsOrigin() - self:GetCursorPosition()):Normalized()
    local rotate_direction = RotatePosition(Vector(0,0,0), QAngle(0, 90, 0), direction)
    local center = self.remenant:GetAbsOrigin() + direction * kv.placement_front_range
    local start_rotate_point = center + rotate_direction * kv.placement_radius
    local rotate_direction = rotate_direction * kv.placement_radius
    for i=0,6 do
        local new_rotate_direction = RotatePosition(Vector(0, 0, 0), QAngle(0, 30 * i, 0), rotate_direction)
        local wall = CreateUnitByName("npc_nature_wall_dummy", center + new_rotate_direction, false, nil, nil, self:GetCaster():GetTeamNumber())
        wall:SetNeverMoveToClearSpace(true)
        wall:AddNewModifier(self:GetCaster(), self, "modifier_npc_nature_wall_lua_thinker", kv)
        table.insert(self.invoker_nature_wall_lua_units_remenant, wall)
    end
    EmitSoundOn("Hero_EarthShaker.Fissure.Cast", self:GetCaster())
end

modifier_npc_nature_wall_lua_thinker = class({})
function modifier_npc_nature_wall_lua_thinker:IsHidden() return true end
function modifier_npc_nature_wall_lua_thinker:IsPurgable() return false end
function modifier_npc_nature_wall_lua_thinker:DestroyOnExpire() return true end
function modifier_npc_nature_wall_lua_thinker:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
    }
end

function modifier_npc_nature_wall_lua_thinker:OnCreated(kv)
    if not IsServer() then
        return
    end
    self:GetParent():SetHullRadius(40)
    self:SetDuration(kv.duration + 0.5, true)
    self.pcf = ParticleManager:CreateParticle("particles/nature_wall.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.pcf, 1, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.pcf, 2, Vector(20,0,0))
    self:StartIntervalThink(kv.duration)
end

function modifier_npc_nature_wall_lua_thinker:OnIntervalThink()
    ParticleManager:DestroyParticle(self.pcf, false)
    ParticleManager:ReleaseParticleIndex(self.pcf)
end

function modifier_npc_nature_wall_lua_thinker:OnDestroy()
    if not IsServer() then return end
    self:GetAbility().invoker_nature_wall_lua_units = table.remove_item(self:GetAbility().invoker_nature_wall_lua_units, self:GetParent())
    UTIL_Remove(self:GetParent())
end