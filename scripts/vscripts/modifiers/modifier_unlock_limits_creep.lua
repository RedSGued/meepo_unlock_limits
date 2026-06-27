LinkLuaModifier("modifier_item_moon_shard_consumed_lua", "items/item_moon_shard_lua", LUA_MODIFIER_MOTION_NONE)

modifier_unlock_limits_creep = class({})
function modifier_unlock_limits_creep:IsHidden() return true end
function modifier_unlock_limits_creep:IsDebuff() return false end
function modifier_unlock_limits_creep:IsPurgable() return false end
function modifier_unlock_limits_creep:IsPurgeException() return false end
function modifier_unlock_limits_creep:IsStunDebuff() return false end
function modifier_unlock_limits_creep:RemoveOnDeath() return false end
function modifier_unlock_limits_creep:DestroyOnExpire() return false end

function modifier_unlock_limits_creep:OnCreated()
    if not IsServer() then return end
    if self:GetParent():GetClassname() == "npc_dota_lone_druid_bear" then
        local has_scepter
        local has_shard
        local has_moon
        local owner
        local ent = Entities:FindAllByClassname("npc_dota_lone_druid_bear")
        for _,bear in pairs(ent) do
            if bear.GetOwner and bear:GetOwner() ~= nil then
                owner = bear:GetOwner()
                if owner then
                    owner = owner:GetAssignedHero()
                end
                if owner and owner:GetUnitName() == "npc_dota_hero_lone_druid" then
                    if not bear:IsAlive() then
                        if self:GetParent() ~= bear then
                            has_scepter = bear:FindModifierByName("modifier_item_ultimate_scepter_consumed") or bear:FindModifierByName("modifier_item_ultimate_scepter_consumed_alchemist")
                            has_shard = bear:FindModifierByName("modifier_item_aghanims_shard")
                            local mod = bear:FindModifierByName("modifier_item_moon_shard_consumed_lua")
                            if mod then
                                has_moon = mod:GetStackCount()
                            end
                        end
                        --это нужно чтобы код снизу сработал, не удаляйте
                        Timers:CreateTimer(3,function()
                            UTIL_Remove(bear)
                        end)
                    end
                end
            end
        end
        if has_scepter ~= nil then
            self:GetParent():AddNewModifier(owner, nil, "modifier_item_ultimate_scepter_consumed", {})
        end
        if has_shard ~= nil then
            self:GetParent():AddNewModifier(owner, nil, "modifier_item_aghanims_shard", {})
        end
        if has_moon ~= nil then
            local mod = self:GetParent():AddNewModifier(owner, nil, "modifier_item_moon_shard_consumed_lua", {})
            mod:SetStackCount(has_moon)
        end
    end
end

function modifier_unlock_limits_creep:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_IGNORE_ATTACKSPEED_LIMIT,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
    }
end

function modifier_unlock_limits_creep:CheckState()
    return 
    {
        [MODIFIER_STATE_CAN_USE_BACKPACK_ITEMS] = true,
    }
end

function modifier_unlock_limits_creep:GetModifierIgnoreMovespeedLimit()
    return 1
end

function modifier_unlock_limits_creep:GetModifierAttackSpeed_Limit()
    return 1
end

function modifier_unlock_limits_creep:GetModifierTotalDamageOutgoing_Percentage(data)
	if data and data.target and data.target:IsBuilding() then
		return -90
	end
end