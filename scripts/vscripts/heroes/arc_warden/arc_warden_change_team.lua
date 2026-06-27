LinkLuaModifier( "modifier_arc_warden_change_team", "heroes/arc_warden/arc_warden_change_team.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_change_team_control", "heroes/arc_warden/arc_warden_change_team.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_change_team_instic", "heroes/arc_warden/arc_warden_change_team.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_ward_protection", "heroes/arc_warden/arc_warden_change_team.lua", LUA_MODIFIER_MOTION_NONE )

arc_warden_change_team = class({})

function arc_warden_change_team:Precache(context)
	PrecacheResource("particle", "particles/change_team/radiantv1_effect.vpcf", context)
	PrecacheResource("particle", "particles/change_team/dire_v1_effect.vpcf", context)
end

function arc_warden_change_team:IsStealable()
	return false
end

function arc_warden_change_team:IsRefreshable()
	return false
end

function arc_warden_change_team:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

function arc_warden_change_team:OnSpellStart()
	ProjectileManager:ProjectileDodge(self:GetCaster())
	local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_arc_warden/arc_warden_tempest_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	ParticleManager:SetParticleControlEnt(particle, 0, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(particle)
	if self:GetCaster():HasModifier("modifier_arc_warden_change_team_control") then
		self:GetCaster():RemoveModifierByName("modifier_arc_warden_change_team_control")
		return
	end
	self:GetCaster():StartGesture(ACT_DOTA_SPAWN)
	local team = self:GetCaster():GetTeamNumber() == DOTA_TEAM_BADGUYS and DOTA_TEAM_GOODGUYS or DOTA_TEAM_BADGUYS

	if team == DOTA_TEAM_BADGUYS then
        self:GetCaster():EmitSound("Hero_ArcWarden.ChangeTeam.Dire")
	else
		self:GetCaster():EmitSound("Hero_ArcWarden.ChangeTeam.Radiant")
	end

    local hero = self:GetCaster()
	local reliable_gold = PlayerResource:GetReliableGold(hero:GetPlayerID())
	local unreliable_gold = PlayerResource:GetUnreliableGold(hero:GetPlayerID())

    local abi = self
    hero:SetTeam(team)
	PlayerResource:SetCustomTeamAssignment(hero:GetPlayerID(), team)

    local wards_check = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_ALL, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_CLOSEST, false )
    for _, ward in pairs(wards_check) do
        if (ward:GetUnitName() == "npc_dota_observer_wards" or ward:GetUnitName() == "npc_dota_sentry_wards") and ward:GetPlayerOwnerID() == self:GetCaster():GetPlayerOwnerID() then
            ward:SetTeam(team)
            ward:AddNewModifier(hero, abi, "modifier_arc_warden_ward_protection", {})
        end 
    end

	hero:AddNewModifier(hero, abi, "modifier_arc_warden_change_team", {})
    local tempest = hero:GetTempest()
	if tempest and not tempest:IsNull() then
		tempest:SetTeam(team)
		tempest:Kill(nil, nil)
    end
	hero:AddNewModifier(hero, abi, "modifier_arc_warden_change_team_control", {})
	self:EndCooldown()
	hero:SpendGold(hero:GetGold(), DOTA_ModifyGold_Unspecified)
	hero:ModifyGold(unreliable_gold, false, DOTA_ModifyGold_Unspecified)
	hero:ModifyGold(reliable_gold, true, DOTA_ModifyGold_Unspecified)
end

modifier_arc_warden_change_team = class({})
function modifier_arc_warden_change_team:IsHidden() return true end
function modifier_arc_warden_change_team:IsDebuff() return false end
function modifier_arc_warden_change_team:IsPurgable() return false end
function modifier_arc_warden_change_team:IsPurgeException() return false end
function modifier_arc_warden_change_team:IsStunDebuff() return false end
function modifier_arc_warden_change_team:RemoveOnDeath() return false end
function modifier_arc_warden_change_team:DestroyOnExpire() return false end

function modifier_arc_warden_change_team:OnCreated()
	if not IsServer() then return end
end

function modifier_arc_warden_change_team:OnStackCountChanged(StackCount)
	-- if not IsServer() then return end
	-- if self:GetParent():HasModifier("modifier_arc_warden_tempest_absorb_buff") then return end
	-- if self:GetStackCount() == 6 then 
	-- 	self:GetParent():SetModel("models/arc_neutral/arc_neutral.vmdl") 
	-- 	self:GetParent():SetOriginalModel("models/arc_neutral/arc_neutral.vmdl") 
	-- elseif self:GetStackCount() == 2 or self:GetStackCount() == 3 then
	-- 	self:GetParent():SetModel("models/arc_neutral/arc_default.vmdl") 
	-- 	self:GetParent():SetOriginalModel("models/arc_neutral/arc_default.vmdl") 
	-- end
end

