modifier_unlock_limits_kunkka_special = class({})
function modifier_unlock_limits_kunkka_special:IsHidden() return true end
function modifier_unlock_limits_kunkka_special:IsPurgable() return false end
function modifier_unlock_limits_kunkka_special:IsPurgeException() return false end
function modifier_unlock_limits_kunkka_special:RemoveOnDeath() return false end
function modifier_unlock_limits_kunkka_special:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.5)
end
function modifier_unlock_limits_kunkka_special:OnIntervalThink()
    if not IsServer() then return end
    local kunkka_ghostship_30lvl = self:GetParent():FindAbilityByName("kunkka_ghostship_30lvl")
    if kunkka_ghostship_30lvl and kunkka_ghostship_30lvl:bIsUpgraded() and not kunkka_ghostship_30lvl:IsFullyCastable() then
        if self:GetParent():HasModifier("modifier_fountain_aura_buff") then
            kunkka_ghostship_30lvl:EndCooldown()
        end
    end
end

function modifier_unlock_limits_kunkka_special:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
    }
end

function modifier_unlock_limits_kunkka_special:CustomOnAbilityFullyCast(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.ability:GetName() == "kunkka_torrent_30lvl" then
        if params.ability:bIsUpgraded() then
            local kunkka_torrent_30lvl = self:GetParent():FindAbilityByName("kunkka_torrent_30lvl")
            if kunkka_torrent_30lvl then
                local point = kunkka_torrent_30lvl:GetCursorPosition()
                local point_caster = self:GetParent():GetCursorPosition()
                Timers:CreateTimer(kunkka_torrent_30lvl:GetSpecialValueFor("delay"), function()
                    local particle = ParticleManager:CreateParticle("particles/econ/events/ti7/blink_dagger_start_ti7_lvl2.vpcf", PATTACH_WORLDORIGIN, nil)
                    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
                    ParticleManager:ReleaseParticleIndex(particle)
                    FindClearSpaceForUnit(self:GetParent(), point, true)
                    EmitSoundOnLocationWithCaster(point, "DOTA_Item.BlinkDagger.Activate", self:GetParent())
                    local particle_end = ParticleManager:CreateParticle("particles/econ/events/ti7/blink_dagger_end_ti7_lvl2.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
                    ParticleManager:SetParticleControl(particle_end, 0, point)
                    ParticleManager:ReleaseParticleIndex(particle_end)
                end)
            end
        end
    end
end

function modifier_unlock_limits_kunkka_special:CustomOnDeath(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.inflictor == nil then return end
    if not params.unit:IsRealHero() then return end
    if params.inflictor:GetAbilityName() == "kunkka_tidebringer_30lvl" then
        if params.inflictor:bIsUpgraded() then
            self:GiveBottle(params.unit)
        end
    end
end

function modifier_unlock_limits_kunkka_special:GiveBottle(target)
    if not IsServer() then return end
    local free_slot = nil
    for i=0, 14 do
        if target:GetItemInSlot(i) == nil then
            free_slot = i
            break
        end
    end
    if free_slot ~= nil then
        local item_kunkka_bottle = CreateItem("item_kunkka_bottle", target, target)
        target:AddItem(item_kunkka_bottle)
        item_kunkka_bottle:SetPurchaser(target)
    else
        local radiant_spawns = Entities:FindAllByClassname("info_player_start_goodguys")
        local dire_spawns = Entities:FindAllByClassname("info_player_start_badguys")
        local respawn_position = radiant_spawns[RandomInt(1, #radiant_spawns)]:GetAbsOrigin()
        if target:GetTeamNumber() == DOTA_TEAM_BADGUYS then
            respawn_position = dire_spawns[RandomInt(1, #dire_spawns)]:GetAbsOrigin()
        end
        local item_kunkka_bottle = CreateItem("item_kunkka_bottle", target, target)
        CreateItemOnPositionForLaunch( respawn_position, item_kunkka_bottle )
        item_kunkka_bottle:LaunchLootInitialHeight( false, 0, 100, 0.25, respawn_position )
    end
end