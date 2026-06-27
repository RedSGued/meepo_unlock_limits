modifier_invoker_ghost_walk_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_ghost_walk_lua_cast_cd", "heroes/invoker/invoker_ghost_walk_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_ghost_walk_lua", "heroes/invoker/invoker_ghost_walk_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_ghost_walk_lua_enemy", "heroes/invoker/invoker_ghost_walk_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_ghost_walk_lua()
    local kv = OrbController:GetAbilityKV("invoker_ghost_walk_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_ghost_walk_lua_cast_cd")
    if #custom_cd > 0 then
        kv.health_regen = 1
        kv.mana_regen = 0.25
        kv.enemy_slow = -10
    end
    DeepPrintTable(kv)
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, kv.ally_cast_area_of_effect, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        if unit:IsHero() or unit:GetUnitName() == "npc_dota_invoker_forged_spirit" then
            unit:AddNewModifier( unit, self, "modifier_invoker_ghost_walk_lua", kv )
        end
    end
    self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_invoker_ghost_walk_lua", kv )
    self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_invoker_ghost_walk_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_ghost_walk_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_ghost_walk_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_ghost_walk_lua_cast_cd")
    if #custom_cd > 0 then
        kv.health_regen = 1
        kv.mana_regen = 0.25
        kv.enemy_slow = -10
    end
    self.remenant:AddNewModifier( self:GetCaster(), self, "modifier_invoker_ghost_walk_lua", kv )
end

modifier_invoker_ghost_walk_lua = class({})
--Classifications template
function modifier_invoker_ghost_walk_lua:GetTexture()
    return "invoker_ghost_walk"
end

function modifier_invoker_ghost_walk_lua:IsHidden()
    return false
end

function modifier_invoker_ghost_walk_lua:IsDebuff()
    return false
end

function modifier_invoker_ghost_walk_lua:IsPurgable()
    return false
end

function modifier_invoker_ghost_walk_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_ghost_walk_lua:IsStunDebuff()
    return false
end

function modifier_invoker_ghost_walk_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_ghost_walk_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_ghost_walk_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.active = true
    self:SetDuration(kv.duration, true)
    self.health_regen = kv.health_regen
    self.mana_regen = kv.mana_regen
    self.self_slow = kv.self_slow
    self.disable_time = kv.disable_time
    self.area_of_effect = kv.area_of_effect
    self.aura_fade_time = kv.aura_fade_time
    self.enemy_slow = kv.enemy_slow
    self.fade_time = self:GetCaster() == self:GetParent() and 0 or kv.fade_time
    self:SetHasCustomTransmitterData( true )
    print("self.self_slow", self.self_slow)
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_ghost_walk.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "Hero_Invoker.GhostWalk", self:GetCaster() )
end

function modifier_invoker_ghost_walk_lua:OnIntervalThink()
    self.active = true
    self:StartIntervalThink(-1)
end

function modifier_invoker_ghost_walk_lua:AddCustomTransmitterData()
    return {
        health_regen = self.health_regen,
        mana_regen = self.mana_regen,
        fade_time = self.fade_time,
        self_slow = self.self_slow
    }
end

function modifier_invoker_ghost_walk_lua:HandleCustomTransmitterData( data )
    self.health_regen = data.health_regen
    self.mana_regen = data.mana_regen
    self.fade_time = data.fade_time
    self.self_slow = data.self_slow
end

function modifier_invoker_ghost_walk_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
		MODIFIER_EVENT_ON_ATTACK,
    }
end

function modifier_invoker_ghost_walk_lua:GetModifierInvisibilityLevel()
    local effect_multiple = math.min((self:GetDuration() - self:GetRemainingTime()) / self.fade_time, 1)
    return 1 * effect_multiple
end

function modifier_invoker_ghost_walk_lua:GetModifierConstantHealthRegen()
    return self.health_regen
end

function modifier_invoker_ghost_walk_lua:GetModifierConstantManaRegen()
    return self.mana_regen
end

function modifier_invoker_ghost_walk_lua:GetModifierMoveSpeedBonus_Percentage()
    return self.self_slow
