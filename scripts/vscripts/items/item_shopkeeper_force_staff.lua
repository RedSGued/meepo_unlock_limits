LinkLuaModifier("modifier_item_shopkeeper_force_staff", "items/item_shopkeeper_force_staff", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_force_staff_buff", "items/item_shopkeeper_force_staff", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_force_staff_debuff", "items/item_shopkeeper_force_staff", LUA_MODIFIER_MOTION_NONE)

item_shopkeeper_force_staff = class({})

function item_shopkeeper_force_staff:GetBehavior()
    if self:GetCaster():HasModifier("modifier_item_shopkeeper_force_staff_buff") then
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_UNRESTRICTED + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE
    end
    return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
end

function item_shopkeeper_force_staff:GetCastRange( location , target)
    if self:GetCaster() and self:GetCaster():HasModifier("modifier_item_shopkeeper_force_staff_buff") then
        return 9999
    end
    return self.BaseClass.GetCastRange(self, location, target)
end

function item_shopkeeper_force_staff:GetManaCost(iLevel)
    if self:GetCaster() and self:GetCaster():HasModifier("modifier_item_shopkeeper_force_staff_buff") then
        return 0
    end
    return self.BaseClass.GetManaCost(self, iLevel)
end

function item_shopkeeper_force_staff:GetIntrinsicModifierName()
    return "modifier_item_shopkeeper_force_staff"
end

function item_shopkeeper_force_staff:OnSpellStart()
    if not IsServer() then return end
    local modifier_item_shopkeeper_force_staff_buff = self:GetCaster():FindModifierByName("modifier_item_shopkeeper_force_staff_buff")
    if modifier_item_shopkeeper_force_staff_buff then
        local target = modifier_item_shopkeeper_force_staff_buff.target
        local point = self:GetCursorPosition()
        local max_distance = self:GetSpecialValueFor("max_distance")
        local direction = (point - target:GetAbsOrigin())
        direction.z = 0
        local distance_pos = direction:Length2D()
        direction = direction:Normalized()
        if (distance_pos > max_distance) or point == target:GetAbsOrigin() then
            point = target:GetAbsOrigin() + direction * max_distance
        end
        local modifier_item_shopkeeper_force_staff_debuff = target:FindModifierByName("modifier_item_shopkeeper_force_staff_debuff")
        if modifier_item_shopkeeper_force_staff_debuff then
            local direction = (point - target:GetAbsOrigin())
            direction.z = 0
            direction = direction:Normalized()
            modifier_item_shopkeeper_force_staff_debuff.point = point
            modifier_item_shopkeeper_force_staff_debuff.direction = direction * 20
            modifier_item_shopkeeper_force_staff_debuff:StartIntervalThink(0.01)
            modifier_item_shopkeeper_force_staff_debuff:SetDuration(2, true)
        end
        modifier_item_shopkeeper_force_staff_buff:Destroy()
        return
    end
    local target = self:GetCursorTarget()
    target:AddNewModifier(self:GetCaster(), self, "modifier_item_shopkeeper_force_staff_debuff", {duration = self:GetSpecialValueFor("duration")})
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_shopkeeper_force_staff_buff", {duration = self:GetSpecialValueFor("duration"), target = target:entindex()})
    EmitSoundOnLocationWithCaster(target:GetAbsOrigin(), "Hero_Necrolyte.SpiritForm.Cast", self:GetCaster())
end

modifier_item_shopkeeper_force_staff = class({})
function modifier_item_shopkeeper_force_staff:IsHidden() return true end
function modifier_item_shopkeeper_force_staff:IsPurgable() return false end
function modifier_item_shopkeeper_force_staff:IsPurgeException() return false end
function modifier_item_shopkeeper_force_staff:RemoveOnDeath() return false end

function modifier_item_shopkeeper_force_staff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
    }
end

function modifier_item_shopkeeper_force_staff:GetModifierBonusStats_Intellect()
    return self:GetAbility():GetSpecialValueFor("bonus_intellect")
end

function modifier_item_shopkeeper_force_staff:GetModifierHealthBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_health")
end

modifier_item_shopkeeper_force_staff_debuff = class({})
function modifier_item_shopkeeper_force_staff_debuff:IsPurgable() return false end
function modifier_item_shopkeeper_force_staff_debuff:IsPurgeException() return false end
function modifier_item_shopkeeper_force_staff_debuff:GetTexture() return "item_shopkeeper_force_staff" end

function modifier_item_shopkeeper_force_staff_debuff:OnCreated(params)
    if not IsServer() then return end
    local pcf = ParticleManager:CreateParticle("particles/force_staff_amb_ground.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(pcf, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(pcf, 1, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(pcf, 2, Vector(self:GetRemainingTime(),0,0))
    self:AddParticle(pcf, false, false, -1, false, false)

    local new_fx = ParticleManager:CreateParticle("particles/force_staff_custom_ambient.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(new_fx, 0, self:GetParent():GetAbsOrigin())
    self:AddParticle(new_fx, false, false, -1, false, false)

    self:GetParent():Stop()
end

function modifier_item_shopkeeper_force_staff_debuff:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
    local pcf = ParticleManager:CreateParticle("particles/force_staff_custom_end.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(pcf, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(pcf)
    self:GetParent():EmitSound("Hero_Rubick.Telekinesis.Target.Land")
    self:GetParent():EmitSound("Hero_PrimalBeast.RockThrow.Impact")
    local modifier_item_shopkeeper_force_staff_buff = self:GetCaster():FindModifierByName("modifier_item_shopkeeper_force_staff_buff")
    if modifier_item_shopkeeper_force_staff_buff then
        modifier_item_shopkeeper_force_staff_buff:Destroy()
    end
end

function modifier_item_shopkeeper_force_staff_debuff:OnIntervalThink()
    if not IsServer() then return end
    local position = self:GetParent():GetAbsOrigin()
    local new_position = self:GetParent():GetAbsOrigin() + self.direction
    new_position = GetGroundPosition(new_position, nil)
    self:GetParent():SetAbsOrigin(new_position)
    local distance = (self.point - new_position):Length2D()
    if distance < 10 then
        self:Destroy()
    end
end

function modifier_item_shopkeeper_force_staff_debuff:CheckState()
    if self:GetParent() == self:GetCaster() then
        return 
        {
            [MODIFIER_STATE_ROOTED] = true,
            [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        }
    end
    return 
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_item_shopkeeper_force_staff_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_VISUAL_Z_DELTA,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION
    }
end

function modifier_item_shopkeeper_force_staff_debuff:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_item_shopkeeper_force_staff_debuff:GetVisualZDelta()
    return 100
end

modifier_item_shopkeeper_force_staff_buff = class({})
function modifier_item_shopkeeper_force_staff_buff:IsHidden() return true end
function modifier_item_shopkeeper_force_staff_buff:IsPurgable() return false end
function modifier_item_shopkeeper_force_staff_buff:OnCreated(params)
    if not IsServer() then return end
    self.target = EntIndexToHScript(params.target)
    self:GetAbility():EndCooldown()
    self:StartIntervalThink(FrameTime())
end
function modifier_item_shopkeeper_force_staff_buff:OnIntervalThink()
    if not IsServer() then return end
    if self.target == nil then
        self:Destroy()
        return
    end
    if self.target:IsNull() or not self.target:IsAlive() then
        self:Destroy()
        return
    end
end
function modifier_item_shopkeeper_force_staff_buff:OnDestroy()
    if not IsServer() then return end
    if self:GetAbility() == nil then return end
    if self:GetAbility():IsNull() then return end
    self:GetAbility():UseResources(false, false, false, true)
end