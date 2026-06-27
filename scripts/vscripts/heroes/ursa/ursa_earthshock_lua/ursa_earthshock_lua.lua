LinkLuaModifier("modifier_earthshock_lua_debuff", "heroes/ursa/ursa_earthshock_lua/modifier_earthshock_lua_debuff", 0)

ursa_earthshock_lua = ursa_earthshock_lua or class({})

function ursa_earthshock_lua:GetAbilityTextureName()
    return self:bIsUpgraded() and "ursa_earthshock_30lvl" or "ursa_earthshock"
end

function ursa_earthshock_lua:GetCastRange(vLocation, hTarget)
    if IsServer() then return end
    if self:bIsUpgraded() then
        return self:GetSpecialValueFor("max_distance")
    end
end

function ursa_earthshock_lua:GetBehavior()
    if not self:bIsUpgraded() then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING
    else
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_IMMEDIATE + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING + DOTA_ABILITY_BEHAVIOR_DIRECTIONAL
    end
end

function ursa_earthshock_lua:OnAbilityUpgrade(hUpgradeAbility)
    if not IsServer() then return end
    self.BaseClass.OnAbilityUpgrade(self, hUpgradeAbility)
    self:EnableAbilityChargesOnTalentUpgrade( hUpgradeAbility, "special_bonus_unique_ursa_3" )
	self:RefreshCharges()
end

function ursa_earthshock_lua:OnSpellStart()
    local parent = self:GetCaster()
    local distance = self:GetSpecialValueFor("hop_distance")
    local max_distance = self:GetSpecialValueFor("max_distance")
    local height = self:bIsUpgraded() and self:GetSpecialValueFor("hop_30lvl_height") or self:GetSpecialValueFor("hop_height")
    local hop_duration = self:GetSpecialValueFor("hop_duration")
    local radius = self:GetSpecialValueFor("shock_radius")
    local damage = self:GetSpecialValueFor("shock_damage")
    local debuff_duration = self:GetDuration()
    local direction = parent:GetForwardVector()
    if self:bIsUpgraded() then
        hop_duration = self:GetSpecialValueFor("hop_30lvl_duration")
        local point = self:GetCursorPosition()
        direction = point - self:GetCaster():GetAbsOrigin()
        direction.z = 0
        if point == parent:GetAbsOrigin() then
            direction = (direction + parent:GetForwardVector()):Normalized()
        end
        distance = math.min(max_distance, (direction):Length2D())
        direction = direction:Normalized()
    end
    if parent:HasShard() then
        enrage_duration = self:GetSpecialValueFor("shard_enrage_duration")
        local enrage = parent:FindAbilityByName("ursa_enrage_30lvl")
        local enrage_modifier = "modifier_ursa_enrage_30lvl"
        if not enrage then
            enrage = parent:FindAbilityByName("ursa_enrage")
            enrage_modifier = "modifier_ursa_enrage"
        end
        if enrage then
            parent:EmitSound("Hero_Ursa.Enrage.Shard")
            parent:AddNewModifier(parent, enrage, enrage_modifier, {duration = enrage_duration})
            local damage_increase_duration = enrage:GetSpecialValueFor("damage_increase_duration")
            parent:AddNewModifier(parent, enrage, "modifier_ursa_increase_damage", {duration = damage_increase_duration + enrage_duration})
        end
    end

    local arc_modifier = parent:AddNewModifier(parent, self, "modifier_generic_arc_lua", {
        dir_x = direction.x,
        dir_y = direction.y,
        duration = hop_duration,
        distance = distance,
        height = height,
        fix_end = false,
        isForward = true,
        activity = ACT_DOTA_CAST_ABILITY_1,
    })

    arc_modifier:SetEndCallback(function(interrupted)
        if not interrupted then
            parent:EmitSound("Hero_Ursa.Earthshock")
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ursa/ursa_earthshock.vpcf", PATTACH_WORLDORIGIN, parent)
            ParticleManager:SetParticleControl(particle, 0, parent:GetAbsOrigin())
            ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius/2, radius/4))
            ParticleManager:ReleaseParticleIndex(particle)
            local fury_swipes_count = self:GetSpecialValueFor("fury_swipe_stacks_on_hit")
            local fury_swipes = parent:FindAbilityByName("ursa_fury_swipes")

            local enemies = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, DOTA_UNIT_TARGET_FLAG_NONE, 0, false)
            for _, enemy in pairs(enemies) do
                if self:bIsUpgraded() then
                    enemy:AddNewModifier(self:GetCaster(), self, "modifier_generic_knockback_lua",{duration = 0.5, height = 150})
                    enemy:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = 1.5 * (1-enemy:GetStatusResistance())})
                end
                if fury_swipes then
                    local fury_swipes_duration = fury_swipes:GetSpecialValueFor("bonus_reset_time")
                    local fury_swipes_modifier
                    if not enemy:HasModifier("modifier_ursa_fury_swipes_damage_increase") then
                        fury_swipes_modifier = enemy:AddNewModifier(parent, fury_swipes, "modifier_ursa_fury_swipes_damage_increase", {duration = fury_swipes_duration*(1 - enemy:GetStatusResistance())})
                    else
                        fury_swipes_modifier = enemy:FindModifierByName("modifier_ursa_fury_swipes_damage_increase")
                    end
                    fury_swipes_modifier:SetStackCount(fury_swipes_modifier:GetStackCount() + fury_swipes_count)
                end
                ApplyDamage({
                    attacker = parent,
                    victim = enemy,
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = self,
                })
                enemy:AddNewModifier(parent, self, "modifier_earthshock_lua_debuff", {duration = debuff_duration*(1 - enemy:GetStatusResistance())})
            end
        end
    end)
end