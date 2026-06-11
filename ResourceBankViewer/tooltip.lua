RBV = RBV or {}

local function GetItemIDFromLink(link)
    if not link then return nil end

    local itemID = link:match("item:(%d+)")
    if itemID then
        return tonumber(itemID)
    end

    return nil
end

GameTooltip:HookScript("OnTooltipSetItem", function(tooltip)
    if not RBVDB or RBVDB.enabled == false then return end
    if not RBV.GetResourceBankCount then return end

    local _, link = tooltip:GetItem()
    if not link then return end

    local itemID = GetItemIDFromLink(link)
    if not itemID then return end

    local amount = RBV.GetResourceBankCount(itemID)

    if amount and amount > 0 then
        tooltip:AddLine("Resource Bank: " .. amount, 0.2, 1, 0.2)
        tooltip:Show()
    end
end)