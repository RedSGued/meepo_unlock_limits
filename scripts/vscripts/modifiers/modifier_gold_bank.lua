modifier_gold_bank = class({})
function modifier_gold_bank:GetTexture() return "alchemist_goblins_greed" end
function modifier_gold_bank:IsHidden() return true end
function modifier_gold_bank:IsDebuff() return false end
function modifier_gold_bank:IsPurgable() return false end
function modifier_gold_bank:IsPurgeException() return false end
function modifier_gold_bank:IsStunDebuff() return false end
function modifier_gold_bank:RemoveOnDeath() return false end
function modifier_gold_bank:DestroyOnExpire() return false end
function modifier_gold_bank:OnCreated()
    if not IsServer() then return end
    self.gold = 0
end
function modifier_gold_bank:UpdateGold(gold)
    self.gold = gold
    CustomGameEventManager:Send_ServerToAllClients("event_no_limit_update_player_gold", {player_id = self:GetParent():GetPlayerOwnerID(), gold = self.gold})
end