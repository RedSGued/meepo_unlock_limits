-- Перманентная нейтрализация героя забаненного игрока.
-- Полноценный сетевой "kick" в опубликованной кастомке Lua-API не предоставляет,
-- поэтому бан реализован как вечный стан + сайленс + запрет действий + неуязвимость
-- (чтобы герой не кормил врага и не мешал команде).
modifier_ban_permanent = class({})

function modifier_ban_permanent:IsHidden() return false end
function modifier_ban_permanent:IsDebuff() return true end
function modifier_ban_permanent:IsPurgable() return false end
function modifier_ban_permanent:IsPurgeException() return false end
function modifier_ban_permanent:IsStunDebuff() return true end
function modifier_ban_permanent:RemoveOnDeath() return false end
function modifier_ban_permanent:DestroyOnExpire() return false end

function modifier_ban_permanent:GetAttributes()
    return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_ban_permanent:CheckState()
    return {
        [MODIFIER_STATE_STUNNED]            = true,
        [MODIFIER_STATE_SILENCED]           = true,
        [MODIFIER_STATE_MUTED]              = true,
        [MODIFIER_STATE_ROOTED]             = true,
        [MODIFIER_STATE_DISARMED]           = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_INVULNERABLE]       = true,
        [MODIFIER_STATE_NO_HEALTH_BAR]      = false,
        [MODIFIER_STATE_PASSIVES_DISABLED]  = true,
    }
end

function modifier_ban_permanent:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self:StartIntervalThink(2)
    self:OnIntervalThink()
end

function modifier_ban_permanent:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    -- Снимаем все ability points/прерываем любые касты и подстраховываем стан-анимацию.
    parent:InterruptMotionControllers(true)
    if not parent:HasModifier("modifier_stunned") then
        parent:AddNewModifier(parent, nil, "modifier_stunned", { duration = 2.5 })
    end
end
