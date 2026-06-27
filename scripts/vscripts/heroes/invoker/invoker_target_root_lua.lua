modifier_invoker_target_root_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_target_root_lua_cast_cd", "heroes/invoker/invoker_target_root_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_target_root_lua", "heroes/invoker/invoker_target_root_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_target_root_lua()
	if self:GetCursorTarget() == nil or self:GetCursorTarget():GetTeamNumber() == self:GetCaster():GetTeamNumber() then
		self:EndCooldown()
        self:RefundManaCost()
		return
	end
	if self:GetCursorTarget():TriggerSpellAbsorb(self) then
		return
	end
    local kv = OrbController:GetAbilityKV("invoker_target_root_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_target_root_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration_root = 0.3
    end
    ProjectileManager:CreateTrackingProjectile({
        Target = self:GetCursorTarget(),
        Source = self:GetCaster(),
        Ability = self,	
        
        EffectName = "particles/invoker_magicka/target_root/target_root_projectile.vpcf",
        iMoveSpeed = 2000,
        bDodgeable = true,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
        
        bDrawsOnMinimap = false,
        bVisibleToEnemies = true,
        ExtraData = kv
    })
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_target_root_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_target_root_lua_remenant()
	if self:GetCursorTarget() == nil or self:GetCursorTarget():GetTeamNumber() == self:GetCaster():GetTeamNumber() then
		self:EndCooldown()
        self:RefundManaCost()
		return
	end
	if self:GetCursorTarget():TriggerSpellAbsorb(self) then
		return
	end
    local kv = OrbController:GetAbilityKV("invoker_target_root_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_target_root_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 0.3
    end
    ProjectileManager:CreateTrackingProjectile({
        Target = self:GetCursorTarget(),
        Source = self:GetCaster(),
        Ability = self,	
        
        EffectName = "particles/invoker_magicka/target_root/target_root_projectile.vpcf",
        iMoveSpeed = 2000,
        bDodgeable = true,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
        
        bDrawsOnMinimap = false,
        bVisibleToEnemies = true,
        ExtraData = kv
    })
end

function invoker_invoke_lua:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
    if hTarget ~= nil and not ExtraData.tornado then
        hTarget:AddNewModifier(self:GetCaster(), self, "modifier_invoker_target_root_lua", ExtraData)
    end
end

modifier_invoker_target_root_lua = class({})
--Classifications template
function modifier_invoker_target_root_lua:IsHidden()
    return false
end

function modifier_invoker_target_root_lua:IsDebuff()
    return true
end

function modifier_invoker_target_root_lua:IsPurgable()
    return true
end

function modifier_invoker_target_root_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_target_root_lua:IsStunDebuff()
    return false
end

function modifier_invoker_target_root_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_target_root_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_target_root_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = kv.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
    local mod = self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_rooted", {duration = kv.duration_root})
    if mod then
        local pcf = ParticleManager:CreateParticle("particles/econ/items/treant_protector/treant_ti10_immortal_head/treant_ti10_immortal_overgrowth_root_small.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        mod:AddParticle(pcf, false, false, -1, false, false)
    end
    self.damage = kv.damage_fire
    self:SetDuration(kv.duration, true)
    self:StartIntervalThink(1)
end

function modifier_invoker_target_root_lua:OnIntervalThink()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

