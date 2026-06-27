LinkLuaModifier("modifier_techies_reactive_tazer_lua", "heroes/techies/techies_reactive_tazer_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_techies_reactive_tazer_lua_instic", "heroes/techies/techies_reactive_tazer_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_techies_reactive_tazer_lua_debuff", "heroes/techies/techies_reactive_tazer_lua", LUA_MODIFIER_MOTION_NONE)

techies_reactive_tazer_lua = class({})

function techies_reactive_tazer_lua:OnUpgrade()
    if self:bIsUpgraded() then
        self:RefreshIntrinsicModifier()
    end
end

function techies_reactive_tazer_lua:GetBehavior()
    if self:GetCaster():HasShard() then
        return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
    end
    return self.BaseClass.GetBehavior(self)
end

function techies_reactive_tazer_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "techies_reactive_tazer_30lvl"
    end
    return "techies_reactive_tazer"
end

function techies_reactive_tazer_lua:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_tazer_explode.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_tazer_link.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_tazer_target.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_tazer.vpcf", context)
    PrecacheResource("particle", "particles/status_fx/status_effect_techies_tazer.vpcf", context)
    PrecacheResource("particle", "particles/techies_tazer_ground_explosion.vpcf", context)
end

function techies_reactive_tazer_lua:OnSpellStart()
    if not IsServer() then return end
    local duration = self:GetSpecialValueFor("duration")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_techies_reactive_tazer_lua", {duration = duration})
end

function techies_reactive_tazer_lua:GetIntrinsicModifierName()
    if self:bIsUpgraded() then
        return "modifier_techies_reactive_tazer_lua_instic"
    end
end

modifier_techies_reactive_tazer_lua_instic = class({})
--Classifications template
function modifier_techies_reactive_tazer_lua_instic:IsHidden()
    return true
end

function modifier_techies_reactive_tazer_lua_instic:IsDebuff()
    return false
end

function modifier_techies_reactive_tazer_lua_instic:IsPurgable()
    return false
end

function modifier_techies_reactive_tazer_lua_instic:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_techies_reactive_tazer_lua_instic:IsStunDebuff()
    return false
end

function modifier_techies_reactive_tazer_lua_instic:RemoveOnDeath()
    return true
end

function modifier_techies_reactive_tazer_lua_instic:DestroyOnExpire()
    return true
end

function modifier_techies_reactive_tazer_lua_instic:OnCreated()
    if not IsServer() then
        return
    end
    self.stun_radius = self:GetAbility():GetSpecialValueFor("stun_radius")
    self.disarm_duration = self:GetAbility():GetSpecialValueFor("disarm_duration")
    self:StartIntervalThink(1)
end

function modifier_techies_reactive_tazer_lua_instic:OnRefresh()
    self.stun_radius = self:GetAbility():GetSpecialValueFor("stun_radius")
    self.disarm_duration = self:GetAbility():GetSpecialValueFor("disarm_duration")
end

function modifier_techies_reactive_tazer_lua_instic:OnIntervalThink()
    self.disarm_duration = self:GetAbility():GetSpecialValueFor("disarm_duration")
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self.stun_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        ApplyDamage({
			victim = unit,
			attacker = self:GetCaster(),
			damage = self:GetAbility():GetSpecialValueFor("shard_damage"),
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NONE,
			ability = self:GetAbility()
		})
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_techies_reactive_tazer_lua_debuff", {duration = self.disarm_duration * (1-unit:GetStatusResistance())})
    end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_tazer_explode.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(self.stun_radius,0,0))
    ParticleManager:ReleaseParticleIndex(particle)
    self:GetParent():EmitSound("Hero_Techies.ReactiveTazer.Detonate")
end

modifier_techies_reactive_tazer_lua = class({})

