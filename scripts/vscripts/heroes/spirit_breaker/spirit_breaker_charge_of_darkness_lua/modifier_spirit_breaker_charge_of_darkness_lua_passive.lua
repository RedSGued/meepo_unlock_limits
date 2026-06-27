modifier_spirit_breaker_charge_of_darkness_lua_passive = class({})

function modifier_spirit_breaker_charge_of_darkness_lua_passive:IsHidden() return true end
function modifier_spirit_breaker_charge_of_darkness_lua_passive:IsPurgable() return false end
function modifier_spirit_breaker_charge_of_darkness_lua_passive:IsPurgeException() return false end
function modifier_spirit_breaker_charge_of_darkness_lua_passive:RemoveOnDeath() return false end

function modifier_spirit_breaker_charge_of_darkness_lua_passive:OnCreated()
    if not IsServer() then return end
    self:SetStackCount(0)
    self:StartIntervalThink(FrameTime())
end

function modifier_spirit_breaker_charge_of_darkness_lua_passive:OnIntervalThink()
    if not IsServer() then return end
    if self:GetAbility():GetAutoCastState() then
        self:SetStackCount(1)
    else
        self:SetStackCount(0)
    end
end