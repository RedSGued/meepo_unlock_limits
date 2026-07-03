modifier_npc_dota_hero_slark_fix = class({})
function modifier_npc_dota_hero_slark_fix:IsHidden() return true end
function modifier_npc_dota_hero_slark_fix:IsDebuff() return false end
function modifier_npc_dota_hero_slark_fix:IsPurgable() return false end
function modifier_npc_dota_hero_slark_fix:IsPurgeException() return false end
function modifier_npc_dota_hero_slark_fix:IsStunDebuff() return false end
function modifier_npc_dota_hero_slark_fix:RemoveOnDeath() return false end
function modifier_npc_dota_hero_slark_fix:DestroyOnExpire() return false end

function modifier_npc_dota_hero_slark_fix:OnDestroy()
    if self.timer then
        Timers:RemoveTimer(self.timer)
    end
end

function modifier_npc_dota_hero_slark_fix:CustomOnAbilityFullyCast(data)
    if data.ability and data.ability:GetAbilityName() == "slark_shadow_dance" then
        local ability = data.ability
        local caster = data.unit
        ability:EndCooldown()
        ability:SetActivated(false)
        self.timer = Timers:CreateTimer(function()
            if not caster or caster:IsNull() then return nil end
            if caster:HasModifier("modifier_slark_shadow_dance") then
                return FrameTime()
            end
            if ability and not ability:IsNull() then
                ability:SetActivated(true)
                ability:UseResources(false, false, false, true)
            end
            self.timer = nil
            return nil
        end)
    end
end

function modifier_npc_dota_hero_slark_fix:OnRefresh(data)
    if data.ability and data.ability:GetAbilityName() == "slark_shadow_dance" then
        local ability = data.ability
        local caster = data.unit
        if self.timer then
            Timers:RemoveTimer(self.timer)
        end
        ability:EndCooldown()
        ability:SetActivated(false)
        self.timer = Timers:CreateTimer(function()
            if not caster or caster:IsNull() then return nil end
            if caster:HasModifier("modifier_slark_shadow_dance") then
                return FrameTime()
            end
            if ability and not ability:IsNull() then
                ability:SetActivated(true)
                ability:UseResources(false, false, false, true)
            end
            self.timer = nil
            return nil
        end)
    end
end
end