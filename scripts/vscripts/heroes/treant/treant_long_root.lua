LinkLuaModifier("modifier_treant_long_root_custom", "heroes/treant/treant_long_root", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_long_root_custom_invul_unit", "heroes/treant/treant_long_root", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_long_root_custom_sound_thinker", "heroes/treant/treant_long_root", LUA_MODIFIER_MOTION_NONE)

treant_long_root = class({})

function treant_long_root:Precache(context)
	PrecacheModel("particles/treant_protector_boss/ground_roots/models/vine.vmdl", context)
end

function treant_long_root:GetAssociatedSecondaryAbilities()
    return "treant_overgrowth"
end

function treant_long_root:Spawn()
    if not IsServer() then return end
    if not self:GetAltCastState() then
        self:ToggleAltCast()
    end
    self.original_ulti = self:GetCaster():FindAbilityByName("treant_overgrowth")
end

function treant_long_root:GetAOERadius()
    if not self.original_ulti then return end
    if not self:GetAltCastState() then
        return self.original_ulti:GetSpecialValueFor("radius")
    else
        return
    end

end

function treant_long_root:OnUpgrade()
    if self.original_ulti then
        self.original_ulti:SetLevel(self:GetLevel())
    end
end

function treant_long_root:GetBehavior()
    if not self:GetAltCastState() then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET + 1099511627776 + DOTA_ABILITY_BEHAVIOR_AOE
    else
        return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + 1099511627776
    end
end

function treant_long_root:GetCastAnimation()
    if not self:GetAltCastState() then 
        return ACT_DOTA_CAST_ABILITY_5 
    else 
        return ACT_DOTA_CAST_ABILITY_2
    end
end

function treant_long_root:OnSpellStart()
    if not IsServer() then return end
    if not self:GetAltCastState() then
        if self.original_ulti then    
            self.original_ulti:OnSpellStart()
            self:StartCooldown(self.original_ulti:GetEffectiveCooldown(self.original_ulti:GetLevel()))
        else
            self:StartCooldown(self:GetEffectiveCooldown(self:GetLevel()))
        end
        return
    end
    local target = self:GetCursorTarget()
    local direction = (target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin())
    local length = direction:Length2D()
    local speed = math.max(500, length / 2)

    self:GetCaster():EmitSound("long_root_cast")

    local modifier_treant_long_root_custom_sound_thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_treant_long_root_custom_sound_thinker", {duration = length / speed}, target:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)

    local projectile = 
    {
        EffectName = "particles/treant_root_projectile.vpcf",
        Ability = self,
        Target = target,
        Source = self:GetCaster(),
        iMoveSpeed = speed,
        vSourceLoc = self:GetCaster():GetOrigin(),
        bDodgeable = false,
        bProvidesVision = true,
        iVisionRadius = 150,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_NONE,
        iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
        ExtraData = {sound_thinker = modifier_treant_long_root_custom_sound_thinker:entindex()}
    }

    ProjectileManager:CreateTrackingProjectile( projectile )
end

function treant_long_root:OnProjectileHit(target, vLocation)
    if target then
        if target:TriggerSpellAbsorb(self) then
            return
        end
        target:AddNewModifier(self:GetCaster(), self, "modifier_treant_long_root_custom", {duration = self:GetSpecialValueFor("duration") * (1 - target:GetStatusResistance()) })
    end
end

function treant_long_root:OnProjectileThink_ExtraData(location, data)
    if not IsServer() then return end
    if data.sound_thinker then
        local thinker = EntIndexToHScript(data.sound_thinker)
        if thinker then
            thinker:SetAbsOrigin(location)
        end
    end
end

function treant_long_root:AddNewSilence(target)
    if not IsServer() then return end
    target:AddNewModifier(self:GetCaster(), self, "modifier_treant_long_root_custom", {duration = self:GetSpecialValueFor("duration") * (1 - target:GetStatusResistance()) })
end

modifier_treant_long_root_custom = class({})

function modifier_treant_long_root_custom:OnCreated()
    self.percent_damage = self:GetAbility():GetSpecialValueFor("percent_damage")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    if not IsServer() then return end

    local particle = ParticleManager:CreateParticle( "particles/treant_protector_boss/ground_roots/ground_roots.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)

    local root_unit = CreateUnitByName("npc_dota_creep_badguys_melee", self:GetParent():GetAbsOrigin(), false, nil, nil, self:GetCaster():GetTeamNumber())
    root_unit:SetModelScale(1.2)
    root_unit:SetOriginalModel("particles/treant_protector_boss/ground_roots/models/vine.vmdl")
    root_unit:SetModel("particles/treant_protector_boss/ground_roots/models/vine.vmdl")
    root_unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_treant_long_root_custom_invul_unit", {})
    self.root_unit = root_unit
    self.damage_timer = 1

    self:GetParent():EmitSound("treant_root")

    self:StartIntervalThink(FrameTime())
end

-- speed 3500

function modifier_treant_long_root_custom:OnIntervalThink()
    if not IsServer() then return end
    if self.root_unit == nil or self.root_unit:IsNull() then
        self:Destroy()
        return
    end
    local attach = self.root_unit:ScriptLookupAttachment( "attach_hitloc" )
    local vLocation = self.root_unit:GetAttachmentOrigin( attach )
    self:GetParent():SetAbsOrigin(vLocation)
    self.damage_timer = self.damage_timer + FrameTime()
    if self.damage_timer >= 1 then
        local damage = (self:GetParent():GetMaxHealth() * self.percent_damage / 100) + self.damage
        damage = damage / self:GetDuration()
        ApplyDamage({victim = self:GetParent(), attacker = self:GetCaster(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
        self.damage_timer = 0
    end
end

function modifier_treant_long_root_custom:OnDestroy()
    if not IsServer() then return end
    if self.root_unit and not self.root_unit:IsNull() then
        UTIL_Remove(self.root_unit)
    end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_treant_long_root_custom:CheckState()
    return
    {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_treant_long_root_custom:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        --MODIFIER_PROPERTY_MODEL_SCALE,
    }
end

function modifier_treant_long_root_custom:GetModifierModelScale()
    return -20
end

function modifier_treant_long_root_custom:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

modifier_treant_long_root_custom_invul_unit = class({})
function modifier_treant_long_root_custom_invul_unit:IsHidden() return true end
function modifier_treant_long_root_custom_invul_unit:IsPurgable() return false end
function modifier_treant_long_root_custom_invul_unit:IsPurgeException() return false end
function modifier_treant_long_root_custom_invul_unit:CheckState()
    return
    {
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
    }
end

modifier_treant_long_root_custom_sound_thinker = class({})
function modifier_treant_long_root_custom_sound_thinker:IsHidden() return true end
function modifier_treant_long_root_custom_sound_thinker:IsPurgable() return false end
function modifier_treant_long_root_custom_sound_thinker:IsPurgeException() return false end
function modifier_treant_long_root_custom_sound_thinker:OnCreated()
    if not IsServer() then return end
    self:GetParent():EmitSound("long_root_move")
end