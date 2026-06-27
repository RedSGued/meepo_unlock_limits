LinkLuaModifier("modifier_ball_lightning_movement", "heroes/storm_spirit/storm_spirit_ball_lightning_lua/modifier_ball_lightning_movement", LUA_MODIFIER_MOTION_HORIZONTAL)

storm_spirit_ball_lightning_lua = storm_spirit_ball_lightning_lua or class({})

function storm_spirit_ball_lightning_lua:OnUpgrade()
    local caster = self:GetCaster()
    local galvanized = caster:FindModifierByName("modifier_storm_spirit_galvanized_lua")
    galvanized:UltimateUpgrade()
end

function storm_spirit_ball_lightning_lua:GetAbilityTextureName()
    if not self:bIsUpgraded() then
        return "storm_spirit_ball_lightning"
    else
        return "storm_spirit_ball_lightning_30lvl"
    end
end

function storm_spirit_ball_lightning_lua:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_keeper_of_the_light/keeper_of_the_light_chakra_magic.vpcf", context)
end

function storm_spirit_ball_lightning_lua:GetManaCost()
    if self:GetLevel() <= 0 then
        return 0
    end
    local mana_percentage = self:GetSpecialValueFor("ball_lightning_initial_mana_percentage") / 100
    local mana_base =  self:GetSpecialValueFor("ball_lightning_initial_mana_base")
    local caster = self:GetCaster()
    return 25 + caster:GetMaxMana() * mana_percentage
end

function storm_spirit_ball_lightning_lua:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_ball_lightning_movement") then
        self:RefundManaCost() 
        return
    end

    local start_pos = caster:GetAbsOrigin()
    local target = self:GetCursorTarget()
    local end_pos = self:GetCursorPosition()

    if target and target == caster then
        end_pos = start_pos
    end

    ProjectileManager:ProjectileDodge(caster)
    caster:EmitSound("Hero_StormSpirit.BallLightning")
    local move_speed = self:GetSpecialValueFor("ball_lightning_move_speed")
    local distance = (end_pos - start_pos):Length2D()
    local duration = distance / move_speed

    caster:AddNewModifier(caster, self, "modifier_ball_lightning_movement", {duration = duration, is_upgraded = self:bIsUpgraded()})
    caster:RemoveModifierByName("modifier_ball_lightning_mana_refund")
end