LinkLuaModifier( "modifier_furion_sprout_lua_thinker", "heroes/furion/furion_sprout_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_furion_sprout_lua_tree_move", "heroes/furion/furion_sprout_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_furion_sprout_lua", "heroes/furion/furion_sprout_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_furion_sprout_healing_lua", "heroes/furion/furion_sprout_lua.lua", LUA_MODIFIER_MOTION_NONE )

furion_sprout_lua = class({})

function furion_sprout_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "furion_sprout_30lvl"
    end
    return "furion_sprout"
end

function furion_sprout_lua:OnSpellStart()
	self.duration = self:GetSpecialValueFor( "duration" )
	self.radius = 150
	self.vision_range = self:GetSpecialValueFor( "vision_range" )
	if self:bIsUpgraded() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_furion_sprout_lua_tree_move", {duration = self.duration})
	end
    EmitSoundOn( "Hero_Furion.Sprout", self:GetCaster() )
	AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), self:GetSpecialValueFor("vision_range"), self.duration, true)
	local hTarget = self:GetCursorTarget()
	local vTargetPosition = nil
	if hTarget == nil or ( hTarget ~= nil and ( not hTarget:TriggerSpellAbsorb( self ) ) ) then
		if hTarget ~= nil then 
			vTargetPosition = hTarget:GetOrigin()
		else
			vTargetPosition = self:GetCursorPosition()
		end

		local radius = self:GetSpecialValueFor("sprout_damage_radius")
		local damage = self:GetSpecialValueFor("sprout_damage")
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), vTargetPosition, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			ApplyDamage({
				victim = unit,
				attacker = self:GetCaster(),
				damage = damage,
				damage_type = DAMAGE_TYPE_MAGICAL,
				damage_flags = DOTA_DAMAGE_FLAG_NONE,
				ability = self
			})
		end

		for i=1,8 do 
			local pos = RotatePosition(Vector(0, 0, 0), QAngle(0, 360/8 * i, 0), Vector(0, self.radius, 0))
			local counter = self:GetSpecialValueFor( "duration" )
			local tree = CreateTempTree( pos + vTargetPosition, self.duration )
			if self:bIsUpgraded() then
				Timers:CreateTimer(FrameTime(),function()
					counter = counter - FrameTime()
					if counter >= 0 then
						if tree:IsNull() then
							tree = CreateTempTree( pos + vTargetPosition, counter )
						end
						return FrameTime()
					end
				end)
			end
			ResolveNPCPositions( pos + vTargetPosition, 64.0 )
		end

		local trees = GridNav:GetAllTreesAroundPoint(vTargetPosition, self:GetSpecialValueFor("healing_radius"), true)
		for _, tree in pairs(trees) do
			local thinker_pos = tree:GetAbsOrigin()
			local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_furion_sprout_lua_thinker", {duration = self.duration}, thinker_pos, self:GetCaster():GetTeamNumber(), false)
		end
	end
end

modifier_furion_sprout_lua_thinker = class({})
--Classifications template
function modifier_furion_sprout_lua_thinker:IsHidden()
	return true
end

function modifier_furion_sprout_lua_thinker:IsDebuff()
	return false
end

function modifier_furion_sprout_lua_thinker:IsPurgable()
	return false
end

function modifier_furion_sprout_lua_thinker:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_furion_sprout_lua_thinker:IsStunDebuff()
	return false
end

function modifier_furion_sprout_lua_thinker:RemoveOnDeath()
	return true
end

function modifier_furion_sprout_lua_thinker:DestroyOnExpire()
	return true
end

function modifier_furion_sprout_lua_thinker:OnCreated()
	if not IsServer() then
		return
	end
	self.radius = self:GetAbility():GetSpecialValueFor("healing_tree_proximity")
	
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_furion/furion_sprout_healing_aoe.vpcf", PATTACH_POINT, self:GetParent())
	ParticleManager:SetParticleControl(pcf, 0, self:GetParent():GetOrigin())
	ParticleManager:SetParticleControl(pcf, 1, Vector(self.radius, self.radius, self.radius))
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_furion_sprout_lua_thinker:OnDestroy()
	if not IsServer() then
		return
	end
	UTIL_Remove(self:GetParent())
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_furion_sprout_lua_thinker:IsAura()
	return true
end

function modifier_furion_sprout_lua_thinker:GetModifierAura()
	return "modifier_furion_sprout_healing_lua"
end

function modifier_furion_sprout_lua_thinker:GetAuraRadius()
	return self.radius
end

