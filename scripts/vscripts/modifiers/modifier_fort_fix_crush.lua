modifier_fort_fix_crush = class({})
function modifier_fort_fix_crush:IsHidden() return true end
function modifier_fort_fix_crush:IsDebuff() return false end
function modifier_fort_fix_crush:IsPurgable() return false end
function modifier_fort_fix_crush:IsPurgeException() return false end
function modifier_fort_fix_crush:IsStunDebuff() return false end
function modifier_fort_fix_crush:RemoveOnDeath() return false end
function modifier_fort_fix_crush:DestroyOnExpire() return false end

function modifier_fort_fix_crush:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MIN_HEALTH
    }
end

function modifier_fort_fix_crush:GetMinHealth()
	return 1
end

function modifier_fort_fix_crush:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if self:GetParent():GetHealth() <= 5 then
            MeepoBossMode:OnGameEnd(data.unit:GetTeamNumber(), data.unit, data.attacker)
		end
	end
end