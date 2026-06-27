undying_flesh_golem_lua = class({})

function undying_flesh_golem_lua:Spawn()
    self.mana_multiplier = self:GetSpecialValueFor("ManaPercentPerSecond") / 100
    if not IsServer() then return end
end

function undying_flesh_golem_lua:SetDisabled(bDisabled)

    if not IsServer() then return end
    if self:GetToggleState() and bDisabled then
        self:ToggleAbility()
    end

    self:SetActivated(not bDisabled)

end

function undying_flesh_golem_lua:ResetToggleOnRespawn()
    return true
end

function undying_flesh_golem_lua:OnToggle()
    if not IsServer() then return end
    local caster = self:GetCaster()
    self.mana_multiplier = self:GetSpecialValueFor("ManaPercentPerSecond") / 100
    if self.mana_multiplier <= 0 then
        self.mana_multiplier = 0
    end
    if self:GetToggleState() then
        if self:GetCooldownTimeRemaining() > 0 and self:GetCaster():HasModifier("modifier_undying_flesh_golem") then
            CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "CreateIngameErrorMessage", {reason=80, message="#dota_hud_error_ability_in_cooldown"})
            self:RefundManaCost()
            return
        end
        caster:EmitSound("Hero_Undying.FleshGolem.Cast")
        caster:AddNewModifier(caster, self, "modifier_undying_flesh_golem", {})
        caster:SetContextThink("UndyingFleshGolemManaBurn", function( caster )
            if not self:GetToggleState() then
                return nil
            end
            local current_mana = caster:GetMana()
            local mana_cost = self.mana_multiplier * caster:GetMaxMana() * FrameTime()*5
            if current_mana < mana_cost then
                self:EndCooldown()
                self:ToggleAbility()
                return nil
            end
            caster:SpendMana(mana_cost, self)
            return FrameTime()*5
        end, FrameTime()*5)
    else
        if self:GetCooldownTimeRemaining() > 0 and caster:IsAlive() then
            self:ToggleAbility()
            return
        end

        caster:RemoveModifierByName("modifier_undying_flesh_golem")
        caster:EmitSound("Hero_Undying.FleshGolem.End")
        caster:RemoveModifierByName("undying_flesh_golem_strength")
    end
    self:StartCooldown(self:GetSpecialValueFor("ToggleCooldownTime"))
end
