modifier_treant_building_live = modifier_treant_building_live or class({})
function modifier_treant_building_live:IsPurgable() return false end
function modifier_treant_building_live:IsPurgeException() return false end
function modifier_treant_building_live:RemoveOnDeath() return false end
function modifier_treant_building_live:IsHidden() return true end