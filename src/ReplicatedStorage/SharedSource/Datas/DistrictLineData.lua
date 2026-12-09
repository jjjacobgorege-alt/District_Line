--[[
	DistrictLineData
	----------------
	Single source of truth for the District Line recreation (Phase 1).

	Contains:
	  * Line metadata and TfL brand colours
	  * All 60 District Line stations (name, zone, platforms, interchanges, schematic position)
	  * The six physical branches, in running order
	  * The six service patterns (routes) trains run
	  * S7 Stock rolling stock specification
	  * World scale constants used by DistrictLineService when building geometry

	Positions are a SCHEMATIC layout, not geographic. The trunk runs west -> east
	along +X (Earl's Court at X = 0). Branches leave the trunk roughly where they do
	in real life (Wimbledon to the south-west, Richmond/Ealing to the north-west,
	Edgware Road to the north).
]]

local DistrictLineData = {}

--------------------------------------------------------------------------------
-- LINE METADATA
--------------------------------------------------------------------------------

DistrictLineData.Line = {
	Name = "District",
	FullName = "District Line",
	Code = "DI",
	Operator = "London Underground",
	-- TfL District line green (#007A33)
	Colour = Color3.fromRGB(0, 122, 51),
	ColourHex = "#007A33",
	TextColour = Color3.fromRGB(255, 255, 255),
	TotalStations = 60,
	TotalBranches = 6,
}

--- Brand colours used for interchange badges on signage and the line map.
DistrictLineData.InterchangeColours = {
	["Bakerloo"] = Color3.fromRGB(179, 99, 5),
	["Central"] = Color3.fromRGB(227, 32, 23),
	["Circle"] = Color3.fromRGB(255, 211, 41),
	["District"] = Color3.fromRGB(0, 122, 51),
	["Hammersmith & City"] = Color3.fromRGB(244, 145, 168),
	["Jubilee"] = Color3.fromRGB(160, 165, 169),
	["Metropolitan"] = Color3.fromRGB(155, 0, 88),
	["Northern"] = Color3.fromRGB(0, 0, 0),
	["Piccadilly"] = Color3.fromRGB(0, 54, 136),
	["Victoria"] = Color3.fromRGB(0, 152, 212),
	["Waterloo & City"] = Color3.fromRGB(149, 205, 186),
	["Elizabeth"] = Color3.fromRGB(105, 80, 161),
	["DLR"] = Color3.fromRGB(0, 164, 167),
	["Overground"] = Color3.fromRGB(238, 124, 14),
	["Tram"] = Color3.fromRGB(132, 184, 23),
	["National Rail"] = Color3.fromRGB(27, 62, 143),
	["c2c"] = Color3.fromRGB(176, 0, 108),
}

--------------------------------------------------------------------------------
-- WORLD SCALE
--------------------------------------------------------------------------------

--[[
	Everything the line builder needs to size the world consistently.
	Scale is deliberately compressed versus real life (~1 stud is a little over
	half a metre) so the line stays playable while cars remain proportioned to a
	Roblox character.

	Trunk station spacing is derived so a full 7-car S7 always fits inside the gap.
]]
DistrictLineData.Scale = {
	TrunkStationSpacing = 700, -- studs between adjacent trunk stations
	BranchStationSpacing = 600, -- studs between adjacent branch stations

	TrackGauge = 5.6, -- distance between the running rails
	TrackSeparation = 11, -- centre-to-centre distance of the up / down tracks
	LeftHandRunning = true, -- Underground trains run on the left

	TrackbedWidth = 13,
	TrackbedHeight = 0.8,
	RailHeight = 0.5,
	RailWidth = 0.45,

	PlatformLength = 340,
	PlatformWidth = 14,
	PlatformHeight = 4.2,
	PlatformOffset = 11, -- platform centre distance from track centre

	CorridorHeight = 14, -- clear height above rail level
	CurveSmoothing = 0.5, -- Catmull-Rom tension used for track curves
	TerrainHeight = 0, -- ground level the whole network sits on
}

--------------------------------------------------------------------------------
-- STATIONS  (all 60)
--------------------------------------------------------------------------------
--[[
	Fields:
		Name         display name
		Zone         TfL fare zone string (e.g. "1", "2/3")
		Platforms    number of platform faces in the real station
		Interchanges other Underground / rail lines serving the station
		X, Z         schematic position in studs (Y is derived from ground level)
		Terminus     true if trains can terminate / reverse here
		StepFree     step-free access from street to platform
		Branch       branch this station primarily belongs to
		Opened       year opened (for platform signage detail)
]]
DistrictLineData.Stations = {

	------------------------------------------------------------------ MAINLINE
	EarlsCourt = {
		Name = "Earl's Court", Zone = "1/2", Platforms = 6, Branch = "Mainline",
		Interchanges = { "Piccadilly" }, Terminus = true, StepFree = true, Opened = "1871",
		X = 0, Z = 0,
	},
	GloucesterRoad = {
		Name = "Gloucester Road", Zone = "1", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Piccadilly", "Circle" }, Terminus = false, StepFree = false, Opened = "1868",
		X = 700, Z = 0,
	},
	SouthKensington = {
		Name = "South Kensington", Zone = "1", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Piccadilly", "Circle" }, Terminus = false, StepFree = false, Opened = "1868",
		X = 1400, Z = 0,
	},
	SloaneSquare = {
		Name = "Sloane Square", Zone = "1", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Circle" }, Terminus = false, StepFree = false, Opened = "1868",
		X = 2100, Z = 0,
	},
	Victoria = {
		Name = "Victoria", Zone = "1", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Victoria", "Circle", "National Rail" }, Terminus = true, StepFree = true, Opened = "1868",
		X = 2800, Z = 0,
	},
	StJamessPark = {
		Name = "St James's Park", Zone = "1", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Circle" }, Terminus = false, StepFree = false, Opened = "1868",
		X = 3500, Z = 0,
	},
	Westminster = {
		Name = "Westminster", Zone = "1", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Jubilee", "Circle" }, Terminus = false, StepFree = true, Opened = "1868",
		X = 4200, Z = 0,
	},
	Embankment = {
		Name = "Embankment", Zone = "1", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Bakerloo", "Northern", "Circle" }, Terminus = false, StepFree = false, Opened = "1870",
		X = 4900, Z = 0,
	},
	Temple = {
		Name = "Temple", Zone = "1", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Circle" }, Terminus = false, StepFree = false, Opened = "1870",
		X = 5600, Z = 0,
	},
	Blackfriars = {
		Name = "Blackfriars", Zone = "1", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Circle", "National Rail" }, Terminus = false, StepFree = true, Opened = "1870",
		X = 6300, Z = 0,
	},
	MansionHouse = {
		Name = "Mansion House", Zone = "1", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Circle" }, Terminus = false, StepFree = false, Opened = "1871",
		X = 7000, Z = 0,
	},
	CannonStreet = {
		Name = "Cannon Street", Zone = "1", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Circle", "National Rail" }, Terminus = false, StepFree = false, Opened = "1884",
		X = 7700, Z = 0,
	},
	Monument = {
		Name = "Monument", Zone = "1", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Circle", "Northern", "Central", "Waterloo & City", "DLR" },
		Terminus = false, StepFree = false, Opened = "1884",
		X = 8400, Z = 0,
	},
	TowerHill = {
		Name = "Tower Hill", Zone = "1", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Circle", "DLR" }, Terminus = true, StepFree = true, Opened = "1882",
		X = 9100, Z = 0,
	},
	AldgateEast = {
		Name = "Aldgate East", Zone = "1", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Hammersmith & City" }, Terminus = false, StepFree = false, Opened = "1884",
		X = 9800, Z = 0,
	},
	Whitechapel = {
		Name = "Whitechapel", Zone = "2", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Hammersmith & City", "Overground", "Elizabeth" },
		Terminus = false, StepFree = true, Opened = "1876",
		X = 10500, Z = 0,
	},
	StepneyGreen = {
		Name = "Stepney Green", Zone = "2", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Hammersmith & City" }, Terminus = false, StepFree = false, Opened = "1902",
		X = 11200, Z = 0,
	},
	MileEnd = {
		Name = "Mile End", Zone = "2", Platforms = 4, Branch = "Mainline",
		Interchanges = { "Central", "Hammersmith & City" }, Terminus = false, StepFree = true, Opened = "1902",
		X = 11900, Z = 0,
	},
	BowRoad = {
		Name = "Bow Road", Zone = "2", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Hammersmith & City" }, Terminus = false, StepFree = false, Opened = "1902",
		X = 12600, Z = 0,
	},
	BromleyByBow = {
		Name = "Bromley-by-Bow", Zone = "2/3", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Hammersmith & City" }, Terminus = false, StepFree = false, Opened = "1902",
		X = 13300, Z = 0,
	},
	WestHam = {
		Name = "West Ham", Zone = "2/3", Platforms = 8, Branch = "Mainline",
		Interchanges = { "Jubilee", "Hammersmith & City", "DLR", "Elizabeth", "National Rail" },
		Terminus = true, StepFree = true, Opened = "1902",
		X = 14000, Z = 0,
	},
	Plaistow = {
		Name = "Plaistow", Zone = "3", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Hammersmith & City" }, Terminus = false, StepFree = false, Opened = "1902",
		X = 14700, Z = 0,
	},
	UptonPark = {
		Name = "Upton Park", Zone = "3", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Hammersmith & City" }, Terminus = false, StepFree = false, Opened = "1902",
		X = 15400, Z = 0,
	},
	EastHam = {
		Name = "East Ham", Zone = "3", Platforms = 2, Branch = "Mainline",
		Interchanges = { "Hammersmith & City" }, Terminus = false, StepFree = true, Opened = "1902",
		X = 16100, Z = 0,
	},
	Barking = {
		Name = "Barking", Zone = "4", Platforms = 8, Branch = "Mainline",
		Interchanges = { "Hammersmith & City", "Overground", "c2c", "National Rail" },
		Terminus = true, StepFree = true, Opened = "1854",
		X = 16800, Z = 0,
	},
	Upney = {
		Name = "Upney", Zone = "4", Platforms = 2, Branch = "Mainline",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1932",
		X = 17500, Z = 0,
	},
	Becontree = {
		Name = "Becontree", Zone = "5", Platforms = 2, Branch = "Mainline",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1926",
		X = 18200, Z = 0,
	},
	DagenhamHeathway = {
		Name = "Dagenham Heathway", Zone = "5", Platforms = 2, Branch = "Mainline",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1932",
		X = 18900, Z = 0,
	},
	DagenhamEast = {
		Name = "Dagenham East", Zone = "5", Platforms = 2, Branch = "Mainline",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1885",
		X = 19600, Z = 0,
	},
	ElmPark = {
		Name = "Elm Park", Zone = "6", Platforms = 2, Branch = "Mainline",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1935",
		X = 20300, Z = 0,
	},
	Hornchurch = {
		Name = "Hornchurch", Zone = "6", Platforms = 2, Branch = "Mainline",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1885",
		X = 21000, Z = 0,
	},
	UpminsterBridge = {
		Name = "Upminster Bridge", Zone = "6", Platforms = 2, Branch = "Mainline",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1934",
		X = 21700, Z = 0,
	},
	Upminster = {
		Name = "Upminster", Zone = "6", Platforms = 6, Branch = "Mainline",
		Interchanges = { "c2c", "National Rail", "Overground" }, Terminus = true, StepFree = true, Opened = "1885",
		X = 22400, Z = 0,
	},

	------------------------------------------------------------------ WIMBLEDON
	WestBrompton = {
		Name = "West Brompton", Zone = "2", Platforms = 4, Branch = "Wimbledon",
		Interchanges = { "Overground" }, Terminus = false, StepFree = true, Opened = "1866",
		X = -300, Z = 600,
	},
	FulhamBroadway = {
		Name = "Fulham Broadway", Zone = "2", Platforms = 3, Branch = "Wimbledon",
		Interchanges = {}, Terminus = false, StepFree = true, Opened = "1880",
		X = -500, Z = 1200,
	},
	ParsonsGreen = {
		Name = "Parsons Green", Zone = "2", Platforms = 2, Branch = "Wimbledon",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1880",
		X = -650, Z = 1800,
	},
	PutneyBridge = {
		Name = "Putney Bridge", Zone = "2", Platforms = 2, Branch = "Wimbledon",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1880",
		X = -750, Z = 2400,
	},
	EastPutney = {
		Name = "East Putney", Zone = "2/3", Platforms = 2, Branch = "Wimbledon",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1889",
		X = -800, Z = 3000,
	},
	Southfields = {
		Name = "Southfields", Zone = "3", Platforms = 2, Branch = "Wimbledon",
		Interchanges = {}, Terminus = false, StepFree = true, Opened = "1889",
		X = -820, Z = 3600,
	},
	WimbledonPark = {
		Name = "Wimbledon Park", Zone = "3", Platforms = 2, Branch = "Wimbledon",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1889",
		X = -830, Z = 4200,
	},
	Wimbledon = {
		Name = "Wimbledon", Zone = "3", Platforms = 4, Branch = "Wimbledon",
		Interchanges = { "Tram", "National Rail" }, Terminus = true, StepFree = true, Opened = "1889",
		X = -840, Z = 4800,
	},

	------------------------------------------------------------------- RICHMOND
	WestKensington = {
		Name = "West Kensington", Zone = "2", Platforms = 4, Branch = "Richmond",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1874",
		X = -500, Z = -600,
	},
	BaronsCourt = {
		Name = "Barons Court", Zone = "2", Platforms = 4, Branch = "Richmond",
		Interchanges = { "Piccadilly" }, Terminus = false, StepFree = false, Opened = "1905",
		X = -800, Z = -1100,
	},
	Hammersmith = {
		Name = "Hammersmith", Zone = "2", Platforms = 6, Branch = "Richmond",
		Interchanges = { "Piccadilly", "Circle", "Hammersmith & City" },
		Terminus = true, StepFree = true, Opened = "1874",
		X = -1100, Z = -1500,
	},
	RavenscourtPark = {
		Name = "Ravenscourt Park", Zone = "2", Platforms = 2, Branch = "Richmond",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1873",
		X = -1300, Z = -1800,
	},
	StamfordBrook = {
		Name = "Stamford Brook", Zone = "2", Platforms = 2, Branch = "Richmond",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1912",
		X = -1500, Z = -2100,
	},
	TurnhamGreen = {
		Name = "Turnham Green", Zone = "2/3", Platforms = 4, Branch = "Richmond",
		Interchanges = { "Piccadilly" }, Terminus = false, StepFree = false, Opened = "1877",
		X = -1700, Z = -2400,
	},
	Gunnersbury = {
		Name = "Gunnersbury", Zone = "3", Platforms = 3, Branch = "Richmond",
		Interchanges = { "Overground" }, Terminus = false, StepFree = false, Opened = "1877",
		X = -1850, Z = -2800,
	},
	KewGardens = {
		Name = "Kew Gardens", Zone = "3/4", Platforms = 2, Branch = "Richmond",
		Interchanges = { "Overground" }, Terminus = false, StepFree = false, Opened = "1877",
		X = -1950, Z = -3300,
	},
	Richmond = {
		Name = "Richmond", Zone = "4", Platforms = 4, Branch = "Richmond",
		Interchanges = { "Overground", "National Rail" }, Terminus = true, StepFree = true, Opened = "1877",
		X = -2000, Z = -3800,
	},

	------------------------------------------------------------ EALING BROADWAY
	ChiswickPark = {
		Name = "Chiswick Park", Zone = "3", Platforms = 2, Branch = "EalingBroadway",
		Interchanges = {}, Terminus = false, StepFree = false, Opened = "1879",
		X = -2050, Z = -2500,
	},
	ActonTown = {
		Name = "Acton Town", Zone = "3", Platforms = 4, Branch = "EalingBroadway",
		Interchanges = { "Piccadilly" }, Terminus = true, StepFree = false, Opened = "1879",
		X = -2400, Z = -2550,
	},
	EalingCommon = {
		Name = "Ealing Common", Zone = "3", Platforms = 2, Branch = "EalingBroadway",
		Interchanges = { "Piccadilly" }, Terminus = false, StepFree = false, Opened = "1879",
		X = -2800, Z = -2600,
	},
	EalingBroadway = {
		Name = "Ealing Broadway", Zone = "3", Platforms = 6, Branch = "EalingBroadway",
		Interchanges = { "Central", "Elizabeth", "National Rail" },
		Terminus = true, StepFree = true, Opened = "1879",
		X = -3200, Z = -2650,
	},

	---------------------------------------------------------------- EDGWARE ROAD
	HighStreetKensington = {
		Name = "High Street Kensington", Zone = "1", Platforms = 4, Branch = "EdgwareRoad",
		Interchanges = { "Circle" }, Terminus = false, StepFree = true, Opened = "1868",
		X = -200, Z = -650,
	},
	NottingHillGate = {
		Name = "Notting Hill Gate", Zone = "1/2", Platforms = 4, Branch = "EdgwareRoad",
		Interchanges = { "Central", "Circle" }, Terminus = false, StepFree = false, Opened = "1868",
		X = -50, Z = -1250,
	},
	Bayswater = {
		Name = "Bayswater", Zone = "1", Platforms = 2, Branch = "EdgwareRoad",
		Interchanges = { "Circle" }, Terminus = false, StepFree = false, Opened = "1868",
		X = 100, Z = -1850,
	},
	Paddington = {
		Name = "Paddington", Zone = "1", Platforms = 4, Branch = "EdgwareRoad",
		Interchanges = { "Bakerloo", "Circle", "Hammersmith & City", "Elizabeth", "National Rail" },
		Terminus = true, StepFree = true, Opened = "1863",
		X = 300, Z = -2400,
	},
	EdgwareRoad = {
		Name = "Edgware Road", Zone = "1", Platforms = 4, Branch = "EdgwareRoad",
		Interchanges = { "Bakerloo", "Circle", "Hammersmith & City" },
		Terminus = true, StepFree = false, Opened = "1863",
		X = 500, Z = -2900,
	},

	--------------------------------------------------------------------- OLYMPIA
	KensingtonOlympia = {
		Name = "Kensington (Olympia)", Zone = "2", Platforms = 3, Branch = "Olympia",
		Interchanges = { "Overground", "National Rail" }, Terminus = true, StepFree = true, Opened = "1864",
		X = -700, Z = -150,
	},
}

--------------------------------------------------------------------------------
-- BRANCHES  (physical track, in running order west -> east / outbound)
--------------------------------------------------------------------------------

DistrictLineData.Branches = {
	Mainline = {
		Name = "Upminster – Earl's Court",
		Stations = {
			"EarlsCourt", "GloucesterRoad", "SouthKensington", "SloaneSquare", "Victoria",
			"StJamessPark", "Westminster", "Embankment", "Temple", "Blackfriars",
			"MansionHouse", "CannonStreet", "Monument", "TowerHill", "AldgateEast",
			"Whitechapel", "StepneyGreen", "MileEnd", "BowRoad", "BromleyByBow",
			"WestHam", "Plaistow", "UptonPark", "EastHam", "Barking",
			"Upney", "Becontree", "DagenhamHeathway", "DagenhamEast", "ElmPark",
			"Hornchurch", "UpminsterBridge", "Upminster",
		},
	},
	Wimbledon = {
		Name = "Wimbledon – Earl's Court",
		Stations = {
			"EarlsCourt", "WestBrompton", "FulhamBroadway", "ParsonsGreen", "PutneyBridge",
			"EastPutney", "Southfields", "WimbledonPark", "Wimbledon",
		},
	},
	Richmond = {
		Name = "Richmond – Earl's Court",
		Stations = {
			"EarlsCourt", "WestKensington", "BaronsCourt", "Hammersmith", "RavenscourtPark",
			"StamfordBrook", "TurnhamGreen", "Gunnersbury", "KewGardens", "Richmond",
		},
	},
	EalingBroadway = {
		Name = "Ealing Broadway – Turnham Green",
		Stations = {
			"TurnhamGreen", "ChiswickPark", "ActonTown", "EalingCommon", "EalingBroadway",
		},
	},
	EdgwareRoad = {
		Name = "Edgware Road – Earl's Court",
		Stations = {
			"EarlsCourt", "HighStreetKensington", "NottingHillGate", "Bayswater", "Paddington",
			"EdgwareRoad",
		},
	},
	Olympia = {
		Name = "Kensington (Olympia) – Earl's Court",
		Stations = { "EarlsCourt", "KensingtonOlympia" },
	},
}

--------------------------------------------------------------------------------
-- ROUTES  (service patterns trains actually run)
--------------------------------------------------------------------------------

--- Builds a new list that walks the given list backwards.
local function reversed(list)
	local out = {}
	for i = #list, 1, -1 do
		out[#out + 1] = list[i]
	end
	return out
end

--- Appends `list` onto `out`, optionally skipping the first N entries (to avoid
--- duplicating the station where two sections join).
local function append(out, list, skipFirst)
	for i = (skipFirst or 0) + 1, #list do
		out[#out + 1] = list[i]
	end
	return out
end

--- Returns a slice of `list` from `fromIndex` to `toIndex` inclusive.
local function slice(list, fromIndex, toIndex)
	local out = {}
	for i = fromIndex, toIndex do
		out[#out + 1] = list[i]
	end
	return out
end

local mainline = DistrictLineData.Branches.Mainline.Stations
local wimbledon = DistrictLineData.Branches.Wimbledon.Stations
local richmond = DistrictLineData.Branches.Richmond.Stations
local ealing = DistrictLineData.Branches.EalingBroadway.Stations
local edgware = DistrictLineData.Branches.EdgwareRoad.Stations
local olympia = DistrictLineData.Branches.Olympia.Stations

local TOWER_HILL_INDEX = 14 -- index of Tower Hill within the mainline list

-- 1. Upminster <-> Earl's Court: the core trunk service.
local routeUpminster = slice(mainline, 1, #mainline)

-- 2. Wimbledon <-> Tower Hill: branch in, terminate before Aldgate East.
-- reversed(wimbledon) already ends at Earl's Court, so the trunk picks up from
-- Gloucester Road (mainline index 2) without repeating the interchange.
local routeWimbledonTowerHill = append(append({}, reversed(wimbledon), 0),
	slice(mainline, 2, TOWER_HILL_INDEX))

-- 3. Richmond <-> Upminster.
local routeRichmondUpminster = append(append({}, reversed(richmond), 0), slice(mainline, 2, #mainline))

-- 4. Ealing Broadway <-> Upminster (Ealing branch joins at Turnham Green).
local routeEalingUpminster = append(append({}, reversed(ealing), 0), {})
do
	-- Turnham Green is the last entry of reversed(ealing); continue west->east
	-- from Turnham Green along the Richmond branch down to Earl's Court.
	local richmondReversed = reversed(richmond) -- {Richmond, ..., TurnhamGreen, ...}
	local turnhamIndex
	for i, id in ipairs(richmondReversed) do
		if id == "TurnhamGreen" then
			turnhamIndex = i
			break
		end
	end
	append(routeEalingUpminster, slice(richmondReversed, (turnhamIndex or 1) + 1, #richmondReversed), 0)
	append(routeEalingUpminster, slice(mainline, 2, #mainline), 0)
end

-- 5. Edgware Road <-> Wimbledon.
-- reversed(edgware) ends at Earl's Court; continue onto the Wimbledon branch.
local routeEdgwareWimbledon = append(append({}, reversed(edgware), 0),
	slice(wimbledon, 2, #wimbledon))

-- 6. Kensington (Olympia) shuttle.
local routeOlympiaShuttle = slice(olympia, 1, #olympia)

DistrictLineData.Routes = {
	{
		Id = "UpminsterEarlsCourt",
		Name = "Upminster – Earl's Court",
		Display = "Upminster",
		Stations = routeUpminster,
		Trains = 1,
		Enabled = true,
		DwellTime = 20,
	},
	{
		Id = "WimbledonTowerHill",
		Name = "Wimbledon – Tower Hill",
		Display = "Tower Hill",
		Stations = routeWimbledonTowerHill,
		Trains = 1,
		Enabled = true,
		DwellTime = 18,
	},
	{
		Id = "RichmondUpminster",
		Name = "Richmond – Upminster",
		Display = "Upminster",
		Stations = routeRichmondUpminster,
		Trains = 1,
		Enabled = true,
		DwellTime = 18,
	},
	{
		Id = "EalingUpminster",
		Name = "Ealing Broadway – Upminster",
		Display = "Upminster",
		Stations = routeEalingUpminster,
		Trains = 1,
		Enabled = true,
		DwellTime = 18,
	},
	{
		Id = "EdgwareWimbledon",
		Name = "Edgware Road – Wimbledon",
		Display = "Wimbledon",
		Stations = routeEdgwareWimbledon,
		Trains = 1,
		Enabled = false,
		DwellTime = 18,
	},
	{
		Id = "OlympiaShuttle",
		Name = "Kensington (Olympia) – Earl's Court",
		Display = "Earl's Court",
		Stations = routeOlympiaShuttle,
		Trains = 1,
		Enabled = false,
		DwellTime = 15,
	},
}

--------------------------------------------------------------------------------
-- ROLLING STOCK — S7 STOCK
--------------------------------------------------------------------------------

DistrictLineData.Stock = {
	Name = "S7 Stock",
	FullName = "London Underground S7 Stock",
	Manufacturer = "Bombardier Transportation (Derby)",
	EnteredService = 2010,
	LinesOperated = { "District", "Circle", "Hammersmith & City" },

	CarsPerUnit = 7,
	-- "Driving Motor" ends have a cab; "Trailer" cars are intermediate.
	Formation = {
		"Driving Motor", "Trailer", "Trailer", "Motor", "Trailer", "Trailer", "Driving Motor",
	},

	-- Geometry in studs (kept proportional to a Roblox character).
	CarLength = 44,
	CarWidth = 9.5,
	CarHeight = 11,
	CarGap = 2,
	FloorHeight = 3.2,
	RoofHeight = 10.4,
	DoorWidth = 5.2,
	DoorHeight = 7.4,
	DoorsPerSidePerCar = 3,
	WindowHeight = 3.6,
	WheelRadius = 1.5,

	-- Performance.
	MaxSpeed = 78, -- studs per second (~ decent line speed)
	Acceleration = 22, -- studs per second squared
	ServiceBrake = 30,
	EmergencyBrake = 55,
	DoorOpenTime = 1.2,
	DoorCloseTime = 1.2,
	DwellTime = 18, -- seconds stopped with doors open

	--[[
		Livery. S7 Stock is largely unpainted aluminium with a dark window band
		and red door leaves; cab fronts are dark with a red lower panel.
		Adjust freely if you want a different period or variant.
	]]
	Livery = {
		Body = Color3.fromRGB(200, 203, 206), -- brushed aluminium / off-white
		BodyTrim = Color3.fromRGB(168, 172, 176),
		WindowBand = Color3.fromRGB(32, 34, 38), -- dark charcoal glazing band
		Glass = Color3.fromRGB(46, 60, 74),
		Door = Color3.fromRGB(206, 32, 41), -- TfL red door leaves
		Roof = Color3.fromRGB(120, 123, 127),
		Skirt = Color3.fromRGB(58, 60, 64),
		CabFront = Color3.fromRGB(38, 40, 44),
		CabRed = Color3.fromRGB(206, 32, 41),
		Headlight = Color3.fromRGB(255, 248, 220),
		TailLight = Color3.fromRGB(220, 30, 30),
	},

	--[[
		Next-station display strings. {station} and {next} are substituted.
	]]
	Announcements = {
		Arriving = "This train is for {next}.",
		DoorsOpen = "This is {station}. Doors open on the {side}.",
		DoorsClosing = "Doors closing. Please stand clear of the doors.",
		Departed = "The next station is {next}.",
		Terminus = "This train terminates here. All change please.",
	},
}

--------------------------------------------------------------------------------
-- HELPERS
--------------------------------------------------------------------------------

--- Returns the station record for `stationId`, or nil.
function DistrictLineData.GetStation(stationId)
	return DistrictLineData.Stations[stationId]
end

--- Returns the display name for `stationId` ("Unknown" when missing).
function DistrictLineData.GetStationName(stationId)
	local station = DistrictLineData.Stations[stationId]
	return station and station.Name or "Unknown"
end

--- Returns the branch record for `branchKey`, or nil.
function DistrictLineData.GetBranch(branchKey)
	return DistrictLineData.Branches[branchKey]
end

--- Returns the route record for `routeId`, or nil.
function DistrictLineData.GetRoute(routeId)
	for _, route in ipairs(DistrictLineData.Routes) do
		if route.Id == routeId then
			return route
		end
	end
	return nil
end

--- Returns a new list of every station id on the District Line, sorted alphabetically
--- by display name. Used by the line map UI.
function DistrictLineData.GetAlphabeticalStations()
	local out = {}
	for id in pairs(DistrictLineData.Stations) do
		out[#out + 1] = id
	end
	table.sort(out, function(a, b)
		return DistrictLineData.Stations[a].Name < DistrictLineData.Stations[b].Name
	end)
	return out
end

--- Iterates the branch keys in a stable order.
DistrictLineData.BranchOrder = {
	"Mainline", "Wimbledon", "Richmond", "EalingBroadway", "Edgware