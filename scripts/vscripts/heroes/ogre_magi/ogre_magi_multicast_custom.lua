LinkLuaModifier( "modifier_ogre_magi_multicast_custom", "heroes/ogre_magi/ogre_magi_multicast_custom", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ogre_magi_multicast_custom_use", "heroes/ogre_magi/ogre_magi_multicast_custom", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ogre_magi_multihit_haste", "heroes/ogre_magi/ogre_magi_multicast_custom", LUA_MODIFIER_MOTION_NONE )

ogre_magi_multicast_custom = class({})

function ogre_magi_multicast_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ogre_magi_multicast_30lvl"
    end
    return "ogre_magi_multicast"
end

function ogre_magi_multicast_custom:Precache( context )
    PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_multicast.vpcf", context )
    PrecacheResource( "particle", "particles/ogre_magi_boss/multihit/multihit.vpcf", context )
end

function ogre_magi_multicast_custom:GetIntrinsicModifierName()
	return "modifier_ogre_magi_multicast_custom"
end

modifier_ogre_magi_multicast_custom = class({})

modifier_ogre_magi_multicast_custom.one_target = 
{
	["ogre_magi_fireblast_custom"] = true,
	["ogre_magi_unrefined_fireblast"] = true,
	["ogre_magi_unrefined_fireblast_custom"] = true,
}

modifier_ogre_magi_multicast_custom.item_exceptions =
{
	["item_spirit_vessel"] = true,
	["item_urn_of_shadows"] = true,
	["item_holy_locket"] = true,
	["item_moon_shard_lua"] = true,
	["item_harpoon"] = true,
}

function modifier_ogre_magi_multicast_custom:IsPurgable()
	return false
end

function modifier_ogre_magi_multicast_custom:IsHidden()
	return true
end

function modifier_ogre_magi_multicast_custom:DeclareFunctions()
	return
    {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
        MODIFIER_EVENT_ON_ATTACK,
	}
end

function modifier_ogre_magi_multicast_custom:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
end

