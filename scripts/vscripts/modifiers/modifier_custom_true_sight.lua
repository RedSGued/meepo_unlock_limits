modifier_custom_true_sight = class({})
function modifier_custom_true_sight:IsHidden() return true end
function modifier_custom_true_sight:IsDebuff() return false end
function modifier_custom_true_sight:IsPurgable() return false end
function modifier_custom_true_sight:IsPurgeException() return false end
function modifier_custom_true_sight:IsStunDebuff() return false end
function modifier_custom_true_sight:RemoveOnDeath() return true end
function modifier_custom_true_sight:DestroyOnExpire() return true end

function modifier_custom_true_sight:OnCreated(data)
    if not IsServer() then return end
    self.aura_radius = data.aura_radius or 0
end

function modifier_custom_true_sight:OnDestroy()
    if not IsServer() then return end
    if self:GetParent():GetClassname() == "npc_dota_thinker" then
        UTIL_Remove(self:GetParent())
    end
end

function modifier_custom_true_sight:IsAura() return true end
function modifier_custom_true_sight:GetModifierAura() return "modifier_truesight" end
function modifier_custom_true_sight:GetAuraRadius() return self.aura_radius end
function modifier_custom_true_sight:GetAuraDuration() return 0.1 end
function modifier_custom_true_sight:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_custom_true_sight:GetAuraSearchType() return DOTA_UNIT_TARGET_ALL end
function modifier_custom_true_sight:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end