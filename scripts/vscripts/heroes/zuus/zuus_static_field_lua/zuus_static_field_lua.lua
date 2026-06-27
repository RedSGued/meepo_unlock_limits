LinkLuaModifier("modifier_zuus_static_field_lua", "heroes/zuus/zuus_static_field_lua/modifier_zuus_static_field_lua", 0)
zuus_static_field_lua = zuus_static_field_lua or class({})

function zuus_static_field_lua:Spawn()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_zuus_static_field_lua", {})
end