function modifier_ogre_magi_multicast_custom:CustomOnAttack(params)
    if not IsServer() then return end
    if params.attacker == self:GetParent() then
        if not self:GetAbility():bIsUpgraded() then return end
        if self:GetParent():PassivesDisabled() then return end
        if self:GetCaster().attack_multihit then return end
        local chance_2 = self:GetAbility():GetSpecialValueFor( "multicast_2_times" )
        local chance_3 = self:GetAbility():GetSpecialValueFor( "multicast_3_times" )
        local chance_4 = self:GetAbility():GetSpecialValueFor( "multicast_4_times" )
        local strength_mult = self:GetAbility():GetSpecialValueFor("strength_mult")
        if strength_mult > 0 then
            if chance_2 > 0 then
                chance_2 = chance_2 + (self:GetCaster():GetStrength() * strength_mult)
            end
            if chance_3 > 0 then
                chance_3 = chance_3 + (self:GetCaster():GetStrength() * strength_mult)
            end
            if chance_4 > 0 then
                chance_4 = chance_4 + (self:GetCaster():GetStrength() * strength_mult)
            end
        end
        local multicast_multi = 0
        if RollPseudoRandomPercentage(chance_4, 55, self:GetParent()) then 
            multicast_multi = 3 
        else 
            if RollPseudoRandomPercentage(chance_3, 54, self:GetParent()) then 
                multicast_multi = 2 
            else 
                if RollPseudoRandomPercentage(chance_2, 53, self:GetParent()) then
                    multicast_multi = 1 
                end
            end
        end
        if multicast_multi > 0 then
            local heroes = FindUnitsInRadius(self:GetParent():GetTeamNumber(), params.target:GetAbsOrigin(), nil, 850, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_ANY_ORDER, false)
            local creeps = FindUnitsInRadius(self:GetParent():GetTeamNumber(), params.target:GetAbsOrigin(), nil, 850, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_ANY_ORDER, false)
            local random_target = nil
            if #heroes > 0 then
                random_target = heroes[RandomInt(1, #heroes)]
            elseif #creeps > 0 then
                random_target = creeps[RandomInt(1, #creeps)]
            end
            if random_target then
                random_target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ogre_magi_multihit_haste", {count = multicast_multi})
                local sound = math.min( multicast_multi-1, 3 )
                local sound_cast = "Hero_OgreMagi.Fireblast.x" .. sound
                if sound>0 then
                    random_target:EmitSound(sound_cast)
                end
            end
        end
    end
end

function modifier_ogre_magi_multicast_custom:OnAbilityFullyCast( params )
    if params.unit ~= self.parent then return end
    if params.ability == self.ability then return end
    if self.parent:PassivesDisabled() then return end
    if self.item_exceptions[params.ability:GetName()] then return end
    if not params.ability:IsItem() then return end
    local selt_target = false --(params.ability:GetAbilityName() == "ogre_magi_smash" or params.ability:GetAbilityName() == "ogre_magi_bloodlust_custom") and IsSoloMode()
    local target = params.target
    local point = nil
    if not params.ogre_magi_fireblast_upgrade then
        if not selt_target then
            if not target then return end
            if bit.band( params.ability:GetBehaviorInt(), DOTA_ABILITY_BEHAVIOR_POINT ) ~= 0 then return end
            if bit.band( params.ability:GetBehaviorInt(), DOTA_ABILITY_BEHAVIOR_OPTIONAL_UNIT_TARGET ) ~= 0 then return end
        end
    end
    if selt_target  then
        target = self.parent
    end
    local multicast_multi = 1
    local strength_mult = self.ability:GetSpecialValueFor("strength_mult")
    local chance_2 = self.ability:GetSpecialValueFor("multicast_2_times")
    if chance_2 > 0 then
        chance_2 = chance_2 + (self:GetCaster():GetStrength() * strength_mult) 
    end
    local chance_3 = self.ability:GetSpecialValueFor("multicast_3_times")
    if chance_3 > 0 then
        chance_3 = chance_3 + (self:GetCaster():GetStrength() * strength_mult) 
    end
    local chance_4 = self.ability:GetSpecialValueFor("multicast_4_times")
    if chance_4 > 0 then
        chance_4 = chance_4 + (self:GetCaster():GetStrength() * strength_mult) 
    end
    local roll_multicast_4 = RollPseudoRandomPercentage(chance_4, DOTA_PSEUDO_RANDOM_OGRE_ITEM_MULTICAST, self.parent)
    local roll_multicast_3 = RollPseudoRandomPercentage(chance_3, DOTA_PSEUDO_RANDOM_OGRE_ITEM_MULTICAST, self.parent)
    local roll_multicast_2 = RollPseudoRandomPercentage(chance_2, DOTA_PSEUDO_RANDOM_OGRE_ITEM_MULTICAST, self.parent)
    if roll_multicast_4 then
        multicast_multi = 4
    elseif roll_multicast_3 then
        multicast_multi = 3
    elseif roll_multicast_2 then
        multicast_multi = 2
    end
    local delay = params.ability:GetSpecialValueFor( "multicast_delay" ) or 0
    local single = self.one_target[params.ability:GetAbilityName()] or false
    if multicast_multi == 1 then return end
    if point == nil then 
        self.parent:AddNewModifier( self.parent, self.ability, "modifier_ogre_magi_multicast_custom_use", { ability = params.ability:entindex(), target = target:entindex(), multicast = multicast_multi, delay = delay, single = single, } )
    else 
        self.parent:AddNewModifier( self.parent, self.ability, "modifier_ogre_magi_multicast_custom_use", { ability = params.ability:entindex(), x = point.x, y = point.y, z = point.z, multicast = multicast_multi, delay = delay, single = single, } )
    end
end

function modifier_ogre_magi_multicast_custom:GetMultiCastCount()
    local multicast_multi = 0
    local strength_mult = self.ability:GetSpecialValueFor("strength_mult")
    local chance_2 = self.ability:GetSpecialValueFor("multicast_2_times")
    if chance_2 > 0 then
        chance_2 = chance_2 + (self:GetCaster():GetStrength() * strength_mult) 
    end
    local chance_3 = self.ability:GetSpecialValueFor("multicast_3_times")
    if chance_3 > 0 then
        chance_3 = chance_3 + (self:GetCaster():GetStrength() * strength_mult) 
    end
    local chance_4 = self.ability:GetSpecialValueFor("multicast_4_times")
    if chance_4 > 0 then
        chance_4 = chance_4 + (self:GetCaster():GetStrength() * strength_mult) 
    end
    local roll_multicast_4 = RollPseudoRandomPercentage(chance_4, DOTA_PSEUDO_RANDOM_OGRE_ITEM_MULTICAST, self.parent)
    local roll_multicast_3 = RollPseudoRandomPercentage(chance_3, DOTA_PSEUDO_RANDOM_OGRE_ITEM_MULTICAST, self.parent)
    local roll_multicast_2 = RollPseudoRandomPercentage(chance_2, DOTA_PSEUDO_RANDOM_OGRE_ITEM_MULTICAST, self.parent)
    if roll_multicast_4 then
        multicast_multi = 4
    elseif roll_multicast_3 then
        multicast_multi = 3
    elseif roll_multicast_2 then
        multicast_multi = 2
    end
    if multicast_multi > 0 then
        self:PlayEffects( multicast_multi + 1 )
    end
    return multicast_multi
end

function modifier_ogre_magi_multicast_custom:PlayEffects( value )
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_ogre_magi/ogre_magi_multicast.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( value, counter_speed, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	local sound = math.min( value-1, 3 )
	local sound_cast = "Hero_OgreMagi.Fireblast.x" .. sound
	if sound>0 then
		self:GetParent():EmitSound(sound_cast)
	end
end

modifier_ogre_magi_multicast_custom_use = class({})

function modifier_ogre_magi_multicast_custom_use:IsHidden()
	return true
end

function modifier_ogre_magi_multicast_custom_use:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_ogre_magi_multicast_custom_use:IsPurgable()
	return false
end

function modifier_ogre_magi_multicast_custom_use:RemoveOnDeath()
	return false
end

function modifier_ogre_magi_multicast_custom_use:OnCreated( kv )
	if not IsServer() then return end
    self.parent = self:GetParent()
	self.caster = self:GetParent()
	self.ability = EntIndexToHScript( kv.ability )
	self.point = nil 
	self.target = nil 
	if kv.target then 
		self.target = EntIndexToHScript( kv.target )
	else 
		self.point = Vector(kv.x, kv.y, kv.z)
	end
	self.multicast = kv.multicast
	self.delay = kv.delay
	self.single = kv.single==1
	self.buffer_range = 600
	self:SetStackCount( self.multicast )
	self.casts = 0
	if self.multicast==1 then
		self:Destroy()
		return
	end
	self.targets = {}
	self.no_target = 0

	if self.target ~= nil then 
		if self.ability:GetAbilityName() ~= "ogre_magi_ignite_custom" then
			self.targets[self.target] = true
		end
		if self:GetCaster() == self.target then 
			self.no_target = 1
		end
		self.radius = self.ability:GetCastRange( self.target:GetOrigin(), self.target ) + self.buffer_range
		self.target_team = DOTA_UNIT_TARGET_TEAM_FRIENDLY
		if self.target:GetTeamNumber()~=self.caster:GetTeamNumber() then
			self.target_team = DOTA_UNIT_TARGET_TEAM_ENEMY
		end
	end

	self.target_type = self.ability:GetAbilityTargetType()
	if self.target_type==DOTA_UNIT_TARGET_CUSTOM then
		self.target_type = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
	end
	self.target_flags = DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE
	if bit.band( self.ability:GetAbilityTargetFlags(), DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES ) ~= 0 then
		self.target_flags = self.target_flags + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
	end
	self:PlayEffects( self.multicast )
	self:StartIntervalThink( self.delay )
end

function modifier_ogre_magi_multicast_custom_use:OnIntervalThink()
	local current_target = nil

	if self.no_target == 1 then 
		if not self.ability:IsItem() then 
			self.ability:OnSpellStart(true)
		end
	else 
		if self.single then
			current_target = self.target
		else
			local units = FindUnitsInRadius( self.caster:GetTeamNumber(), self.caster:GetOrigin(), nil, self.radius, self.target_team, self.target_type, self.target_flags, FIND_ANY_ORDER, false )
			for _,unit in pairs(units) do
				if not self.targets[unit] then
					local filter = false    
					if self.ability.CastFilterResultTarget then
						filter = self.ability:CastFilterResultTarget( unit ) == UF_SUCCESS
					else
						filter = true
					end
					if filter then
						if #units > 1 and self.ability:GetAbilityName() ~= "ogre_magi_ignite_custom" then
							self.targets[unit] = true
						end
						current_target = unit
						break
					end
				end
			end
			if not current_target then
				self:StartIntervalThink( -1 )
				self:Destroy()
				return
			end
		end

        if self.ability:IsItem() and self.ability:GetAbilityName() == "item_hand_of_midas_lua" then
			self.ability:OnSpellStart(current_target) 
		elseif self.ability:IsItem() then
			self.caster:SetCursorCastTarget( current_target )
			self.ability:OnSpellStart()
		else
			if self.point ~= nil then 
				self.ability:OnSpellStart(nil, nil, self.point)
			else 
				self.ability:OnSpellStart(current_target)
			end
		end
	end

	self.casts = self.casts + 1
	if self.casts>=(self.multicast-1) then
		self:StartIntervalThink( -1 )
		self:Destroy()
	end
end

function modifier_ogre_magi_multicast_custom_use:PlayEffects( value )
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_ogre_magi/ogre_magi_multicast.vpcf", PATTACH_OVERHEAD_FOLLOW, self.caster )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( value, counter_speed, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	local sound = math.min( value-1, 3 )
	local sound_cast = "Hero_OgreMagi.Fireblast.x" .. sound
	if sound>0 then
		self.caster:EmitSound(sound_cast)
	end
end

modifier_ogre_magi_multihit_haste = class({})
function modifier_ogre_magi_multihit_haste:IsHidden() return true end
function modifier_ogre_magi_multihit_haste:IsPurgable() return false end
function modifier_ogre_magi_multihit_haste:IsPurgeException() return false end

function modifier_ogre_magi_multihit_haste:OnCreated(params)
    if not IsServer() then return end
    self.count = params.count
    self:StartIntervalThink(0.6-FrameTime())
end

function modifier_ogre_magi_multihit_haste:OnIntervalThink()
    if not IsServer() then return end
    self.count = self.count - 1
    self:GetCaster().attack_multihit = true
    self:GetCaster():PerformAttack(self:GetParent(), true, true, true, true, false, false, true)
    self:GetCaster().attack_multihit = nil
    local particle = ParticleManager:CreateParticle("particles/ogre_magi_boss/multihit/multihit.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    ParticleManager:ReleaseParticleIndex(particle)
    if self.count <= 0 then
        self:Destroy()
    end
end