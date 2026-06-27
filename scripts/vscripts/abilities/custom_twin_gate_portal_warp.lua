custom_twin_gate_portal_warp = custom_twin_gate_portal_warp or class({})

function custom_twin_gate_portal_warp:IsStealable()
    return false
end

function custom_twin_gate_portal_warp:ProcsMagicStick()
    return false
end

function custom_twin_gate_portal_warp:GetManaCost(iLevel)
    if self:GetCaster():GetMaxMana() == 0 then return 0 end
    return self.BaseClass.GetManaCost(self, iLevel)
end

function custom_twin_gate_portal_warp:OnSpellStart()
    self.target = self:GetCursorTarget()
    self.pair = custom_twin_gate:GetTwinTeleport(self.target)
    self.target:StartGestureFadeWithSequenceSettings(ACT_DOTA_CHANNEL_ABILITY_1)
    self.pair:StartGestureFadeWithSequenceSettings(ACT_DOTA_CHANNEL_ABILITY_1)
    self.target:EmitSound("TwinGate.Channel")
    self.pair:EmitSound("TwinGate.Channel")
    self.target:EmitSound("TwinGate.Teleport.Appear")
    self.pair:EmitSound("TwinGate.Teleport.Appear")
end

function custom_twin_gate_portal_warp:GetChannelAnimation()
    return ACT_DOTA_GENERIC_CHANNEL_1
end

function custom_twin_gate_portal_warp:OnChannelFinish(interrupted)
    self.target:RemoveGesture(ACT_DOTA_CHANNEL_ABILITY_1)
    self.pair:RemoveGesture(ACT_DOTA_CHANNEL_ABILITY_1)
    self.target:StopSound("TwinGate.Channel")
    self.pair:StopSound("TwinGate.Channel")
    if interrupted then return end
    self.pair:EmitSound("TwinGate.Channel.End")
    local pos = self.pair:GetAbsOrigin() + self.pair:GetForwardVector() * 50
    FindClearSpaceForUnit(self:GetCaster(), pos, true)
end