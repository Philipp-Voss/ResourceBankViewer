RBV = RBV or {}

local function GetItemIDFromLink(link)
    if not link then return nil end

    -- Normaler Item-Link
    local itemID = link:match("item:(%d+)")
    if itemID then
        return tonumber(itemID)
    end

    local itemName = link:match("%[(.+)%]")
    if itemName then
        local _, itemLink = GetItemInfo(itemName)

        if itemLink then
            local id = itemLink:match("item:(%d+)")
            if id then
                return tonumber(id)
            end
        end
    end

    return nil
end

local function AddResourceBankAmount(tooltip, itemID)
    if not tooltip then return end
    if not itemID then return end
    if not RBVDB or RBVDB.enabled == false then return end
    if not RBV.GetResourceBankCount then return end

    if tooltip.RBVLastItemID == itemID then
        return
    end

    local amount = RBV.GetResourceBankCount(itemID)

    if amount and amount > 0 then
        tooltip:AddLine("Resource Bank: " .. amount, 0.2, 1, 0.2)
        tooltip.RBVLastItemID = itemID
        tooltip:Show()
    end
end

local function AddResourceBankLine(tooltip)
    if not tooltip then return end

    local _, link = tooltip:GetItem()
    if not link then return end

    local itemID = GetItemIDFromLink(link)
    if not itemID then return end

    AddResourceBankAmount(tooltip, itemID)
end

local function ClearResourceBankMarker(tooltip)
    tooltip.RBVLastItemID = nil
end


local delayFrame = CreateFrame("Frame")
delayFrame:Hide()

delayFrame:SetScript("OnUpdate", function(self, elapsed)
    self.elapsed = (self.elapsed or 0) + elapsed

    if self.elapsed >= 0.05 then
        self:Hide()

        if self.tooltip and self.tooltip:IsShown() then
            AddResourceBankLine(self.tooltip)
        end

        self.tooltip = nil
        self.elapsed = 0
    end
end)

local function AddResourceBankLineDelayed(tooltip)
    delayFrame.tooltip = tooltip
    delayFrame.elapsed = 0
    delayFrame:Show()
end


local function HookTooltip(tooltip)
    if not tooltip or tooltip.RBVHooked then
        return
    end

    tooltip:HookScript("OnTooltipSetItem", AddResourceBankLine)
    tooltip:HookScript("OnShow", AddResourceBankLineDelayed)
    tooltip:HookScript("OnHide", ClearResourceBankMarker)

    tooltip.RBVHooked = true
end

HookTooltip(GameTooltip)
HookTooltip(ItemRefTooltip)

HookTooltip(_G["AtlasLootTooltip"])
HookTooltip(_G["AtlasLootTooltipTEMP"])
HookTooltip(_G["AtlasLootScanTooltip"])


local function AddAtlasLootResourceBankLine(button)
    if not button then return end
    if not button.par then return end
    if not button.par.info then return end

    local itemID = tonumber(button.par.info[2])
    if not itemID then return end

    local tooltip = _G["AtlasLootTooltip"]

    if not tooltip or not tooltip:IsShown() then
        tooltip = _G["AtlasLootTooltipTEMP"]
    end

    if tooltip and tooltip:IsShown() then
        AddResourceBankAmount(tooltip, itemID)
    end
end

local function HookAtlasLootButtons()
    for i = 1, 100 do
        local button = _G["AtlasLootItem_" .. i]

        if button and not button.RBVAtlasLootHooked then
            button:HookScript("OnEnter", function(self)
                AddAtlasLootResourceBankLine(self)
            end)

            button:HookScript("OnLeave", function()
                if AtlasLootTooltip then
                    AtlasLootTooltip.RBVLastItemID = nil
                end

                if AtlasLootTooltipTEMP then
                    AtlasLootTooltipTEMP.RBVLastItemID = nil
                end
            end)

            button.RBVAtlasLootHooked = true
        end
    end
end

local atlasHookFrame = CreateFrame("Frame")
atlasHookFrame.elapsed = 0

atlasHookFrame:SetScript("OnUpdate", function(self, elapsed)
    self.elapsed = self.elapsed + elapsed

    if self.elapsed >= 1 then
        self.elapsed = 0
        HookAtlasLootButtons()
    end
end)