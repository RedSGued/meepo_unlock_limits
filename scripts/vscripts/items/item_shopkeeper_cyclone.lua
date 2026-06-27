LinkLuaModifier("modifier_item_shopkeeper_cyclone", "items/item_shopkeeper_cyclone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_cyclone_buff", "items/item_shopkeeper_cyclone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_cyclone_debuff", "items/item_shopkeeper_cyclone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_cyclone_cooldown", "items/item_shopkeeper_cyclone", LUA_MODIFIER_MOTION_NONE)

item_shopkeeper_cyclone = class({})

function item_shopkeeper_cyclone:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function item_shopkeeper_cyclone:GetCastRange(vLocation, hTarget)
    if IsClient() then
        return self:GetSpecialValueFor("cast_range")
    end
end

function item_shopkeeper_cyclone:GetIntrinsicModifierName()
    return "modifier_item_shopkeeper_cyclone"
end

function item_shopkeeper_cyclone:OnSpellStart()
    if not IsServer() then return end
    local cast_range = self:GetSpecialValueFor("cast_range")
    local point = self:GetCursorPosition()
    local direction = point - self:GetCaster():GetAbsOrigin()
    direction.z = 0
    local length = direction:Length2D()
    direction = direction:Normalized()
    if length > cast_range then
        point = self:GetCaster():GetAbsOrigin() + direction * cast_range
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_shopkeeper_cyclone_buff", {point_x = point.x, point_y = point.y, point_z = point.z, duration = self:GetSpecialValueFor("cyclone_duration")})
end

modifier_item_shopkeeper_cyclone_buff = class({})
function modifier_item_shopkeeper_cyclone_buff:IsPurgable() return false end
function modifier_item_shopkeeper_cyclone_buff:IsPurgeException() return false end
function modifier_item_shopkeeper_cyclone_buff:OnCreated(kv)
    if not IsServer() then return end
    self.angle = self:GetParent():GetAngles()
    self.cyc_pos = self:GetParent():GetAbsOrigin()
    self.end_point = Vector(kv.point_x, kv.point_y, kv.point_z)
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.knockback_distance = self:GetAbility():GetSpecialValueFor("knockback_distance")
    self.targets = {}
    local direction = (self.end_point - self:GetParent():GetAbsOrigin())
    direction.z = 0
    local length = direction:Length2D()
    self.speed = length / kv.duration
    self.direction = direction:Normalized()
    self.pfx = ParticleManager:CreateParticle("amir4an/particles/shopkeeper/amir4anmods_shopkeeper_cyclone.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(self.pfx, 0, self:GetParent():GetAbsOrigin())
    self:AddParticle(self.pfx, false, false, -1, false, false)
    self:GetParent():EmitSound("ShopKeeper.Hero_sound_6")
    self:GetCaster():Purge(false, true, false, true, true)
    self:StartIntervalThink(0.01)
end

function modifier_item_shopkeeper_cyclone_buff:CheckState()
    return
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_FLYING] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
end

function modifier_item_shopkeeper_cyclone_buff:OnIntervalThink()
    self:HorizontalMotion(self:GetParent(), 0.01)
end

function modifier_item_shopkeeper_cyclone_buff:HorizontalMotion(unit, time)
    if not IsServer() then return end
    local angle = self:GetParent():GetAngles()
    local new_angle = RotateOrientation(angle, QAngle(0,20,0))
    local new_position = self:GetParent():GetAbsOrigin()
    if self:GetElapsedTime() <= 0.1 then
        new_position.z = new_position.z + 5
    elseif self:GetDuration() - self:GetElapsedTime() < 0.3 then
        --self.step = self.step or (new_position.z - self:GetParent():GetAbsOrigin().z) / ((self:GetDuration() - self:GetElapsedTime()) / 0.01)
        --new_position.z = new_position.z - self.step
    end
    self:GetParent():SetAngles(angle.x, angle.y+6, angle.z)
    new_position = new_position + self.direction * (self.speed * 0.01)
    self:GetParent():SetAbsOrigin(new_position)
    ParticleManager:SetParticleControl(self.pfx, 0, GetGroundPosition(new_position, nil))
    local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), new_position, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
    for _,unit in pairs(units) do
        if not unit:HasModifier("modifier_item_shopkeeper_cyclone_cooldown") then
            ApplyDamage({attacker = self:GetParent(), victim = unit, ability = self:GetAbility(), damage = self.damage, damage_type = DAMAGE_TYPE_MAGICAL})
            local direction = (unit:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Normalized()
            direction.z = 0
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_generic_knockback_lua", { duration = 0.5, height = 30, distance = self.knockback_distance, IsStun = true, direction_x = direction.x, direction_y = direction.y} )
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_shopkeeper_cyclone_cooldown", {duration = 0.5})
        end
    end
end

function modifier_item_shopkeeper_cyclone_buff:OnDestroy()
    if not IsServer() then return end
    --self:GetParent():StopSound("ShopKeeper.Hero_sound_6")
    self:GetParent():FadeGesture(ACT_DOTA_FLAIL)
    self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin())
    ResolveNPCPositions(self:GetParent():GetAbsOrigin(), 128)
    self:GetParent():SetAngles(self.angle[1], self.angle[2], self.angle[3])
