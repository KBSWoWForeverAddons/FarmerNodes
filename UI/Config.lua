local AddonName, FarmerNodes = ...
local Config = FarmerNodes:NewModule("Config")

local function GetProfile()
	return FarmerNodes.db.profile
end

local function NewIconOption(category, label, order)
	return {
		name = label,
		width = category and 0.85 or "full",
		desc = "Use transparent FarmerNodes artwork on both maps and in node filters. Uncheck to use WoW icons.",
		type = "toggle",
		order = order,
		get = function()
			if category then
				return FarmerNodes:UsesBundledIcons(category)
			end
			return FarmerNodes:UsesBundledIcons("Mining") and FarmerNodes:UsesBundledIcons("Herb Gathering")
		end,
		set = function(_, value)
			local settings = GetProfile().newIcons
			if category then
				settings[category] = value
			else
				settings["Mining"] = value
				settings["Herb Gathering"] = value
			end
			FarmerNodes:OnConfigChanged()
		end,
	}
end

local selectedTrackingSpell

local function TrackingSpells()
	return FarmerNodes.GetTrackingSpells and FarmerNodes:GetTrackingSpells() or {}
end

local function TrackingNames()
	local names = {}
	for spellID, info in pairs(TrackingSpells()) do
		names[spellID] = info.name
	end
	return names
end

local function TrackingOrder()
	return FarmerNodes:GetTrackingOrder(TrackingSpells())
end

local function SelectedTrackingRank(order)
	for rank, spellID in ipairs(order) do
		if spellID == selectedTrackingSpell then
			return rank
		end
	end
	return 1
end

