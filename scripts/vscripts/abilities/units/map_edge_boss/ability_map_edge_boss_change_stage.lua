LinkLuaModifier( "modifier_ability_map_edge_boss_change_stage", "abilities/units/map_edge_boss/ability_map_edge_boss_change_stage.lua", LUA_MODIFIER_MOTION_NONE )

ability_map_edge_boss_change_stage = class({})

function ability_map_edge_boss_change_stage:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {duration = 3})
	local fv = self:GetCaster():GetForwardVector()
	local pos = self:GetCaster():GetAbsOrigin()

	local position_r = RotatePosition(Vector(0,0,0), QAngle(0,60,0), fv)
	local hand_r = CreateUnitByName("npc_map_edge_boss_hand_r", pos + position_r * 400, false, nil, nil, self:GetCaster():GetTeamNumber())
	hand_r:AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {})
	hand_r:AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {})
	hand_r:SetForwardVector(fv)
	local position_l = RotatePosition(Vector(0,0,0), QAngle(0,-60,0), fv)
	local hand_l = CreateUnitByName("npc_map_edge_boss_hand_l", pos + position_l * 400, false, nil, nil, self:GetCaster():GetTeamNumber())
	hand_l:AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {})
	hand_l:AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {})
	hand_l:SetForwardVector(fv)

	local mod = self:GetCaster():FindModifierByName("modifier_ability_map_edge_boss_change_stage")

	mod.hand_r = hand_r
	mod.hand_l = hand_l
end

function ability_map_edge_boss_change_stage:GetIntrinsicModifierName()
	return "modifier_ability_map_edge_boss_change_stage"
end

function ability_map_edge_boss_change_stage:OnOwnerDied()
	map_edge.IsStashUnlocked = true
	send_nolimit_notification("#edge_unlock_stash")
	-- Timers:CreateTimer(map_edge.BossRespawnTimer,function()
	-- 	map_edge:SpawnEdgeBoss()
	-- end)
end

modifier_ability_map_edge_boss_change_stage = class({})
function modifier_ability_map_edge_boss_change_stage:IsHidden() return true end
function modifier_ability_map_edge_boss_change_stage:IsDebuff() return false end
function modifier_ability_map_edge_boss_change_stage:IsPurgable() return false end
function modifier_ability_map_edge_boss_change_stage:IsPurgeException() return false end
function modifier_ability_map_edge_boss_change_stage:IsStunDebuff() return false end
function modifier_ability_map_edge_boss_change_stage:RemoveOnDeath() return true end
function modifier_ability_map_edge_boss_change_stage:DestroyOnExpire() return false end

function modifier_ability_map_edge_boss_change_stage:OnCreated()
	if not IsServer() then return end
    self.spawn_point = self:GetParent():GetAbsOrigin()
	self:GetParent():SetForwardVector(Vector(0,-90,0))
	self.damage_taken = {}
	self.ability_map_edge_boss_hit = self:GetParent():FindAbilityByName("ability_map_edge_boss_hit")
	self.ability_map_edge_boss_roar = self:GetParent():FindAbilityByName("ability_map_edge_boss_roar")
    if not self.particle then
    local particle = ParticleManager:CreateParticle("particles/boss_ground_damage/furion_sprout_damage_aoe.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
        ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin() + Vector(0,0,25))
        ParticleManager:SetParticleControl(particle, 1, Vector(600, 0,0 ))
        self:AddParticle(particle, false, false, -1, false, false)
        self.particle = particle
    end
	self:StartIntervalThink(0.2)
end

