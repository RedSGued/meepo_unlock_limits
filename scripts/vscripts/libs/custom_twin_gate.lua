if not custom_twin_gate then
    custom_twin_gate = class({})
    custom_twin_gate.pairs = {}
    custom_twin_gate.cur_id = 0
end

function custom_twin_gate:CreateTwinGate(twin_gate, type)
    twin_gate:StartGesture(ACT_DOTA_IDLE)
    local cur_id = self.cur_id
    twin_gate.id = cur_id
    self.cur_id = self.cur_id + 1
end

function custom_twin_gate:AddPair(twin1, twin2)
    self:CreateTwinGate(twin1)
    self:CreateTwinGate(twin2)
    local twin1_id = twin1.id
    local twin2_id = twin2.id
    custom_twin_gate.pairs[twin1_id] = twin2
    custom_twin_gate.pairs[twin2_id] = twin1
end

function custom_twin_gate:GetTwinTeleport(twin_gate)
    local id = twin_gate.id
    if not id then return end
    local pair_gate = self.pairs[id]
    return pair_gate
end