local function MoveTrackingSpell(offset)
	local spells = TrackingSpells()
	local order = FarmerNodes:GetTrackingOrder(spells)
	local rank = SelectedTrackingRank(order)
	local target = rank + offset
	if not order[rank] or not order[target] then
		return
	end
	selectedTrackingSpell = order[rank]
	order[rank], order[target] = order[target], order[rank]
	for _, spellID in ipairs(GetProfile().trackingPriority) do
		if not spells[spellID] then
			order[#order + 1] = spellID
		end
	end
	GetProfile().trackingPriority = order
	FarmerNodes:OnConfigChanged()
end

local function GetCircleColor(category)
	local profile = GetProfile()
	if not profile.circleColors then
		profile.circleColors = {}
	end
	if not profile.circleColors[category] then
		profile.circleColors[category] = { r = 1, g = 0, b = 0, a = 1 }
	end
	return profile.circleColors[category]
end

local function ReportImport(success, result, source)
	if success then
		FarmerNodes:Print(string.format("Imported %d locations from %s.", result, source))
	else
		FarmerNodes:Print("|cffff0000Error:|r " .. result)
	end
end

local options = {
	name = "FarmerNodes",
	type = "group",
	args = {
		general = {
			name = "General Settings",
			type = "group",
			order = 1,
			args = {
				showMinimap = {
					name = "Show on Minimap",
					desc = "Draw resource nodes on the minimap.",
					type = "toggle",
					get = function() return GetProfile().showMinimap end,
					set = function(_, val) GetProfile().showMinimap = val; FarmerNodes:OnConfigChanged() end,
					order = 10,
				},
				showWorldMap = {
					name = "Show on World Map",
					desc = "Draw resource nodes on the world map.",
					type = "toggle",
					get = function() return GetProfile().showWorldMap end,
					set = function(_, val) GetProfile().showWorldMap = val; FarmerNodes:OnConfigChanged() end,
					order = 20,
				},
				nodeDisplayMode = {
					name = "Node Display Mode",
					desc = "Control how resource nodes are displayed on the maps. 'Show Most Likely / Base Resource' will show common resources like Fel Iron instead of rare spawns like Khorium.",
					type = "select",
					values = {
						["likely"] = "Show Most Likely / Base Resource",
						["exact"] = "Show Stored/Exact Resource",
						["highest"] = "Show Highest Level Resource",
					},
					get = function() return GetProfile().nodeDisplayMode or "likely" end,
					set = function(_, val) GetProfile().nodeDisplayMode = val; FarmerNodes:OnConfigChanged() end,
					order = 25,
				},
				iconStyle = {
					name = "",
					type = "group",
					inline = true,
					order = 26,
					args = {
						all = NewIconOption(nil, "New Icons", 1),
						indent = { type = "description", name = " ", width = 0.15, order = 2 },
						ore = NewIconOption("Mining", "Mining", 3),
						herbs = NewIconOption("Herb Gathering", "Herbalism", 4),
					},
				},
				minimapTooltips = {
					name = "Minimap Tooltips",
					desc = "Show tooltips when mousing over minimap pins.",
					type = "toggle",
					get = function() return GetProfile().minimapTooltips end,
					set = function(_, val) GetProfile().minimapTooltips = val; FarmerNodes:OnConfigChanged() end,
					order = 30,
				},
				showLootHistory = {
					name = "Show Node Loot History",
					desc = "Record items looted from gathered nodes and display them on map and minimap pin tooltips.",
					type = "toggle",
					get = function() return GetProfile().showLootHistory ~= false end,
					set = function(_, val) GetProfile().showLootHistory = val; FarmerNodes:OnConfigChanged() end,
					order = 35,
				},
				showTrackingWarning = {
					name = "Show Tracking Warning",
					desc = "Show a reminder when you can enable a tracking spell without replacing an active tracker.",
					type = "toggle",
					get = function() return GetProfile().showTrackingWarning end,
					set = function(_, value)
						GetProfile().showTrackingWarning = value
						FarmerNodes:OnConfigChanged()
					end,
					order = 36,
				},
				trackingWarningOptions = {
					name = "Tracking Warning Options",
					type = "group",
					inline = true,
					order = 37,
					hidden = function() return not FarmerNodes.GetTrackingSpells end,
					args = {
						preferTrackingOrder = {
							name = "Use Tracking Priority",
							desc = "Suggest higher-priority tracking spells even when they replace an active tracker. Profession tracking starts at the top.",
							type = "toggle",
							order = 10,
							width = "full",
							get = function() return GetProfile().preferTrackingOrder end,
							set = function(_, value)
								GetProfile().preferTrackingOrder = value
								FarmerNodes:OnConfigChanged()
							end,
						},
						priority = {
							name = "Priority Order",
							type = "select",
							order = 20,
							values = function()
								local spells = TrackingSpells()
								local names = {}
								for rank, spellID in ipairs(FarmerNodes:GetTrackingOrder(spells)) do
									names[spellID] = ("%d. %s"):format(rank, spells[spellID].name)
								end
								return names
							end,
							sorting = TrackingOrder,
							get = function()
								local order = TrackingOrder()
								return order[SelectedTrackingRank(order)]
							end,
							set = function(_, spellID) selectedTrackingSpell = spellID end,
						},
						moveUp = {
							name = "Move Up",
							type = "execute",
							order = 30,
							width = "half",
							disabled = function() return SelectedTrackingRank(TrackingOrder()) <= 1 end,
							func = function() MoveTrackingSpell(-1) end,
						},
						moveDown = {
							name = "Move Down",
							type = "execute",
							order = 40,
							width = "half",
							disabled = function()
								local order = TrackingOrder()
								return SelectedTrackingRank(order) >= #order
							end,
							func = function() MoveTrackingSpell(1) end,
						},
						muted = {
							name = "Mute Tracking Warnings",
							desc = "Check the learned tracking spells you want to hide from the warning.",
							type = "multiselect",
							order = 50,
							values = TrackingNames,
							get = function(_, spellID) return GetProfile().mutedTrackingSpells[spellID] == true end,
							set = function(_, spellID, value)
								GetProfile().mutedTrackingSpells[spellID] = value or nil
								FarmerNodes:OnConfigChanged()
							end,
						},
					},
				},
				worldMapIconsInteractive = {
					name = "Interactive World Map Icons",
					desc = "Allows hovering and right-clicking icons on the World Map.",
					type = "toggle",
					get = function() return GetProfile().worldMapIconsInteractive end,
					set = function(_, val) GetProfile().worldMapIconsInteractive = val; FarmerNodes:OnConfigChanged() end,
					order = 40,
				},
				minimapScale = {
					name = "Minimap Pin Scale",
					desc = "Scale factor of minimap pins.",
					type = "range",
					min = 0.5, max = 2.0, step = 0.05,
					get = function() return GetProfile().minimapScale end,
					set = function(_, val) GetProfile().minimapScale = val; FarmerNodes:OnConfigChanged() end,
					order = 50,
				},
				minimapCircleScale = {
					name = "Minimap Circle Scale",
					desc = "Scale factor of the tracking circle indicators on the minimap.",
					type = "range",
					min = 0.5, max = 2.0, step = 0.05,
					get = function() return GetProfile().minimapCircleScale or 1.0 end,
					set = function(_, val) GetProfile().minimapCircleScale = val; FarmerNodes:OnConfigChanged() end,
					order = 52,
				},
				minimapCircleAlpha = {
					name = "Minimap Circle Opacity",
					desc = "Adjust the transparency of the tracking circle indicators on the minimap.",
					type = "range",
					min = 0.1, max = 1.0, step = 0.05,
					get = function() return GetProfile().minimapCircleAlpha or 0.6 end,
					set = function(_, val) GetProfile().minimapCircleAlpha = val; FarmerNodes:OnConfigChanged() end,
					order = 53,
				},
				minimapCircleSmartAlpha = {
					name = "Smart Circle Opacity",
					desc = "Dynamically lowers the circle indicator opacity in crowded areas to reduce clutter. Remains fully visible if no other nodes are within 5 yards.",
					type = "toggle",
					get = function() return GetProfile().minimapCircleSmartAlpha ~= false end,
					set = function(_, val) GetProfile().minimapCircleSmartAlpha = val; FarmerNodes:OnConfigChanged() end,
					order = 54,
				},
				minimapAlpha = {
					name = "Minimap Pin Opacity",
					desc = "Opacity of minimap pins.",
					type = "range",
					min = 0.1, max = 1.0, step = 0.05,
					get = function() return GetProfile().minimapAlpha or 0.6 end,
					set = function(_, val) GetProfile().minimapAlpha = val; FarmerNodes:OnConfigChanged() end,
					order = 55,
				},
				worldmapScale = {
					name = "World Map Pin Scale",
					desc = "Scale factor of world map pins.",
					type = "range",
					min = 0.5, max = 2.0, step = 0.05,
					get = function() return GetProfile().worldmapScale end,
					set = function(_, val) GetProfile().worldmapScale = val; FarmerNodes:OnConfigChanged() end,
					order = 60,
				},
				worldmapAlpha = {
					name = "World Map Pin Opacity",
					desc = "Opacity of world map pins.",
					type = "range",
					min = 0.1, max = 1.0, step = 0.05,
					get = function() return GetProfile().worldmapAlpha or 1.0 end,
					set = function(_, val) GetProfile().worldmapAlpha = val; FarmerNodes:OnConfigChanged() end,
					order = 65,
				},
				trackDistance = {
					name = "Tracking Radius (Yards)",
					desc = "Distance at which nodes transition into a simple circle indicator.",
					type = "range",
					min = 5, max = 200, step = 5,
					get = function() return GetProfile().trackDistance end,
					set = function(_, val) GetProfile().trackDistance = val; FarmerNodes:OnConfigChanged() end,
					order = 70,
				},
				ui_header = {
					name = "UI & Controls Settings",
					type = "header",
					order = 75,
				},
				showMinimapButton = {
					name = "Show Minimap Button",
					desc = "Shows the FarmerNodes minimap button for quick access.",
					type = "toggle",
					get = function() return not GetProfile().minimapButton.hide end,
					set = function(_, val)
						local hide = not val
						GetProfile().minimapButton.hide = hide
						local DBIcon = LibStub("LibDBIcon-1.0")
						if hide then
							DBIcon:Hide("FarmerNodes")
						else
							DBIcon:Show("FarmerNodes")
						end
					end,
					order = 80,
				},
				showMinimapButtonBorder = {
					name = "Show Minimap Button Border",
					desc = "Shows the gold circular border around the minimap button.",
					type = "toggle",
					get = function() return GetProfile().minimapButton.showBorder ~= false end,
					set = function(_, val)
						GetProfile().minimapButton.showBorder = val
						local DBIcon = LibStub("LibDBIcon-1.0", true)
						local button = DBIcon and DBIcon:GetMinimapButton("FarmerNodes")
						if button and button.border then
							button.border:SetShown(val)
						end
					end,
					order = 80.5,
				},
				resetUIPositions = {
					name = "Reset UI Positions",
					desc = "Resets the position of the Minimap Button back to default.",
					type = "execute",
					func = function()
						local profile = GetProfile()
						profile.minimapButton.minimapPos = 45
						
						local DBIcon = LibStub("LibDBIcon-1.0", true)
						if DBIcon then
							DBIcon:Refresh("FarmerNodes", profile.minimapButton)
							local button = DBIcon:GetMinimapButton("FarmerNodes")
							if button and button.border then
								button.border:SetShown(profile.minimapButton.showBorder ~= false)
							end
						end
						FarmerNodes:Print("UI positions have been reset.")
					end,
					order = 85,
				},
				keybindingsHeader = {
					name = "Keybindings",
					type = "header",
					order = 86,
				},
				openKeybindings = {
					name = "Open WoW Keybindings",
					desc = "Open the World of Warcraft Keybindings settings menu directly.",
					type = "execute",
					func = function()
						FarmerNodes:OpenKeybindingsMenu()
					end,
					order = 86.5,
				},
				toggleMinimapKey = {
					name = "Toggle Minimap Icons",
					desc = "Keybinding to toggle minimap resource icons.",
					type = "keybinding",
					get = function()
						return GetBindingKey("FARMERNODES_TOGGLE_MINIMAP")
					end,
					set = function(_, key)
						if InCombatLockdown() then
							FarmerNodes:Print("Keybindings cannot be changed during combat.")
							return
						end
						local oldKey = GetBindingKey("FARMERNODES_TOGGLE_MINIMAP")
						if oldKey then
							SetBinding(oldKey, nil)
						end
						if key and key ~= "" then
							SetBinding(key, "FARMERNODES_TOGGLE_MINIMAP")
						end
						SaveBindings(GetCurrentBindingSet())
					end,
					order = 87,
				},
				toggleWorldMapKey = {
					name = "Toggle World Map Icons",
					desc = "Keybinding to toggle world map resource icons.",
					type = "keybinding",
					get = function()
						return GetBindingKey("FARMERNODES_TOGGLE_WORLDMAP")
					end,
					set = function(_, key)
						if InCombatLockdown() then
							FarmerNodes:Print("Keybindings cannot be changed during combat.")
							return
						end
						local oldKey = GetBindingKey("FARMERNODES_TOGGLE_WORLDMAP")
						if oldKey then
							SetBinding(oldKey, nil)
						end
						if key and key ~= "" then
							SetBinding(key, "FARMERNODES_TOGGLE_WORLDMAP")
						end
						SaveBindings(GetCurrentBindingSet())
					end,
					order = 88,
				},
			}
		},
		grouping = {
			name = "Node Grouping (Clustering)",
			type = "group",
			order = 1.5,
			args = {
				enableGrouping = {
					name = "Enable Node Grouping",
					desc = "Group/cluster nearby nodes to reduce map clutter. Displays a single node representing the cluster in the center.",
					type = "toggle",
					get = function() return GetProfile().enableGrouping end,
					set = function(_, val)
						GetProfile().enableGrouping = val
						if val and (not FarmerNodesDB.clustered or not next(FarmerNodesDB.clustered)) then
							FarmerNodes.Database:RebuildAllClusters()
						end
						FarmerNodes:OnConfigChanged()
					end,
					order = 10,
				},
				disableMinimapCluster = {
					name = "Disable Clustering on Minimap",
					desc = "Keep showing individual raw nodes on the Minimap even when grouping is enabled.",
					type = "toggle",
					get = function() return GetProfile().disableMinimapCluster ~= false end,
					set = function(_, val)
						GetProfile().disableMinimapCluster = val
						FarmerNodes:OnConfigChanged()
					end,
					order = 12,
					disabled = function() return not GetProfile().enableGrouping end,
				},
				clusterSameTypeOnly = {
					name = "Only Cluster Same Node Types",
					desc = "When enabled, only nodes of the exact same type (e.g. Copper Vein) will be grouped together.",
					type = "toggle",
					get = function() return GetProfile().clusterSameTypeOnly end,
					set = function(_, val)
						GetProfile().clusterSameTypeOnly = val
						FarmerNodes:OnConfigChanged()
					end,
					order = 15,
					disabled = function() return not GetProfile().enableGrouping end,
				},
				groupingRange = {
					name = "Node Grouping Range (Yards)",
					desc = "Maximum distance between nodes to group them into a single cluster.",
					type = "range",
					min = 5, max = 150, step = 5,
					get = function() return GetProfile().groupingRange or 30 end,
					set = function(_, val)
						GetProfile().groupingRange = val
						FarmerNodes:OnConfigChanged()
					end,
					order = 20,
					disabled = function() return not GetProfile().enableGrouping end,
				},
				clusterSeparation = {
					name = "Cluster Separation (Yards)",
					desc = "Minimum distance required between separate clusters. Clusters closer than this will be merged.",
					type = "range",
					min = 5, max = 200, step = 5,
					get = function() return GetProfile().clusterSeparation or 50 end,
					set = function(_, val)
						GetProfile().clusterSeparation = val
						FarmerNodes:OnConfigChanged()
					end,
					order = 30,
					disabled = function() return not GetProfile().enableGrouping end,
				},
				rebuildClusters = {
					name = "Recalculate & Apply Clusters",
					desc = "Recompute all clusters using the current range and separation settings. This may cause a brief pause.",
					type = "execute",
					func = function()
						FarmerNodes.Database:RebuildAllClusters()
						FarmerNodes:OnConfigChanged()
						FarmerNodes:Print("All node clusters have been recalculated.")
					end,
					order = 35,
					disabled = function() return not GetProfile().enableGrouping end,
				},
				showClusterRadius = {
					name = "Show Cluster Radius on Hover",
					desc = "Displays a low-opacity circle showing the physical area/radius of the cluster when you mouse over it on the World Map.",
					type = "toggle",
					get = function() return GetProfile().showClusterRadius ~= false end,
					set = function(_, val) GetProfile().showClusterRadius = val; FarmerNodes:OnConfigChanged() end,
					order = 40,
					disabled = function() return not GetProfile().enableGrouping end,
				},
				clusterCircleAlpha = {
					name = "Radius Circle Opacity",
					desc = "Adjust the transparency of the cluster radius circle.",
					type = "range",
					min = 0.05, max = 0.5, step = 0.05,
					get = function() return GetProfile().clusterCircleAlpha or 0.15 end,
					set = function(_, val) GetProfile().clusterCircleAlpha = val; FarmerNodes:OnConfigChanged() end,
					order = 45,
					disabled = function() return not GetProfile().enableGrouping or GetProfile().showClusterRadius == false end,
				},
				showConnectionLines = {
					name = "Show Connection Lines",
					desc = "Draw thin green lines connecting the cluster center point to the individual sub-nodes.",
					type = "toggle",
					get = function() return GetProfile().showConnectionLines ~= false end,
					set = function(_, val) GetProfile().showConnectionLines = val; FarmerNodes:OnConfigChanged() end,
					order = 50,
					disabled = function() return not GetProfile().enableGrouping end,
				},
			}
		},
		categories = {
			name = "Categories & Locking",
			type = "group",
			order = 2,
			args = {}
		},
		filters = {
			name = "Filters",
			type = "group",
			childGroups = "tab",
			order = 2.5,
			args = {}
		},
		imports = {
			name = "Data Import",
			type = "group",
			order = 3,
			args = {
				header = {
					name = "Import Node Coordinates",
					type = "header",
					order = 1,
				},
				desc = {
					name = "Add bundled Forever Nodes locations or import coordinates from GatherMate2.",
					type = "description",
					order = 2,
				},
				gatherMateWarning = {
					type = "description",
					name = "|cffff4040GatherMate2 is not loaded. The bundled Forever Nodes import is available on WoW Forever.|r",
					hidden = function()
						local isAddOnLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
						return isAddOnLoaded and isAddOnLoaded("GatherMate2")
					end,
					order = 3,
				},
				importForever = {
					type = "execute",
					name = "Import All Bundled Forever Nodes",
					desc = "Add bundled herb, ore, and fishing locations. Existing pins at those coordinates are kept.",
					hidden = function() return not FarmerNodes.IsForever end,
					width = "full",
					func = function()
						local success, result = FarmerNodes.Importers:ImportForeverData()
						ReportImport(success, result, "Forever Nodes")
					end,
					order = 4,
				},
			}
		},
		maintenance = {
			name = "Database Maintenance",
			type = "group",
			order = 4,
			args = {
				sweep = {
					name = "Clean / De-duplicate Database",
					desc = "Cleans up all zones by removing duplicate coordinate entries that are located too close to each other.",
					type = "execute",
					func = function()
						FarmerNodes.Database:SweepDatabase()
						FarmerNodes:Print("Database swept and duplicate coordinates successfully removed.")
					end,
					order = 10,
				},
				clearLootHistory = {
					name = "Clear Node Loot History",
					desc = "Erase all recorded per-node loot history across all categories and zones.",
					type = "execute",
					confirm = true,
					confirmText = "Clear all recorded per-node loot history?",
					func = function()
						FarmerNodes.Database:ClearLootHistory()
						FarmerNodes:Print("All node loot history has been cleared.")
					end,
					order = 15,
				},
			}
		}
	}
}

-- Helper to dynamically populate category options
local function BuildCategoryOptions()
	local catArgs = options.args.categories.args
	local importArgs = options.args.imports.args
	local maintArgs = options.args.maintenance.args

	local orderIdx = 10
	for category in pairs(FarmerNodes.Categories) do
		-- Category Settings
		catArgs[category .. "_header"] = {
			name = category,
			type = "header",
			order = orderIdx,
		}
		catArgs[category .. "_show"] = {
			name = "Display Mode",
			desc = "Control when coordinates for this category are shown on maps.",
			type = "select",
			values = function()
				local modes = {
					["always"] = "Always Show",
					["never"] = "Never Show",
				}
				if category == "Fishing" then
					modes.profession = "Only With Fishing Profession"
					if FarmerNodes:SupportsFishingTracking() then
						modes.active = "Only When Find Fish Is Active"
					end
				else
					modes.active = "Only When Tracking Is Active"
				end
				return modes
			end,
			get = function() return FarmerNodes:GetCategoryDisplayMode(category) end,
			set = function(_, val) GetProfile().showCategories[category] = val; FarmerNodes:OnConfigChanged() end,
			order = orderIdx + 1,
		}
		catArgs[category .. "_lock"] = {
			name = "Lock Category Database",
			desc = "Prevents new nodes from being added to the database when gathering.",
			type = "toggle",
			get = function() return GetProfile().dbLocks[category] end,
			set = function(_, val) GetProfile().dbLocks[category] = val end,
			order = orderIdx + 2,
		}
		catArgs[category .. "_color"] = {
			name = "Minimap Circle Color",
			desc = "Set the color of the tracking circle indicator for this category on the minimap.",
			type = "color",
			hasAlpha = true,
			get = function()
				local c = GetCircleColor(category)
				return c.r, c.g, c.b, c.a
			end,
			set = function(_, r, g, b, a)
				local c = GetCircleColor(category)
				c.r, c.g, c.b, c.a = r, g, b, a
				FarmerNodes:OnConfigChanged()
			end,
			order = orderIdx + 3,
		}

		-- Imports Settings
		importArgs[category .. "_importHeader"] = {
			name = category,
			type = "header",
			order = orderIdx,
		}
		importArgs[category .. "_importSaved"] = {
			name = "Import GatherMate2 Saved Nodes",
			desc = function()
				local _, reason = FarmerNodes.Importers:GetGatherMateSource(category, false)
				return reason or "Import your recorded GatherMate2 locations."
			end,
			disabled = function() return not FarmerNodes.Importers:GetGatherMateSource(category, false) end,
			type = "execute",
			func = function()
				local success, result = FarmerNodes.Importers:ImportFromGatherMate2(category)
				ReportImport(success, result, "GatherMate2")
			end,
			order = orderIdx + 1,
		}
		
		if category ~= "Extract Gas" then
			importArgs[category .. "_importData"] = {
				name = "Import GatherMate2_Data",
				desc = function()
					local _, reason = FarmerNodes.Importers:GetGatherMateSource(category, true)
					return reason or "Import prefilled locations from GatherMate2_Data."
				end,
				disabled = function() return not FarmerNodes.Importers:GetGatherMateSource(category, true) end,
				type = "execute",
				func = function()
					local success, result = FarmerNodes.Importers:ImportFromGatherMateData(category)
					ReportImport(success, result, "GatherMate2_Data")
				end,
				order = orderIdx + 2,
			}
		end

		if FarmerNodes.Importers:HasForeverData(category) then
			importArgs[category .. "_importForever"] = {
				name = "Import Bundled Forever Nodes",
				desc = "Add bundled locations for this category. Existing pins at those coordinates are kept.",
				type = "execute",
				func = function()
					local success, result = FarmerNodes.Importers:ImportForeverData(category)
					ReportImport(success, result, "Forever Nodes")
				end,
				order = orderIdx + 3,
			}
		end

		-- Wipe Buttons
		maintArgs["wipe_" .. category] = {
			name = "Wipe " .. category .. " Coordinates",
			desc = "Permanently deletes all saved coordinates inside this category.",
			type = "execute",
			confirm = true,
			confirmText = "Are you absolutely sure you want to permanently delete all coordinates for: " .. category .. "? This cannot be undone.",
			func = function()
				local oldNodes = FarmerNodesDB.nodes[category]
				FarmerNodesDB.nodes[category] = {}
				if oldNodes then
					for zoneID, coords in pairs(oldNodes) do
						for c, id in pairs(coords) do
							FarmerNodes:DispatchEvent("OnDatabaseUpdated", zoneID, category, c, id, "DELETE")
						end
					end
				end
				FarmerNodes.Database:RebuildCategoryClusters(category)
				FarmerNodes:SendMessage("FarmerNodes_DataChanged")
				FarmerNodes:Print(category .. " database coordinates have been wiped.")
			end,
			order = orderIdx + 20,
		}

		orderIdx = orderIdx + 10
	end
end

local function FilterValues(category)
	local values = {}
	local iconFormat = FarmerNodes:UsesBundledIcons(category) and "|T%s:16:16|t %s" or "|T%s:16:16:0:0:64:64:4:60:4:60|t %s"
	for nodeID, name in pairs(FarmerNodes.ReverseNodeIDs[category]) do
		local icon = FarmerNodes:GetExactNodeIcon(category, nodeID)
		values[nodeID] = string.format(iconFormat, icon, name)
	end
	return values
end

-- Helper to dynamically populate per-node filter options
local function BuildFilterOptions()
	local filterArgs = options.args.filters.args
	local orderedCategories = { "Mining", "Herb Gathering", "Fishing", "Extract Gas", "Treasure" }

	for idx, category in ipairs(orderedCategories) do
		filterArgs[category] = {
			name = category,
			type = "group",
			order = idx * 10,
			args = {
				desc = {
					name = category == "Treasure" and "The automatic filter applies to checked nodes on both maps. Show All resets only the checkboxes."
						or "Checked nodes are shown on the Minimap and World Map. Uncheck a node to hide it.",
					type = "description",
					order = 1,
				},
				hideLowValueTreasure = category == "Treasure" and {
					name = "Hide low-value treasure",
					desc = "Hide Un'Goro Dirt Piles and Bloodpetal Sprouts. Show training chests only to rogues who can gain Lockpicking skill from them. Skill ranges are approximate.",
					type = "toggle",
					width = "full",
					order = 1.5,
					get = function() return GetProfile().hideLowValueTreasure end,
					set = function(_, value)
						GetProfile().hideLowValueTreasure = value
						FarmerNodes:OnConfigChanged()
					end,
				} or nil,
				nodes = {
					name = category,
					type = "multiselect",
					dialogControl = "FarmerNodesFilter",
					width = "full",
					values = function() return FilterValues(category) end,
					get = function(_, key)
						return not FarmerNodes:IsNodeFiltered(category, key)
					end,
					set = function(_, key, val)
						FarmerNodes:SetNodeFiltered(category, key, not val)
						FarmerNodes:OnConfigChanged()
					end,
					order = 10,
				},
			},
		}
	end
end

function Config:OnInitialize()
	BuildCategoryOptions()
	BuildFilterOptions()

	LibStub("AceConfig-3.0"):RegisterOptionsTable("FarmerNodes", options)
	-- Detach settings from the standard Blizzard Options panel
	-- FarmerNodes.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions("FarmerNodes", "FarmerNodes")

	FarmerNodes:RegisterChatCommand("farmer", "SlashCommand")
	FarmerNodes:RegisterChatCommand("fn", "SlashCommand")
end

function FarmerNodes:SlashCommand(input)
	local cmd = (input or ""):trim():lower()
	if not cmd or cmd == "" then
		local AceConfigDialog = LibStub("AceConfigDialog-3.0")
		if AceConfigDialog.OpenFrames["FarmerNodes"] then
			AceConfigDialog:Close("FarmerNodes")
		else
			AceConfigDialog:Open("FarmerNodes")
		end
	elseif cmd == "bind" or cmd == "keybind" or cmd == "keys" or cmd == "keybindings" then
		self:OpenKeybindingsMenu()
	elseif cmd == "sweep" then
		self.Database:SweepDatabase()
		self:Print("Database swept and duplicate coordinates successfully removed.")
	elseif cmd == "debug" then
		if self.Collector then
			self.Collector.debug = not self.Collector.debug
			self:Print("Collector debug logging: " .. (self.Collector.debug and "|cff00ff00Enabled|r" or "|cffff0000Disabled|r"))
		end
	else
		self:Print("Usage: /fn or /farmer (toggles settings), /fn bind (opens keybindings), /fn sweep (cleans coordinates database), /fn debug (toggles collector debug)")
	end
end

FarmerNodes.Config = Config
