modifier_npc_dota_hero_dark_willow_fix = class({})
function modifier_npc_dota_hero_dark_willow_fix:IsHidden() return true end
function modifier_npc_dota_hero_dark_willow_fix:IsDebuff() return false end
function modifier_npc_dota_hero_dark_willow_fix:IsPurgable() return false end
function modifier_npc_dota_hero_dark_willow_fix:IsPurgeException() return false end
function modifier_npc_dota_hero_dark_willow_fix:IsStunDebuff() return false end
function modifier_npc_dota_hero_dark_willow_fix:RemoveOnDeath() return false end
function modifier_npc_dota_hero_dark_willow_fix:DestroyOnExpire() return false end

function modifier_npc_dota_hero_dark_willow_fix:OnDestroy()
    if self.timer then
        Timers:RemoveTimer(self.timer)
    end
end

function modifier_npc_dota_hero_dark_willow_fix:CustomOnAbilityFullyCast(data)
    if data.ability and data.ability:GetAbilityName() == "dark_willow_shadow_realm" then
        local ability = data.ability
        local caster = data.caster
        ability:EndCooldown()
        ability:SetActivated(false)
        local duration = ability:GetDuration()
        if duration <= 0 then
            duration = ability:GetSpecialValueFor("duration")
        end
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