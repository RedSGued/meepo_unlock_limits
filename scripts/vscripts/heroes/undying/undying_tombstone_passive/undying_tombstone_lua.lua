undying_tombstone_lua = undying_tombstone_lua and undying_tombstone_lua or class({})

function undying_tombstone_lua:CastFilterResultTarget()
    return caster:FindAbilityByName("undying_tombstone"):CastFilterResultTarget()
end

function undying_tombstone_lua:OnUpgrade()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local tombstone = caster:FindAbilityByName("undying_tombstone")
    tombstone:SetLevel(self:GetLevel())
end

function undying_tombstone_lua:OnSpellStart()
    if not IsServer() then return end
    local position = self:GetCursorPosition()
    local caster = self:GetCaster()
    local tombstone = caster:FindAbilityByName("undying_tombstone")
    tombstone:OnSpellStart()
end
