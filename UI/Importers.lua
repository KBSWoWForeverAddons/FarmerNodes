local AddonName, FarmerNodes = ...
local Importers = FarmerNodes:NewModule("Importers")

-- The bundled file attaches its raw tables to the addon namespace.
local foreverNodes, foreverPoints = FarmerNodes.nodes, FarmerNodes.points
FarmerNodes.nodes, FarmerNodes.points = nil, nil

local foreverData = {}
if FarmerNodes.IsForever and foreverNodes and foreverPoints then
	local categories = { herb = "Herb Gathering", ore = "Mining", fish = "Fishing" }
	for _, node in ipairs(foreverNodes) do
		local category = categories[node.kind]
		local nodeID = category and FarmerNodes.NodeIDs[category][node.name]
		if nodeID then
			local data = foreverData[category] or {}
			foreverData[category] = data
			for zoneID, points in pairs(foreverPoints[node.key] or {}) do
				local zone = data[zoneID] or {}
				data[zoneID] = zone
				for index = 1, #points, 2 do
					local encoded = FarmerNodes:EncodeLoc(points[index], points[index + 1])
					-- Keep the first source entry when types share a coordinate in this category.
					zone[encoded] = zone[encoded] or nodeID
				end
			end
		end
	end
end

function Importers:HasForeverData(category)
	return next(foreverData[category] or {}) ~= nil
end

function Importers:ImportForeverData(category)
	if category then
		if not self:HasForeverData(category) then
			return false, "No bundled Forever Nodes data for " .. category .. "."
		end
		return true, self:ImportTable(foreverData[category], category, true)
	end
	if not next(foreverData) then
		return false, "Bundled Forever Nodes data is only available on WoW Forever."
	end

	local count = 0
	for resource, data in pairs(foreverData) do
		count = count + self:ImportTable(data, resource, true)
	end
	return true, count
end

local gatherMateSuffixes = {
	["Mining"] = "MineDB",
	["Herb Gathering"] = "HerbDB",
	["Fishing"] = "FishDB",
	["Extract Gas"] = "GasDB",
	["Treasure"] = "TreasureDB",
}

function Importers:GetGatherMateSource(category, prefilled)
	local isAddOnLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
	local sourceAddon = prefilled and "GatherMate2_Data" or "GatherMate2"
	local suffix = gatherMateSuffixes[category]
	if not suffix then
		return nil, "GatherMate2 does not support this category."
	end

	local sourceName = (prefilled and "GatherMateData2" or "GatherMate2") .. suffix
	if not _G[sourceName] then
		if not isAddOnLoaded or not isAddOnLoaded("GatherMate2") then
			return nil, "GatherMate2 is not loaded. Install or enable it and reload the UI."
		end
		if prefilled and not isAddOnLoaded(sourceAddon) then
			local character = UnitName("player")
			local enableState
			if C_AddOns and C_AddOns.GetAddOnEnableState then
				enableState = C_AddOns.GetAddOnEnableState(sourceAddon, character)
			elseif GetAddOnEnableState then
				enableState = GetAddOnEnableState(character, sourceAddon)
			end
			if enableState == 0 then
				return nil, "Install or enable GatherMate2_Data to use this import."
			end
			local loadAddOn = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
			local loaded, reason = loadAddOn(sourceAddon)
			if not loaded then
				return nil, sourceAddon .. ": " .. (reason and (_G["ADDON_" .. reason] or reason) or "Could not load addon.")
			end
		end
	end

	local source = _G[sourceName]
	if type(source) == "table" then
		for _, coords in pairs(source) do
			for _, nodeID in pairs(coords) do
				if FarmerNodes.ReverseNodeIDs[category][nodeID] then
					return source
				end
			end
		end
	end
	return nil, sourceAddon .. " has no importable " .. category .. " locations."
end

function Importers:ImportFromGatherMate2(category)
	local source, reason = self:GetGatherMateSource(category, false)
	if not source then
		return false, reason
	end
	return true, self:ImportTable(source, category)
end

function Importers:ImportFromGatherMateData(category)
	local source, reason = self:GetGatherMateSource(category, true)
	if not source then
		return false, reason
	end
	return true, self:ImportTable(source, category)
end

function Importers:ImportTable(sourceTable, category, preserveExisting)
	local count = 0
	FarmerNodesDB.nodes[category] = FarmerNodesDB.nodes[category] or {}

	for zoneID, coords in pairs(sourceTable) do
		local zone = FarmerNodesDB.nodes[category][zoneID] or {}
		FarmerNodesDB.nodes[category][zoneID] = zone
		for encoded, nodeID in pairs(coords) do
			if FarmerNodes.ReverseNodeIDs[category][nodeID] and (not preserveExisting or not zone[encoded]) then
				zone[encoded] = nodeID
				
				-- Dispatch event for hooks
				FarmerNodes:DispatchEvent("OnDatabaseUpdated", zoneID, category, encoded, nodeID, "ADD")
				count = count + 1
			end
		end
	end

	if count > 0 then
		FarmerNodes.Database:RebuildCategoryClusters(category)
		FarmerNodes:SendMessage("FarmerNodes_DataChanged")
	end
	return count
end

FarmerNodes.Importers = Importers
