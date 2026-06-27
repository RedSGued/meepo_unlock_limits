
LinkLuaModifier("modifier_aghanim_bath_bubble_debuff", "heroes/aghanim/aghanim_bath_bubble", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_bath_bubble_buff", "heroes/aghanim/aghanim_bath_bubble", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_bath_bubble_lop", "heroes/aghanim/aghanim_bath_bubble", LUA_MODIFIER_MOTION_NONE )

aghanim_bath_bubble = class({})

function aghanim_bath_bubble:Precache(context)
    PrecacheResource("particle", "particles/aghanim_bubble.vpcf", context)
    PrecacheResource("particle", "particles/econ/taunts/snapfire/snapfire_taunt_bubble.vpcf", context)
    PrecacheResource("particle", "particles/econ/taunts/snapfire/snapfire_taunt_bubble_pop.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_bath_bubble:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    local distance = self:GetSpecialValueFor("distance") + self:GetCaster():GetCastRangeBonus()
    local spawnPos = self:GetCaster():GetOrigin()

    local direction = point-self:GetCaster():GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()

    local info = 
    {
        Source = self:GetCaster(),
        Ability = self,
        vSpawnOrigin = self:GetCaster():GetAttachmentOrigin(self:GetCaster():ScriptLookupAttachment("attach_staff_fx")),
        bDeleteOnHit = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_BOTH,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO,
        EffectName = "particles/aghanim_bubble.vpcf",
        fDistance = distance,
        fStartRadius = 100,
        fEndRadius = 100,
        vVelocity = direction * 1200,
        iSourceAttachment   = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        bProvidesVision = false,
        ExtraData = {heal = self:GetSpecialValueFor("heal"), damage = self:GetSpecialValueFor("damage")}
    }

    self:GetCaster():EmitSound("Birzha.WaterBubble")

    ProjectileManager:CreateLinearProjectile(info)
end

function aghanim_bath_bubble:OnProjectileHit_ExtraData(target, vLocation, table)

    if target == nil then
        local particle = ParticleManager:CreateParticle("particles/econ/taunts/snapfire/snapfire_taunt_bubble_pop.vpcf", PATTACH_WORLDORIGIN, nil)
        local p = GetGroundPosition(vLocation, nil)
        ParticleManager:SetParticleControl(particle, 0, p)
    end

    if target ~= nil and target ~= self:GetCaster() then
        if target:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
            target:AddNewModifier(self:GetCaster(), self, "modifier_aghanim_bath_bubble_debuff", {duration = self:GetSpecialValueFor("stun_duration") * (1-target:GetStatusResistance())})
            self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_bath_bubble_lop", {duration = self:GetSpecialValueFor("stun_duration") * (1-target:GetStatusResistance()), target = target:entindex()})
        else
            target:AddNewModifier(self:GetCaster(), self, "modifier_aghanim_bath_bubble_buff", {duration = self:GetSpecialValueFor("buff_duration")})
            self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_bath_bubble_lop", {duration = self:GetSpecialValueFor("buff_duration"), target = target:entindex()})
        end
        return true
    end
end

modifier_aghanim_bath_bubble_debuff = class({})

function modifier_aghanim_bath_bubble_debuff:GetTexture() return "aghanim_bubble" end

function modifier_aghanim_bath_bubble_debuff:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/econ/taunts/snapfire/snapfire_taunt_bubble.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt( particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetOrigin(), true )
    self:AddParticle(particle, false, false, -1, false, false)
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ice_slide", {})
    self.lop_damage = self:GetAbility():GetSpecialValueFor("lop_damage")
    self.dmg = self:GetAbility():GetSpecialValueFor("damage") + (self:GetCaster():GetMaxMana() / 100 * self:GetAbility():GetSpecialValueFor("damage_from_mana"))
    self.damage = 0
end

function modifier_aghanim_bath_bubble_debuff:OnDestroy()
    if not IsServer() then return end
    ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = self.dmg, damage_type = DAMAGE_TYPE_PURE})
    self:GetParent():RemoveModifierByName("modifier_ice_slide")
    self:GetCaster():RemoveModifierByName("modifier_aghanim_bath_bubble_lop")
    self:GetParent():EmitSound("Birzha.VoidBubble")
