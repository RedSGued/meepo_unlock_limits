require("web/store/store_data")

modifier_no_limit_fountain_effect = class({})
function modifier_no_limit_fountain_effect:IsHidden() return true end
function modifier_no_limit_fountain_effect:IsPurgable() return false end
function modifier_no_limit_fountain_effect:IsPurgeException() return false end
function modifier_no_limit_fountain_effect:RemoveOnDeath() return false end
function modifier_no_limit_fountain_effect:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.5)
end
function modifier_no_limit_fountain_effect:OnIntervalThink()
    if not IsServer() then return end
    if self:GetParent():HasModifier("modifier_fountain_aura_buff") then
        if self.particle then return end
        local player_id = self:GetParent():GetPlayerOwnerID()
        if web_server.players_list[player_id] == nil then return end
        if web_server.players_list[player_id].fountain_effect_item ~= 0 then
            local particle_effect = FOUNTAINS_EFFECTS[web_server.players_list[player_id].fountain_effect_item]
            if particle_effect == nil then return end
            self.particle = ParticleManager:CreateParticle(particle_effect, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
            self:AddParticle(self.particle, false, false, -1, false, false)
        end
    else
        if self.particle then
            ParticleManager:DestroyParticle(self.particle, false)
            ParticleManager:ReleaseParticleIndex(self.particle)
            self.particle = nil
        end
    end
end
function modifier_no_limit_fountain_effect:UpdateParticle()
    if not IsServer() then return end
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
        self.particle = nil
    end
end