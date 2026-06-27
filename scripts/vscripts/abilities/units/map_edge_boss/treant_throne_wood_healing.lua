LinkLuaModifier("modifier_map_edge_boss_wood_healing", "abilities/map_edge_boss_wood_healing", LUA_MODIFIER_MOTION_NONE)

map_edge_boss_wood_healing = class({})

function map_edge_boss_wood_healing:OnSpellStart()
    if not IsServer() then return end
    local positions = 
    {
        Vector(-6789.21, -4525.04, 299.337),
        Vector(-6260.53, -4596.25, 299.337),
        Vector(-6036.44, -3983.78, 299.337),
        Vector(-5484.21, -4088.02, 299.337),
        Vector(-5460.5, -4467.63, 299.337),
        Vector(-5023.17, -4668.79, 299.337),
        Vector(-4554.83, -5327.83, 299.337),
        Vector(-4632.36, -5696.83, 299.337),
        Vector(-4847.47, -5999.16, 330.298),
        Vector(-4058.13, -5470.94, 299.337),
        Vector(-5049.48, -5530.91, 299.337),
        Vector(-5362.11, -4927.95, 316.776),
    }
    Timers:CreateTimer(3, function()
        local pos = GetGroundPosition(table.remove(positions, RandomInt(1, #positions)), nil)
        self:SpawnTree(pos)
    end)
end

function map_edge_boss_wood_healing:SpawnTree(point)
    if not self:GetCaster():HasModifier("modifier_fort_treant_sleep_animation") then return end
    local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_furion/furion_sprout.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleControl( nFXIndex, 0, point )
    ParticleManager:SetParticleControl( nFXIndex, 1, Vector( 0.0, r, 0.0 ) )
    ParticleManager:ReleaseParticleIndex( nFXIndex )
    
    for i = 1,3 do
        CreateTempTree( point + RandomVector(50), 720 )
    end
    for i = 1,3 do
        ResolveNPCPositions( point + RandomVector(50), 64.0 )
    end

    local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_map_edge_boss_wood_healing", {}, point, self:GetCaster():GetTeamNumber(), false)
    if thinker then
        local modifier_map_edge_boss_wood_healing = thinker:FindModifierByName("modifier_map_edge_boss_wood_healing")
        thinker:EmitSound("Hero_Furion.Sprout")
    end
end

function map_edge_boss_wood_healing:OnProjectileHit(target, vLocation)
    if not IsServer() then return end
    local heal_percent = self:GetSpecialValueFor("heal_percent")
    target:Heal(target:GetMaxHealth() * heal_percent * 0.01, self)
end

modifier_map_edge_boss_wood_healing = class({})
function modifier_map_edge_boss_wood_healing:IsHidden() return true end
function modifier_map_edge_boss_wood_healing:IsPurgable() return false end
function modifier_map_edge_boss_wood_healing:IsPurgeException() return false end
function modifier_map_edge_boss_wood_healing:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_furion/furion_sprout_damage_aoe.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(150, 0,0 ))
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(1)
end
function modifier_map_edge_boss_wood_healing:OnIntervalThink()
    if not IsServer() then return end
    local trees = GridNav:GetAllTreesAroundPoint(self:GetParent():GetAbsOrigin(), 150, true)
    if #trees <= 0 then
        self:Destroy()
        return
    end
    local info = 
    {
        EffectName = "particles/units/heroes/hero_treant/treant_leech_seed_projectile.vpcf",
        Ability = self:GetAbility(),
        Target = self:GetCaster(),
        Source = self:GetParent(),
        iMoveSpeed = 1200,
        vSourceLoc = self:GetParent():GetOrigin(),
        bDodgeable = false,
        bProvidesVision = true,
        iVisionRadius = 150,
        iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
    }
    ProjectileManager:CreateTrackingProjectile( info )
end