function modifier_furion_sprout_lua_thinker:GetAuraDuration()
	return FrameTime()
end

function modifier_furion_sprout_lua_thinker:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_furion_sprout_lua_thinker:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING
end

function modifier_furion_sprout_lua_thinker:GetAuraSearchFlags()
	return 0
end

modifier_furion_sprout_healing_lua = modifier_furion_sprout_healing_lua or class({})
function modifier_furion_sprout_healing_lua:IsPurgable() return false end
function modifier_furion_sprout_healing_lua:IsPurgeException() return false end
function modifier_furion_sprout_healing_lua:RemoveOnDeath() return true end
function modifier_furion_sprout_healing_lua:IsHidden() return false end

function modifier_furion_sprout_healing_lua:OnCreated(data)
	if not IsServer() then return end
	local ability = self:GetAbility()
	local interval = self:GetAbility():GetSpecialValueFor("sprout_heal_interval")
	self.heal = self:GetAbility():GetSpecialValueFor("sprout_heal_per_second") / interval
	self.building_healing_pct = self:GetAbility():GetSpecialValueFor("building_healing_pct") / 100
	self:StartIntervalThink(interval)
end

function modifier_furion_sprout_healing_lua:OnIntervalThink()
	local parent = self:GetParent()
	if parent:IsBuilding() then
		parent:HealWithParams(self.heal * self.building_healing_pct, self:GetCaster(), false, true, self:GetAbility(), false)
		SendOverheadEventMessage(self:GetCaster():GetPlayerOwner(), OVERHEAD_ALERT_HEAL, parent, self.heal * self.building_healing_pct, self:GetCaster():GetPlayerOwner())
	else
		parent:HealWithParams(self.heal, self:GetCaster(), false, true, self:GetAbility(), false)
		SendOverheadEventMessage(self:GetCaster():GetPlayerOwner(), OVERHEAD_ALERT_HEAL, parent, self.heal, self:GetCaster():GetPlayerOwner())
	end
end

modifier_furion_sprout_lua = class({})
--Classifications template
function modifier_furion_sprout_lua:IsHidden()
	return false
end

function modifier_furion_sprout_lua:IsDebuff()
	return true
end

function modifier_furion_sprout_lua:IsPurgable()
	return false
end

function modifier_furion_sprout_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_furion_sprout_lua:IsStunDebuff()
	return false
end

function modifier_furion_sprout_lua:RemoveOnDeath()
	return true
end

function modifier_furion_sprout_lua:DestroyOnExpire()
	return true
end

function modifier_furion_sprout_lua:CheckState()
	return {
		[MODIFIER_STATE_TETHERED] = true
	}
end

modifier_furion_sprout_lua_tree_move = class({})
--Classifications template
function modifier_furion_sprout_lua_tree_move:IsHidden()
	return true
end

function modifier_furion_sprout_lua_tree_move:IsDebuff()
	return false
end

function modifier_furion_sprout_lua_tree_move:IsPurgable()
	return false
end

function modifier_furion_sprout_lua_tree_move:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_furion_sprout_lua_tree_move:IsStunDebuff()
	return false
end

function modifier_furion_sprout_lua_tree_move:RemoveOnDeath()
	return true
end

function modifier_furion_sprout_lua_tree_move:DestroyOnExpire()
	return true
end

function modifier_furion_sprout_lua_tree_move:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_furion_sprout_lua_tree_move:CheckState()
	return {
		[MODIFIER_STATE_ALLOW_PATHING_THROUGH_TREES] = true
	}
end

function modifier_furion_sprout_lua_tree_move:OnCreated()
	if not IsServer() then
		return
	end
	self.tbl = {}
	self.last_pos = self:GetParent():GetAbsOrigin()
	self:StartIntervalThink(FrameTime())
end

function modifier_furion_sprout_lua_tree_move:OnIntervalThink()
	if (self.last_pos - self:GetParent():GetAbsOrigin()):Length2D() > 50 then
		if GridNav:IsNearbyTree(self:GetParent():GetAbsOrigin(), 24, false) then
			return
		end
		local tree = CreateTempTree(self:GetParent():GetAbsOrigin(), self:GetRemainingTime())
		table.insert(self.tbl, self:GetParent():GetAbsOrigin())
		self.last_pos = self:GetParent():GetAbsOrigin()
	end
end

function modifier_furion_sprout_lua_tree_move:OnDestroy()
	if not IsServer() then
		return
	end
	for _,pos in pairs(self.tbl) do
		GridNav:DestroyTreesAroundPoint(pos, 10, true)
	end
end