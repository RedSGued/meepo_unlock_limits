modifier_invoker_heallig_tree_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_heallig_tree_lua_cast_cd", "heroes/invoker/invoker_heallig_tree_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_heallig_tree_lua_thinker", "heroes/invoker/invoker_heallig_tree_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_heallig_tree_lua_thinker_heal", "heroes/invoker/invoker_heallig_tree_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_heallig_tree_lua()
    local kv = OrbController:GetAbilityKV("invoker_heallig_tree_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_heallig_tree_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 1
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_heallig_tree_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_heallig_tree_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_heallig_tree_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_heallig_tree_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_heallig_tree_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 1
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_heallig_tree_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_invoker_heallig_tree_lua_thinker = class({})
--Classifications template
function modifier_invoker_heallig_tree_lua_thinker:IsHidden()
    return true
end

function modifier_invoker_heallig_tree_lua_thinker:IsDebuff()
    return false
end

function modifier_invoker_heallig_tree_lua_thinker:IsPurgable()
    return false
end

function modifier_invoker_heallig_tree_lua_thinker:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_heallig_tree_lua_thinker:IsStunDebuff()
    return false
end

function modifier_invoker_heallig_tree_lua_thinker:RemoveOnDeath()
    return true
end

function modifier_invoker_heallig_tree_lua_thinker:DestroyOnExpire()
    return true
end

function modifier_invoker_heallig_tree_lua_thinker:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.duration = kv.duration
    self.radius = kv.radius
    self.heal = kv.heal
    self.tree = CreateTempTreeWithModel(self:GetParent():GetAbsOrigin(), self:GetDuration(), "models/props_tree/dire_tree006.vmdl")
    ResolveNPCPositions( self:GetParent():GetAbsOrigin(), 64.0 )
    self.tree:SetMaterialGroup("3")
    self.tree:SetModelScale(1.2)
    local pcf = ParticleManager:CreateParticle("particles/items_fx/seeds_of_serenity.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.tree)
    ParticleManager:SetParticleControl(pcf, 0, self.tree:GetAbsOrigin())
    ParticleManager:SetParticleControl(pcf, 1, Vector(self.radius,0,0))
    self:AddParticle(pcf, false, false, -1, false, false)
    local pcf = ParticleManager:CreateParticle("particles/invoker_heallig_tree.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.tree)
    self:AddParticle(pcf, false, false, -1, false, false)
    EmitSoundOn("Hero_Treant.LivingArmor.Cast", self:GetParent())
    EmitSoundOn("Hero_Treant.LivingArmor.Target", self:GetParent())
    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_heallig_tree_lua_thinker:OnIntervalThink()
    if self.tree and not self.tree:IsNull() then
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_BOTH,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _, unit in pairs(units) do
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_heallig_tree_lua_thinker_heal", {heal = self.heal})
        end
    else
        self:Destroy()
    end
end

function modifier_invoker_heallig_tree_lua_thinker:OnDestroy()
    if not IsServer() then
        return
    end
    UTIL_Remove(self:GetParent())
end

modifier_invoker_heallig_tree_lua_thinker_heal = class({})
--Classifications template
function modifier_invoker_heallig_tree_lua_thinker_heal:GetTexture()
    return "invoker_heallig_tree_lua"
end

function modifier_invoker_heallig_tree_lua_thinker_heal:IsHidden()
    return false
end

function modifier_invoker_heallig_tree_lua_thinker_heal:IsDebuff()
    return false
end

function modifier_invoker_heallig_tree_lua_thinker_heal:IsPurgable()
    return false
end

function modifier_invoker_heallig_tree_lua_thinker_heal:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_heallig_tree_lua_thinker_heal:IsStunDebuff()
    return false
end

function modifier_invoker_heallig_tree_lua_thinker_heal:RemoveOnDeath()
    return true
end

function modifier_invoker_heallig_tree_lua_thinker_heal:DestroyOnExpire()
    return true
end

function modifier_invoker_heallig_tree_lua_thinker_heal:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.heal = kv.heal
    self:SetHasCustomTransmitterData( true )
    self:StartIntervalThink(0.3)
end

function modifier_invoker_heallig_tree_lua_thinker_heal:OnRefresh(kv)
    if not IsServer() then
        return
    end
    self.heal = kv.heal
    self:StartIntervalThink(0.3)
    self:SendBuffRefreshToClients()
end

function modifier_invoker_heallig_tree_lua_thinker_heal:OnIntervalThink()
    self:Destroy()
end

function modifier_invoker_heallig_tree_lua_thinker_heal:AddCustomTransmitterData()
    return {
        heal = self.heal,
    }
end

function modifier_invoker_heallig_tree_lua_thinker_heal:HandleCustomTransmitterData( data )
    self.heal = data.heal
end

function modifier_invoker_heallig_tree_lua_thinker_heal:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
    }
end

function modifier_invoker_heallig_tree_lua_thinker_heal:GetModifierConstantHealthRegen()
    return self.heal
end