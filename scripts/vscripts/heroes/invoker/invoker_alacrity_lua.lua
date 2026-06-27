modifier_invoker_alacrity_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_alacrity_lua_cast_cd", "heroes/invoker/invoker_alacrity_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_alacrity_lua", "scripts/vscripts/heroes/invoker/invoker_alacrity_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_alacrity_lua()
    local kv = OrbController:GetAbilityKV("invoker_alacrity_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_alacrity_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 1
    end
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_5"):GetLevel() > 0 then
        kv.bonus_attack_speed = kv.bonus_attack_speed + 30
        kv.bonus_damage = kv.bonus_damage + 30
    end
    self:GetCursorTarget():AddNewModifier( self:GetCaster(), self, "modifier_invoker_alacrity_lua", kv )
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_alacrity_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_alacrity_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_alacrity_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_alacrity_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 1
    end
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_5"):GetLevel() > 0 then
        kv.bonus_attack_speed = kv.bonus_attack_speed + 30
        kv.bonus_damage = kv.bonus_damage + 30
    end
    if self:GetCursorTarget() == nil or self:GetCursorTarget():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
        self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_invoker_alacrity_lua", kv )
    else
        self:GetCursorTarget():AddNewModifier( self:GetCaster(), self, "modifier_invoker_alacrity_lua", kv )
	end
end

modifier_invoker_alacrity_lua = class({})
--Classifications template
function modifier_invoker_alacrity_lua:GetTexture()
    return "invoker_alacrity"
end

function modifier_invoker_alacrity_lua:IsHidden()
    return false
end

function modifier_invoker_alacrity_lua:IsDebuff()
    return false
end

function modifier_invoker_alacrity_lua:IsPurgable()
    return true
end

function modifier_invoker_alacrity_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_alacrity_lua:IsStunDebuff()
    return false
end

function modifier_invoker_alacrity_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_alacrity_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_alacrity_lua:OnCreated(kv)
    self:SetHasCustomTransmitterData( true )

    self.bonus_attack_range = self:GetCaster():FindAbilityByName("invoker_wex_lua"):GetLevel() * 10 + 50
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.bonus_damage = kv.bonus_damage
    self.bonus_attack_speed = kv.bonus_attack_speed
    self.bonus_attack_range = kv.bonus_attack_range

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_alacrity.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
	self:AddParticle(effect_cast,false,false,-1,false,false)
	EmitSoundOn( "Hero_Invoker.Alacrity", self:GetParent() )
    self:SendBuffRefreshToClients()
end

function modifier_invoker_alacrity_lua:OnRefresh(kv)
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.bonus_damage = kv.bonus_damage
    self.bonus_attack_speed = kv.bonus_attack_speed
    self.bonus_attack_range = kv.bonus_attack_range

	EmitSoundOn( "Hero_Invoker.Alacrity", self:GetParent() )
    self:SendBuffRefreshToClients()
end

function modifier_invoker_alacrity_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS
    }
end

function modifier_invoker_alacrity_lua:GetModifierAttackRangeBonus()
    return self.bonus_attack_range
end

function modifier_invoker_alacrity_lua:GetModifierPreAttack_BonusDamage()
    return self.bonus_damage
end

function modifier_invoker_alacrity_lua:GetModifierAttackSpeedBonus_Constant()
    return self.bonus_attack_speed
end

function modifier_invoker_alacrity_lua:GetEffectName()
	return "particles/units/heroes/hero_invoker/invoker_alacrity_buff.vpcf"
end

function modifier_invoker_alacrity_lua:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

function modifier_invoker_alacrity_lua:AddCustomTransmitterData()
    return {
        bonus_damage = self.bonus_damage,
        bonus_attack_speed = self.bonus_attack_speed,
        bonus_attack_range = self.bonus_attack_range,
    }
end

function modifier_invoker_alacrity_lua:HandleCustomTransmitterData( data )
    self.bonus_damage = data.bonus_damage
    self.bonus_attack_speed = data.bonus_attack_speed
    self.bonus_attack_range = data.bonus_attack_range
end
