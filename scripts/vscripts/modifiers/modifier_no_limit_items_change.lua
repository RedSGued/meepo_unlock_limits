modifier_no_limit_items_change = class({})
function modifier_no_limit_items_change:IsHidden() return true end
function modifier_no_limit_items_change:IsPurgable() return false end
function modifier_no_limit_items_change:IsPurgeException() return false end
function modifier_no_limit_items_change:RemoveOnDeath() return false end

function modifier_no_limit_items_change:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.2)
end

function modifier_no_limit_items_change:OnIntervalThink()
    if not IsServer() then return end
    local children = self:GetParent():GetChildren();
    for k,child in pairs(children) do
        if child:GetClassname() == "dota_item_wearable" then
            if self:GetParent():GetUnitName() == "npc_dota_hero_pudge" then
                local hHook = self:GetParent():GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
                if hHook ~= child then
                    child:AddEffects(EF_NODRAW);
                end
            else
                child:AddEffects(EF_NODRAW);
            end
        end
    end
end

function modifier_no_limit_items_change:OnDestroy()
    if not IsServer() then return end
    local children = self:GetParent():GetChildren();
    for k,child in pairs(children) do
        if child:GetClassname() == "dota_item_wearable" then
            child:RemoveEffects(EF_NODRAW);
        end
    end
end