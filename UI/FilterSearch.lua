local _, FarmerNodes = ...
local gui = LibStub("AceGUI-3.0")

-- Keep the edit box alive while rebuilding just the results. AceConfig
-- supplies the initial checks and handles individual checkbox changes.
local function SetList(group, values)
	local ids = {}
	for id in pairs(values) do table.insert(ids, id) end
	table.sort(ids)

	group:SetLayout("Flow")
	group:PauseLayout()
	local search = gui:Create("EditBox")
	search:SetLabel("Search by node name or WoW object ID")
	search:DisableButton(true)
	search:SetFullWidth(true)
	group:AddChild(search)

	local function Button(label, callback)
		local button = gui:Create("Button")
		button:SetText(label)
		button:SetWidth(120)
		button:SetCallback("OnClick", callback)
		group:AddChild(button)
		return button
	end

	local function SetVisible(checked)
		for id, check in pairs(group.checks) do
			FarmerNodes:SetNodeFiltered(group.category, id, not checked)
			group.selected[id] = checked
			check:SetValue(checked)
		end
		FarmerNodes:OnConfigChanged()
	end

	local show = Button("Show All", function() SetVisible(true) end)
	local hide = Button("Hide All", function() SetVisible(false) end)
	local results = gui:Create("SimpleGroup")
	results:SetFullWidth(true)
	group.selected = {}

	local function Refresh()
		local query = search:GetText():trim():lower():gsub(" %(x%d+%)$", "")
		local number = tonumber(query:match("^#?(%d+)$") or "")
		local matches = {}
		-- Include alternate node names, but never match the icon markup.
		for name, id in pairs(FarmerNodes.NodeIDs[group.category]) do
			if name:lower():find(query, 1, true) then
				matches[id] = true
			end
		end
		if number then
			for _, id in ipairs(ids) do
				for _, objectID in ipairs(FarmerNodes:GetNodeObjectIDs(id) or {}) do
					if objectID == number then matches[id] = true end
				end
			end
		end
		results:PauseLayout()
		results:ReleaseChildren()
		group.checks = {}
		for _, id in ipairs(ids) do
			if matches[id] then
				local check = gui:Create("CheckBox")
				check:SetFullWidth(true)
				local objects = FarmerNodes:GetNodeObjectIDs(id)
				if objects and #objects > 1 then
					check:SetLabel(values[id])
					check:SetDescription("Object IDs: " .. table.concat(objects, ", "))
				elseif objects then
					check:SetLabel(values[id] .. "  |cff999999#" .. objects[1] .. "|r")
				else
					check:SetLabel(values[id])
				end
				check:SetValue(group.selected[id])
				check:SetCallback("OnValueChanged", function(_, _, checked)
					group.selected[id] = checked
					group:Fire("OnValueChanged", id, checked)
				end)
				results:AddChild(check)
				group.checks[id] = check
			end
		end
		local empty = not next(group.checks)
		if empty then
			local label = gui:Create("Label")
			label:SetText("No matching nodes in " .. group.category .. ".")
			label:SetFullWidth(true)
			results:AddChild(label)
		end
		show:SetText(query == "" and "Show All" or "Show Matches")
		hide:SetText(query == "" and "Hide All" or "Hide Matches")
		show:SetDisabled(empty)
		hide:SetDisabled(empty)
		results:ResumeLayout()
		if not group.LayoutPaused and group.parent then group.parent:DoLayout() end
	end

	Button("Clear", function()
		search:SetText("")
		Refresh()
	end)
	group:AddChild(results)
	search:SetCallback("OnTextChanged", Refresh)
	search:SetCallback("OnEnterPressed", Refresh)
	Refresh()
	group:ResumeLayout()
end

gui:RegisterWidgetType("FarmerNodesFilter", function()
	local group = gui.WidgetRegistry.InlineGroup()
	group.type = "FarmerNodesFilter"
	function group:SetLabel(category)
		self.category = category
		self:SetTitle(category .. " Nodes")
	end
	function group:SetMultiselect() end
	function group:SetDisabled() end
	group.SetList = SetList
	function group:SetItemValue(id, checked)
		self.selected[id] = checked
		if self.checks[id] then self.checks[id]:SetValue(checked) end
	end
	function group:OnRelease()
		self.selected, self.checks = nil, nil
	end
	return group
end, 1)
