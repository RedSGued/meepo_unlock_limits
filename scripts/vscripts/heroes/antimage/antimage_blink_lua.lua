LinkLuaModifier( "modifier_antimage_rage", "heroes/antimage/antimage_blink_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_antimage_ability_channel", "heroes/antimage/modifier_antimage_ability_channel.lua", LUA_MODIFIER_MOTION_NONE )

antimage_blink_lua = class({})

function antimage_blink_lua:IsStealable()
    return not self:bIsUpgraded()
end

function antimage_blink_lua:OnUpgrade()
	if self:GetUpgradeLevel() == self:GetLevel() then
        ABILITIES_SPECIAL_UPGRADE_FLAGS.antimage_flag = true
        CustomNetTables:SetTableValue("dota_no_limit", "special_upgrade_flags", ABILITIES_SPECIAL_UPGRADE_FLAGS)

		self:GetCaster().RageMod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_antimage_rage", {})

        self:GetCaster().GetRage = function(self)
            return self:GetCaster().RageMod:GetStackCount()
        end
        
        self:GetCaster().SetRage = function(self, number)
            self.RageMod:SetStackCount(number)
        end
        
        self:GetCaster().IncreaseRage = function(self, count)
            local v = 0.1
            Timers:CreateTimer(FrameTime(),function()
                if count <= 0 then
                    return
                end
                self.RageMod:IncrementStackCount()
                count = count - 1
                if count ~= 0 then 
                    if v > 0.1 then
                        v = v - 0.01
                    end
                    return v
                end
            end)
        end
        
        self:GetCaster().DecrementRage = function(self, count)
            if count == nil then
                self.RageMod:DecrementStackCount()
            elseif type(count) == "number" then
                Timers:CreateTimer(FrameTime(),function()
                    self.RageMod:DecrementStackCount()
                    count = count - 1
                    if count ~= 0 then 
                        return 0.1
                    end
                end)
            end
        end
	end
end

function antimage_blink_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "antimage_blink_30lvl"
	end
	return "antimage_blink"
end

function antimage_blink_lua:GetCooldown(iLevel)
	if self:bIsUpgraded() then
		return 0.1
	end
	return self.BaseClass.GetCooldown(self, iLevel)
end

function antimage_blink_lua:OnSpellStart()
    if not self:bIsUpgraded() then
        ProjectileManager:ProjectileDodge(self:GetCaster())

        local origin = self:GetCaster():GetAbsOrigin()
        local diff = self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()
        local max_range = max(min(self:GetSpecialValueFor("AbilityCastRange"), diff:Length2D()), self:GetSpecialValueFor("min_blink_range"))
        local effect_cast_a = ParticleManager:CreateParticle( "particles/units/heroes/hero_antimage/antimage_blink_start.vpcf", PATTACH_WORLDORIGIN, nil )
        ParticleManager:SetParticleControl( effect_cast_a, 0, origin )
        ParticleManager:SetParticleControlForward( effect_cast_a, 0, diff:Normalized() )
        ParticleManager:ReleaseParticleIndex( effect_cast_a )
        EmitSoundOnLocationWithCaster( origin, "Hero_Antimage.Blink_out", self:GetCaster() )
        FindClearSpaceForUnit( self:GetCaster(), origin + diff:Normalized() * max_range, true )

        local effect_cast_b = ParticleManager:CreateParticle( "particles/units/heroes/hero_antimage/antimage_blink_end.vpcf", PATTACH_ABSORIGIN, self:GetCaster() )
        ParticleManager:SetParticleControl( effect_cast_b, 0, self:GetCaster():GetOrigin() )
        ParticleManager:SetParticleControlForward( effect_cast_b, 0, diff:Normalized() )
        ParticleManager:ReleaseParticleIndex( effect_cast_b )
        EmitSoundOnLocationWithCaster( self:GetCaster():GetOrigin(), "Hero_Antimage.Blink_in", self:GetCaster() )
    else
        local origin = self:GetCaster():GetAbsOrigin()
        local point = self:GetCursorPosition()
        local range = self:GetSpecialValueFor("AbilityCastRange")
        local direction = (point - origin)
        local len = direction:Length2D()
        local duration = 1 + len/1000 * 0.4
        self.direction = direction:Normalized()
        max_rage = len * 10 / range
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_antimage_ability_channel", {max_rage = max_rage})

		self:GetCaster():StartGestureWithPlaybackRate(ACT_DOTA_CAST_ABILITY_2, 0.3 / (max_rage*FrameTime()))
    end
	if self:GetCaster():HasScepter() then
		local abi = self:GetCaster():FindAbilityByName("antimage_mana_break")
		if abi and abi:GetLevel() > 0 then
			self:GetCaster():AddNewModifier(self:GetCaster(), abi, "modifier_antimage_empowered_mana_break", {duration = self:GetSpecialValueFor("empowered_mana_break_duration")})
		end
	end
end

