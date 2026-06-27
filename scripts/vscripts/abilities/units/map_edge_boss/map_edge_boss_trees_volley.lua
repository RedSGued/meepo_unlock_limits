LinkLuaModifier("modifier_map_edge_boss_trees_volley", "abilities/map_edge_boss_trees_volley", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_map_edge_boss_trees_volley_position", "abilities/map_edge_boss_trees_volley", LUA_MODIFIER_MOTION_NONE)

map_edge_boss_trees_volley = class({})

function map_edge_boss_trees_volley:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_map_edge_boss_trees_volley", {duration = 5})
end

function map_edge_boss_trees_volley:OnProjectileHit( hTarget, vLocation )
	if not IsServer() then return end
	self.radius = 200
	EmitSoundOnLocationWithCaster( vLocation, "OgreTank.GroundSmash", self:GetCaster() )
	
    local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), vLocation, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_CLOSEST, false )
	for _,enemy in pairs( enemies ) do
		if enemy ~= nil then
			EmitSoundOn( "Hero_Tiny.Tree.Target", enemy )
            ApplyDamage( { victim = enemy, attacker = self:GetCaster(), damage = self:GetSpecialValueFor( "damage" ), damage_type = DAMAGE_TYPE_MAGICAL, ability = self } )
		end
	end
	return true
end

modifier_map_edge_boss_trees_volley = class({})
function modifier_map_edge_boss_trees_volley:IsHidden() return true end
function modifier_map_edge_boss_trees_volley:IsPurgable() return false end
function modifier_map_edge_boss_trees_volley:IsPurgeException() return false end
function modifier_map_edge_boss_trees_volley:OnCreated()
	if not IsServer() then return end
	self:StartIntervalThink(1)
    self:OnIntervalThink()
end

function modifier_map_edge_boss_trees_volley:FindTree()
    local locations = 
    {
        Vector(-7296.37, -5168.84, 128),
        Vector(-7284.68, -4462.97, 128),
        Vector(-7289.61, -3911.12, 128),
        Vector(-5667.38, -6981.24, 128),
        Vector(-5100.5, -7038.99, 128),
        Vector(-4352.77, -7061.25, 128),
    }
    local tree = nil
    for _, loc in pairs(locations) do
        local trees = GridNav:GetAllTreesAroundPoint(loc, 300, false)
        if #trees > 0 then
            tree = trees[1]
            break
        end
    end
    return tree
end

function modifier_map_edge_boss_trees_volley:OnIntervalThink()
	if not IsServer() then return end
    local random_tree = self:FindTree()
    if random_tree == nil then return end
    local random_target = nil
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 2000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, 0, 0, false)
    if #units > 0 then
        random_target = units[1]
    end
    if random_target == nil then return end

    local pos = random_target:GetAbsOrigin()
    local direction = pos - random_tree:GetAbsOrigin()
    direction.z = 0
    local length = direction:Length2D()
    direction = direction:Normalized()
    local speed = length / 2

    CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_map_edge_boss_trees_volley_position", {duration = 2}, pos, self:GetCaster():GetTeamNumber(), false)

    local info = 
    {
        EffectName = "particles/treant_protector_boss/treant_heal/treant_heal_model.vpcf",
        Ability = self:GetAbility(),
        vSpawnOrigin = random_tree:GetAbsOrigin() + Vector(0, 0, 200),
        fStartRadius = 0,
        fEndRadius = 0,
        vVelocity = direction * speed,
        fDistance = length,
        Source = self:GetCaster(),
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
    }

    ProjectileManager:CreateLinearProjectile( info )

    EmitSoundOn( "Hero_Tiny.Tree.Throw", self:GetCaster() )

    if random_tree.CutDown then
        random_tree:CutDown(self:GetCaster():GetTeamNumber())
    else
        GridNav:DestroyTreesAroundPoint(random_tree:GetAbsOrigin(), 10, true)
    end
end

function modifier_map_edge_boss_trees_volley:OnDestroy()
    if not IsServer() then return end
    GridNav:RegrowAllTrees()
end

modifier_map_edge_boss_trees_volley_position = class({})
function modifier_map_edge_boss_trees_volley_position:IsHidden() return true end
function modifier_map_edge_boss_trees_volley_position:IsPurgable() return false end
function modifier_map_edge_boss_trees_volley_position:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_calldown.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl( particle, 0, self:GetParent():GetAbsOrigin() )
	ParticleManager:SetParticleControl( particle, 1, Vector( 200, 0, -200 + 65 ) )
	ParticleManager:SetParticleControl( particle, 2, Vector( 2, 0, 0 ) )
    self:AddParticle( particle, false, false, -1, false, false )
end