function modifier_techies_reactive_tazer_lua:OnCreated()
    self.bonus_ms = self:GetAbility():GetSpecialValueFor("bonus_ms")
    self.disarm_duration = self:GetAbility():GetSpecialValueFor("disarm_duration")
    self.stun_radius = self:GetAbility():GetSpecialValueFor("stun_radius")
    if not IsServer() then return end
    self:GetParent():EmitSound("DOTA_Item.Mjollnir.Loop")
    local techies_reactive_tazer_stop_lua = self:GetCaster():FindAbilityByName("techies_reactive_tazer_stop_lua")
    if techies_reactive_tazer_stop_lua then
        techies_reactive_tazer_stop_lua:SetLevel(self:GetAbility():GetLevel())
        techies_reactive_tazer_stop_lua:UseResources(false, false, false, true)
        self:GetCaster():SwapAbilities("techies_reactive_tazer_lua", "techies_reactive_tazer_stop_lua", false, true)
    end
end

function modifier_techies_reactive_tazer_lua:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_techies_reactive_tazer_lua:GetModifierMoveSpeedBonus_Percentage()
    return self.bonus_ms
end

function modifier_techies_reactive_tazer_lua:CustomOnAttackLanded(params)
    if not IsServer() then return end
    if params.target == nil then return end
    if params.target ~= self:GetParent() then return end
    if params.attacker == self:GetParent() then return end
    params.attacker:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_techies_reactive_tazer_lua_debuff", {duration = self.disarm_duration * (1-params.attacker:GetStatusResistance())})
end

function modifier_techies_reactive_tazer_lua:OnDestroy()
    if not IsServer() then return end
    self:GetParent():EmitSound("Hero_Techies.ReactiveTazer.Detonate")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_tazer_explode.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(self.stun_radius,0,0))
    ParticleManager:ReleaseParticleIndex(particle)
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.stun_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, 0, false)
    for _, unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_techies_reactive_tazer_lua_debuff", {duration = self.disarm_duration * (1-unit:GetStatusResistance())})
    end
    local techies_reactive_tazer_stop_lua = self:GetCaster():FindAbilityByName("techies_reactive_tazer_stop_lua")
    if techies_reactive_tazer_stop_lua then
        self:GetCaster():SwapAbilities("techies_reactive_tazer_stop_lua", "techies_reactive_tazer_lua", false, true)
    end
    self:GetParent():StopSound("DOTA_Item.Mjollnir.Loop")
end

function modifier_techies_reactive_tazer_lua:GetEffectName()
    return "particles/units/heroes/hero_techies/techies_tazer.vpcf"
end

function modifier_techies_reactive_tazer_lua:GetStatusEffectName()
    return "particles/status_fx/status_effect_techies_tazer.vpcf"
end

modifier_techies_reactive_tazer_lua_debuff = class({})
function modifier_techies_reactive_tazer_lua_debuff:OnCreated()
    if not IsServer() then return end
	if self:GetCaster():HasShard() then
		ApplyDamage({
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self:GetAbility():GetSpecialValueFor("shard_damage"),
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NONE,
			ability = self:GetAbility()
		})
	end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_tazer_link.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt( particle, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
    ParticleManager:SetParticleControlEnt( particle, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
    ParticleManager:ReleaseParticleIndex(particle)
    self.effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_techies/techies_tazer_target.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControlEnt( self.effect_cast, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControlEnt( self.effect_cast, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    self:AddParticle( self.effect_cast, false, false, -1, false, false )
    if self:GetParent():IsDebuffImmune() then return end
    self:GetParent():Purge(true, false, false, false, false)
end
function modifier_techies_reactive_tazer_lua_debuff:OnRefresh()
    if not IsServer() then return end
	if self:GetCaster():HasShard() then
		ApplyDamage({
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self:GetAbility():GetSpecialValueFor("shard_damage"),
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NONE,
			ability = self:GetAbility()
		})
	end
    if self:GetParent():IsDebuffImmune() then return end
    self:GetParent():Purge(true, false, false, false, false)
end

function modifier_techies_reactive_tazer_lua_debuff:CheckState()
    return
    {
        [MODIFIER_STATE_DISARMED] = true,
    }
end

techies_reactive_tazer_stop_lua = class({})
function techies_reactive_tazer_stop_lua:OnSpellStart()
    if not IsServer() then return end
    local modifier_techies_reactive_tazer_lua = self:GetCaster():FindModifierByName("modifier_techies_reactive_tazer_lua")
    if modifier_techies_reactive_tazer_lua then
        modifier_techies_reactive_tazer_lua:Destroy()
    end
end
