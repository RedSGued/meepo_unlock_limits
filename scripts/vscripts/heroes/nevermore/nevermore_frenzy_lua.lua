LinkLuaModifier("modifier_nevermore_frenzy_lua", "heroes/nevermore/nevermore_frenzy_lua", LUA_MODIFIER_MOTION_NONE)

nevermore_frenzy_lua = class({})

function nevermore_frenzy_lua:GetBehavior()
    if self:bIsUpgraded() then
        return DOTA_ABILITY_BEHAVIOR_PASSIVE
    end
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
end

function nevermore_frenzy_lua:GetCooldown(iLevel)
    if self:bIsUpgraded() then
        return 0
    end
    return self.BaseClass.GetCooldown(self, iLevel)
end

function nevermore_frenzy_lua:GetManaCost(iLevel)
    if self:bIsUpgraded() then
        return 0
    end
    return self.BaseClass.GetManaCost(self, iLevel)
end

function nevermore_frenzy_lua:OnSpellStart()
    if not IsServer() then return end
    local modifier_nevermore_necromastery_lua = self:GetCaster():GetModifierStackCount("modifier_nevermore_necromastery_lua", self:GetCaster())
    if modifier_nevermore_necromastery_lua < self:GetSpecialValueFor("soul_cost") then
        local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
        if player then
            CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message="#dota_hud_error_not_enough_souls"})
        end
        self:EndCooldown()
        self:RefundManaCost()
        return
    end
    self:GetCaster():EmitSound("Hero_Nevermore.Frenzy")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_nevermore_frenzy_lua", {duration = self:GetSpecialValueFor("duration")})
end

function nevermore_frenzy_lua:GetIntrinsicModifierName()
    if self:bIsUpgraded() then
        return "modifier_nevermore_frenzy_lua"
    end
end

modifier_nevermore_frenzy_lua = class({})
function modifier_nevermore_frenzy_lua:IsHidden() return false end
function modifier_nevermore_frenzy_lua:IsDebuff() return false end
function modifier_nevermore_frenzy_lua:IsPurgable() return false end
function modifier_nevermore_frenzy_lua:IsPurgeException() return false end
function modifier_nevermore_frenzy_lua:IsStunDebuff() return false end
function modifier_nevermore_frenzy_lua:RemoveOnDeath() return not self:GetAbility():IsPassive() end
function modifier_nevermore_frenzy_lua:DestroyOnExpire() return true end

function modifier_nevermore_frenzy_lua:OnCreated()
    self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
    self.cast_speed_pct = self:GetAbility():GetSpecialValueFor("cast_speed_pct")
    self.bonus_movespeed = self:GetAbility():GetSpecialValueFor("bonus_move_speed")
    if not IsServer() then return end
	local particle = ParticleManager:CreateParticle("particles/items2_fx/mask_of_madness.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
	self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_nevermore_frenzy_lua:OnRefresh()
    self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
    self.cast_speed_pct = self:GetAbility():GetSpecialValueFor("cast_speed_pct")
    self.bonus_movespeed = self:GetAbility():GetSpecialValueFor("bonus_move_speed")
end

function modifier_nevermore_frenzy_lua:OnDestroy()
    if not IsServer() then return end
    if self:GetAbility():IsPassive() then return end
    local modifier_nevermore_necromastery_lua = self:GetParent():FindModifierByName("modifier_nevermore_necromastery_lua")
    if modifier_nevermore_necromastery_lua then
        local souls = modifier_nevermore_necromastery_lua:GetStackCount()
        souls = math.max(0, souls - self:GetAbility():GetSpecialValueFor("soul_cost"))
        modifier_nevermore_necromastery_lua:SetStackCount(souls)
    end
end

function modifier_nevermore_frenzy_lua:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_nevermore_frenzy_lua:GetModifierMoveSpeedBonus_Percentage()
    return self.bonus_movespeed
end

function modifier_nevermore_frenzy_lua:GetModifierAttackSpeedBonus_Constant()
    return self.bonus_attack_speed
end

function modifier_nevermore_frenzy_lua:GetModifierPercentageCasttime()
    return self.cast_speed_pct - 100
end