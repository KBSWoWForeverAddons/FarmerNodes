local _, FarmerNodes = ...

local minimap = C_Minimap
if not (minimap and minimap.GetNumTrackingTypes and minimap.GetTrackingInfo) then
	return
end

-- Forever separates gathering, creature tracking, and Find Treasure.
-- Treat other clients as having one slot for tracking spells.
local gatheringSpells = {
	[2383] = true, -- Find Herbs
	[2580] = true, -- Find Minerals
	[43308] = true, -- Find Fish
}

local function GetTrackingSlot(spellID)
	if FarmerNodes.IsForever then
		if spellID == 2481 then
			return "treasure"
		elseif gatheringSpells[spellID] then
			return "gathering"
		end
	end
	return "creature"
end

local reminder = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
reminder:SetPoint("TOP", UIParent, "TOP", 0, -48)
reminder:SetFrameStrata("HIGH")
reminder:SetBackdrop({
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	edgeSize = 1,
})
reminder:SetBackdropColor(0.07, 0.05, 0.03, 0.92)
reminder:SetBackdropBorderColor(0.65, 0.45, 0.17, 1)
reminder:Hide()

local label = reminder:CreateFontString(nil, "OVERLAY", "GameFontNormal")
label:SetPoint("CENTER")

local function IsTrackingInfoSecret(info)
	return issecretvalue and (issecretvalue(info) or (info and (issecretvalue(info.spellID)
		or issecretvalue(info.active) or issecretvalue(info.name))))
end

local function RefreshReminder()
	if not FarmerNodes.db or not FarmerNodes.db.profile.showTrackingWarning or UnitIsDeadOrGhost("player") then
		reminder:Hide()
		return
	end

	local occupied = {}
	local missing = {}
	local count = minimap.GetNumTrackingTypes()
	for index = 1, count do
		local info = minimap.GetTrackingInfo(index)
		if IsTrackingInfoSecret(info) then
			reminder:Hide()
			return
		end
		if info and info.spellID and info.spellID > 0 then
			local slot = GetTrackingSlot(info.spellID)
			if info.active then
				occupied[slot] = true
			elseif info.name and (not C_Spell or not C_Spell.IsSpellUsable or C_Spell.IsSpellUsable(info.spellID)) then
				missing[slot] = missing[slot] or {}
				table.insert(missing[slot], info.name)
			end
		end
	end

	local choices = {}
	for _, slot in ipairs({ "treasure", "gathering", "creature" }) do
		if missing[slot] and not occupied[slot] then
			table.insert(choices, table.concat(missing[slot], " / "))
		end
	end
	if #choices == 0 then
		reminder:Hide()
		return
	end

	label:SetText("Tracking off: " .. table.concat(choices, "\n"))
	label:SetWidth(math.min(label:GetUnboundedStringWidth(), UIParent:GetWidth() * 0.5))
	reminder:SetSize(label:GetWidth() + 24, label:GetStringHeight() + 14)
	reminder:Show()
end

reminder:SetScript("OnEvent", RefreshReminder)
reminder:RegisterEvent("PLAYER_ENTERING_WORLD")
reminder:RegisterEvent("MINIMAP_UPDATE_TRACKING")
reminder:RegisterEvent("SPELLS_CHANGED")
reminder:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
reminder:RegisterEvent("PLAYER_DEAD")
reminder:RegisterEvent("PLAYER_ALIVE")
reminder:RegisterEvent("PLAYER_UNGHOST")
FarmerNodes:RegisterMessage("FarmerNodes_ConfigChanged", RefreshReminder)
