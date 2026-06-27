hobgen_friendly_fire = class({})

LinkLuaModifier("modifier_hobgen_friendly_fire_thinker", "heroes/hobgen/hobgen_friendly_fire", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hobgen_friendly_fire_slow", "heroes/hobgen/hobgen_friendly_fire", LUA_MODIFIER_MOTION_NONE)

function hobgen_friendly_fire:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_molten_armor.vpcf', context )
    PrecacheResource( "particle", 'particles/hobgen/airstrike/airstrike.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_airstrike_debuff.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_kaboom.vpcf', context )
end

function hobgen_friendly_fire:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function hobgen_friendly_fire:OnSpellStart()
    local main_pos = self:GetCursorPosition()
    local info = {
		-- Target = target,
        iMoveSpeed = 600,
		Source = self:GetCaster(),
		Ability = self,	
		
		EffectName = "particles/hobgen/airstrike/airstrike.vpcf",
		iMoveSpeed = 700,
		bDodgeable = false,
	
		vSourceLoc = self:GetCaster():GetOrigin(),

		bDrawsOnMinimap = false,
		bVisibleToEnemies = true,
		bProvidesVision = true,
		iVisionRadius = projectile_vision,
		iVisionTeamNumber = self:GetCaster():GetTeamNumber()
	}
    Timers:CreateTimer(0.15,function()
            local target = CreateModifierThinker(self:GetCaster(), self, "modifier_hobgen_friendly_fire_thinker", {duration = self:GetSpecialValueFor("duration")}, main_pos, self:GetCaster():GetTeamNumber(), false)
            info.Target = target
            -- local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_airstrike.vpcf", PATTACH_CUSTOMORIGIN, nil)
            -- ParticleManager:SetParticleControl(0, PATTACH_POINT, self:GetCaster():GetOrigin())
            -- ParticleManager:SetParticleControl(1, PATTACH_POINT, target:GetOrigin())
            ProjectileManager:CreateTrackingProjectile(info)
        end)
        local range = self:GetCastRange(self:GetCaster():GetAbsOrigin(), nil)
    for i = 1, 2 do
        Timers:CreateTimer(0.15 * (i+1),function()
            local target = CreateModifierThinker(self:GetCaster(), self, "modifier_hobgen_friendly_fire_thinker", {duration = self:GetSpecialValueFor("duration")}, self:GetCaster():GetAbsOrigin() + RandomVector(RandomInt(300, range)), self:GetCaster():GetTeamNumber(), false)
            info.Target = target
            -- local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_airstrike.vpcf", PATTACH_CUSTOMORIGIN, nil)
            -- ParticleManager:SetParticleControl(0, PATTACH_POINT, self:GetCaster():GetOrigin())
            -- ParticleManager:SetParticleControl(1, PATTACH_POINT, target:GetOrigin())
            ProjectileManager:CreateTrackingProjectile(info)
        end)
    end
    EmitSoundOn("Underlord_Hobgen.Explosivo.Cast", self:GetCaster())
end

function hobgen_friendly_fire:OnProjectileHit(hTarget, vLocation)
    if hTarget ~= nil then
        local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_kaboom.vpcf", PATTACH_POINT_FOLLOW, hTarget)
        ParticleManager:ReleaseParticleIndex(pcf)
        EmitSoundOnLocationWithCaster(hTarget:GetAbsOrigin(), "Underlord_Hobgen.Explosivo.Cast", self:GetCaster())
        local damage = self:GetSpecialValueFor("damage")
        local normal_duration = self:GetSpecialValueFor("duration")
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"),  DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _,unit in pairs(units) do
            if unit:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
                ApplyDamage({
                    victim = unit,
                    attacker = self:GetCaster(),
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = 0,
                    ability = self
                })
                local duration = normal_duration * (1 - unit:GetStatusResistance())
                unit:AddNewModifier(self:GetCaster(), self, "modifier_hobgen_friendly_fire_slow", {duration = duration})
            elseif unit ~= self:GetCaster() then
                ApplyDamage({
                    victim = unit,
                    attacker = self:GetCaster(),
                    damage = damage / 2,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = 0,
                    ability = self
                })
                local duration = normal_duration * (1 - unit:GetStatusResistance())
                unit:AddNewModifier(self:GetCaster(), self, "modifier_hobgen_friendly_fire_slow", {duration = duration})
            end
        end
        UTIL_Remove(hTarget)
    end
end
modifier_hobgen_friendly_fire_thinker = class({})
modifier_hobgen_friendly_fire_slow = class({})
--Classifications template
function modifier_hobgen_friendly_fire_slow:IsHidden()
    return false
end

function modifier_hobgen_friendly_fire_slow:IsDebuff()
    return true
end

function modifier_hobgen_friendly_fire_slow:IsPurgable()
    return true
end

function modifier_hobgen_friendly_fire_slow:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_friendly_fire_slow:IsStunDebuff()
    return false
end

function modifier_hobgen_friendly_fire_slow:RemoveOnDeath()
    return true
end

function modifier_hobgen_friendly_fire_slow:DestroyOnExpire()
    return true
end

function modifier_hobgen_friendly_fire_slow:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
    if not IsServer() then
        return
    end
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        -- mod:IncrementStackCount()
        mod.burned_targets[self:GetParent()] = true
    end
    self:StartIntervalThink(1)
end

function modifier_hobgen_friendly_fire_slow:OnDestroy()
    if not IsServer() then
        return
    end
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        -- mod:DecrementStackCount()
        mod.burned_targets[self:GetParent()] = nil
    end
end

function modifier_hobgen_friendly_fire_slow:OnIntervalThink()
    if self:GetCaster():GetTeamNumber() == self:GetParent():GetTeamNumber() then
        ApplyDamage({
            victim = self:GetParent(),
            attacker = self:GetCaster(),
            damage = self:GetParent():GetHealth() * 0.01 /2,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage_flags = 0,
            ability = self:GetAbility()
        })
    else
        ApplyDamage({
            victim = self:GetParent(),
            attacker = self:GetCaster(),
            damage = self:GetParent():GetHealth() * 0.01,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage_flags = 0,
            ability = self:GetAbility()
        })
    end
end

function modifier_hobgen_friendly_fire_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_hobgen_friendly_fire_slow:GetModifierMoveSpeedBonus_Percentage()
    return -self.slow
end

function modifier_hobgen_friendly_fire_slow:GetEffectName()
    return "particles/underlords/hobgen/hobgen_airstrike_debuff.vpcf"
end

function modifier_hobgen_friendly_fire_slow:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end