end

function modifier_item_shopkeeper_cyclone_buff:GetStatusEffectName()
    return "amir4an/particles/shopkeeper/amir4anmods_shopkeeper_hex_status_effect.vpcf"
end

function modifier_item_shopkeeper_cyclone_buff:StatusEffectPriority()
    return 10
end

function modifier_item_shopkeeper_cyclone_buff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
    }
end

function modifier_item_shopkeeper_cyclone_buff:GetOverrideAnimation( params )
    return ACT_DOTA_CYCLONE -- ACT_DOTA_FLAIL
end

function modifier_item_shopkeeper_cyclone_buff:IsAura()
    return true
end

function modifier_item_shopkeeper_cyclone_buff:GetModifierAura()
    return "modifier_item_shopkeeper_cyclone_debuff"
end

function modifier_item_shopkeeper_cyclone_buff:GetAuraDuration()
    return 0
end

function modifier_item_shopkeeper_cyclone_buff:GetAuraRadius()
    return 900
end

function modifier_item_shopkeeper_cyclone_buff:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_shopkeeper_cyclone_buff:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_shopkeeper_cyclone_buff:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_item_shopkeeper_cyclone_debuff = class({})
function modifier_item_shopkeeper_cyclone_debuff:IsHidden() return true end
function modifier_item_shopkeeper_cyclone_debuff:IsPurgable() return false end
function modifier_item_shopkeeper_cyclone_debuff:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole_scepter_pull_debuff.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt( particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetOrigin(), true )
    ParticleManager:SetParticleControlEnt( particle, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetOrigin(), true )
    self:AddParticle( particle, false, false, -1, false, false )
    self:StartIntervalThink(FrameTime())
end
function modifier_item_shopkeeper_cyclone_debuff:OnIntervalThink()
    if not IsServer() then return end
    local aura_owner = self:GetCaster()
    local direction = (aura_owner:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Normalized()
    direction.z = 0
    local new_position = self:GetParent():GetAbsOrigin() + direction * 400 * FrameTime()
    self:GetParent():SetAbsOrigin(new_position)
end
function modifier_item_shopkeeper_cyclone_debuff:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

modifier_item_shopkeeper_cyclone = class({})
function modifier_item_shopkeeper_cyclone:IsHidden() return true end
function modifier_item_shopkeeper_cyclone:IsPurgable() return false end
function modifier_item_shopkeeper_cyclone:IsPurgeException() return false end
function modifier_item_shopkeeper_cyclone:RemoveOnDeath() return false end
function modifier_item_shopkeeper_cyclone:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
    }
end
function modifier_item_shopkeeper_cyclone:GetModifierMoveSpeedBonus_Constant()
    return self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
end
function modifier_item_shopkeeper_cyclone:GetModifierConstantManaRegen()
    return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end
function modifier_item_shopkeeper_cyclone:GetModifierBonusStats_Intellect()
    return self:GetAbility():GetSpecialValueFor("bonus_intellect")
end

modifier_item_shopkeeper_cyclone_cooldown = class({})
function modifier_item_shopkeeper_cyclone_cooldown:IsHidden() return true end
function modifier_item_shopkeeper_cyclone_cooldown:IsPurgable() return false end
function modifier_item_shopkeeper_cyclone_cooldown:IsPurgeException() return false end
function modifier_item_shopkeeper_cyclone_cooldown:RemoveOnDeath() return false end