function modifier_arc_warden_change_team:OnDestroy()
	-- if not IsServer() then return end
	-- if self:GetParent():HasModifier("modifier_arc_warden_tempest_absorb_buff") then return end
	-- if self:GetStackCount() == DOTA_TEAM_CUSTOM_1 then
	-- 	self:GetParent():SetModel("models/arc_neutral/arc_neutral.vmdl") 
	-- 	self:GetParent():SetOriginalModel("models/arc_neutral/arc_neutral.vmdl")
	-- elseif self:GetStackCount() == 2 or self:GetStackCount() == 3 then
	-- 	self:GetParent():SetModel("models/arc_neutral/arc_default.vmdl") 
	-- 	self:GetParent():SetOriginalModel("models/arc_neutral/arc_default.vmdl") 
	-- end
end

modifier_arc_warden_change_team_control = class({})
function modifier_arc_warden_change_team_control:IsHidden() return false end
function modifier_arc_warden_change_team_control:IsDebuff() return false end
function modifier_arc_warden_change_team_control:IsPurgable() return false end
function modifier_arc_warden_change_team_control:IsPurgeException() return false end
function modifier_arc_warden_change_team_control:IsStunDebuff() return false end
function modifier_arc_warden_change_team_control:RemoveOnDeath() return false end
function modifier_arc_warden_change_team_control:DestroyOnExpire() return true end
function modifier_arc_warden_change_team_control:GetTexture() return "arc_warden_samost" end

-- function modifier_arc_warden_change_team_control:OnCreated()
-- 	if not IsServer() then return end
-- 	if self:GetParent():GetTeam() == DOTA_TEAM_BADGUYS then
-- 		local particle = ParticleManager:CreateParticle("particles/change_team/dire_v1_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
-- 		self:AddParticle(particle, false, false, -1, false, false)
-- 		self:GetCaster():SetRenderColor(0, 0, 190)
-- 		local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_tempest_eyes.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
-- 		ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_head", self:GetParent():GetAbsOrigin(), true)
-- 		self:AddParticle(pcf, false, false, -1, false, false)
-- 		local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_tempest_buff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
-- 		self:AddParticle(pcf, false, false, -1, false, false)
-- 	elseif self:GetParent():GetTeam() == DOTA_TEAM_GOODGUYS then
-- 		local particle = ParticleManager:CreateParticle("particles/change_team/radiantv1_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
-- 		self:AddParticle(particle, false, false, -1, false, false)
-- 	end
-- end

function modifier_arc_warden_change_team_control:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_EVENT_ON_RESPAWN
	}
end

function modifier_arc_warden_change_team_control:OnRemoved()
	if not IsServer() then return end
	self:GetAbility():SetActivated(true)
	self:GetAbility():UseResources(false, false, false, true)

	local team = self:GetCaster():GetTeamNumber() == DOTA_TEAM_BADGUYS and DOTA_TEAM_GOODGUYS or DOTA_TEAM_BADGUYS
	self:GetCaster():SetRenderColor(255, 255, 255)
	self:GetAbility():SetActivated(true)
	self:GetAbility():StartCooldown(self:GetAbility():GetSpecialValueFor("cooldown"))
	-- self:GetCaster():ChangeTeam(DOTA_TEAM_CUSTOM_1)
	local hero = self:GetCaster()
	local reliable_gold = PlayerResource:GetReliableGold(hero:GetPlayerID())
	local unreliable_gold = PlayerResource:GetUnreliableGold(hero:GetPlayerID())
	self:GetCaster():SetTeam(team)
	PlayerResource:SetCustomTeamAssignment(self:GetCaster():GetPlayerID(), team)
    local wards_check = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_ALL, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_CLOSEST, false )
    for _, ward in pairs(wards_check) do
        if (ward:GetUnitName() == "npc_dota_observer_wards" or ward:GetUnitName() == "npc_dota_sentry_wards") and ward:GetPlayerOwnerID() == self:GetCaster():GetPlayerOwnerID() then
            ward:SetTeam(team)
            ward:AddNewModifier(hero, self:GetAbility(), "modifier_arc_warden_ward_protection", {})
        end 
    end
	local tempest = self:GetCaster():GetTempest()
	if tempest and not tempest:IsNull() then
		tempest:SetTeam(team)
		tempest:Kill(nil, nil)
	end

	hero:SpendGold(hero:GetGold(), DOTA_ModifyGold_Unspecified)
	hero:ModifyGold(unreliable_gold, false, DOTA_ModifyGold_Unspecified)
	hero:ModifyGold(reliable_gold, true, DOTA_ModifyGold_Unspecified)
end

modifier_arc_warden_ward_protection = class({})
function modifier_arc_warden_ward_protection:IsHidden() return true end
function modifier_arc_warden_ward_protection:IsDebuff() return false end
function modifier_arc_warden_ward_protection:IsPurgable() return false end
function modifier_arc_warden_ward_protection:IsPurgeException() return false end
function modifier_arc_warden_ward_protection:RemoveOnDeath() return true end
function modifier_arc_warden_ward_protection:DestroyOnExpire() return true end

function modifier_arc_warden_ward_protection:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_GOLD_BOUNTY_CREEP,
        MODIFIER_PROPERTY_EXP_RATE_BOOST,
    }
end

function modifier_arc_warden_ward_protection:GetModifierGoldBountyCreep()
    return 0
end

function modifier_arc_warden_ward_protection:GetModifierExpRateBoost()
    return 0
end