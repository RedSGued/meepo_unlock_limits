modifier_storm_spirit_overload_lua_model_scale = modifier_storm_spirit_overload_lua_model_scale or class({})

function modifier_storm_spirit_overload_lua_model_scale:IsPurgable() return false end
function modifier_storm_spirit_overload_lua_model_scale:IsPurgeException() return false end
function modifier_storm_spirit_overload_lua_model_scale:RemoveOnDeath() return true end
function modifier_storm_spirit_overload_lua_model_scale:IsHidden() return false end

function modifier_storm_spirit_overload_lua_model_scale:OnCreated(data)
    if not IsServer() then return end
    local stacks = data.stacks
    local duration = self:GetAbility():GetSpecialValueFor("overload_model_scale_stack_duration")
    self:SetDuration(duration, true)
    self:SetStackCount(self:GetStackCount() + stacks)
    Timers:CreateTimer(duration, function()
        if self and not self:IsNull() then
            self:SetStackCount(max(0, self:GetStackCount() - stacks))
        end
    end)
end

function modifier_storm_spirit_overload_lua_model_scale:OnRefresh(data)
    self:OnCreated(data)
end

function modifier_storm_spirit_overload_lua_model_scale:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_storm_spirit_overload_lua_model_scale:GetModifierModelScale()
    return - self:GetStackCount() * 3
end