function antimage_blink_lua:CastAbility(rage_count)
	StopSoundOn("ne_blink", self:GetCaster())
	StopSoundOn("blink_cast", self:GetCaster())
	self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_2)
	-- self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_2_ES_ROLL_START)
	local origin = self:GetCaster():GetOrigin()
	local range = self:GetSpecialValueFor("AbilityCastRange")
	local max_range
	if rage_count then
		max_range = math.max(rage_count / 10 * range, 50)
		if rage_count > 2 then
			ProjectileManager:ProjectileDodge(self:GetCaster())
		end
		-- self:GetCaster():SetRage(0)
	end
	local effect_cast_a = ParticleManager:CreateParticle( "particles/antimage_blink_start_ti7.vpcf", PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( effect_cast_a, 0, origin )
	ParticleManager:SetParticleControlForward( effect_cast_a, 0, self.direction:Normalized() )
	ParticleManager:ReleaseParticleIndex( effect_cast_a )
	EmitSoundOnLocationWithCaster( origin, "Hero_Antimage.Blink_out", self:GetCaster() )
	FindClearSpaceForUnit( self:GetCaster(), origin + self.direction * max_range, true )
	local effect_cast_b = ParticleManager:CreateParticle( "particles/econ/items/antimage/antimage_ti7/antimage_blink_ti7_end.vpcf", PATTACH_ABSORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast_b, 0, self:GetCaster():GetOrigin() )
	ParticleManager:SetParticleControlForward( effect_cast_b, 0, self.direction:Normalized() )
	ParticleManager:ReleaseParticleIndex( effect_cast_b )
	EmitSoundOnLocationWithCaster( self:GetCaster():GetOrigin(), "Hero_Antimage.Blink_in", self:GetCaster() )
	if self:GetCaster():HasModifier("modifier_antimage_demon_form") then
		self:StartCooldown(self:GetCaster():FindAbilityByName("antimage_demon_form"):GetSpecialValueFor("blink_cooldown"))
	else
		self:StartCooldown(0.5)
	end
end

modifier_antimage_rage = class({})

function modifier_antimage_rage:IsHidden()
    return not IsInToolsMode()
end

function modifier_antimage_rage:IsDebuff()
    return false
end

function modifier_antimage_rage:IsPurgable()
    return false
end

function modifier_antimage_rage:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_antimage_rage:IsStunDebuff()
    return false
end

function modifier_antimage_rage:RemoveOnDeath()
    return false
end

function modifier_antimage_rage:DestroyOnExpire()
    return false
end

function modifier_antimage_rage:OnStackCountChanged()
    if self:GetStackCount() > 100 then
        self:SetStackCount(100)
    end
end

function modifier_antimage_rage:OnCreated()
    self.think = false
    self.hero_hit = 5
    self.creep_kill = 3
    self.max_rage = 100
    self.passive_regen = 0.2
    self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.regen = 0.2
    if not IsServer() then
        return
    end
    if IsInToolsMode() then
        self:SetStackCount(100)
    end
end

function modifier_antimage_rage:OnRefresh()
    self.hero_hit = 5
    self.creep_kill = 3
    self.max_rage = 100
    self.passive_regen = 0.2
    self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.regen = 0.2
    if not IsServer() then
        return
    end
    if self:GetStackCount() > self.max_rage then
        self:SetStackCount(self.max_rage)
    end
end

function modifier_antimage_rage:DeclareFunctions()
    return {
        -- MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,

        MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING
    }
end

-- function modifier_antimage_rage:GetModifierManaBonus()
--     return -999999
-- end

function modifier_antimage_rage:GetModifierTotalDamageOutgoing_Percentage()
    return self:GetStackCount() * self.bonus_damage
end

function modifier_antimage_rage:GetModifierConstantHealthRegen()
    return self:GetStackCount() * self.regen
end

function modifier_antimage_rage:CustomOnAttackLanded(data)
    if data.attacker:IsBuilding() then
        return
    end
    if data.attacker == self:GetParent() then
        if data.target:IsHero() and not data.target:HasModifier("modifier_antimage_demon_form") then
            self:GetParent():IncreaseRage(self.hero_hit)
        end
    end
end

function modifier_antimage_rage:CustomOnDeath(data)
    if data.attacker == self:GetParent() and not data.attacker:HasModifier("modifier_antimage_demon_form") and data.attacker:GetTeamNumber() ~= data.unit:GetTeamNumber() then
        self:GetParent():IncreaseRage(self.creep_kill)
    end
    if data.unit == self:GetParent() then
        self:GetParent():SetRage(self:GetParent().RageMod:GetStackCount() / 2)
    end
end

function modifier_antimage_rage:CustomOnTakeDamage(data)
    if data.attacker == self:GetParent() and data.inflictor and data.inflictor:GetAbilityName() == "item_radiance" and data.unit:IsRealHero() then
        self:GetParent():IncreaseRage(2)
    end
end

function modifier_antimage_rage:OnTooltip()
    return self.max_rage
end

function modifier_antimage_rage:GetModifierPercentageManacostStacking()
    return 100
end