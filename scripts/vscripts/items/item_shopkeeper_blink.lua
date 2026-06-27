item_shopkeeper_blink = class({})

function item_shopkeeper_blink:GetCastRange(vLocation, hTarget)
    if IsClient() then
        return self:GetSpecialValueFor("blink_range")
    end
end

function item_shopkeeper_blink:OnSpellStart()
    if not IsServer() then return end
    local origin_point = self:GetCaster():GetAbsOrigin()
    local target_point = self:GetCursorPosition()
    local target_unit = self:GetCursorTarget()
    local cast_to_base = false
    if target_unit ~= nil then
        local ent_dota_fountain_good = Entities:FindByName(nil, "ent_dota_fountain_good")
        local ent_dota_fountain_bad = Entities:FindByName(nil, "ent_dota_fountain_bad")
        local respawn_position = ent_dota_fountain_good:GetAbsOrigin()
        if self:GetCaster():GetTeamNumber() == DOTA_TEAM_BADGUYS then
            respawn_position = ent_dota_fountain_bad:GetAbsOrigin()
        end
        target_point = respawn_position
        cast_to_base = respawn_position
    end

    local blink_range = self:GetSpecialValueFor("blink_range") + self:GetCaster():GetCastRangeBonus()
    local blink_range_clamp = self:GetSpecialValueFor("blink_range_clamp") + self:GetCaster():GetCastRangeBonus()

    local particle_start = ParticleManager:CreateParticle("particles/econ/events/fall_2021/blink_dagger_fall_2021_end_lvl2.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle_start, 0, origin_point)
    ParticleManager:ReleaseParticleIndex(particle_start)

    local direction = target_point - origin_point
    direction.z = 0
    local length = direction:Length2D()
    direction = direction:Normalized()

    if length > blink_range then
        target_point = origin_point + direction * blink_range_clamp
    end

    self:GetCaster():SetAbsOrigin(target_point)
    FindClearSpaceForUnit(self:GetCaster(), target_point, true)

    if cast_to_base then
        self:GetCaster():FaceTowards(cast_to_base)
    end

    ProjectileManager:ProjectileDodge(self:GetCaster())

    self:GetCaster():EmitSound("DOTA_Item.Arcane_Blink.Activate")
    self:GetCaster():EmitSound("Blink_Layer.Arcane")

    local particle_end = ParticleManager:CreateParticle("particles/econ/events/fall_2021/blink_dagger_fall_2021_start_lvl2.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    ParticleManager:ReleaseParticleIndex(particle_end)
end