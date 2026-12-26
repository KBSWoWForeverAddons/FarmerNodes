local _, FarmerNodes = ...

local minimap = C_Minimap
if not (minimap and minimap.GetNumTrackingTypes and minimap.GetTrackingInfo) then
	return
end

local function GetTrackingSlot(spellID)
	-- Find Treasure can coexist with other trackers on Forever. Treat other
	-- tracking spells as sharing a slot until their compatibility is verified.
	if FarmerNodes.IsForever and spellID == 2481 then
		return "treasure"
	end
	return "standard"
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

local buttons, dismissed = {}, {}
local visibilityRegistered = false
local RefreshReminder

local function GetCastButton(index)
	if buttons[index] then
		return buttons[index]
	end

	local button = CreateFrame("Button", nil, reminder, "SecureActionButtonTemplate")
	button:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
	button:SetAttribute("type1", "spell")
	button:SetAttribute("useOnKeyDown", false)
	button:SetHighlightTexture("Interface\\Buttons\\WHITE8X8")
	button:GetHighlightTexture():SetVertexColor(1, 0.8, 0.4, 0.15)
	button:SetScript("OnMouseUp", function(self, mouseButton)
		local spellID = self:GetAttribute("spell1")
		if mouseButton == "RightButton" and spellID and not InCombatLockdown() then
			dismissed[spellID] = true
			RefreshReminder()
		end
	end)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:SetSpellByID(self:GetAttribute("spell1"))
		GameTooltip:AddLine("Right-click to dismiss until reload or login.", 1, 0.82, 0)
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", function() GameTooltip:Hide() end)

	button.icon = button:CreateTexture(nil, "ARTWORK")
	button.icon:SetSize(22, 22)
	button.icon:SetPoint("LEFT", 4, 0)
	button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	button.label:SetPoint("LEFT", button.icon, "RIGHT", 8, 0)
	button.label:SetJustifyH("LEFT")
	buttons[index] = button
	return button
end

local function HideReminder()
	if visibilityRegistered then
		UnregisterStateDriver(reminder, "visibility")
		visibilityRegistered = false
	end
	reminder:Hide()
end

local function IsTrackingInfoSecret(info)
	return issecretvalue and (issecretvalue(info) or (info and (issecretvalue(info.spellID)
		or issecretvalue(info.active) or issecretvalue(info.name))))
end

local professionPriority = { [2580] = 1, [2383] = 2, [43308] = 3 }

function FarmerNodes:GetTrackingSpells()
	local spells = {}
	for index = 1, minimap.GetNumTrackingTypes() do
		local info = minimap.GetTrackingInfo(index)
		if IsTrackingInfoSecret(info) or (info and issecretvalue and issecretvalue(info.texture)) then
			return {}
		end
		if info and info.spellID and info.spellID > 0 and info.name then
			spells[info.spellID] = info
		end
	end
	return spells
end

function FarmerNodes:GetTrackingOrder(spells)
	local order, remaining, seen = {}, {}, {}
	for _, spellID in ipairs(self.db.profile.trackingPriority) do
		if spells[spellID] then
			order[#order + 1] = spellID
			seen[spellID] = true
		end
	end
	for spellID in pairs(spells) do
		if not seen[spellID] then
			remaining[#remaining + 1] = spellID
		end
	end
	table.sort(remaining, function(left, right)
		local leftRank, rightRank = professionPriority[left] or 4, professionPriority[right] or 4
		if leftRank ~= rightRank then
			return leftRank < rightRank
		end
		return spells[left].name < spells[right].name or (spells[left].name == spells[right].name and left < right)
	end)
	for _, spellID in ipairs(remaining) do
		order[#order + 1] = spellID
	end
	return order
end

RefreshReminder = function()
	if InCombatLockdown() then
		return
	end
	if not FarmerNodes.db or not FarmerNodes.db.profile.showTrackingWarning or UnitIsDeadOrGhost("player") then
		HideReminder()
		return
	end

	local profile = FarmerNodes.db.profile
	local spells = FarmerNodes:GetTrackingSpells()
	local order = FarmerNodes:GetTrackingOrder(spells)
	local active, missing = {}, {}
	for rank, spellID in ipairs(order) do
		local info = spells[spellID]
		local slot = GetTrackingSlot(spellID)
		if info.active then
			active[slot] = active[slot] or { name = info.name, rank = rank }
		elseif not profile.mutedTrackingSpells[spellID] and not dismissed[spellID]
			and (not C_Spell or not C_Spell.IsSpellUsable or C_Spell.IsSpellUsable(spellID)) then
			missing[slot] = missing[slot] or {}
			table.insert(missing[slot], { name = info.name, rank = rank, spellID = spellID, texture = info.texture })
		end
	end
	local choices = {}
	for _, slot in ipairs({ "treasure", "standard" }) do
		local candidates, current = missing[slot], active[slot]
		if candidates then
			local preferred = candidates[1]
			if not current then
				for index = 1, profile.preferTrackingOrder and 1 or #candidates do
					local candidate = candidates[index]
					candidate.text = "Tracking off: " .. candidate.name
					choices[#choices + 1] = candidate
				end
			elseif profile.preferTrackingOrder and preferred.rank < current.rank then
				preferred.text = ("Switch to %s (replaces %s)"):format(preferred.name, current.name)
				choices[#choices + 1] = preferred
			end
		end
	end
	if #choices == 0 then
		HideReminder()
		return
	end

	local width, height = 0, 5
	for index, choice in ipairs(choices) do
		local button = GetCastButton(index)
		button:SetAttribute("spell1", choice.spellID)
		button.icon:SetTexture(choice.texture or 134400)
		button.label:SetText(choice.text)
		button.label:SetWidth(math.min(button.label:GetUnboundedStringWidth(), UIParent:GetWidth() * 0.5))
		button:SetPoint("TOPLEFT", reminder, "TOPLEFT", 5, -height)
		local rowHeight = math.max(28, button.label:GetStringHeight() + 6)
		button:SetHeight(rowHeight)
		button:Show()
		width = math.max(width, button.label:GetWidth() + 40)
		height = height + rowHeight
	end
	for index = 1, #buttons do
		local button = buttons[index]
		if index <= #choices then
			button:SetWidth(width)
		else
			button:Hide()
		end
	end
	reminder:SetSize(width + 10, height + 5)
	if not visibilityRegistered then
		RegisterStateDriver(reminder, "visibility", "[combat][dead] hide; show")
		visibilityRegistered = true
	end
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
reminder:RegisterEvent("PLAYER_REGEN_ENABLED")
FarmerNodes:RegisterMessage("FarmerNodes_ConfigChanged", RefreshReminder)