end

function modifier_aghanim_bath_bubble_debuff:CheckState()
    return 
    {
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_FLYING] = true,
        [MODIFIER_STATE_SILENCED] = true,
    }
end

function modifier_aghanim_bath_bubble_debuff:DeclareFunctions()
    return 
    {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION
    }
end

function modifier_aghanim_bath_bubble_debuff:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_aghanim_bath_bubble_debuff:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.attacker == self:GetParent() then return end
    self.damage = self.damage + params.damage
    if self.damage >= self.lop_damage then
        self:Destroy()
    end
end

modifier_aghanim_bath_bubble_buff = class({})

function modifier_aghanim_bath_bubble_buff:GetTexture() return "aghanim_bubble" end

function modifier_aghanim_bath_bubble_buff:OnCreated()
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed")
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/econ/taunts/snapfire/snapfire_taunt_bubble.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt( particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetOrigin(), true )
    self:AddParticle(particle, false, false, -1, false, false)
    self.lop_damage = self:GetAbility():GetSpecialValueFor("lop_damage")
    self.damage = 0
    self.heal = self:GetAbility():GetSpecialValueFor("heal")
end

function modifier_aghanim_bath_bubble_buff:OnDestroy()
    if not IsServer() then return end
    self:GetParent():EmitSound("Birzha.VoidBubble")
    self:GetParent():Heal(self.heal, self:GetAbility())
    self:GetCaster():RemoveModifierByName("modifier_aghanim_bath_bubble_lop")
end

function modifier_aghanim_bath_bubble_buff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_aghanim_bath_bubble_buff:GetModifierAttackSpeedBonus_Constant()
    return self.attack_speed
end

function modifier_aghanim_bath_bubble_buff:GetModifierMoveSpeedBonus_Percentage()
    return self.movespeed
end

function modifier_aghanim_bath_bubble_buff:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.attacker == self:GetParent() then return end
    self.damage = self.damage + params.damage
    if self.damage >= self.lop_damage then
        self:Destroy()
    end
end

aghanim_bath_bubble_lop = class({})

function aghanim_bath_bubble_lop:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():RemoveModifierByName("modifier_aghanim_bath_bubble_lop")
end

modifier_aghanim_bath_bubble_lop = class({})

function modifier_aghanim_bath_bubble_lop:IsHidden() return true end
function modifier_aghanim_bath_bubble_lop:IsPurgable() return false end
function modifier_aghanim_bath_bubble_lop:IsPurgeException() return false end

function modifier_aghanim_bath_bubble_lop:OnCreated(params)
    if not IsServer() then return end
    self.target = EntIndexToHScript(params.target)
    local aghanim_bath_bubble_lop = self:GetCaster():FindAbilityByName("aghanim_bath_bubble_lop")
    if aghanim_bath_bubble_lop then
        aghanim_bath_bubble_lop:SetLevel(1)
    end
    self:GetParent():SwapAbilities("aghanim_bath_bubble", "aghanim_bath_bubble_lop", false, true)
end

function modifier_aghanim_bath_bubble_lop:OnDestroy()
    if not IsServer() then return end

    if not self:GetParent():HasModifier("modifier_aghanim_change_style_main_bath") then return end

    self:GetParent():SwapAbilities("aghanim_bath_bubble_lop", "aghanim_bath_bubble", false, true)

    local aghanim_bath_bubble = self:GetCaster():FindAbilityByName("aghanim_bath_bubble")
    if aghanim_bath_bubble then
        aghanim_bath_bubble:EndCooldown()
        aghanim_bath_bubble:UseResources(false, false, false, true)
    end

    if self.target then
        self.target:RemoveModifierByName("modifier_aghanim_bath_bubble_debuff")
        self.target:RemoveModifierByName("modifier_aghanim_bath_bubble_buff")
    end
end
