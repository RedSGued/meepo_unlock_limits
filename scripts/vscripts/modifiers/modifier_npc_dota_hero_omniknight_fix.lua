modifier_npc_dota_hero_omniknight_fix = class({})
function modifier_npc_dota_hero_omniknight_fix:IsHidden() return true end
function modifier_npc_dota_hero_omniknight_fix:IsDebuff() return false end
function modifier_npc_dota_hero_omniknight_fix:IsPurgable() return false end
function modifier_npc_dota_hero_omniknight_fix:IsPurgeException() return false end
function modifier_npc_dota_hero_omniknight_fix:IsStunDebuff() return false end
function modifier_npc_dota_hero_omniknight_fix:RemoveOnDeath() return false end
function modifier_npc_dota_hero_omniknight_fix:DestroyOnExpire() return false end

function modifier_npc_dota_hero_omniknight_fix:OnDestroy()
    if self.timer then
        Timers:RemoveTimer(self.timer)
    end
end

function modifier_npc_dota_hero_omniknight_fix:CustomOnAbilityFullyCast(data)
    if data.ability and data.ability:GetAbilityName() == "omniknight_guardian_angel" then
        local ability = data.ability
        local caster = data.caster
        local duration = ability:GetLevelSpecialValueFor("duration", ability:GetLevel() - 1)
        ability:EndCooldown()
        ability:SetActivated(false)
        self.timer = Timers:CreateTimer(duration, function()
            if ability and not ability:IsNull() then
                ability:SetActivated(true)
                ability:UseResources(false, false, false, true)
            end
            self.timer = nil
            return nil
        end)
    end
end

function modifier_npc_dota_hero_omniknight_fix:OnRefresh(data)
    if data.ability and data.ability:GetAbilityName() == "omniknight_guardian_angel" then
        local ability = data.ability
        local caster = data.caster
        if self.timer then
            Timers:RemoveTimer(self.timer)
        end
        local duration = ability:GetLevelSpecialValueFor("duration", ability:GetLevel() - 1)
        ability:EndCooldown()
        ability:SetActivated(false)
        self.timer = Timers:CreateTimer(duration, function()
            if ability and not ability:IsNull() then
                ability:SetActivated(true)
                ability:UseResources(false, false, false, true)
            end
            self.timer = nil
            return nil
        end)
    end
end