end

function modifier_invoker_ghost_walk_lua:CustomOnTakeDamage(data)
    if data.unit == self:GetParent() and data.attacker:IsControllableByAnyPlayer() then
        self.active = false
        self:StartIntervalThink(self.disable_time)
    end
end

function modifier_invoker_ghost_walk_lua:CustomOnAbilityExecuted( data )
	if IsServer() then
		if data.unit~=self:GetParent() then return end
        local list = {
            ["invoker_exort_lua"] = true,
            ["invoker_wex_lua"] = true,
            ["invoker_quas_lua"] = true,
            ["invoker_nature_lua"] = true,
            ["invoker_chaos_lua"] = true,
        }
        if not list[data.ability:GetAbilityName()] or data.ability:IsItem() then
            if self.remenant then
                local mod = self.remenant:FindModifierByName("modifier_invoker_ghost_walk_lua")
                if mod then
                    mod:Destroy()
                end
            end
            self:Destroy()
        end
	end
end

function modifier_invoker_ghost_walk_lua:CustomOnAttack( data )
	if IsServer() then
		if data.attacker~=self:GetParent() then return end
        if self.remenant then
            local mod = self.remenant:FindModifierByName("modifier_invoker_ghost_walk_lua")
            if mod then
                mod:Destroy()
            end
        end
		self:Destroy()
	end
end

function modifier_invoker_ghost_walk_lua:CheckState()
	return {
		[MODIFIER_STATE_INVISIBLE] = true,
	}
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_invoker_ghost_walk_lua:IsAura()
    return true
end

function modifier_invoker_ghost_walk_lua:GetModifierAura()
    return "modifier_invoker_ghost_walk_lua_enemy"
end

function modifier_invoker_ghost_walk_lua:GetAuraRadius()
    return self.area_of_effect
end

function modifier_invoker_ghost_walk_lua:GetAuraDuration()
    return self.aura_fade_time
end

function modifier_invoker_ghost_walk_lua:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_invoker_ghost_walk_lua:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_invoker_ghost_walk_lua:GetAuraSearchFlags()
    return 0
end

modifier_invoker_ghost_walk_lua_enemy = class({})
--Classifications template
function modifier_invoker_ghost_walk_lua_enemy:GetTexture()
    return "invoker_ghost_walk"
end

function modifier_invoker_ghost_walk_lua_enemy:IsHidden()
    return false
end

function modifier_invoker_ghost_walk_lua_enemy:IsDebuff()
    return true
end

function modifier_invoker_ghost_walk_lua_enemy:IsPurgable()
    return true
end

function modifier_invoker_ghost_walk_lua_enemy:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_ghost_walk_lua_enemy:IsStunDebuff()
    return true
end

function modifier_invoker_ghost_walk_lua_enemy:RemoveOnDeath()
    return true
end

function modifier_invoker_ghost_walk_lua_enemy:DestroyOnExpire()
    return true
end

function modifier_invoker_ghost_walk_lua_enemy:OnCreated()
    self.enemy_slow = 0
    if not IsServer() then
        return
    end
    local mod = self:GetAuraOwner():FindModifierByName("modifier_invoker_ghost_walk_lua")
    if mod then
        self.enemy_slow = mod.enemy_slow
    end
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
    self:ForceRefresh()
end

function modifier_invoker_ghost_walk_lua_enemy:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_invoker_ghost_walk_lua_enemy:GetModifierMoveSpeedBonus_Percentage()
    return not self:GetParent():IsDebuffImmune() and self.enemy_slow or 0
end

function modifier_invoker_ghost_walk_lua_enemy:GetEffectName()
	return "particles/units/heroes/hero_invoker/invoker_ghost_walk_debuff.vpcf"
end

function modifier_invoker_ghost_walk_lua_enemy:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_invoker_ghost_walk_lua_enemy:AddCustomTransmitterData()
    return {
        enemy_slow = self.enemy_slow,
    }
end

function modifier_invoker_ghost_walk_lua_enemy:HandleCustomTransmitterData( data )
    self.enemy_slow = data.enemy_slow
end
