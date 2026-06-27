hobgen_burnout = class({})

LinkLuaModifier("modifier_hobgen_burnout_controll", "heroes/hobgen/hobgen_burnout", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hobgen_burnout_controll_fire", "heroes/hobgen/hobgen_burnout", LUA_MODIFIER_MOTION_NONE)

function hobgen_burnout:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_explosivo_projectile.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_explosivo_implosion.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_2spell.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_supercharge_buff.vpcf', context )
    PrecacheResource( "particle", 'particles/units/heroes/hero_huskar/huskar_burning_spear_debuff.vpcf', context )
end

function hobgen_burnout:OnSpellStart()
    if not self.castID then
        self.targets = {}
        self.castID = 0
    end
    self.castID = self.castID + 1
    self.targets[self.castID] = {}
    local info = {
		Target = self:GetCursorTarget(),
        iMoveSpeed = 1000,
		Source = self:GetCaster(),
		Ability = self,	
		
		EffectName = "particles/underlords/hobgen/hobgen_explosivo_projectile.vpcf",
		bDodgeable = false,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
		vSourceLoc = self:GetCaster():GetOrigin(),

		bDrawsOnMinimap = false,
		bVisibleToEnemies = true,
		bProvidesVision = true,
		iVisionRadius = projectile_vision,
		iVisionTeamNumber = self:GetCaster():GetTeamNumber()
	}
    ProjectileManager:CreateTrackingProjectile(info)
    EmitSoundOn("Underlord_Hobgen.AirStrike", self:GetCursorTarget())
end

function hobgen_burnout:OnProjectileHit(hTarget, vLocation)
    if hTarget ~= nil then
        EmitSoundOn("Underlord_Hobgen.AirStrike.Damage", self:GetCursorTarget())
        hTarget:AddNewModifier(self:GetCaster(), self, "modifier_hobgen_burnout_controll", {duration = self:GetSpecialValueFor("duration")})
        hTarget:AddNewModifier(self:GetCaster(), self, "modifier_hobgen_burnout_controll_fire", {duration = self:GetSpecialValueFor("duration")})
        EmitSoundOn("Underlord_Hobgen.Explosivo.Target", hTarget)
    end
end

modifier_hobgen_burnout_controll_fire = class({})
--Classifications template
function modifier_hobgen_burnout_controll_fire:IsHidden()
    return false
end

function modifier_hobgen_burnout_controll_fire:IsDebuff()
    return true
end

function modifier_hobgen_burnout_controll_fire:IsPurgable()
    return true
end

function modifier_hobgen_burnout_controll_fire:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_burnout_controll_fire:IsStunDebuff()
    return false
end

function modifier_hobgen_burnout_controll_fire:RemoveOnDeath()
    return true
end

function modifier_hobgen_burnout_controll_fire:DestroyOnExpire()
    return true
end

function modifier_hobgen_burnout_controll_fire:OnCreated()
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    if not IsServer() then
        return
    end
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        -- mod:IncrementStackCount()
        mod.burned_targets[self:GetParent()] = true
    end
    local castID = self:GetAbility().castID
    self:GetAbility().targets[castID][self:GetParent()] = true
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    local interval = self:GetAbility():GetSpecialValueFor("interval")
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hobgen_burnout_controll", {duration = self:GetDuration()})
    local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_explosivo_implosion.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
    local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_2spell.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(pcf, 1, Vector(self.radius, 0, 0))
    self:AddParticle(pcf, false, false, -1, false, false)
    local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_supercharge_buff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
    self:StartIntervalThink(interval)
end

function modifier_hobgen_burnout_controll_fire:OnDestroy()
    if not IsServer() then
        return
    end
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        -- mod:DecrementStackCount()
        mod.burned_targets[self:GetParent()] = nil
    end
    local mod = self:GetParent():FindModifierByName("modifier_hobgen_burnout_controll")
    if mod then
        mod:Destroy()
    end
end

function modifier_hobgen_burnout_controll_fire:OnIntervalThink()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

function modifier_hobgen_burnout_controll_fire:GetEffectName()
    return "particles/units/heroes/hero_huskar/huskar_burning_spear_debuff.vpcf"
end

function modifier_hobgen_burnout_controll_fire:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end

modifier_hobgen_burnout_controll = class({})
--Classifications template
function modifier_hobgen_burnout_controll:IsHidden()
    return not IsInToolsMode()
end

function modifier_hobgen_burnout_controll:IsDebuff()
    return true
end

function modifier_hobgen_burnout_controll:IsPurgable()
    return true
end

function modifier_hobgen_burnout_controll:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_burnout_controll:IsStunDebuff()
    return false
end

function modifier_hobgen_burnout_controll:RemoveOnDeath()
    return true
end

function modifier_hobgen_burnout_controll:DestroyOnExpire()
    return true
end

function modifier_hobgen_burnout_controll:OnStackCountChanged(iStackCount)
    if not IsServer() then
        return
    end
    self:SetDuration(self:GetRemainingTime() + 0.1, true)
    if self:GetStackCount() >= self.time_to_burn then
        if not self:GetAbility().targets[self:GetAbility().castID][self:GetParent()] then
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hobgen_burnout_controll_fire", {duration = self.duration})
        end
    end
    if self:GetStackCount() >= self.time_to_burn + 2 then
        self:SetStackCount(0)
    end
end

function modifier_hobgen_burnout_controll:OnCreated()
    if not IsServer() then
        return
    end
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
    self.time_to_burn = self:GetAbility():GetSpecialValueFor("time_to_burn") * 10
    self:StartIntervalThink(0.1)
end

function modifier_hobgen_burnout_controll:OnIntervalThink()
    local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius,  DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        if unit ~= self:GetParent() then
            local mod = unit:FindModifierByName("modifier_hobgen_burnout_controll")
            if mod then
                mod:IncrementStackCount()
            else
                unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hobgen_burnout_controll", {duration = 0.2})
            end
        end
    end
end