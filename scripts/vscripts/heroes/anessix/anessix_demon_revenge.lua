anessix_demon_revenge = class({})

LinkLuaModifier("modifier_anessix_demon_revenge_controll", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_demon_revenge_target", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)

function anessix_demon_revenge:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/anessix/anessix_summon_golem.vpcf', context )
    PrecacheResource( "particle", 'particles/items_fx/black_king_bar_avatar.vpcf', context )
    PrecacheResource( "particle", 'particles/anessix/anessix_demon_mark.vpcf', context )
    PrecacheResource( "particle", 'models/items/warlock/archivist_golem/archivist_golem.vmdl', context )
end

function anessix_demon_revenge:OnSpellStart()
    local target = self:GetCursorTarget()
    self.target = self:GetCursorTarget()
    local pos = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 250
    local health = self:GetCaster():GetMaxHealth() * self:GetSpecialValueFor("health") / 100
    local damage = self:GetCaster():GetMaxHealth() * self:GetSpecialValueFor("damage") / 100
    local regen = self:GetSpecialValueFor("regen")
    local armor = self:GetSpecialValueFor("armor")
    local mana = self:GetSpecialValueFor("mana")
    local move_speed = self:GetSpecialValueFor("move_speed")
    GridNav:DestroyTreesAroundPoint(pos, 150, true)
    local unit = CreateUnitByName("npc_dota_anessix_golem", pos, true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
    local pcf = ParticleManager:CreateParticle("particles/underlords/anessix/anessix_summon_golem.vpcf", PATTACH_POINT_FOLLOW, unit)
    ParticleManager:SetParticleControl(pcf, 0, unit:GetAbsOrigin())
    ParticleManager:SetParticleControl(pcf, 1, unit:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(pcf)
    unit:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = 1 * (1 - unit:GetStatusResistance())})
    if self:GetSpecialValueFor("bkb") == 1 then 
        local mod = unit:AddNewModifier(self:GetCaster(), self, "modifier_debuff_immune", {})
        local pcf = ParticleManager:CreateParticle("particles/items_fx/black_king_bar_avatar.vpcf", PATTACH_POINT_FOLLOW, unit)
        mod:AddParticle(pcf, false, false, -1, false, false)
    end
    Timers:CreateTimer(FrameTime()*3 + 1,function()
        local order = {
            UnitIndex = unit:entindex(),
            OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
            TargetIndex = target:entindex(),
        }
        ExecuteOrderFromTable( order )
        unit:AddNewModifier(self:GetCaster(), self, "modifier_anessix_demon_revenge_controll", {target = target:entindex()})
    end)
    unit:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)
    unit:SetBaseMaxHealth(health)
    unit:SetMaxHealth(health)
    unit:SetHealth(health)
    -- unit:SetBaseHealthRegen(regen)
    unit:SetPhysicalArmorBaseValue(armor)
    unit:SetBaseDamageMin(damage)
    unit:SetBaseDamageMax(damage)
    unit:SetMaxMana(mana)
    unit:SetBaseMoveSpeed(move_speed)
    unit:AddNewModifier(self:GetCaster(), self, "modifier_kill", {duration = self:GetSpecialValueFor("life_time")})
    unit:FindAbilityByName("anessix_demon_main_spell"):SetLevel(self:GetLevel())
    unit:FindAbilityByName("anessix_demon_spell1"):SetLevel(self:GetLevel())
    unit:FindAbilityByName("anessix_demon_spell2"):SetLevel(self:GetLevel())
    unit:FindAbilityByName("anessix_demon_spell3"):SetLevel(self:GetLevel())
    local abi = unit:AddAbility("anessix_phantom_pain")
    abi:SetLevel(self:GetCaster():FindAbilityByName("anessix_phantom_pain"):GetLevel())
    EmitSoundOn("Underlord_Anessix.Golem.Spawn", unit)
end

modifier_anessix_demon_revenge_controll = class({})
--Classifications template
function modifier_anessix_demon_revenge_controll:IsHidden()
    return true
end

function modifier_anessix_demon_revenge_controll:IsDebuff()
    return false
end

function modifier_anessix_demon_revenge_controll:IsPurgable()
    return false
end

function modifier_anessix_demon_revenge_controll:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_demon_revenge_controll:IsStunDebuff()
    return false
end

function modifier_anessix_demon_revenge_controll:RemoveOnDeath()
    return true
end

function modifier_anessix_demon_revenge_controll:DestroyOnExpire()
    return false
end

function modifier_anessix_demon_revenge_controll:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_anessix_demon_revenge_controll:OnCreated(data)
    if not IsServer() then
        return
    end
    self.state = true
    self.target = EntIndexToHScript(data.target)
    self.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_anessix_demon_revenge_target", {})

    local pcf = ParticleManager:CreateParticle("particles/anessix/anessix_demon_mark.vpcf", PATTACH_OVERHEAD_FOLLOW, self.target)
    self:AddParticle(pcf, false, false, -1, false, false)
    self:StartIntervalThink(0.1)
end

function modifier_anessix_demon_revenge_controll:OnDestroy()
    if not IsServer() then
        return
    end
    local mod = self.target:FindModifierByName("modifier_anessix_demon_revenge_target")
    if mod then
        mod:Destroy()
    end
end

function modifier_anessix_demon_revenge_controll:OnIntervalThink()
	if not self.target:IsAlive() then
		self:GetParent():ForceKill( false )
		self:Destroy()
		return
	end
end

function modifier_anessix_demon_revenge_controll:CheckState()
    return {
        [MODIFIER_STATE_IGNORING_MOVE_AND_ATTACK_ORDERS] = self.state,
        [MODIFIER_STATE_IGNORING_STOP_ORDERS ] = self.state,
        [MODIFIER_STATE_IGNORING_MOVE_ORDERS ] = self.state,
    }
end

modifier_anessix_demon_revenge_target = class({})
--Classifications template
function modifier_anessix_demon_revenge_target:GetTexture()
    return "anessix_passive_png"
end

function modifier_anessix_demon_revenge_target:IsHidden()
    return false
end

function modifier_anessix_demon_revenge_target:IsDebuff()
    return true
end

function modifier_anessix_demon_revenge_target:IsPurgable()
    return false
end

function modifier_anessix_demon_revenge_target:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_demon_revenge_target:IsStunDebuff()
    return false
end

function modifier_anessix_demon_revenge_target:RemoveOnDeath()
    return true
end

function modifier_anessix_demon_revenge_target:DestroyOnExpire()
    return true
end

function modifier_anessix_demon_revenge_target:OnDestroy()
    self:GetAbility().target = nil
end

function modifier_anessix_demon_revenge_target:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PROVIDES_FOW_POSITION
    }
end

function modifier_anessix_demon_revenge_target:GetModifierProvidesFOWVision()
    return 1
end