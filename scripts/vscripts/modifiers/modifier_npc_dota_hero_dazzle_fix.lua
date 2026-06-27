modifier_npc_dota_hero_dazzle_fix = class({})
function modifier_npc_dota_hero_dazzle_fix:IsHidden() return true end
function modifier_npc_dota_hero_dazzle_fix:IsDebuff() return false end
function modifier_npc_dota_hero_dazzle_fix:IsPurgable() return false end
function modifier_npc_dota_hero_dazzle_fix:IsPurgeException() return false end
function modifier_npc_dota_hero_dazzle_fix:IsStunDebuff() return false end
function modifier_npc_dota_hero_dazzle_fix:RemoveOnDeath() return false end
function modifier_npc_dota_hero_dazzle_fix:DestroyOnExpire() return false end

function modifier_npc_dota_hero_dazzle_fix:OnDestroy()
    if self.timer then
        Timers:RemoveTimer(self.timer)
    end
end

function modifier_npc_dota_hero_dazzle_fix:CustomOnAbilityFullyCast(data)
    if data.ability:GetAbilityName() == "dazzle_shallow_grave" then
        data.ability:EndCooldown()
        data.ability:SetActivated(false)
        self.timer = Timers:CreateTimer(function()
            if data.target and not data.target:IsNull() and data.target:HasModifier("modifier_dazzle_shallow_grave") then
                return FrameTime()
            end
            if data.ability and not data.ability:IsNull() then
                data.ability:SetActivated(true)
                data.ability:UseResources(false, false, false, true)
            end
            self.timer = nil
            return nil
        end)
    end
end