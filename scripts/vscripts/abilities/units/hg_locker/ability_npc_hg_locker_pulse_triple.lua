LinkLuaModifier( "modifier_ability_npc_hg_locker_pulse_triple", "abilities/units/hg_locker/ability_npc_hg_locker_pulse_triple.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_hg_locker_pulse_triple_intrin", "abilities/units/hg_locker/ability_npc_hg_locker_pulse_triple.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_hg_locker_pulse_triple_pull", "abilities/units/hg_locker/ability_npc_hg_locker_pulse_triple.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_hg_locker_pulse_triple = class({})

function ability_npc_hg_locker_pulse_triple:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ability_npc_hg_locker_pulse_triple", {duration = self:GetSpecialValueFor("charge_duration") * 3 - FrameTime()})
end

function ability_npc_hg_locker_pulse_triple:GetIntrinsicModifierName()
	return 'modifier_ability_npc_hg_locker_pulse_triple_intrin'
end

modifier_ability_npc_hg_locker_pulse_triple_intrin = class({})
function modifier_ability_npc_hg_locker_pulse_triple_intrin:IsHidden() return true end
function modifier_ability_npc_hg_locker_pulse_triple_intrin:IsDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_triple_intrin:IsPurgable() return false end
function modifier_ability_npc_hg_locker_pulse_triple_intrin:IsPurgeException() return false end
function modifier_ability_npc_hg_locker_pulse_triple_intrin:IsStunDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_triple_intrin:RemoveOnDeath() return false end
function modifier_ability_npc_hg_locker_pulse_triple_intrin:DestroyOnExpire() return false end

function modifier_ability_npc_hg_locker_pulse_triple_intrin:OnCreated()
	if not IsServer() then return end
	self.stage = 70
	if IsInToolsMode() then
		self.stage = 0
	end
end

function modifier_ability_npc_hg_locker_pulse_triple_intrin:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MIN_HEALTH,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

function modifier_ability_npc_hg_locker_pulse_triple_intrin:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if self:GetParent():GetHealthPercent() < (self.stage + 1) then
			self:GetAbility():OnSpellStart()
			self.stage = self.stage - 30
		end
	end
end

function modifier_ability_npc_hg_locker_pulse_triple_intrin:GetMinHealth()
	return max(self.stage * self:GetParent():GetMaxHealth() / 100, 0)
end

function modifier_ability_npc_hg_locker_pulse_triple_intrin:GetModifierIncomingDamage_Percentage(data)
	if (data.attacker:GetAbsOrigin() - data.target:GetAbsOrigin()):Length2D() > 900 then
		ApplyDamage({
			victim = data.attacker,
			attacker = data.target,
			damage = data.original_damage,
			damage_type = data.damage_type,
			damage_flags = DOTA_DAMAGE_FLAG_REFLECTION,
		})
		return -9999
	end
end

modifier_ability_npc_hg_locker_pulse_triple = class({})
function modifier_ability_npc_hg_locker_pulse_triple:IsHidden() return true end
function modifier_ability_npc_hg_locker_pulse_triple:IsDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_triple:IsPurgable() return false end
function modifier_ability_npc_hg_locker_pulse_triple:IsPurgeException() return false end
function modifier_ability_npc_hg_locker_pulse_triple:IsStunDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_triple:RemoveOnDeath() return true end
function modifier_ability_npc_hg_locker_pulse_triple:DestroyOnExpire() return true end

function modifier_ability_npc_hg_locker_pulse_triple:OnCreated()
	if not IsServer() then return end
	self:GetCaster():FindModifierByName("modifier_ability_npc_hg_locker_laser").rotate_angle_increace_speed = 2
	self:GetCaster():StartGestureWithFadeAndPlaybackRate(ACT_DOTA_CAST_ABILITY_1, 3, 1, 8)
	self.pusle_duration = 1
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	self.pcf = ParticleManager:CreateParticle("particles/building_locker/energy_collect_sparks.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 3, Vector(self.radius,self.pusle_duration,4))
	-- self:AddParticle(pcf, false, false, -1, false, false)
	self:StartIntervalThink(4)
end

function modifier_ability_npc_hg_locker_pulse_triple:OnIntervalThink()
	if self.pcf then
		ParticleManager:DestroyParticle(self.pcf, false)
		ParticleManager:ReleaseParticleIndex(self.pcf)
	end
	local parent = self:GetParent()
	-- Timers:CreateTimer(2,function()
		parent:RemoveGesture(ACT_DOTA_CAST_ABILITY_1)
	-- end)
    local pulse = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_generic_ring_lua", {
		end_radius = self.radius, 
		speed = self.radius / self.pusle_duration, 
		target_team = DOTA_UNIT_TARGET_TEAM_ENEMY,
		target_type = DOTA_UNIT_TARGET_HERO
	} )
	pulse:SetCallback( function( enemy )
		enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ability_npc_hg_locker_pulse_triple_pull", {duration = 0.4, push_length = 400 })
	end)
	self:GetCaster():StartGestureWithFadeAndPlaybackRate(ACT_DOTA_CAST_ABILITY_1, 3, 1, 8)
	self.pcf = ParticleManager:CreateParticle("particles/building_locker/energy_collect_sparks.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 3, Vector(self.radius,self.pusle_duration,4))
end

function modifier_ability_npc_hg_locker_pulse_triple:OnDestroy()
	if not IsServer() then return end
	self:GetCaster():FindModifierByName("modifier_ability_npc_hg_locker_laser").rotate_angle_increace_speed = 0
	if self.pcf then
		ParticleManager:DestroyParticle(self.pcf, false)
		ParticleManager:ReleaseParticleIndex(self.pcf)
	end
	-- self:GetCaster():FindAbilityByName("ability_npc_hg_locker_laser"):RefreshIntrinsicModifier()
	local parent = self:GetParent()
	-- Timers:CreateTimer(2,function()
		parent:RemoveGesture(ACT_DOTA_CAST_ABILITY_1)
	-- end)
    local pulse = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_generic_ring_lua", {
		end_radius = self.radius, 
		speed = self.radius / self.pusle_duration, 
		target_team = DOTA_UNIT_TARGET_TEAM_ENEMY,
		target_type = DOTA_UNIT_TARGET_HERO
	} )
	local caster = self:GetCaster()
	local abi = self:GetAbility()
	pulse:SetCallback( function( enemy )
		enemy:AddNewModifier(caster, abi, "modifier_ability_npc_hg_locker_pulse_triple_pull", {duration = 0.4, push_length = 400})
    end)