function modifier_ability_map_edge_boss_change_stage:OnIntervalThink()
	if not self:GetParent():IsAlive() then
        self:Destroy()
        return 
    end
    if self.particle then
        ParticleManager:SetParticleControl(self.particle, 0, self:GetParent():GetAbsOrigin() + Vector(0,0,25))
    end
    local distance_to_spawn = (self.spawn_point - self:GetParent():GetAbsOrigin()):Length2D()
    if distance_to_spawn > 300 then
        self:GetParent():SetAbsOrigin(self.spawn_point)
    end
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_FARTHEST, false)
	if #units > 0 then

		if not self.ignore_head then
			if self.ability_map_edge_boss_hit:IsFullyCastable() then
				self:GetCaster():CastAbilityNoTarget(self.ability_map_edge_boss_hit, -1)
				print("cast hit")
				self.ignore_head = true
				Timers:CreateTimer(5,function()
					self.ignore_head = false
				end)
				return
			end
			if self.ability_map_edge_boss_roar:IsFullyCastable() then
				self:GetCaster():CastAbilityNoTarget(self.ability_map_edge_boss_roar, -1)
				print("cast roar")
				self.ignore_head = true
				Timers:CreateTimer(2.5,function()
					self.ignore_head = false
				end)
				return
			end
		end

		local free_hand
		if (self.hand_r and not self.hand_r.casting and not self.hand_r.grabbed) then 
			free_hand = self.hand_r
		end
		if (self.hand_l and not self.hand_l.casting and not self.hand_l.grabbed) then
			free_hand = self.hand_l
		end

		local grab_lock = false
		if self.hand_r and self.hand_r.grabbed or hand_l and self.hand_l.grabbed then
			grab_lock = true
		end

		if free_hand then
			if self:GetParent():GetHealthPercent() < 50 and not free_hand.grabbed and not grab_lock then
				local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), free_hand:GetAbsOrigin(), nil, 500, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_FARTHEST, false)
				if #units > 0 then
					local target = units[RandomInt(1, #units)]
					free_hand:CastAbilityOnTarget(target, free_hand:FindAbilityByName("ability_map_edge_boss_hand_grab_enemy"), -1)
					free_hand.grabbed = true
					free_hand.grabbed_unit = target
					print("cast grab")
					Timers:CreateTimer(20,function()
						free_hand.grabbed = false
					end)
					return
				end
			end
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), free_hand:GetAbsOrigin(), nil, 500, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_FARTHEST, false)
			if #units > 0 then
				free_hand:CastAbilityOnPosition(units[RandomInt(1, #units)]:GetAbsOrigin(), free_hand:FindAbilityByName("ability_map_edge_boss_hand_smash"), -1)
				free_hand.casting = true
				print("cast smash")
				Timers:CreateTimer(5,function()
					free_hand.casting = false
				end)
			end
		end
	end
end

function modifier_ability_map_edge_boss_change_stage:OnDestroy()
	if not IsServer() then return end
	if self.hand_l and not self.hand_l:IsNull() then
		if self.hand_l.grabbed and self.hand_l.grabbed_unit then
			self.hand_l.grabbed_unit:RemoveModifierByName("modifier_ability_map_edge_boss_hand_grab_enemy_debuff")
		end
		Timers:CreateTimer(FrameTime(),function()
			self.hand_l:Kill(nil,nil)
			self.hand_l = nil
		end)
	end
	if self.hand_r and not self.hand_r:IsNull() then
		if self.hand_r.grabbed and self.hand_r.grabbed_unit then
			self.hand_r.grabbed_unit:RemoveModifierByName("modifier_ability_map_edge_boss_hand_grab_enemy_debuff")
		end
		Timers:CreateTimer(FrameTime(),function()
			self.hand_r:Kill(nil,nil)
			self.hand_r = nil
		end)
	end
end

function modifier_ability_map_edge_boss_change_stage:DeclareFunctions()
	return 
    {
		MODIFIER_PROPERTY_MIN_HEALTH,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_ABSORB_SPELL
	}
end

function modifier_ability_map_edge_boss_change_stage:GetAbsorbSpell(data)
	if data.ability:GetCaster():GetTeam() == self:GetParent():GetTeam() then return end
	
	local particle = ParticleManager:CreateParticle("particles/items_fx/immunity_sphere.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(particle)

	self:GetCaster():EmitSound("DOTA_Item.LinkensSphere.Activate")

	return 1
end

function modifier_ability_map_edge_boss_change_stage:CheckState()
	if not IsServer() then return end
	return {
		[MODIFIER_STATE_ROOTED] = true
	}
end

function modifier_ability_map_edge_boss_change_stage:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if not self:GetParent().stage_changed and self:GetParent():GetHealthPercent() < 70 then
			self:GetParent().stage_changed = true
			self:GetAbility():OnSpellStart()
		end
		if self.damage_taken[data.attacker] ~= nil then
			self.damage_taken[data.attacker] = self.damage_taken[data.attacker] + data.damage
		else
			self.damage_taken[data.attacker] = data.damage
		end
		self:GetParent().last_take_damage = GameRules:GetGameTime()
	end
end

function modifier_ability_map_edge_boss_change_stage:GetMinHealth()
	if not self:GetParent().stage_changed then
		return self:GetParent():GetMaxHealth() * 0.68
	end
end

function modifier_ability_map_edge_boss_change_stage:GetModifierIncomingDamage_Percentage(data)
	if (data.attacker:GetAbsOrigin() - data.target:GetAbsOrigin()):Length2D() > 600 then
		ApplyDamage({
			victim = data.attacker,
			attacker = data.target,
			damage = data.original_damage,
			damage_type = data.damage_type,
			damage_flags = DOTA_DAMAGE_FLAG_REFLECTION,
		})
		return -9999
	end
	if data.original_damage > 100000 then
		return -99999
	end
end