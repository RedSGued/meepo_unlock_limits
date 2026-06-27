modifier_custom_invoker_cooldown = class({})
--Classifications template
function modifier_custom_invoker_cooldown:GetTexture()
    return self.ability_name
end

function modifier_custom_invoker_cooldown:IsHidden()
    return false
end

function modifier_custom_invoker_cooldown:IsDebuff()
    return true
end

function modifier_custom_invoker_cooldown:IsPurgable()
    return false
end

function modifier_custom_invoker_cooldown:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_custom_invoker_cooldown:IsStunDebuff()
    return false
end

function modifier_custom_invoker_cooldown:RemoveOnDeath()
    return false
end

function modifier_custom_invoker_cooldown:DestroyOnExpire()
    return true
end

function modifier_custom_invoker_cooldown:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_custom_invoker_cooldown:OnCreated(data)
    if not IsServer() then
        return
    end
    self.tbl = 
    {
        [1] = 10,
        [2] = 7.5,
        [3] = 5,
        [4] = 5
    }
    self.ability_name = self:GetAbility().current_ability
    if self.ability_name == "invoker_flame_guard_lua" then
        self:SetDuration(60, true)
    elseif self.ability_name == "invoker_sun_strike_lua" or self.ability_name == "invoker_target_root_lua" then
        self:SetDuration(20, true)
    elseif self.ability_name == "invoker_purge_heal_lua" then
        local kv = OrbController:GetAbilityKV("invoker_purge_heal_lua")
        self:SetDuration(max(kv.cooldown, 5), true)
    elseif self.ability_name == "invoker_ball_light_lua" then
        self:SetDuration(-1, true)
        self:StartIntervalThink(FrameTime())
        -- Timers:CreateTimer(FrameTime(),function()
        --     if not self or self:IsNull() then
        --         return
        --     end
        --     self:SetDuration(self.tbl[self:GetAbility():GetLevel()], true)
        --     return FrameTime()
        -- end)
    else
        self:SetDuration(self.tbl[self:GetAbility():GetLevel()], true)
    end
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
end

function modifier_custom_invoker_cooldown:OnIntervalThink()
    if self:GetParent():HasModifier("modifier_generic_arc_lua") then
        self:SetDuration(self.tbl[self:GetAbility():GetLevel()], true)
    end
end

function modifier_custom_invoker_cooldown:AddCustomTransmitterData()
    return {
        ability_name = self.ability_name,
    }
end

function modifier_custom_invoker_cooldown:HandleCustomTransmitterData( data )
    self.ability_name = data.ability_name
end

function modifier_custom_invoker_cooldown:CustomOnAbilityFullyCast(data)
    if data.unit == self:GetParent() and (data.ability:GetAbilityName() == "item_refresher" or data.ability:GetAbilityName() == "item_refresher_lua" or data.ability:GetAbilityName() == "item_refresher_shard") then
		for _,mod in pairs(self:GetParent():FindAllModifiers()) do
			if string.find(mod:GetName(), "_cast_cd") then
				mod:Destroy()
			end
		end
    end
end