end

function modifier_ability_npc_hg_locker_pulse_triple:CheckState()
	return {
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
	}
end

modifier_ability_npc_hg_locker_pulse_triple_pull = class({})

function modifier_ability_npc_hg_locker_pulse_triple_pull:IsDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_triple_pull:IsHidden() return true end
function modifier_ability_npc_hg_locker_pulse_triple_pull:IsPurgable() return false end
function modifier_ability_npc_hg_locker_pulse_triple_pull:IsStunDebuff() return true end
function modifier_ability_npc_hg_locker_pulse_triple_pull:IgnoreTenacity() return true end
function modifier_ability_npc_hg_locker_pulse_triple_pull:IsMotionController() return true end
function modifier_ability_npc_hg_locker_pulse_triple_pull:GetMotionControllerPriority() return DOTA_MOTION_CONTROLLER_PRIORITY_MEDIUM end
function modifier_ability_npc_hg_locker_pulse_triple_pull:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_ability_npc_hg_locker_pulse_triple_pull:GetEffectName()
    return "particles/econ/events/fall_2021/force_staff_fall_2021.vpcf" 
end

function modifier_ability_npc_hg_locker_pulse_triple_pull:CheckState()
    return   {
		[MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_STUNNED] = true, 
	}
end

function modifier_ability_npc_hg_locker_pulse_triple_pull:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
    }
end

function modifier_ability_npc_hg_locker_pulse_triple_pull:GetOverrideAnimation( params )
    return ACT_DOTA_FLAIL
end

function modifier_ability_npc_hg_locker_pulse_triple_pull:OnCreated()
    if IsServer() then
        self:GetParent():InterruptMotionControllers(false)
        self.normalVelocity = 1200
        self.direction = (self:GetCaster():GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Normalized() * -1
        self.distance = 400
        self.traveled = 0
        self:StartIntervalThink(FrameTime())
    end
end

function modifier_ability_npc_hg_locker_pulse_triple_pull:OnIntervalThink()
    if IsServer() then
        self:HorizontalMotion(FrameTime())
        GridNav:DestroyTreesAroundPoint(self:GetParent():GetAbsOrigin(), 100, false)
    end
end

function modifier_ability_npc_hg_locker_pulse_triple_pull:HorizontalMotion(dt)
    if IsServer() then
        if self.traveled < self.distance then
			ApplyDamage({
				victim = self:GetParent(),
				attacker = self:GetCaster(),
				damage = self:GetParent():GetMaxHealth() * 0.1 * dt,
				damage_type = DAMAGE_TYPE_PURE,
				damage_flags = DOTA_DAMAGE_FLAG_REFLECTION,
			})
            self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + self.direction * self.normalVelocity * dt)
            self.traveled = self.traveled + self.normalVelocity * dt
            self:GetParent():SetAbsOrigin(Vector(self:GetParent():GetAbsOrigin().x, self:GetParent():GetAbsOrigin().y, GetGroundHeight(self:GetParent():GetAbsOrigin(), self:GetParent())))
        else
            FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), false)
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), 'modifier_item_force_staff_2_buff', {duration = self:GetAbility():GetSpecialValueFor("duration")})
            if not self:IsNull() then
                self:Destroy()
            end
        end
    end
end
