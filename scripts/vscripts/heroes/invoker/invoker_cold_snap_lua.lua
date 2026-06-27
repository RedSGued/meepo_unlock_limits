modifier_invoker_cold_snap_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_cold_snap_lua_cast_cd", "heroes/invoker/invoker_cold_snap_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_cold_snap_lua", "heroes/invoker/invoker_cold_snap_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_cold_snap_lua()
	if self:GetCursorTarget():TriggerSpellAbsorb(self) then
		return
	end
	local kv = OrbController:GetAbilityKV("invoker_cold_snap_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_cold_snap_lua_cast_cd")
    if #custom_cd > 0 then
        kv.freeze_duration = 0.1
        kv.freeze_damage = 5
    end
	if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_9"):GetLevel() > 0 then
		kv.AbilityCooldown = kv.AbilityCooldown - 5
	end
    self:GetCursorTarget():AddNewModifier( self:GetCaster(), self, "modifier_invoker_cold_snap_lua", kv )
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_cold_snap_lua_cast_cd", {duration = kv.AbilityCooldown})
end

-- function invoker_invoke_lua:invoker_cold_snap_lua()
-- 	if self:GetCursorTarget() == nil or self:GetCursorTarget():GetTeamNumber() == self:GetCaster():GetTeamNumber() then
-- 		self:EndCooldown()
--         self:RefundManaCost()
-- 		return
-- 	end
-- 	if self:GetCursorTarget():TriggerSpellAbsorb(self) then
-- 		return
-- 	end
-- 	local kv = OrbController:GetAbilityKV("invoker_cold_snap_lua")
-- 	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_cold_snap_lua_cast_cd")
--     if #custom_cd > 0 then
--         kv.freeze_duration = 0.1
--         kv.freeze_damage = 5
--     end
-- 	if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_9"):GetLevel() > 0 then
-- 		kv.AbilityCooldown = kv.AbilityCooldown - 5
-- 	end
--     self:GetCursorTarget():AddNewModifier( self:GetCaster(), self, "modifier_invoker_cold_snap_lua", kv )
-- end

modifier_invoker_cold_snap_lua = class({})

function modifier_invoker_cold_snap_lua:GetTexture()
	return "invoker_cold_snap"
end

function modifier_invoker_cold_snap_lua:IsHidden()
	return false
end

function modifier_invoker_cold_snap_lua:IsDebuff()
	return true
end

function modifier_invoker_cold_snap_lua:IsStunDebuff()
	return false
end

function modifier_invoker_cold_snap_lua:IsPurgable()
	return true
end

function modifier_invoker_cold_snap_lua:OnCreated( kv )
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.damage = kv.freeze_damage
    self.duration = kv.freeze_duration
    self.cooldown = max(kv.freeze_cooldown, 0.1)
    self.threshold = kv.damage_trigger
    self.freeze_heal = kv.freeze_heal

	self.onCooldown = true
	self:StartIntervalThink( self.cooldown )

    self:Freeze()
	if self.freeze_heal > 0 then
		self:GetCaster():HealWithParams(self.freeze_heal, self:GetAbility(), false, true, self:GetAbility(), true)
	end
	EmitSoundOn( "Hero_Invoker.ColdSnap.Cast", self:GetParent() )
	EmitSoundOn( "Hero_Invoker.ColdSnap", self:GetParent() )
end

function modifier_invoker_cold_snap_lua:OnRefresh( kv )
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.damage = kv.freeze_damage
    self.duration = kv.freeze_duration
    self.cooldown = max(kv.freeze_cooldown, 0.1)
    self.threshold = kv.damage_trigger
    self.freeze_heal = kv.freeze_heal

	self.onCooldown = true
	self:StartIntervalThink( self.cooldown )
    self:Freeze()
	if self.freeze_heal > 0 then
		self:GetCaster():HealWithParams(self.freeze_heal, self:GetAbility(), false, true, self:GetAbility(), true)
	end
	EmitSoundOn( "Hero_Invoker.ColdSnap.Cast", self:GetParent() )
	EmitSoundOn( "Hero_Invoker.ColdSnap", self:GetParent() )
end

function modifier_invoker_cold_snap_lua:OnIntervalThink()
    self.onCooldown = false
    self:StartIntervalThink(-1)
end

function modifier_invoker_cold_snap_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
	}
end

function modifier_invoker_cold_snap_lua:CustomOnTakeDamage( data )
	if data.unit~=self:GetParent() then return end
	if data.damage<self.threshold then return end
	if self:GetParent():IsDebuffImmune() then return end
	if self.onCooldown then return end
	self:Freeze()
	local direction = self:GetCaster():GetOrigin()-self:GetParent():GetOrigin()
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_cold_snap.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
	ParticleManager:SetParticleControlEnt(effect_cast, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
	ParticleManager:SetParticleControl( effect_cast, 1, self:GetParent():GetOrigin() + direction )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

function modifier_invoker_cold_snap_lua:Freeze()
	self:GetParent():HealWithParams(self.freeze_heal, self:GetAbility(), false, true, self:GetAbility(), true)
	EmitSoundOn( "Hero_Invoker.ColdSnap.Freeze", self:GetParent() )
	self.onCooldown = true
	self:GetParent():AddNewModifier(self:GetCaster(),self:GetAbility(),"modifier_stunned",{ duration = self.duration })
	self:StartIntervalThink( self.cooldown )
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	})
end

function modifier_invoker_cold_snap_lua:GetEffectName()
	return "particles/units/heroes/hero_invoker/invoker_cold_snap_status.vpcf"
end

function modifier_invoker_cold_snap_lua:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end
