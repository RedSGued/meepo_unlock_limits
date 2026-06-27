LinkLuaModifier("modifier_silencer_curse_of_the_silent_lua", "heroes/silencer/silencer_curse_of_the_silent_lua/modifier_silencer_curse_of_the_silent_lua", 0)
LinkLuaModifier("modifier_silencer_curse_of_the_silent_no_mag_dmg", "heroes/silencer/silencer_curse_of_the_silent_lua/modifier_silencer_curse_of_the_silent_no_mag_dmg", 0)

silencer_curse_of_the_silent_lua = silencer_curse_of_the_silent_lua or class({})

function silencer_curse_of_the_silent_lua:OnUpgrade()
    if self:bIsUpgraded() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_silencer_curse_of_the_silent_no_mag_dmg", {})
    end
end

function silencer_curse_of_the_silent_lua:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function silencer_curse_of_the_silent_lua:GetAbilityTextureName()
	return self:bIsUpgraded() and "silencer_curse_of_the_silent_30lvl" or "silencer_curse_of_the_silent"
end

function silencer_curse_of_the_silent_lua:OnAbilityUpgrade(hUpgradeAbility)
	-- self:EnableAbilityChargesOnTalentUpgrade( hUpgradeAbility, "special_bonus_unique_silencer_arcane_curse_charges" )
	-- self.BaseClass.OnAbilityUpgrade( self, hUpgradeAbility )
	-- self:RefreshCharges()
end

function silencer_curse_of_the_silent_lua:OnSpellStart()
    local position = self:GetCursorPosition()
    local caster = self:GetCaster()
    local radius = self:GetAOERadius()
    local duration = self:GetSpecialValueFor("duration")

    caster:EmitSound("Hero_Silencer.Curse.cast")
    EmitSoundOnLocationWithCaster(position, "Hero_Silencer.Curse", caster)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_silencer/silencer_curse_aoe.vpcf", PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(particle, 0, position)
    ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))

    local enemies  = FindUnitsInRadius(caster:GetTeamNumber(), position, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for _, enemy in pairs(enemies) do
        enemy:AddNewModifier(caster, self, "modifier_silencer_curse_of_the_silent_lua", {duration = duration * (1 - enemy:GetStatusResistance())})
    end
end

