invoker_eternity_trap = class({})

LinkLuaModifier("modifier_invoker_eternity_trap", "heroes/invoker/invoker_eternity_trap", LUA_MODIFIER_MOTION_NONE)

function invoker_eternity_trap:Spawn()
    if not IsServer() then
        return
    end
    Timers:CreateTimer(0.03,function()
        self:SetHidden(false)
        if IsInToolsMode() then
            self:SetLevel(1)
        end
    end)
end

function invoker_eternity_trap:IsRefreshable()
    return false
end

function invoker_eternity_trap:GetIntrinsicModifierName()
    -- return "modifier_invoker_eternity_trap"
end

function invoker_eternity_trap:OnSpellStart()
    local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
    CustomGameEventManager:Send_ServerToPlayer(player, "InitOpenItemsSelected", {ban_item_count = self:GetSpecialValueFor("ban_item_count")})
end

modifier_invoker_eternity_trap = class({})
--Classifications template
function modifier_invoker_eternity_trap:IsHidden()
    return true
end

function modifier_invoker_eternity_trap:IsDebuff()
    return false
end

function modifier_invoker_eternity_trap:IsPurgable()
    return false
end

function modifier_invoker_eternity_trap:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_eternity_trap:IsStunDebuff()
    return false
end

function modifier_invoker_eternity_trap:RemoveOnDeath()
    return false
end

function modifier_invoker_eternity_trap:DestroyOnExpire()
    return false
end

function modifier_invoker_eternity_trap:OnCreated()
    if not IsServer() then
        return
    end
    self.bonus_ms_death = self:GetAbility():GetSpecialValueFor("bonus_ms_death")
    self.bonus_ms_total = 0
    self:SetHasCustomTransmitterData( true )
end

function modifier_invoker_eternity_trap:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    }
end

function modifier_invoker_eternity_trap:CustomOnDeath(event)
    if event.unit == self:GetParent() then
        self:GetParent():RespawnHero(false, false)
        self.bonus_ms_total = self.bonus_ms_total + self.bonus_ms_death
        self:SendBuffRefreshToClients()
    end
end

function modifier_invoker_eternity_trap:GetModifierMoveSpeedBonus_Constant()
    return self.bonus_ms_total
end

function modifier_invoker_eternity_trap:GetActivityTranslationModifiers()
    return "divine_sorrow_sunstrike"
end

function modifier_invoker_eternity_trap:CustomOnAbilityFullyCast(data)
    if data.unit == self:GetParent() and (data.ability:GetAbilityName() == "item_refresher" or data.ability:GetAbilityName() == "item_refresher_shard") then
		for _,mod in pairs(self:GetParent():FindAllModifiers()) do
			if string.find(mod:GetName(), "_cast_cd") then
				mod:Destroy()
			end
		end
    end
end

function modifier_invoker_eternity_trap:AddCustomTransmitterData()
    return {
        bonus_ms_total = self.bonus_ms_total,
    }
end

function modifier_invoker_eternity_trap:HandleCustomTransmitterData( data )
    self.bonus_ms_total = data.bonus_ms_total
end

