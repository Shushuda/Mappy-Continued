-- 10/14/2020 - Updated to support new Backdrop requirments in Shadowlands - LynchburgJack

local _
_, Mappy = ...

local gAddonName = select(1, ...)

gMappy_Settings = nil

-- MBB compatibility
Mappy.MBBenabled = nil

-- FarmHud compatibility
Mappy.FarmHudEnabled = nil

-- Immersion compatibility
Mappy.ImmersionEnabled = nil

-- 12.0.7: Blizzard removed Minimap:SetBlipTexture() from API
Mappy.enableBlips = false

-- WoW Forever client
Mappy.IsForeverClient = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT

Mappy.StackingInfo = {}

Mappy.CoordAnchorInfo = {}

Mappy.FadeStart = nil
Mappy.FadeTarget = nil
Mappy.MinimapFaderAlpha = 1
Mappy.ButtonFaderAlpha = 1
Mappy.FadeDuration = 0.25
Mappy.IsHovering = false
Mappy.ButtonHideDelay = 3
Mappy.ButtonFadeDuration = 0.2
Mappy.ButtonsHidden = false
-- Frames whose mouse Mappy turned off at 0% alpha
Mappy.ClickThroughFrames = {}

-- Border tint. Retail's tooltip art at 85% is closest to the old border
-- Forever's is drawn as is
Mappy.BorderTint = Mappy.IsForeverClient and 1 or 0.85

-- Like Blizzard's SetupPieceVisuals(), but can flip a piece upside down
local function setupBorderPiece(pContainer, pPiece, pSetup, pPieceLayout)
    local vInfo = C_Texture.GetAtlasInfo(pPieceLayout.atlas)
    if not vInfo then
        return
    end

    pPiece:SetHorizTile(vInfo.tilesHorizontally)
    pPiece:SetVertTile(vInfo.tilesVertically)
    -- Texture coordinates go before the atlas, as Blizzard does for its mirrored pieces
    if pPieceLayout.flip then
        pPiece:SetTexCoord(0, 1, 1, 0)
    else
        pPiece:SetTexCoord(0, 1, 0, 1)
    end
    pPiece:SetAtlas(pPieceLayout.atlas, true)
end

-- Forever-style border, same as menu windows (Forever client)
-- The window's top has a title bar, so the top uses the bottom pieces upside down
-- Offsets are from Mappy's backdrop, which sits 4 outside the map
-- So the sides are 17, 12, 7 and 12 outside the map (left, top, right, bottom)
Mappy.WindowBorderLayout = {
    disableSharpening = true,
    setupPieceVisualsFunction = setupBorderPiece,
    TopLeftCorner = { atlas = "UI-Frame-Metal-CornerBottomLeft", x = -13, y = 8, flip = true },
    TopRightCorner = { atlas = "UI-Frame-Metal-CornerBottomRight", x = 3, y = 8, flip = true },
    BottomLeftCorner = { atlas = "UI-Frame-Metal-CornerBottomLeft", x = -13, y = -8 },
    BottomRightCorner = { atlas = "UI-Frame-Metal-CornerBottomRight", x = 3, y = -8 },
    TopEdge = { atlas = "_UI-Frame-Metal-EdgeBottom", flip = true },
    BottomEdge = { atlas = "_UI-Frame-Metal-EdgeBottom" },
    LeftEdge = { atlas = "!UI-Frame-Metal-EdgeLeft" },
    RightEdge = { atlas = "!UI-Frame-Metal-EdgeRight" },
}

-- Window border art sizes the offsets were tuned with (Forever 1.60.1)
Mappy.WindowBorderArtSizes = {
    ["UI-Frame-Metal-CornerBottomLeft"] = { width = 95, height = 100 },
    ["UI-Frame-Metal-CornerBottomRight"] = { width = 95, height = 100 },
    ["!UI-Frame-Metal-EdgeLeft"] = { width = 95 },
    ["!UI-Frame-Metal-EdgeRight"] = { width = 95 },
    ["_UI-Frame-Metal-EdgeBottom"] = { height = 100 },
}

-- Each window border corner's neighbors: same row, same column
Mappy.WindowBorderCorners = {
    TopLeftCorner = { "TopRightCorner", "BottomLeftCorner" },
    TopRightCorner = { "TopLeftCorner", "BottomRightCorner" },
    BottomLeftCorner = { "BottomRightCorner", "TopLeftCorner" },
    BottomRightCorner = { "BottomLeftCorner", "TopRightCorner" },
}

Mappy.BlizzardButtonNames = {
    "MinimapCluster.DielFrame", -- Forever client
    "GameTimeFrame",
    "MinimapCluster.IndicatorFrame.MailFrame",
    "MinimapCluster.IndicatorFrame.CraftingOrderFrame",
    "MinimapCluster.Tracking",
	"MiniMapBattlefieldFrame",
	"MiniMapMeetingStoneFrame",
	"MiniMapVoiceChatFrame",
	"FeedbackUIButton",
    "MinimapCluster.InstanceDifficulty",
	"MiniMapLFGFrame",
	"GuildInstanceDifficulty",
    "ExpansionLandingPageMinimapButton",
    "AddonCompartmentFrame",
}

Mappy.BlizzardMinimalistButtons = {
    [GameTimeFrame] = true,
    [MinimapCluster.IndicatorFrame.MailFrame] = true,
    [MinimapCluster.Tracking] = true,
    [AddonCompartmentFrame] = true,
}

-- Retail client
if MinimapCluster.IndicatorFrame.CraftingOrderFrame then
    Mappy.BlizzardMinimalistButtons[MinimapCluster.IndicatorFrame.CraftingOrderFrame] = true
end
if MinimapCluster.InstanceDifficulty then
    Mappy.BlizzardMinimalistButtons[MinimapCluster.InstanceDifficulty] = true
end

-- Forever client
if Mappy.IsForeverClient then
    -- Mail icon fills its frame and gets no border, so it's stacked like an addon button
    Mappy.BlizzardMinimalistButtons[MinimapCluster.IndicatorFrame.MailFrame] = nil
end

-- Blizzard's minimap insets for buttons Mappy moves
-- IDs are Blizz's local constants
Mappy.BlizzardInsetIDs = {
    ExpansionLandingPageOverlay = true,
    CamelotDielFrame = true, -- Forever client
    CamelotQueueStatusButton = true, -- Forever client
}

Mappy.OtherAddonButtonNames = {
	"CT_RASets_Button",
    "MBB_MinimapButtonFrame",
}

Mappy.IgnoreFrames = {
	Minimap = true,
	MinimapBackdrop = true,
	MiniMapPing = true,
	MinimapToggleButton = true,
	MinimapZoneTextButton = true,

	-- Group Finder eye, only stacked if enabled in options (Forever client)
	QueueStatusButton = true,

	CT_RASetsFrame = true,
}

Mappy.CoordAnchor = "BOTTOMLEFT"

-- placeholder for coord anchor
Mappy.CoordInfo = {
    BOTTOMLEFT = {
        CoordOffsetX = 5,
        CoordOffsetY = 4,
    },

    BOTTOM = {
        CoordOffsetX = 0,
        CoordOffsetY = 10,
    },

    BOTTOMRIGHT = {
        CoordOffsetX = -5,
        CoordOffsetY = 4,
    },
}

Mappy.ZoomButtonPositions = {
    TOPLEFT = {
        ZoomIn = { "TOPLEFT", 26, -6 },
        ZoomOut = { "TOPLEFT", 6, -28 },
    },
    TOPRIGHT = {
        ZoomIn = { "TOPRIGHT", -26, -6 },
        ZoomOut = { "TOPRIGHT", -6, -28 },
    },
    BOTTOMLEFT = {
        ZoomIn = { "BOTTOMLEFT", 26, 6 },
        ZoomOut = { "BOTTOMLEFT", 6, 28 },
    },
    BOTTOMRIGHT = {
        ZoomIn = { "BOTTOMRIGHT", -26, 6 },
        ZoomOut = { "BOTTOMRIGHT", -6, 28 },
    },
}

Mappy.StartingCorner = "TOPRIGHT"

Mappy.CornerInfo = {
	TOPRIGHT = {
		NextCorner = "BOTTOMRIGHT",
		AnchorPoint = "TOP",
		RelativePoint = "BOTTOM",
		ButtonGap = 1,
		HorizGap = 0,
		VertGap = -1,
		HorizInsetDir = -1,
		VertInsetDir = -1,
		IsVert = true,
        OffsetPositive = false,
	},

	BOTTOMRIGHT = {
		NextCorner = "BOTTOMLEFT",
		AnchorPoint = "RIGHT",
		RelativePoint = "LEFT",
		ButtonGap = 1,
		HorizGap = -1,
		VertGap = 0,
		HorizInsetDir = -1,
		VertInsetDir = 1,
		IsVert = false,
        OffsetPositive = false,
	},

	BOTTOMLEFT = {
		NextCorner = "TOPLEFT",
		AnchorPoint = "BOTTOM",
		RelativePoint = "TOP",
		ButtonGap = 1,
		HorizGap = 0,
		VertGap = 1,
		HorizInsetDir = 1,
		VertInsetDir = 1,
		IsVert = true,
        OffsetPositive = true,
	},

	TOPLEFT = {
		NextCorner = "TOPRIGHT",
		AnchorPoint = "LEFT",
		RelativePoint = "RIGHT",
		ButtonGap = 1,
		HorizGap = 1,
		VertGap = 0,
		HorizInsetDir = 1,
		VertInsetDir = -1,
		IsVert = false,
        OffsetPositive = true,
	},
}

Mappy.CornerInfoCCW = {
	TOPRIGHT = {
		NextCorner = "TOPLEFT",
		AnchorPoint = "RIGHT",
		RelativePoint = "LEFT",
		ButtonGap = 1,
		HorizGap = -1,
		VertGap = 0,
		HorizInsetDir = -1,
		VertInsetDir = -1,
		IsVert = false,
        OffsetPositive = false,
	},

	BOTTOMRIGHT = {
		NextCorner = "TOPRIGHT",
		AnchorPoint = "BOTTOM",
		RelativePoint = "TOP",
		ButtonGap = 1,
		HorizGap = 0,
		VertGap = 1,
		HorizInsetDir = -1,
		VertInsetDir = 1,
		IsVert = true,
        OffsetPositive = true,
	},

	BOTTOMLEFT = {
		NextCorner = "BOTTOMRIGHT",
		AnchorPoint = "LEFT",
		RelativePoint = "RIGHT",
		ButtonGap = 1,
		HorizGap = 1,
		VertGap = 0,
		HorizInsetDir = 1,
		VertInsetDir = 1,
		IsVert = false,
        OffsetPositive = true,
	},

	TOPLEFT = {
		NextCorner = "BOTTOMLEFT",
		AnchorPoint = "TOP",
		RelativePoint = "BOTTOM",
		ButtonGap = 1,
		HorizGap = 0,
		VertGap = -1,
		HorizInsetDir = 1,
		VertInsetDir = -1,
		IsVert = true,
        OffsetPositive = false,
	},
}

Mappy.ProfileNameMap = {
	DEFAULT = "Normal",
	gather = "Gather",
	NONE = "Don't change"
}

Mappy.ObjectIconsNormalLargePath = "Interface\\MINIMAP\\ObjectIconsAtlas"
Mappy.ObjectIconsHighlightLargePath = "Interface\\Addons\\Mappy\\Textures\\ObjectIconsAtlas_On"

Mappy.ObjectIconsNormalSmallPath = "Interface\\Addons\\Mappy\\Textures\\ObjectIconsAtlas_Small"
Mappy.ObjectIconsHighlightSmallPath = "Interface\\Addons\\Mappy\\Textures\\ObjectIconsAtlas_On_Small"

Mappy.ObjectIconsNormalOldPath = "Interface\\Addons\\Mappy\\Textures\\ObjectIconsAtlas_Old"
Mappy.ObjectIconsHighlightOldPath = "Interface\\Addons\\Mappy\\Textures\\ObjectIconsAtlas_On_Old"

Mappy.ObjectIconsNormalSmallOldPath = "Interface\\Addons\\Mappy\\Textures\\ObjectIconsAtlas_Small_Old"
Mappy.ObjectIconsHighlightSmallOldPath = "Interface\\Addons\\Mappy\\Textures\\ObjectIconsAtlas_On_Small_Old"

Mappy.ObjectIconsNormalPath = ""
Mappy.ObjectIconsHighlightPath = ""

Mappy.HousingIndoorBgPath = "Interface\\Addons\\Mappy\\Textures\\UIHudMinimapHousingIndoorStaticBg"

-- Masks for the map's alpha, 000 (hidden) to 255 (fully shown)
Mappy.MinimapMaskPathFormat = "Interface\\Addons\\Mappy\\Textures\\MinimapMasks\\%03d.tga"
Mappy.MinimapMaskPath = string.format(Mappy.MinimapMaskPathFormat, 255)

Mappy.SquareQuestRingPath = "Interface\\Addons\\Mappy\\Textures\\SquareQuestRing"
Mappy.SquareTaskRingPath = "Interface\\Addons\\Mappy\\Textures\\SquareTaskRing"
Mappy.SquareArchRingPath = "Interface\\Addons\\Mappy\\Textures\\SquareArchRing"

-- Default ring alpha, 0-255 scale
-- Stolen from the regular map's defaults, eyeballed to be correct lol
Mappy.BlobRingAlpha = 128


-- local functions

local function tableContains(table, key)
    return table[key] ~= nil
end

local function scaleBlobAlpha(pBase, pAlpha)
    return math.floor(pBase * pAlpha + 0.5)
end

-- Show the checkbox label and a description on mouseover
local function setCheckbuttonTooltip(pButton, pText)
    pButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip_SetTitle(GameTooltip, self.Text:GetText())
        GameTooltip_AddNormalLine(GameTooltip, pText)
        GameTooltip:Show()
    end)
    pButton:SetScript("OnLeave", GameTooltip_Hide)
end

-- Grey out the checkbox and its label when disabled
local function setCheckbuttonEnabled(pButton, pEnabled)
    pButton:SetEnabled(pEnabled)
    pButton.Text:SetFontObject(pEnabled and "GameFontNormalSmall" or "GameFontDisableSmall")
end

-- Grey out the slider and its labels when disabled
local function setSliderEnabled(pSlider, pEnabled)
    -- The slider's SetEnabled has no default for nil
    pSlider:SetEnabled(pEnabled and true or false)
    pSlider.Text:SetFontObject(pEnabled and "GameFontHighlight" or "GameFontDisable")
    pSlider.Low:SetFontObject(pEnabled and "GameFontHighlightSmall" or "GameFontDisableSmall")
    pSlider.High:SetFontObject(pEnabled and "GameFontHighlightSmall" or "GameFontDisableSmall")
end

-- Add the frame and every frame inside it, since each one takes the mouse on its own
local function addFrameTree(pFrames, pFrame)
    table.insert(pFrames, pFrame)
    for _, vChild in ipairs({ pFrame:GetChildren() }) do
        addFrameTree(pFrames, vChild)
    end
end

--

function Mappy:AddonLoaded(pEventID, pAddonName)
    if pAddonName ~= gAddonName then
		return
	end
	
	if not gMappy_Settings then
		self:InitializeSettings()
	end

	-- Remove unused AttachmentPosition, old versions saved a full copy of UIParent in it
	for _, vProfile in pairs(gMappy_Settings.Profiles) do
		vProfile.AttachmentPosition = nil

        -- Remove settings of removed options
        vProfile.FadeBlobs = nil
        vProfile.FadeIndoorMap = nil
        vProfile.IndoorFadeDelay = nil
	end

	--
	
	self.CurrentProfile = gMappy_Settings.Profiles[gMappy_Settings.CurrentProfileName]
	
	if not self.CurrentProfile then
		self.CurrentProfile = gMappy_Settings.Profiles.DEFAULT
	end

	self.SchedulerLib:ScheduleUniqueTask(0.5, self.InitializeMinimap, self)
	
	self.OptionsPanel = self:New(self._OptionsPanel, UIParent)
	self.AppearancePanel = self:New(self._AppearancePanel, UIParent)
	self.ButtonOptionsPanel = self:New(self._ButtonOptionsPanel, UIParent)
	self.ProfilesPanel = self:New(self._ProfilesPanel, UIParent)
	
	-- Commands
	
	SlashCmdList.MAPPY = function (...) Mappy:ExecuteCommand(...) end
	SLASH_MAPPY1 = "/mappy"

	-- Unregister to avoid firing for every load-on-demand addon
	self.EventLib:UnregisterEvent("ADDON_LOADED", self.AddonLoaded, self)
end

function Mappy:InitializeSettings()
	gMappy_Settings =
	{
		Profiles =
		{
			DEFAULT =
			{
				MinimapSize = 140,
				MinimapAlpha = 1,
				MinimapCombatAlpha = 0.2,
				MinimapMovingAlpha = 0.2,
                MinimapHoverAlpha = 1,

				Point = "TOPRIGHT",
				RelativePoint = "TOPRIGHT",
				OffsetX = -32,
				OffsetY = -32,

				HideTimeOfDay = false,
				HideZoneName = false,
				GhostMinimap = false,
				AutoArrangeButtons = true,
				StackToScreen = false,
				HideBorder = false,
                WindowBorder = false,
				HideTracking = false,
                HideAddonCompartment = false,
                HideZoomButtons = false,
				HideTimeManagerClock = false,
				HideDiel = false,
				FlashGatherNodes = false,
                NormalGatherNodes = true, -- use large icons
                UseAddonPosition = false,
                CoordSize = 1,
                CoordAnchor = "BOTTOMLEFT",
                ZoomButtonsCorner = "TOPLEFT",
                MinimapHoverOpaque = false,
                HideMinimapAtZeroAlpha = true,
                DimIndoorMap = false,
                FadeButtons = true,
                AutoHideButtons = true,
                HideQuestRing = false,
                HideTaskRing = false,
                HideArchRing = false,
                StackGroupFinder = true,
                AlwaysShowGroupFinder = true,
                AlwaysShowMail = true,
			},
			gather =
			{
				MinimapSize = 1000,
				MinimapAlpha = 0,
				MinimapCombatAlpha = 0,
				MinimapMovingAlpha = 0,
                MinimapHoverAlpha = 1,

				Point = "CENTER",
				RelativePoint = "CENTER",
				OffsetX = 0,
				OffsetY = 0,
				
				HideTimeOfDay = false,
				HideZoneName = false,
				GhostMinimap = true,
				AutoArrangeButtons = true,
				StackToScreen = true,
				HideBorder = true,
                WindowBorder = false,
				HideTracking = false,
                HideAddonCompartment = false,
                HideZoomButtons = false,
				HideTimeManagerClock = false,
				HideDiel = false,
				FlashGatherNodes = true,
                NormalGatherNodes = false, -- use large icons
                UseAddonPosition = false,
                CoordSize = 1,
                CoordAnchor = "BOTTOMLEFT",
                ZoomButtonsCorner = "TOPLEFT",
                MinimapHoverOpaque = false,
                HideMinimapAtZeroAlpha = false,
                DimIndoorMap = false,
                FadeButtons = true,
                AutoHideButtons = true,
                HideQuestRing = true,
                HideTaskRing = true,
                HideArchRing = true,
                StackGroupFinder = true,
                AlwaysShowGroupFinder = true,
                AlwaysShowMail = true,
			},
		},
	}
end

function Mappy:InitializeMinimap()
    -- Enlarge and add borders to minimalist buttons
    self:EnlargeMinimalistButtons()

    -- Locate the addon buttons around the minimap
	self:FindMinimapButtons()

    self:InitializeDragging()
	self:InitializeSquareShape()

	-- Zone text background, first one found: 12.1.5, 12.1.7, Forever
	-- TODO: Remove MinimapCluster.BorderTop once 12.1.7 is live
	self.ZoneTextBorder = MinimapCluster.BorderTop
		or MinimapCluster.ZoneTextButton.BorderTop
		or MinimapCluster.ZoneTextButton.StateTexture

    if self.ZoneTextBorder then
        self.ZoneTextBorder:Hide()
    end
    Minimap.ZoomHitArea:Hide()

	-- Remove the zone text hover glow (Forever client)
	if MinimapCluster.ZoneTextButton.AddTexture then
		MinimapCluster.ZoneTextButton.AddTexture:SetTexture(nil)
	end

    -- Workaround for self:GetParent():Layout() errors after 10.0.5
    -- Minimap.lua:376
	MinimapCluster.Layout = function() end

	-- Add scroll wheel support
	Minimap:SetScript("OnMouseWheel", function (pMinimap, pDirection) self:MinimapMouseWheel(pDirection) end)
	Minimap:EnableMouseWheel(true)

	-- Add the coordinates display
	self.CoordString = Minimap:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	self.CoordString:SetHeight(12)

	-- Hide built-in coordinates (Forever client)
	if MinimapCluster.MinimapContainer and MinimapCluster.MinimapContainer.PlayerCoords then
		MinimapCluster.MinimapContainer.PlayerCoords:Hide()
	end

	self.SchedulerLib:ScheduleRepeatingTask(0.2, self.Update, self)

	-- Register for events
	self.EventLib:RegisterEvent("ZONE_CHANGED", self.ZoneChanged, self)
	self.EventLib:RegisterEvent("ZONE_CHANGED_INDOORS", self.ZoneChanged, self)

	self.EventLib:RegisterEvent("PLAYER_ENTERING_WORLD", self.RegenEnabled, self)
	self.EventLib:RegisterEvent("PLAYER_REGEN_ENABLED", self.RegenEnabled, self)
	self.EventLib:RegisterEvent("PLAYER_REGEN_DISABLED", self.RegenDisabled, self)
	self.EventLib:RegisterEvent("PLAYER_STARTED_MOVING", self.StartedMoving, self)
	self.EventLib:RegisterEvent("PLAYER_STOPPED_MOVING", self.StoppedMoving, self)

    self.EventLib:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED", self.TalentChanged, self)

	-- Hover alpha handling
	Minimap:HookScript("OnEnter", function() Mappy:MinimapOnEnter() end)
	Minimap:HookScript("OnLeave", function() Mappy:MinimapOnLeave() end)

    -- Minimap fade workaround
    self.MinimapFader = CreateFrame("Frame")
    hooksecurefunc(self.MinimapFader, "SetAlpha", function(_, pAlpha) Mappy:ApplyMinimapAlpha(pAlpha) end)

	-- Button mouseover fade workaround
	self.ButtonFader = CreateFrame("Frame")
    hooksecurefunc(self.ButtonFader, "SetAlpha", function(_, pAlpha)
        Mappy.ButtonFaderAlpha = pAlpha
        Mappy:SetButtonsAlpha()
    end)
	self:UpdateButtonAutoHide()

    local vDBIcon = LibStub("LibDBIcon-1.0", true)
    if vDBIcon then
        -- Mappy's button mouseover option replaces LibDBIcon's
        for _, vName in ipairs(vDBIcon:GetButtonList()) do
            self:DisableLibDBIconMouseover(vDBIcon, vName)
        end
        -- Also when an addon turns it on later
        hooksecurefunc(vDBIcon, "ShowOnEnter", function(_, pName, pEnable)
            if pEnable then
                Mappy:DisableLibDBIconMouseover(vDBIcon, pName)
                Mappy:SetButtonsAlpha()
            end
        end)
    end

    -- Reapply addon positioning and minimap size after Edit Mode exit
    hooksecurefunc(EditModeManagerFrame, "ExitEditMode", self.EditModeExit)

    -- Apply Edit Mode positioning on enter to avoid positioning issues (select frames only)
    hooksecurefunc(EditModeManagerFrame, "EnterEditMode", self.EditModeEnter)

    -- Reapply addon positioning after Blizzard reapplies the Edit Mode layout (level up etc)
    hooksecurefunc(EditModeManagerFrame, "UpdateLayoutInfo", self.EditModeLayoutUpdated)

    -- Stop minimap rotation
    self:StopMinimapRotation()
    -- Also when settings change
    self.EventLib:RegisterEvent("CVAR_UPDATE", self.CVarUpdated, self)

    if Mappy.FarmHudEnabled then
        -- Stop rotation and restore Mappy's alpha when FarmHud's HUD hides
        FarmHud:HookScript("OnHide", function()
            -- It also hides with the UI, but keeps the minimap in the HUD then
            if not Mappy:IsMinimapInFarmHud() then
                Mappy:StopMinimapRotation()
                Mappy:ApplyMinimapAlpha(Mappy.MinimapFaderAlpha)
            end
        end)

        -- Put the map's parts and quest areas back to 100% and their defaults while
        -- the minimap is in the HUD and show FarmHud's stand-in at the map's spot
        FarmHud:HookScript("OnShow", function()
            Mappy:ApplyMinimapAlpha(Mappy.MinimapFaderAlpha)
        end)

        -- Let FarmHud keep frames anchored to the minimap in place while the HUD is shown
        FarmHud:RegisterForeignAddOnObject(MinimapCluster, gAddonName)
    end

    if Mappy.ImmersionEnabled then
        -- Let the minimap follow UI fades
        self:ClearIgnoreParentAlpha()

        -- Clear it again when Immersion's "Hide minimap" is unticked
        local vHideMinimapSetting = "IMMERSION_hideminimap"
        if Settings.GetSetting(vHideMinimapSetting) then
            Settings.SetOnValueChangedCallback(vHideMinimapSetting, function(_, _, pHide)
                if not pHide then
                    Mappy:ClearIgnoreParentAlpha()
                end
            end)
        else
            self:ErrorMessage("Please update Immersion, this version doesn't fully work with Mappy. If it's already up to date, please report this on Mappy Continued's GitHub page.")
        end
    end

    -- TODO: Remove guard once 12.1.7 is live
    if MinimapCluster.UpdateMinimapConfig then
        -- Undo the round minimap art whenever rotation changes (Forever client)
        hooksecurefunc(MinimapCluster, "UpdateMinimapConfig", function() Mappy:RestoreSquareSkin() end)
        -- Also once now
        self:RestoreSquareSkin()
    end

    -- Put the zone text back whenever Edit Mode moves it
    hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function() Mappy:AnchorZoneText() end)
    -- Also once now
    self:AnchorZoneText()

    -- Clear Blizzard's minimap insets whenever they're set
    hooksecurefunc(C_Minimap, "SetMinimapInsetInfo", function(pID) Mappy:ClearBlizzardInsets(pID) end)
    -- Also once now, for insets set before Mappy loaded
    self:ClearBlizzardInsets()

    -- Blizzard bug workaround: anything that hides the mail frame (UIParent hides etc)
    -- hides also the mail envelope, but only new mail brings it back
    MinimapCluster.IndicatorFrame.MailFrame:HookScript("OnShow", function(pMailFrame)
        pMailFrame.MailIcon:SetShown(HasNewMail())
    end)

	self:RegenEnabled()

    -- Schedule the configuration
	self.SchedulerLib:ScheduleUniqueTask(0.5, self.ConfigureMinimap, self)

	-- Monitor the mounted state so we can determine which opacity setting to use
	self.SchedulerLib:ScheduleUniqueRepeatingTask(0.5, self.UpdateMountedState, self)
end

function Mappy:FindMinimapButtons()
    self.MinimapButtons = {}
    self.MinimapButtonsByFrame = {}

    for _, vButtonName in ipairs(self.BlizzardButtonNames) do
        self.IgnoreFrames[vButtonName] = true

        -- Find the frame by name; nil if missing in this client
        -- Turn combined names with dots into actual frames ("MinimapCluster.Tracking" etc)
        local vButton = _G
        for vKey in vButtonName:gmatch("[^.]+") do
            vButton = vButton and vButton[vKey]
        end

        if vButton then
            self:RegisterMinimapButton(vButton, true)
        end
    end

	for _, vButtonName in ipairs(self.OtherAddonButtonNames) do
		self.IgnoreFrames[vButtonName] = true
	
		local vButton = _G[vButtonName]
		
		if vButton then
			self:RegisterMinimapButton(vButton)
		end
	end

    -- MBB compatibility
    if not Mappy.MBBenabled then
        self:FindAddonButtons(MinimapCluster)
        self:FindAddonButtons(MinimapBackdrop)
        self:FindAddonButtons(Minimap)
    end
end

function Mappy:RegisterMinimapButton(pButton, pAlwaysStack, pIndex)
	if self.MinimapButtonsByFrame[pButton] then
		return
	end

	table.insert(self.MinimapButtons, pIndex or #self.MinimapButtons + 1, pButton)
	self.MinimapButtonsByFrame[pButton] = true
	
	for vName, vFunction in pairs(self._MinimapButton) do
		pButton[vName] = vFunction
	end
	
	pButton.Mappy_AlwaysStack = pAlwaysStack
	
	if pAlwaysStack then
		pButton:Mappy_SetStackingEnabled(true)
	end
end

function Mappy:ConfigureMinimapOptions()
	-- Forever client
	if Mappy.IsForeverClient and self.CurrentProfile.StackGroupFinder then
		self:StackGroupFinder()
	else
		self:ReleaseGroupFinder()
	end

	if self.CurrentProfile.AutoArrangeButtons then
		self:EnableButtonStacking()
	else
		self:DisableButtonStacking()
	end

	if self.CurrentProfile.HideTimeOfDay then
		GameTimeFrame:Hide()
	else
		GameTimeFrame:Show()
	end

	if self.CurrentProfile.HideZoneName then
        MinimapCluster.ZoneTextButton:Hide()
	else
        MinimapCluster.ZoneTextButton:Show()
	end

	if self.CurrentProfile.HideTracking then
        MinimapCluster.Tracking:Hide()
	else
        MinimapCluster.Tracking:Show()
	end

    if self.CurrentProfile.HideAddonCompartment then
        AddonCompartmentFrame:Hide()
    else
        AddonCompartmentFrame:Show()
    end

	if self.CurrentProfile.HideTimeManagerClock then
		if TimeManagerClockButton then
			TimeManagerClockButton:Hide()
		end
	else
		if TimeManagerClockButton then
			TimeManagerClockButton:Show()
		end
	end

	-- Forever client
	if MinimapCluster.DielFrame then
		if self.CurrentProfile.HideDiel then
			MinimapCluster.DielFrame:Hide()
		else
			MinimapCluster.DielFrame:Show()
		end
	end

    if self.CurrentProfile.GhostMinimap then
        self:GhostMinimap()
    else
        self:UnghostMinimap()
    end

	if self.CurrentProfile.NormalGatherNodes then
        if self.CurrentProfile.OldGatherNodes then
            self.ObjectIconsNormalPath = self.ObjectIconsNormalOldPath
            self.ObjectIconsHighlightPath = self.ObjectIconsHighlightOldPath
        else
            self.ObjectIconsNormalPath = self.ObjectIconsNormalLargePath
            self.ObjectIconsHighlightPath = self.ObjectIconsHighlightLargePath
        end
	else
        if self.CurrentProfile.OldGatherNodes then
            self.ObjectIconsNormalPath = self.ObjectIconsNormalSmallOldPath
            self.ObjectIconsHighlightPath = self.ObjectIconsHighlightSmallOldPath
        else
            self.ObjectIconsNormalPath = self.ObjectIconsNormalSmallPath
            self.ObjectIconsHighlightPath = self.ObjectIconsHighlightSmallPath
        end
	end
	
	if Mappy.enableBlips then
		if self.GatherFlashState then
			Minimap:SetBlipTexture(self.ObjectIconsHighlightPath)
		else
			Minimap:SetBlipTexture(self.ObjectIconsNormalPath)
		end
	end

	if self.CurrentProfile.FlashGatherNodes then
		self:StartGatherFlash()
	else
		self:StopGatherFlash()
	end

    -- Quest area edge patterns
    self:ApplyBlobAlpha()

    self:UpdateMinimapShown()
    self:UpdateClickThrough()

	self:AdjustBackgroundStyle()
end

function Mappy:EnableButtonStacking()
	self.StackingEnabled = true
	
	for _, vButton in ipairs(self.MinimapButtons) do
		vButton:Mappy_SetStackingEnabled(true)
	end
end

function Mappy:DisableButtonStacking()
	self.StackingEnabled = false

	for _, vButton in ipairs(self.MinimapButtons) do
		vButton:Mappy_SetStackingEnabled(false)
	end
end

-- Stack the Group Finder eye like a Blizzard button (Forever client)
function Mappy:StackGroupFinder()
    if self.MinimapButtonsByFrame[QueueStatusButton] then
        return
    end

    local vIndex = 1
    for vButtonIndex, vButton in ipairs(self.MinimapButtons) do
        if vButton.Mappy_AlwaysStack then
            vIndex = vButtonIndex + 1
        end
    end

    self:RegisterMinimapButton(QueueStatusButton, true, vIndex)
    QueueStatusButton:SetScale(1)
end

-- Give the Group Finder eye back to Edit Mode (Forever client)
function Mappy:ReleaseGroupFinder()
    if not self.MinimapButtonsByFrame[QueueStatusButton] then
        return
    end

    for vIndex, vButton in ipairs(self.MinimapButtons) do
        if vButton == QueueStatusButton then
            table.remove(self.MinimapButtons, vIndex)
            break
        end
    end
    self.MinimapButtonsByFrame[QueueStatusButton] = nil

    -- Remove the replacements, it will fallback to Blizzard's stuff
    -- Assigning the originals directly would leave taint
    QueueStatusButton.SetPoint = nil
    QueueStatusButton.ClearAllPoints = nil
    QueueStatusButton.Mappy_SetPoint = nil
    QueueStatusButton.Mappy_ClearAllPoints = nil
    QueueStatusButton.Mappy_SavedAnchors = nil
    QueueStatusButton.Mappy_StackingActive = false

    QueueStatusButton:SetParent(UIParent)
    -- Keep the eye art under the clicky button area
    QueueStatusButton.Eye:SetFrameLevel(QueueStatusButton:GetFrameLevel() - 1)
    QueueStatusButton:SetAlpha(1)

    -- Set Edit Mode size first, the position offsets depend on it
    -- Guard in case Edit Mode didn't fill the layout info yet (during login)
    if QueueStatusButton.systemInfo then
        QueueStatusButton:SetScale(QueueStatusButton:GetSettingValue(Enum.EditModeGroupFinderSetting.Size) / 100)
        self:ApplyEditModeAnchor(QueueStatusButton)
    end
end

-- create borders and enlarge these new mini buttons
function Mappy:EnlargeMinimalistButtons()
    -- calendar
    local GameTime = GameTimeFrame:CreateTexture(nil, "OVERLAY")
    -- Interface\\Minimap\\MiniMap-TrackingBorder
    GameTime:SetTexture(136430)
    GameTime:SetPoint("CENTER", GameTimeFrame, "CENTER", 10, -10)
    GameTime:SetSize(60,60)

    local GameTimeBG = GameTimeFrame:CreateTexture(nil, "BACKGROUND")
    -- Interface\\Minimap\\UI-Minimap-Background
    GameTimeBG:SetTexture(136467)
    GameTimeBG:SetPoint("CENTER", GameTimeFrame, "CENTER")
    GameTimeBG:SetSize(30,30)

    -- mail (Retail client)
    -- on Forever the icon is displayed as-is
    if not Mappy.IsForeverClient then
        local MailFrame = MinimapCluster.IndicatorFrame.MailFrame:CreateTexture(nil, "OVERLAY")
        MailFrame:SetTexture(136430)
        MailFrame:SetPoint("CENTER", MiniMapMailIcon, "CENTER", 10, -10)
        MailFrame:SetSize(53,53)

        local MailFrameBG = MinimapCluster.IndicatorFrame.MailFrame:CreateTexture(nil, "BACKGROUND")
        MailFrameBG:SetTexture(136467)
        MailFrameBG:SetPoint("CENTER", MiniMapMailIcon, "CENTER")
        MailFrameBG:SetSize(25,25)
    end

    -- crafting orders (Retail client)
    if MinimapCluster.IndicatorFrame.CraftingOrderFrame then
        local CraftingOrderFrame = MinimapCluster.IndicatorFrame.CraftingOrderFrame:CreateTexture(nil, "OVERLAY")
        CraftingOrderFrame:SetTexture(136430)
        CraftingOrderFrame:SetPoint("CENTER", MiniMapCraftingOrderIcon, "CENTER", 10, -10)
        CraftingOrderFrame:SetSize(53,53)

        local CraftingOrderFrameBG = MinimapCluster.IndicatorFrame.CraftingOrderFrame:CreateTexture(nil, "BACKGROUND")
        CraftingOrderFrameBG:SetTexture(136467)
        CraftingOrderFrameBG:SetPoint("CENTER", MiniMapCraftingOrderIcon, "CENTER")
        CraftingOrderFrameBG:SetSize(25,25)
    end

    -- tracking
    local Tracking = MinimapCluster.Tracking.Button:CreateTexture(nil, "OVERLAY")
    Tracking:SetTexture(136430)
    Tracking:SetPoint("CENTER", MinimapCluster.Tracking.Button, "CENTER", 10, -10)
    Tracking:SetSize(53,53)

    local TrackingBG = MinimapCluster.Tracking:CreateTexture(nil, "BACKGROUND")
    TrackingBG:SetTexture(136467)
    TrackingBG:SetPoint("CENTER", MinimapCluster.Tracking.Button, "CENTER")
    TrackingBG:SetSize(25,25)

    -- addon compartment
    local AddonCompartment = AddonCompartmentFrame:CreateTexture(nil, "OVERLAY")
    AddonCompartment:SetTexture(136430)
    AddonCompartment:SetPoint("CENTER", AddonCompartmentFrame.Text, "CENTER", 10, -10)
    AddonCompartment:SetSize(53,53)

    local AddonCompartmentBG = AddonCompartmentFrame:CreateTexture(nil, "BACKGROUND")
    AddonCompartmentBG:SetTexture(136467)
    AddonCompartmentBG:SetPoint("CENTER", AddonCompartmentFrame.Text, "CENTER")
    AddonCompartmentBG:SetSize(25,25)

    -- Stop it from shifting on click
    AddonCompartmentFrame:SetPushedTextOffset(0, 0)

    -- Fill the inside of the borders to cover Blizzard's own button borders (Forever client)
    if Mappy.IsForeverClient then
        -- Calendar border is bigger, so its center sits slightly up and left
        self:ScaleButtonArt(GameTimeFrame, GameTimeFrame, 1.1, -1, 1)
        self:ScaleButtonArt(AddonCompartmentFrame, AddonCompartmentFrame.Text, 1.25, 0, 0)
    end
end

-- Center a button's art on its border and scale it
-- SetAtlas resets the size on every hover and click
-- But not scale!
function Mappy:ScaleButtonArt(pButton, pCenter, pScale, pOffsetX, pOffsetY)
    pButton.StateTexture:ClearAllPoints()
    pButton.StateTexture:SetPoint("CENTER", pCenter, "CENTER", pOffsetX, pOffsetY)
    pButton.StateTexture:SetScale(pScale)

    pButton.AddTexture:ClearAllPoints()
    pButton.AddTexture:SetPoint("CENTER", pCenter, "CENTER", pOffsetX, pOffsetY)
    pButton.AddTexture:SetScale(pScale)
end

function Mappy:InitializeDragging()
    Minimap:RegisterForDrag("LeftButton")

    Minimap:SetScript("OnDragStart", function() Mappy:StartMovingMinimap() end)
    Minimap:SetScript("OnDragStop", function() Mappy:StopMovingMinimap() end)

    MinimapCluster.Mappy_SetPoint = MinimapCluster.SetPoint
    MinimapCluster.Mappy_ClearAllPoints = MinimapCluster.ClearAllPoints

    Minimap.Mappy_SetPoint = Minimap.SetPoint
    Minimap.Mappy_ClearAllPoints = Minimap.ClearAllPoints

    Minimap:Mappy_ClearAllPoints()
    Minimap:Mappy_SetPoint("TOPLEFT", MinimapCluster, "TOPLEFT", 0, 0)
end

function Mappy:AdjustBackgroundStyle()
    local vWindowBorder = self:UsesWindowBorder()

    self.TooltipBorder:SetShown(not self.CurrentProfile.HideBorder and not vWindowBorder)

    if self.WindowBorder then
        self.WindowBorder:SetShown(vWindowBorder)
        if vWindowBorder then
            self:CheckWindowBorderArt()
            self:CropWindowBorderCorners()
        end
    end

    -- The zone name sits right above the border
    self:AnchorZoneText()
end

-- Forever-style border is drawn (Forever client)
function Mappy:UsesWindowBorder()
    return self.WindowBorder ~= nil and self.CurrentProfile.WindowBorder and not self.CurrentProfile.HideBorder
end

-- Crop the Forever-style border's corners where they'd overlap on a small map
-- Keeps their outer part
function Mappy:CropWindowBorderCorners()
    local vLayout = self.WindowBorderLayout
    local vWidth, vHeight = self.WindowBorder:GetSize()

    -- Room between the outer sides of opposite corners
    vWidth = vWidth - vLayout.TopLeftCorner.x + vLayout.TopRightCorner.x
    vHeight = vHeight + vLayout.TopLeftCorner.y - vLayout.BottomLeftCorner.y

    for vName, vNeighbors in pairs(self.WindowBorderCorners) do
        local vInfo = C_Texture.GetAtlasInfo(vLayout[vName].atlas)
        local vRowInfo = C_Texture.GetAtlasInfo(vLayout[vNeighbors[1]].atlas)
        local vColumnInfo = C_Texture.GetAtlasInfo(vLayout[vNeighbors[2]].atlas)
        if not (vInfo and vRowInfo and vColumnInfo) then
            return
        end

        -- Each corner gives up half of the overlap
        local vCropX = math.max(0, (vInfo.width + vRowInfo.width - vWidth) / 2)
        local vCropY = math.max(0, (vInfo.height + vColumnInfo.height - vHeight) / 2)

        local vLeft, vRight = vInfo.leftTexCoord, vInfo.rightTexCoord
        local vTop, vBottom = vInfo.topTexCoord, vInfo.bottomTexCoord
        local vKeepX = (vRight - vLeft) * (1 - vCropX / vInfo.width)
        local vKeepY = (vBottom - vTop) * (1 - vCropY / vInfo.height)

        -- Keep the art's outer side and its bottom, since every corner is a bottom piece
        if vName:find("Left") then
            vRight = vLeft + vKeepX
        else
            vLeft = vRight - vKeepX
        end
        vTop = vBottom - vKeepY

        if vLayout[vName].flip then
            vTop, vBottom = vBottom, vTop
        end

        local vPiece = self.WindowBorder[vName]
        vPiece:SetTexture(vInfo.file or vInfo.filename)
        vPiece:SetTexCoord(vLeft, vRight, vTop, vBottom)
        vPiece:SetSize(vInfo.width - vCropX, vInfo.height - vCropY)
    end
end

-- Warn once if the Forever-style border's art changed size, since its offsets were tuned to it
function Mappy:CheckWindowBorderArt()
    if self.WindowBorderArtChecked then
        return
    end
    self.WindowBorderArtChecked = true

    for vAtlas, vSize in pairs(self.WindowBorderArtSizes) do
        local vInfo = C_Texture.GetAtlasInfo(vAtlas)
        -- Sizes read back slightly off (95.000076), so allow a margin
        if not vInfo
        or (vSize.width and math.abs(vInfo.width - vSize.width) > 0.5)
        or (vSize.height and math.abs(vInfo.height - vSize.height) > 0.5) then
            self:ErrorMessage("The border art has changed; it may look wrong now. Please report this on Mappy Continued's GitHub page.")
            return
        end
    end
end

function Mappy:InitializeSquareShape()
	Minimap:SetMaskTexture(self.MinimapMaskPath)

	-- Pre-load ring textures into engine cache for Set*BlobRingTexture
	local vRingPreloader = Minimap:CreateTexture(nil, "BACKGROUND")
	vRingPreloader:SetTexture(self.SquareQuestRingPath)
	vRingPreloader:SetTexture(self.SquareTaskRingPath)
	vRingPreloader:SetTexture(self.SquareArchRingPath)
	vRingPreloader:SetTexture(nil)
	Minimap:SetQuestBlobRingTexture(self.SquareQuestRingPath)
	Minimap:SetTaskBlobRingTexture(self.SquareTaskRingPath)
	Minimap:SetArchBlobRingTexture(self.SquareArchRingPath)

    MinimapCompassTexture:SetTexture(nil)

	MinimapBackdrop = CreateFrame("Frame", "Backdrop", MinimapBackdrop)

	-- Transfer StaticOverlayTexture from the original MinimapBackdrop
	-- Use custom square texture instead of Blizzard's circular one
	local vStaticOverlay = MinimapBackdrop:GetParent().StaticOverlayTexture
	if vStaticOverlay then
		vStaticOverlay:SetParent(MinimapBackdrop)
		vStaticOverlay:ClearAllPoints()
		vStaticOverlay:SetAllPoints(Minimap)
		vStaticOverlay:SetDrawLayer("BACKGROUND")
		vStaticOverlay:SetTexture(self.HousingIndoorBgPath)
		-- Prevent overwriting with atlas area
		vStaticOverlay.SetAtlas = function() end
		MinimapBackdrop.StaticOverlayTexture = vStaticOverlay
	end

    -- Blizzard re-anchors this button through MinimapBackdrop
    MinimapBackdrop.ExternalEventURLButton = MinimapBackdrop:GetParent().ExternalEventURLButton

    -- Change the backdrop to size with the map, 4 outside it
    MinimapBackdrop:ClearAllPoints()
    MinimapBackdrop:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -4, 4)
    MinimapBackdrop:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", 4, -4)

    -- Tooltip border, the default
    self.TooltipBorder = CreateFrame("Frame", nil, MinimapBackdrop, "NineSliceCodeTemplate")
    self.TooltipBorder:SetAllPoints()
    NineSliceUtil.ApplyLayoutByName(self.TooltipBorder, "TooltipDefaultLayout")
    -- The tooltip's dark fill would cover the map
    self.TooltipBorder.Center:Hide()
    self.TooltipBorder:SetBorderColor(self.BorderTint, self.BorderTint, self.BorderTint)

    -- Forever-style border (Forever client)
    if Mappy.IsForeverClient then
        self.WindowBorder = CreateFrame("Frame", nil, MinimapBackdrop, "NineSliceCodeTemplate")
        self.WindowBorder:SetAllPoints()
        NineSliceUtil.ApplyLayout(self.WindowBorder, self.WindowBorderLayout)
        self.WindowBorder:SetScript("OnSizeChanged", function() Mappy:CropWindowBorderCorners() end)
        self.WindowBorder:Hide()
    end

    MinimapZoneText:SetAllPoints(MinimapCluster.ZoneTextButton)
    MinimapZoneText:SetJustifyH("CENTER")

    -- Use retail's zone text size (to override Forever's smaller font)
    MinimapZoneText:SetFont(GameFontNormal:GetFont())

    -- Raise zoom buttons above the border; ConfigureMinimap restores their corner
    self:ConfigureZoomButtons()
    Minimap.ZoomIn:SetFrameLevel(self.TooltipBorder:GetFrameLevel() + 1)
    Minimap.ZoomOut:SetFrameLevel(self.TooltipBorder:GetFrameLevel() + 1)
end

-- Stop minimap rotation
-- But let FarmHud do whatever
function Mappy:StopMinimapRotation()
    if not self:IsMinimapInFarmHud() and GetCVarBool("rotateMinimap") then
		SetCVar("rotateMinimap", false)
	end
end

-- Edit Mode writes the setting at login and whenever it's changed
function Mappy:CVarUpdated(pEventID, pName)
	if pName == "rotateMinimap" then
		self:StopMinimapRotation()
	end
end

-- Undo the round mask and frame art applied on rotation changes (Forever client)
function Mappy:RestoreSquareSkin()
	Minimap:SetMaskTexture(self.MinimapMaskPath)
	MinimapCompassTexture:SetTexture(nil)
	MinimapCompassTextureUnderlay:Hide()
end

-- Immersion makes the minimap ignore UI fades unless its "Hide minimap" is ticked
function Mappy:ClearIgnoreParentAlpha()
    Minimap:SetIgnoreParentAlpha(false)
    MinimapCluster:SetIgnoreParentAlpha(false)
end

-- Move the zone text to the top and make it wider
function Mappy:AnchorZoneText()
    -- Right above the border
    local vOffset = self:UsesWindowBorder() and 8 or 4

    MinimapCluster.ZoneTextButton:ClearAllPoints()
    MinimapCluster.ZoneTextButton:SetPoint("BOTTOM", Minimap, "TOP", 0, vOffset)
    MinimapCluster.ZoneTextButton:SetSize(180, 12)
end

-- Clear Blizzard's minimap insets for buttons Mappy moves
function Mappy:ClearBlizzardInsets(pID)
    -- TODO: Remove once 12.1.7 is live and Forever has named insets
    -- Before 12.1.7 there's one unnamed inset, only set for the expansion button
    if not (MinimapUtil and MinimapUtil.UpdateInsetForFrame) then
        C_Minimap.ClearMinimapInsetInfo()
        return
    end

    if pID then
        if self.BlizzardInsetIDs[pID] then
            C_Minimap.ClearMinimapInsetInfo(pID)
        end
    else
        for vID in pairs(self.BlizzardInsetIDs) do
            C_Minimap.ClearMinimapInsetInfo(vID)
        end
    end
end

function Mappy:SetCounterClockwise(pCCW)
	self.CurrentProfile.CCW = pCCW
	self:LoadProfile(self.CurrentProfile)
end

function Mappy:SetGhost(pGhost)
	if pGhost then
		self:GhostMinimap()
	else
		self:UnghostMinimap()
	end
end

function Mappy:GhostMinimap()
	self.CurrentProfile.GhostMinimap = true

    if not self:IsMinimapInFarmHud() then
	    Minimap:RegisterForDrag()
	    Minimap:EnableMouse(false)

	    MinimapCluster:RegisterForDrag()
	    MinimapCluster:EnableMouse(false)

	    Minimap:EnableMouseWheel(false)
    end
end

function Mappy:UnghostMinimap()
	self.CurrentProfile.GhostMinimap = false

    if not self:IsMinimapInFarmHud() then
        Minimap:RegisterForDrag("LeftButton")
        Minimap:EnableMouse(true)

        Minimap:SetScript("OnMouseWheel", function (self, direction) Mappy:MinimapMouseWheel(direction) end)
        Minimap:EnableMouseWheel(true)
    end
end

function Mappy:SaveProfile(pName)
	if not pName or pName == "" then
		Mappy:ErrorMessage("You must specify a name for the profile")
		return
	end
	
	local vName = string.lower(pName)
	
	-- Clone the current profile
	
	local vProfile = {}
	
	for vKey, vValue in pairs(self.CurrentProfile) do
		vProfile[vKey] = vValue
	end
	
	gMappy_Settings.Profiles[vName] = vProfile
	gMappy_Settings.CurrentProfileName = vName
	
	self.CurrentProfile = vProfile
end

function Mappy:LoadProfileName(pName)
	if not pName or pName == "" then
		self:ErrorMessage("You must specify a name for the profile")
		return
	end
	
	local vName = pName:lower()
	
	if not gMappy_Settings.Profiles[vName] then
		self:ErrorMessage("Couldn't find a saved profile with the name %s", pName)
		return
	end
	
	gMappy_Settings.CurrentProfileName = vName
	self:LoadProfile(gMappy_Settings.Profiles[vName])
end

function Mappy:LoadDefaultProfile()
	gMappy_Settings.CurrentProfileName = "DEFAULT"
	self:LoadProfile(gMappy_Settings.Profiles.DEFAULT)
end

function Mappy:LoadProfile(pProfile)
	local vProfileChanged = self.CurrentProfile ~= pProfile
	
	self.CurrentProfile = pProfile
	self:UpdateButtonAutoHide()

	if vProfileChanged then
		if self.OptionsPanel:IsVisible() then
			self.OptionsPanel:OnShow()
		end

		if self.AppearancePanel:IsVisible() then
			self.AppearancePanel:OnShow()
		end

		if self.ButtonOptionsPanel:IsVisible() then
			self.ButtonOptionsPanel:OnShow()
		end
		
		if self.ProfilesPanel:IsVisible() then
			self.ProfilesPanel:OnShow()
		end
	end
	
	self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
end

function Mappy:ExecuteCommand(pCommand)
	local	vStartIndex, vEndIndex, vCommand, vParameter = string.find(pCommand, "(%w+) ?(.*)")
	
	if not vCommand then
        if Mappy.SettingsCategory then
            -- Opening settings is restricted in combat
            if InCombatLockdown() then
                self:ErrorMessage("Cannot open settings during combat.")
            else
                Settings.OpenToCategory(Mappy.SettingsCategory:GetID())
            end
        end
		return
	end
	
	vCommand = vCommand:lower()
	
	if self[vCommand] then
		self[vCommand](self, vParameter)
	
	-- See if there's a profile with the name and load it if there is
		
	elseif gMappy_Settings.Profiles[vCommand] then
		gMappy_Settings.CurrentProfileName = vCommand
		self:LoadProfile(gMappy_Settings.Profiles[vCommand])
	else
		-- Also accept a profile's display name (ProfileNameMap), so
		-- "/mappy normal" works as well as "/mappy default" (key DEFAULT).
		local vMatchedKey
		for vKey, vDisplay in pairs(self.ProfileNameMap) do
			if vDisplay:lower() == vCommand and gMappy_Settings.Profiles[vKey] then
				vMatchedKey = vKey
				break
			end
		end

		if vMatchedKey then
			gMappy_Settings.CurrentProfileName = vMatchedKey
			self:LoadProfile(gMappy_Settings.Profiles[vMatchedKey])
		else
			self:ErrorMessage("Expected command")
		end
	end
end

function Mappy:help()
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy help"..NORMAL_FONT_COLOR_CODE..": Shows this list")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy default"..NORMAL_FONT_COLOR_CODE..": Loads the default profile")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy save settingsname"..NORMAL_FONT_COLOR_CODE..": Saves the settings under the name settingsname")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy load settingsname"..NORMAL_FONT_COLOR_CODE..": Loads the settings")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy settingsname"..NORMAL_FONT_COLOR_CODE..": Shorthand version of /mappy load")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy ghost"..NORMAL_FONT_COLOR_CODE..": Mouse clicks in the minimap will be passed through to the background")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy unghost"..NORMAL_FONT_COLOR_CODE..": Mouse clicks work as usual")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy corner TOPLEFT|TOPRIGHT|BOTTOMLEFT|BOTTOMRIGHT"..NORMAL_FONT_COLOR_CODE..": Sets the starting corner for button stacking")
	self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy reset"..NORMAL_FONT_COLOR_CODE..": Resets all settings and profiles")
    self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy unlock"..NORMAL_FONT_COLOR_CODE..": Unlocks the minimap for dragging")
    self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy lock"..NORMAL_FONT_COLOR_CODE..": Locks the minimap, preventing its movement")
    self:NoteMessage(HIGHLIGHT_FONT_COLOR_CODE.."/mappy reload"..NORMAL_FONT_COLOR_CODE..": Reload Mappy if something doesn't look right")
end

function Mappy:ghost(pParameter)
	self:GhostMinimap()
end

function Mappy:unghost(pParameter)
	self:UnghostMinimap()
end

function Mappy:unlock(pParameter)
    self.CurrentProfile.LockPosition = nil
end

function Mappy:lock(pParameter)
    self.CurrentProfile.LockPosition = true
end

function Mappy:save(pParameter)
	self:SaveProfile(pParameter)
end

function Mappy:load(pParameter)
	self:LoadProfileName(pParameter)
end

function Mappy:reload(pParameter)
    self:LoadProfile(self.CurrentProfile)
end

function Mappy:default(pParameter)
	self:LoadDefaultProfile()
end

function Mappy:corner(pParameter)
	local vCorner = pParameter:upper()
	
	if vCorner == "TOPLEFT"
	or vCorner == "TOPRIGHT"
	or vCorner == "BOTTOMLEFT"
	or vCorner == "BOTTOMRIGHT" then
		self.CurrentProfile.StartingCorner = vCorner
		self:LoadProfile(self.CurrentProfile)
	else
		self:ErrorMessage("Corner must be TOPLEFT, TOPRIGHT, BOTTOMLEFT, or BOTTOMRIGHT")
	end
end

function Mappy:cw(pParameter)
	self:SetCounterClockwise(false)
end

function Mappy:ccw(pParameter)
	self:SetCounterClockwise(true)
end

function Mappy:reset(pParameter)
	self:InitializeSettings()
	self:LoadProfile(gMappy_Settings.Profiles.DEFAULT)
end

function Mappy:BeginStackingButtons()
	if self.CurrentProfile.StackToScreen then
		self.StackingInfo.StackingParent = UIParent
		
		if self.CurrentProfile.HideTimeOfDay then
			self.StackingInfo.StackingInsetX = 18
			self.StackingInfo.StackingInsetY = 18
		else
			self.StackingInfo.StackingInsetX = 24
			self.StackingInfo.StackingInsetY = 24
		end
	else
        if self:IsMinimapInFarmHud() then
            self.StackingInfo.StackingParent = FarmHudMinimapDummy
        else
		    self.StackingInfo.StackingParent = Minimap
        end
		self.StackingInfo.StackingInsetX = 0
		self.StackingInfo.StackingInsetY = 0
	end
	
	self.StackingInfo.Corner = self.StartingCorner
	self.StackingInfo.CornerInfo = (self.CurrentProfile.CCW and self.CornerInfoCCW or self.CornerInfo)[self.StackingInfo.Corner]
	self.StackingInfo.PreviousButton = nil
	
	if self.StackingInfo.CornerInfo.IsVert then
		self.StackingInfo.SpaceRemaining = self.StackingInfo.StackingParent:GetHeight() - (2 * self.StackingInfo.StackingInsetY)
	else
		self.StackingInfo.SpaceRemaining = self.StackingInfo.StackingParent:GetWidth() - (2 * self.StackingInfo.StackingInsetX)
	end
	
	self.StackingInfo.ButtonFrameLevel = Minimap:GetFrameLevel() + 5
end

function Mappy:StackButton(pButton, pNextButton)
	-- Calculate the space used by the button

	local vSpaceUsed
	local vButtonSize = pButton:GetHeight()
    local MiniOffsetH = 0
    local MiniOffsetV = 0

    -- Check if mini button and add more space for border if yes
    if tableContains(self.BlizzardMinimalistButtons, pButton) then
        vButtonSize = vButtonSize + 16
        -- Room for both borders after another mini button, otherwise only for this one
        if tableContains(self.BlizzardMinimalistButtons, self.StackingInfo.PreviousButton) then
            MiniOffsetH = -16
            MiniOffsetV = -16
        elseif self.StackingInfo.PreviousButton == MinimapCluster.IndicatorFrame.MailFrame then
            -- Forever client (Retail never enters this and will be caught by the above table lookup instead)
            -- Mail icon has no border, but its art reaches the frame's edge
            MiniOffsetH = -11
            MiniOffsetV = -11
        else
            MiniOffsetH = -7
            MiniOffsetV = -7
        end
    elseif tableContains(self.BlizzardMinimalistButtons, self.StackingInfo.PreviousButton) then
        -- Correct offset if previous button was mini, but current button is not
        if self.StackingInfo.PreviousButton == MinimapCluster.InstanceDifficulty then
            -- ...unless it's the dungeon difficulty icon, it's badly formatted
            MiniOffsetH = MiniOffsetH - 2
            MiniOffsetV = MiniOffsetV - 2
        else
            MiniOffsetH = MiniOffsetH - 7
            MiniOffsetV = MiniOffsetV - 7
        end
    end

	if not self.StackingInfo.PreviousButton then
		vSpaceUsed = vButtonSize / 2 -- Corner, so use half the size
	else
		vSpaceUsed = vButtonSize + self.StackingInfo.CornerInfo.ButtonGap
	end

    -- Jump past the clock if this button would cover it
    if self.StackingInfo.Corner:sub(1, 6) == "BOTTOM"
    and not self.StackingInfo.CornerInfo.IsVert
    and self.StackingInfo.StackingParent == Minimap
    and self.StackingInfo.PreviousButton
    and TimeManagerClockButton
    and TimeManagerClockButton:IsVisible() then
        if self.CurrentProfile.CCW then
            if self.StackingInfo.PreviousButton:GetRight() < TimeManagerClockButton:GetRight()
            and self.StackingInfo.PreviousButton:GetRight() + vSpaceUsed > TimeManagerClockButton:GetLeft() then
                local vGapWidth = TimeManagerClockButton:GetLeft() - self.StackingInfo.PreviousButton:GetRight()
                local vClockButtonWidth = TimeManagerClockButton:GetWidth()

                self.StackingInfo.PreviousButton = TimeManagerClockButton
                self.StackingInfo.SpaceRemaining = self.StackingInfo.SpaceRemaining - vClockButtonWidth - vGapWidth
            end
        else
            if self.StackingInfo.PreviousButton:GetLeft() > TimeManagerClockButton:GetLeft()
            and self.StackingInfo.PreviousButton:GetLeft() - vSpaceUsed < TimeManagerClockButton:GetRight() then
                local vGapWidth = self.StackingInfo.PreviousButton:GetLeft() - TimeManagerClockButton:GetRight()
                local vClockButtonWidth = TimeManagerClockButton:GetWidth()

                self.StackingInfo.PreviousButton = TimeManagerClockButton
                self.StackingInfo.SpaceRemaining = self.StackingInfo.SpaceRemaining - vClockButtonWidth - vGapWidth
            end
        end
    end

	-- See if there's going to be room for the next button

	if pNextButton then
        local vNextButtonSize = pNextButton:GetHeight()

        if tableContains(self.BlizzardMinimalistButtons, pNextButton) then
            vNextButtonSize = vNextButtonSize + 16
        end

		local	vSpaceNeeded = vSpaceUsed + vNextButtonSize / 2

		if self.StackingInfo.SpaceRemaining < vSpaceNeeded then
			-- Change the stacking direction and corner
			
			self.StackingInfo.Corner = self.StackingInfo.CornerInfo.NextCorner
			self.StackingInfo.CornerInfo = (self.CurrentProfile.CCW and self.CornerInfoCCW or self.CornerInfo)[self.StackingInfo.Corner]
			self.StackingInfo.PreviousButton = nil
			
			if self.StackingInfo.CornerInfo.IsVert then
				self.StackingInfo.SpaceRemaining = self.StackingInfo.StackingParent:GetHeight() - (2 * self.StackingInfo.StackingInsetY)
                MiniOffsetH = 0
			else
				self.StackingInfo.SpaceRemaining = self.StackingInfo.StackingParent:GetWidth() - (2 * self.StackingInfo.StackingInsetX)
                MiniOffsetV = 0
			end
			
			vSpaceUsed = vButtonSize / 2
		end
	end

    if self.StackingInfo.CornerInfo.OffsetPositive then
        MiniOffsetH = -MiniOffsetH
        MiniOffsetV = -MiniOffsetV
    end

    if self.StackingInfo.CornerInfo.IsVert then
        MiniOffsetH = 0
    else
        MiniOffsetV = 0
    end

	-- Stack the button

	pButton:SetParent(MinimapCluster)
	pButton:SetAlpha(1)
	Mappy.SetFrameLevel(pButton, self.StackingInfo.ButtonFrameLevel)

	if not pButton.Mappy_ClearAllPoints then
		self:DebugMark()
		self:DebugMessage("Mappy_ClearAllPoints is nil.  Name is %s", pButton:GetName() or "nil")
		self:DebugTable("pButton", pButton)
		self:DebugStack()
	end

	pButton:Mappy_ClearAllPoints()

	if not self.StackingInfo.PreviousButton then
		pButton:Mappy_SetPoint(
				"CENTER",
				self.StackingInfo.StackingParent,
				self.StackingInfo.Corner,
				self.StackingInfo.CornerInfo.HorizInsetDir * self.StackingInfo.StackingInsetX,
				self.StackingInfo.CornerInfo.VertInsetDir * self.StackingInfo.StackingInsetY)

		self.StackingInfo.PreviousButton = pButton
	else
		pButton:Mappy_SetPoint(
				self.StackingInfo.CornerInfo.AnchorPoint,
				self.StackingInfo.PreviousButton,
				self.StackingInfo.CornerInfo.RelativePoint,
				self.StackingInfo.CornerInfo.HorizGap + MiniOffsetH,
                self.StackingInfo.CornerInfo.VertGap + MiniOffsetV)
	end

	self.StackingInfo.SpaceRemaining = self.StackingInfo.SpaceRemaining - vSpaceUsed
	self.StackingInfo.PreviousButton = pButton
end

function Mappy:SetMinimapAlpha(pAlpha)
	if self.DisableUpdates then
		return
	end
	
	self.CurrentProfile.MinimapAlpha = pAlpha
	self:AdjustAlpha(pAlpha)
end

function Mappy:SetMinimapCombatAlpha(pAlpha)
	if self.DisableUpdates then
		return
	end
	
	self.CurrentProfile.MinimapCombatAlpha = pAlpha
	self:AdjustAlpha(pAlpha)
end

function Mappy:SetMinimapMovingAlpha(pAlpha)
	if self.DisableUpdates then
		return
	end
	
	self.CurrentProfile.MinimapMovingAlpha = pAlpha
	self:AdjustAlpha(pAlpha)
end

function Mappy:SetMinimapHoverOpaque(pValue)
	if self.DisableUpdates then
		return
	end

	self.CurrentProfile.MinimapHoverOpaque = pValue
    self.AppearancePanel:UpdateDependentOptions()
end

function Mappy:SetMinimapHoverAlpha(pAlpha)
    if self.DisableUpdates then
        return
    end

    self.CurrentProfile.MinimapHoverAlpha = pAlpha
    self:AdjustAlpha(pAlpha)
end

function Mappy:SetMinimapSize(pSize)
	if self.DisableUpdates then
		return
	end
	
	self.CurrentProfile.MinimapSize = pSize
	self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
end

-- Saved layouts can be newer than the manager's Lua cache. Read them and prepend
-- presets exactly as UpdateLayoutInfo does, without touching its live tables.
local function GetSavedEditModeLayouts()
    local vLayoutInfo = C_EditMode.GetLayouts()
    local vLayouts = EditModePresetLayoutManager:GetCopyOfPresetLayouts()
    for _, vLayout in ipairs(vLayoutInfo.layouts) do
        vLayouts[#vLayouts + 1] = vLayout
    end
    vLayoutInfo.layouts = vLayouts
    return vLayoutInfo
end

function Mappy:GetEditModeMinimapScale()
    local vLayoutInfo = GetSavedEditModeLayouts()
    local vLayout = EditModeManagerFrame.overrideLayoutInfo or vLayoutInfo.layouts[vLayoutInfo.activeLayout]
    if (not vLayout or vLayout.layoutType == Enum.EditModeLayoutType.Preset)
    and self.CurrentProfile.MinimapScale then
        return self.CurrentProfile.MinimapScale
    end
    for _, vSystem in ipairs(vLayout and vLayout.systems or {}) do
        if vSystem.system == Enum.EditModeSystem.Minimap then
            for _, vSetting in ipairs(vSystem.settings) do
                if vSetting.setting == Enum.EditModeMinimapSetting.Size then
                    -- EditModeSettingDisplayInfo: 50..200%, in 10% steps.
                    return (50 + vSetting.value * 10) / 100
                end
            end
        end
    end
    return 1
end

function Mappy:SetEditModeMinimapScale(pScale)
    if self.DisableUpdates or InCombatLockdown()
    or EditModeManagerFrame:IsEditModeActive()
    or EditModeManagerFrame:IsEditModeLocked()
    or EditModeManagerFrame.layoutApplyInProgress
    or (MinimapCluster:IsProtected() and not MinimapCluster:CanChangeProtectedState()) then
        return
    end

    local vValue = math.floor((math.max(0.5, math.min(2, pScale)) * 100 - 50) / 10 + 0.5)
    local vLayoutInfo = GetSavedEditModeLayouts()
    local vLayout = EditModeManagerFrame.overrideLayoutInfo or vLayoutInfo.layouts[vLayoutInfo.activeLayout]
    if vLayout and (vLayout.layoutType == Enum.EditModeLayoutType.Account
    or vLayout.layoutType == Enum.EditModeLayoutType.Character) then
        local vActiveLayout = vLayoutInfo.layouts[vLayoutInfo.activeLayout]
        for _, vSystem in ipairs(vActiveLayout.systems) do
            if vSystem.system == Enum.EditModeSystem.Minimap then
                for _, vSetting in ipairs(vSystem.settings) do
                    if vSetting.setting == Enum.EditModeMinimapSetting.Size then
                        if vSetting.value ~= vValue then
                            vSetting.value = vValue
                            C_EditMode.SaveLayouts(vLayoutInfo)
                        end
                        self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
                        return
                    end
                end
            end
        end
    elseif not vLayout or vLayout.layoutType == Enum.EditModeLayoutType.Preset then
        -- Presets are not editable; never borrow or overwrite another custom layout.
        self.CurrentProfile.MinimapScale = (50 + vValue * 10) / 100
        self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
    end
end

function Mappy:UpdateSizeSliderText()
    if not self.AppearancePanel or not self.AppearancePanel.SizeSlider then
        return
    end
    local vSize = self.CurrentProfile.MinimapSize or 140
    local vScale = self:GetEditModeMinimapScale()
    local vPixels = math.floor(vSize * vScale * MinimapCluster:GetEffectiveScale() + 0.5)
    MappySizeSliderText:SetText(string.format("Size - %dpx (%g x %d%%)", vPixels, vSize, math.floor(vScale * 100 + 0.5)))
end

function Mappy:SetZoomButtonsCorner(pCorner)
    local vCorner = pCorner:upper()
    if self.ZoomButtonPositions[vCorner] then
        self.CurrentProfile.ZoomButtonsCorner = vCorner
        self:LoadProfile(self.CurrentProfile)
    else
        self:ErrorMessage("ZoomButtonsCorner must be TOPLEFT, TOPRIGHT, BOTTOMLEFT, or BOTTOMRIGHT")
    end
end

function Mappy:ConfigureZoomButtons()
    local vPositions = self.ZoomButtonPositions[self.CurrentProfile.ZoomButtonsCorner or "TOPLEFT"]
        or self.ZoomButtonPositions.TOPLEFT
    if Minimap.ZoomIn then
        Minimap.ZoomIn:ClearAllPoints()
        Minimap.ZoomIn:SetPoint(unpack(vPositions.ZoomIn))
    end
    if Minimap.ZoomOut then
        Minimap.ZoomOut:ClearAllPoints()
        Minimap.ZoomOut:SetPoint(unpack(vPositions.ZoomOut))
    end
end

function Mappy:OverrideEditModeSize()
    if InCombatLockdown() or EditModeManagerFrame:IsEditModeActive()
    or (MinimapCluster:IsProtected() and not MinimapCluster:CanChangeProtectedState()) then
        return
    end

    -- Override Edit Mode size
    MinimapCluster.MinimapContainer:SetScale(1)

    local vSize = self.CurrentProfile.MinimapSize or 140
    local vScale = self:GetEditModeMinimapScale()
    if not self:IsMinimapInFarmHud() then
        -- Scale the map and its markers, not the sibling addon buttons.
        Minimap:SetWidth(vSize)
        Minimap:SetHeight(vSize)
        Minimap:Mappy_ClearAllPoints()
        Minimap:Mappy_SetPoint("TOPLEFT", MinimapCluster, "TOPLEFT", 0, 0)
        Minimap:SetScale(vScale * 1.001) -- Poke scaling to refresh the minimap size
        Minimap:SetScale(vScale)
    end
    MinimapCluster:SetWidth(vSize * vScale)
    MinimapCluster:SetHeight(vSize * vScale)

    -- Override day/night button scaling (Forever client)
    if MinimapCluster.DielFrame then
        MinimapCluster.DielFrame:SetScale(1)
    end

    -- Override Group Finder eye scaling while stacked (Forever client)
    if self.MinimapButtonsByFrame[QueueStatusButton] then
        QueueStatusButton:SetScale(1)
    end
end

function Mappy:ConfigureMinimap()
	-- Bail out if the minimap is in a protected state
	if MinimapCluster:IsProtected() and not MinimapCluster:CanChangeProtectedState() then
		return
	end

    if InCombatLockdown() or EditModeManagerFrame:IsEditModeLocked() then
        return
    end

    -- Don't touch the frame if in Edit Mode, it's a taint monster
    if EditModeManagerFrame:IsEditModeActive() then
        return
    end

	self.StartingCorner = self.CurrentProfile.StartingCorner or "TOPRIGHT"
    self.CoordAnchor = self.CurrentProfile.CoordAnchor or "BOTTOMLEFT"

	self:ConfigureMinimapOptions()

    -- Overwrite Edit Mode position or reapply it
    if self.CurrentProfile.UseAddonPosition then
	    self:SetFramePosition(MinimapCluster, self.CurrentProfile)
    else
        C_EditMode.SetActiveLayout(
            EditModeManagerFrame.layoutInfo.activeLayout)
    end

    self:OverrideEditModeSize()
    self:ConfigureZoomButtons()

    -- Recalculate the Group Finder's default position at Mappy's scale (Forever client)
    EventRegistry:TriggerEvent("Minimap.OnScaleUpdated", 1)

    if not self:IsMinimapInFarmHud() then
        -- Move LibDBIcon buttons to the new border
        local vDBIcon = LibStub("LibDBIcon-1.0", true)
        if vDBIcon then
            vDBIcon:SetButtonRadius(vDBIcon.radius)
        end
    end

	if TimeManagerClockButton then
		TimeManagerClockButton:ClearAllPoints()
		TimeManagerClockButton:SetPoint("CENTER", Minimap, "BOTTOM", 0, -1)
        TimeManagerClockTicker:SetAllPoints(TimeManagerClockButton)
        TimeManagerClockTicker:SetJustifyH("CENTER")
        TimeManagerClockTicker:SetJustifyV("MIDDLE")

        if not self.TimeManagerBG then
            self.TimeManagerBG = TimeManagerClockButton:CreateTexture(nil, "BACKGROUND")
        end
        -- Interface\\Minimap\\MinimapClock
        self.TimeManagerBG:SetTexture(1068154)
        self.TimeManagerBG:SetPoint("CENTER", TimeManagerClockTicker, "CENTER", 3, -3)
        self.TimeManagerBG:SetSize(62, 29)
    end

    if self.CoordString then
        self.CoordAnchorInfo = self.CoordInfo[self.CoordAnchor]

        -- Set coord position and offset from border
        self.CoordString:ClearAllPoints()
        self.CoordString:SetPoint(self.CoordAnchor,
                                  Minimap,
                                  self.CoordAnchor,
                                  self.CoordAnchorInfo.CoordOffsetX,
                                  self.CoordAnchorInfo.CoordOffsetY)

        -- Set text size + backwards compatibility
        self.CoordString:SetTextScale(self.CurrentProfile.CoordSize or 1)
    end

    self:StackMinimapButtons()
    self:AdjustAlpha()
    self:UpdateSizeSliderText()
end

-- IsVisible(), but counts the map as shown while it's hidden at 0% alpha
function Mappy:IsButtonVisible(pButton)
    local vFrame = pButton
    while vFrame do
        if not vFrame:IsShown() and vFrame ~= MinimapCluster.MinimapContainer then
            return false
        end
        vFrame = vFrame:GetParent()
    end
    return true
end

function Mappy:StackMinimapButtons()
    if GameTimeFrame then
        GameTimeFrame:ClearAllPoints()
    end
    if MinimapCluster.IndicatorFrame.MailFrame then
        MinimapCluster.IndicatorFrame.MailFrame:ClearAllPoints()
    end
    if MinimapCluster.IndicatorFrame.CraftingOrderFrame then
        MinimapCluster.IndicatorFrame.CraftingOrderFrame:ClearAllPoints()
    end
    if MinimapCluster.Tracking then
         MinimapCluster.Tracking:ClearAllPoints()
    end
    if AddonCompartmentFrame then
        AddonCompartmentFrame:ClearAllPoints()
    end
    if MinimapCluster.InstanceDifficulty then
        MinimapCluster.InstanceDifficulty:ClearAllPoints()
    end

	-- Stack all the known buttons

	self:BeginStackingButtons()

	local	vButton

	for _, vNextButton in pairs(self.MinimapButtons) do

        -- handle special case (avoid showing empty box)
        if vButton and vButton == MinimapCluster.InstanceDifficulty then
            local _, instanceType, difficulty, _, _, _, _, _, _ = GetInstanceInfo()

            if not difficulty or not ( instanceType == "raid"
            or instanceType == "party" or instanceType == "scenario" ) then
                -- hide unclickable invisible button
                vButton:Hide()

                vButton = nil
            else
                -- instance content, show button
                vButton:Show()
            end
        end

        -- TODO: Do the same for Delves but with their special stupid function checker
        -- since they don't work with GetInstanceInfo()
        -- Reuse my Delve code I did for DynamicCam situations PR
        -- Otherwise it stays empty on exiting the Delve and it pisses me off

		if vNextButton.Mappy_SetPoint then
			if vButton and self:IsButtonVisible(vButton) then
				self:StackButton(vButton, vNextButton)
			end

			vButton = vNextButton
        else
            -- Unarranged buttons get the same parent and level as stacked ones
            vNextButton:SetParent(MinimapCluster)
            Mappy.SetFrameLevel(vNextButton, self.StackingInfo.ButtonFrameLevel)
		end
	end

	if vButton and self:IsButtonVisible(vButton) then
		self:StackButton(vButton, nil)
	end

	-- Keep the Group Finder eye art under the clicky button area (Forever client)
	if self.MinimapButtonsByFrame[QueueStatusButton] then
		QueueStatusButton.Eye:SetFrameLevel(QueueStatusButton:GetFrameLevel() - 1)
	end

	-- Stacking sets buttons to full alpha, fade them back
    self:SetButtonsAlpha()
end

function Mappy:GetUIObjectDescription(pUIObject)
	local	vDimensions = math.floor(pUIObject:GetWidth() + 0.5).."x"..math.floor(pUIObject:GetHeight() + 0.5)
	local	vIsShown, vIsVisible
	
	if pUIObject:IsShown() then
		vIsShown = "shown"
	else
		vIsShown = "hidden"
	end
	
	if pUIObject:IsVisible() then
		vIsVisible = "visible"
	else
		vIsVisible = "invisible"
	end
	
	return string.format("%s %s %s %s", vDimensions, pUIObject:GetObjectType(), vIsShown, vIsVisible)
end

function Mappy:ShowFrameTree(pFrame, pFrameLabel, pIndentString)
	local	vNumRegions = pFrame:GetNumRegions()
	local	vNumChildren = pFrame:GetNumChildren()
	
	if not pIndentString then
		pIndentString = ""
	end
	
	if not pFrameLabel then
		Mappy.AnonFrames = {}
		pFrameLabel = pFrame:GetName() or "anonymous"
	end
	
	Mappy:DebugMessage(string.format("%s%s: %s", pIndentString, pFrameLabel, self:GetUIObjectDescription(pFrame)))
	
	local	vIndentString = pIndentString.."    "
	
	if vNumRegions > 0 then
		Mappy:DebugMessage(string.format("%sRegions (%d)", pIndentString, vNumRegions))
		
		for vRegionIndex, vRegion in pairs({pFrame:GetRegions()}) do
			local	vRegionLabel = vRegion:GetName() or ("["..vRegionIndex.."]")
			
			Mappy:DebugMessage(string.format("%s%s: %s", vIndentString, vRegionLabel, self:GetUIObjectDescription(vRegion)))
		end
	end
	
	if vNumChildren > 0 then
		Mappy:DebugMessage(string.format("%sChildren (%d)", pIndentString, vNumChildren))
		
		for vFrameIndex, vFrame in pairs({pFrame:GetChildren()}) do
			local	vFrameName = vFrame:GetName()
			local	vFrameLabel = vFrameName or ("["..vFrameIndex.."]")
			
			if not vFrameName then
				table.insert(Mappy.AnonFrames, vFrame)
			end
			
			self:ShowFrameTree(vFrame, vFrameLabel, vIndentString)
		end
	end
end

function Mappy:IsAnchoredToFrame(pFrame, pAnchoredTo)
	local	vNumPoints = pFrame:GetNumPoints()

	for vPointIndex = 1, vNumPoints do
		local vOk, vPoint, vRelativeTo, vRelativePoint, vXOffset, vYOffset = pcall(pFrame.GetPoint, pFrame, vPointIndex)
		
		if not vOk then
			return false
		end

		if vRelativeTo == pAnchoredTo then
			return true
		end
	end
	
	return false
end

function Mappy:IsButtonFrame(pFrame, pAnchoredTo)
	if pFrame:IsForbidden() then
		return false
	end
	local	vFrameName = pFrame:GetName() or "Anonymous"
	local	vFrameType = pFrame.GetObjectType and pFrame:GetObjectType() or pFrame:GetFrameType()
	local	vFrameWidth = pFrame:GetWidth()
	local	vFrameHeight = pFrame:GetHeight()

	-- Some frames that aren't minimap buttons are secret-tainted, skip them
	if issecretvalue(vFrameWidth) or issecretvalue(vFrameHeight) then
		return false
	end

	if self.IgnoreFrames[vFrameName]
	or self.MinimapButtonsByFrame[pFrame]
	or vFrameType == "Model"
	or vFrameWidth < 24 or vFrameWidth > 48
	or math.abs(vFrameHeight - vFrameWidth) > 1e-3 then
		return false
	end
	
	if pAnchoredTo and not self:IsAnchoredToFrame(pFrame, pAnchoredTo) then
		return false
	end
	
	-- DEFAULT_CHAT_FRAME:AddMessage("Found minimap button "..vFrameName)
	return true
end

function Mappy:FindAddonButtons(pFrame, pAnchoredTo)
    for _, vFrame in pairs({pFrame:GetChildren()}) do
        if self:IsButtonFrame(vFrame, pAnchoredTo) then
            self:RegisterMinimapButton(vFrame)
        end
    end

	if not pAnchoredTo then
		self:FindAddonButtons(UIParent, pFrame)
	end
end

function Mappy:IsDruidTravelForm()
	local _, vClassID = UnitClass("player")

	if vClassID ~= "DRUID" then
		return false
	end

    local vIndex = GetShapeshiftForm()

    if vIndex == 3 then
        return true
    end

    return false
end

function Mappy:GetInstanceType()
	local _, instanceType, _, _, _, _, _, instanceMapID = GetInstanceInfo()

	-- Remap the Garrison instance to an outdoor type
	if instanceMapID == 1159 then
		instanceType = nil
	end

	-- Done
	return instanceType
end

function Mappy:SelectAutoProfile()
	-- Leave if in combat lockdown
	if InCombatLockdown() then
		return
	end

	-- Use the instance type to figure out which profile to select
	local profileName

	local instanceType = self:GetInstanceType()
	if instanceType == "party"
	or instanceType == "raid" then
		profileName = gMappy_Settings.DungeonProfile
	elseif instanceType == "pvp" then
		profileName = gMappy_Settings.BattlegroundProfile
	elseif IsMounted() or IsFlying() or self:IsDruidTravelForm() or UnitInVehicle("player") then
		profileName = gMappy_Settings.MountedProfile
	else
		profileName = gMappy_Settings.DefaultProfile
	end
	
	-- Do nothing if no profile was selected
	if not profileName then
		return
	end
	
	-- Fetch the profile
	local profile = gMappy_Settings.Profiles[profileName]
	if not profile then
		return
	end
	
	-- Load the profile if it's changing
	if profile ~= self.CurrentProfile then
		self:LoadProfile(profile)
	end
end

function Mappy:Update()
	self:SelectAutoProfile()
	
	-- Update the alpha
	
	local	vResting = IsResting()
	
	if self.wasResting ~= vResting then
		self.wasResting = vResting
		self:AdjustAlpha()
	end

	if self.CurrentProfile.MinimapHoverOpaque or self.CurrentProfile.AutoHideButtons then
		local vMouseOver = self:IsMouseOverMinimapArea()
		if self.IsHovering ~= vMouseOver then
			self.IsHovering = vMouseOver
			self:AdjustAlpha()
			self:UpdateButtonAutoHide()
		end
	end

	-- Update the coords
	if not self.CurrentProfile.HideCoordinates then
		self:UpdateCoords()
	end
end

function Mappy:UpdateCoords()
    local map = C_Map.GetBestMapForUnit("player")
    if map then
        local position = C_Map.GetPlayerMapPosition(map, "player")
        if position then
            local vX, vY = position:GetXY()
            self.CoordString:SetText(string.format("%.1f, %.1f", vX * 100, vY * 100))
        else
            self.CoordString:SetText("")
        end
    else
        self.CoordString:SetText("")
    end
end

-- Swap to the mask for this alpha, rounded to 0-255
function Mappy:SetMinimapMaskAlpha(pAlpha)
    local vAlphaByte = math.max(0, math.min(255, math.floor(pAlpha * 255 + 0.5)))
    if self.MinimapMaskAlphaByte == vAlphaByte then
        return
    end

    self.MinimapMaskAlphaByte = vAlphaByte
    self.MinimapMaskPath = string.format(self.MinimapMaskPathFormat, vAlphaByte)
    Minimap:SetMaskTexture(self.MinimapMaskPath)
end

-- Set the map, zone name and clock alpha, and update the buttons, quest areas, the hide and click-through
function Mappy:ApplyMinimapAlpha(pAlpha)
    self.MinimapFaderAlpha = pAlpha

    -- FarmHud sets the map's alpha in its HUD, so keep these at 100% there
    local vMapAlpha = 1
    if not self:IsMinimapInFarmHud() then
        vMapAlpha = pAlpha
        -- Below 100% the map draws indoor art black, so fade it through its mask
        Minimap:SetAlpha(1)
    end
    self:SetMinimapMaskAlpha(vMapAlpha)

    -- Blizzard's backdrop, with Mappy's border and the housing overlay inside
    MinimapBackdrop:GetParent():SetAlpha(vMapAlpha)
    self.CoordString:SetAlpha(vMapAlpha)
    Minimap.ZoomIn:SetAlpha(vMapAlpha)
    Minimap.ZoomOut:SetAlpha(vMapAlpha)
    MinimapCluster.ZoneTextButton:SetAlpha(pAlpha)
    if TimeManagerClockButton then
        TimeManagerClockButton:SetAlpha(pAlpha)
    end
    self:SetButtonsAlpha()
    self:ApplyBlobAlpha()
    self:UpdateMinimapShown()
    self:UpdateClickThrough()
end

-- Fade the edge pattern of quest, world quest and dig site areas
-- The mask fades the rest of them, but not this
function Mappy:ApplyBlobAlpha()
    -- Keep the default while the minimap is in FarmHud's HUD
    local vAlpha = 1
    if not self:IsMinimapInFarmHud() then
        vAlpha = self.MinimapFaderAlpha
    end

    local vRingAlpha = scaleBlobAlpha(self.BlobRingAlpha, vAlpha)

    -- The selected (supertracked) quest's ring ignores these
    Minimap:SetQuestBlobRingAlpha(vRingAlpha)
    Minimap:SetTaskBlobRingAlpha(self.CurrentProfile.HideTaskRing and 0 or vRingAlpha)
    Minimap:SetArchBlobRingAlpha(self.CurrentProfile.HideArchRing and 0 or vRingAlpha)

    -- Only the scalar works on the selected quest's ring, so hide it at 0% too
    local vQuestRingScalar = 1
    if self.CurrentProfile.HideQuestRing or vAlpha == 0 then
        vQuestRingScalar = 0
    end
    -- Only set it when it changes
    if self.QuestRingScalar ~= vQuestRingScalar then
        self.QuestRingScalar = vQuestRingScalar
        Minimap:SetQuestBlobRingScalar(vQuestRingScalar)
    end
end

-- Hide the map at 0% alpha, its icons ignore alpha
-- Uses the container because others show and hide Minimap itself
function Mappy:UpdateMinimapShown()
    local vContainer = MinimapCluster.MinimapContainer

    -- Same safety net as ConfigureMinimap
    if vContainer:IsProtected() and not vContainer:CanChangeProtectedState() then
        return
    end

    -- FarmHud's stand-in for the map is in the container
    local vHide = self.CurrentProfile.HideMinimapAtZeroAlpha
        and self.MinimapFaderAlpha == 0
        and not self:IsMinimapInFarmHud()

    vContainer:SetShown(not vHide)
end

-- Let clicks through what Mappy faded out at 0% alpha
function Mappy:UpdateClickThrough()
    -- Turn the mouse back on first, so changed settings apply
    for vFrame in pairs(self.ClickThroughFrames) do
        -- Ghost mode keeps the map's spot click-through
        vFrame:EnableMouse(vFrame ~= MinimapCluster or not self.CurrentProfile.GhostMinimap)
    end
    wipe(self.ClickThroughFrames)

    if self.MinimapFaderAlpha ~= 0 then
        return
    end

    -- MinimapCluster catches clicks at the map's spot once the map is hidden
    local vFrames = { MinimapCluster }
    addFrameTree(vFrames, MinimapCluster.ZoneTextButton)
    if TimeManagerClockButton then
        addFrameTree(vFrames, TimeManagerClockButton)
    end
    -- Buttons shown only on mouseover count 0% as 100%, so they don't fade out with the map
    if self.CurrentProfile.FadeButtons and not self.CurrentProfile.AutoHideButtons then
        for _, vButton in ipairs(self.MinimapButtons) do
            addFrameTree(vFrames, vButton)
        end
    end

    for _, vFrame in ipairs(vFrames) do
        -- Skip protected frames, combat would block it
        if vFrame:IsMouseEnabled() and not vFrame:IsProtected() then
            vFrame:EnableMouse(false)
            self.ClickThroughFrames[vFrame] = true
        end
    end
end

function Mappy:FadeAlphaTo(pTargetAlpha)
    -- Already there or on the way
    if self.FadeTarget == pTargetAlpha then
        return
    end

    self.FadeStart = self.MinimapFaderAlpha
    self.FadeTarget = pTargetAlpha

    local vFadeInfo = {}
    vFadeInfo.mode = "IN"
    vFadeInfo.startAlpha = self.MinimapFaderAlpha
    vFadeInfo.endAlpha = pTargetAlpha
    vFadeInfo.timeToFade = self.FadeDuration

    -- UIFrameFade calls Show(), so fade a helper frame instead of the minimap
    UIFrameFade(self.MinimapFader, vFadeInfo)
end

function Mappy:AdjustAlpha(pForceAlpha)
	if pForceAlpha then
        UIFrameFadeRemoveFrame(self.MinimapFader)
        self.FadeTarget = pForceAlpha
        self.MinimapFader:SetAlpha(pForceAlpha)
	else
		local vAlpha

		if self.InCombat and not self.IsMounted then
			vAlpha = self.CurrentProfile.MinimapCombatAlpha or 0.2
		elseif self.IsMoving then
			vAlpha = self.CurrentProfile.MinimapMovingAlpha or 0.2
		else
			vAlpha = self.CurrentProfile.MinimapAlpha or 1
		end

		-- Mouseover alpha
		if self.IsHovering and self.CurrentProfile.MinimapHoverOpaque then
			vAlpha = self.CurrentProfile.MinimapHoverAlpha or 1
		end

		self:FadeAlphaTo(vAlpha)
	end
end

function Mappy:ZoneChanged()
	self:AdjustAlpha()
end

function Mappy:RegenEnabled()
	self.InCombat = false

	-- Do a reconfiguration after a short delay
	self.SchedulerLib:ScheduleUniqueTask(0.25, self.ConfigureMinimap, self)
end

function Mappy:RegenDisabled()
	self.InCombat = true

	-- Adjust the alpha for combat
	self:AdjustAlpha()
end

function Mappy:StartedMoving()
	self.IsMoving = true
    self:AdjustAlpha()
end

function Mappy:StoppedMoving()
	self.IsMoving = false
    self:AdjustAlpha()
end

function Mappy:IsMouseOverMinimapArea()
	if MinimapCluster:IsMouseOver()
	or (MinimapCluster.ZoneTextButton:IsVisible() and MinimapCluster.ZoneTextButton:IsMouseOver())
	or (TimeManagerClockButton:IsVisible() and TimeManagerClockButton:IsMouseOver()) then
		return true
	end

	for _, vButton in ipairs(self.MinimapButtons) do
		if vButton:IsVisible() and vButton:IsMouseOver() then
			return true
		end
	end

	return false
end

function Mappy:MinimapOnEnter()
	self.IsHovering = true
	self:AdjustAlpha()
	self:UpdateButtonAutoHide()

    -- Blizzard shows the zoom buttons right before this
    if self.CurrentProfile.HideZoomButtons then
        Minimap.ZoomIn:Hide()
        Minimap.ZoomOut:Hide()
    end
end

function Mappy:MinimapOnLeave()
	if (self.CurrentProfile.MinimapHoverOpaque or self.CurrentProfile.AutoHideButtons) and self:IsMouseOverMinimapArea() then
		return
	end
	self.IsHovering = false
	self:AdjustAlpha()
	self:UpdateButtonAutoHide()
end

function Mappy:TalentChanged()
    -- Restore Mappy positioning and size
    Mappy:LoadProfile(Mappy.CurrentProfile)
end

function Mappy:EditModeExit()
    Mappy:LoadProfile(Mappy.CurrentProfile)
end

function Mappy:EditModeEnter()
    -- Edit Mode scales MinimapContainer itself; don't compound Mappy's map scale.
    if not InCombatLockdown() and not Mappy:IsMinimapInFarmHud()
    and (not MinimapCluster:IsProtected() or MinimapCluster:CanChangeProtectedState()) then
        Minimap:SetScale(1)
    end

    -- Move the minimap to its Edit Mode position
    if Mappy.CurrentProfile.UseAddonPosition then
        Mappy:ApplyEditModeAnchor(MinimapCluster)
    end

    -- Let Edit Mode move the Group Finder eye, it's restacked on exit
    -- Forever client
    if Mappy.MinimapButtonsByFrame[QueueStatusButton] then
        Mappy:ReleaseGroupFinder()
        Mappy:StackMinimapButtons()
    end
end

function Mappy:EditModeLayoutUpdated()
    -- Do not ConfigureMinimap here: its SetActiveLayout would loop back into this hook.
    if Mappy.AppearancePanel and Mappy.AppearancePanel:IsVisible() then
        Mappy.AppearancePanel:OnShow()
    end
    if not InCombatLockdown() and not EditModeManagerFrame:IsEditModeLocked()
    and not EditModeManagerFrame:IsEditModeActive()
    and (not MinimapCluster:IsProtected() or MinimapCluster:CanChangeProtectedState()) then
        -- Undo Edit Mode's size instantly, even when it owns positioning.
        if Mappy.CurrentProfile.UseAddonPosition then
            Mappy:SetFramePosition(MinimapCluster, Mappy.CurrentProfile)
        end
        Mappy:OverrideEditModeSize()
        Mappy:ConfigureZoomButtons()
    end
    if Mappy.CurrentProfile.UseAddonPosition then
        Mappy:LoadProfile(Mappy.CurrentProfile)
    end
end

function Mappy:UpdateMountedState()
	local	isMounted = IsMounted()
	
	if self.IsMounted == isMounted then
		return
	end
	
	self.IsMounted = isMounted
	self:AdjustAlpha()
end

function Mappy:SetFlashGatherNodes(pFlash)
	if pFlash then
		self.CurrentProfile.FlashGatherNodes = true
		self:StartGatherFlash()
	else
		self.CurrentProfile.FlashGatherNodes = nil
		self:StopGatherFlash()
	end
end

function Mappy:SetSmallGatherNodes(pSmall)
	self.CurrentProfile.NormalGatherNodes = not pSmall
	self:ConfigureMinimapOptions()
end

function Mappy:SetOldGatherNodes(pOld)
    self.CurrentProfile.OldGatherNodes = pOld
    self:ConfigureMinimapOptions()
end

function Mappy:SetHideTracking(pHide)
	if pHide then
		self.CurrentProfile.HideTracking = true
        MinimapCluster.Tracking:Hide()
	else
		self.CurrentProfile.HideTracking = nil
        MinimapCluster.Tracking:Show()
	end
end

function Mappy:SetHideAddonCompartment(pHide)
    if pHide then
        self.CurrentProfile.HideAddonCompartment = true
        AddonCompartmentFrame:Hide()
    else
        self.CurrentProfile.HideAddonCompartment = nil
        AddonCompartmentFrame:Show()
    end
end

function Mappy:SetHideTimeManagerClock(pHide)
	if pHide then
		self.CurrentProfile.HideTimeManagerClock = true
        TimeManagerClockButton:Hide()
	else
		self.CurrentProfile.HideTimeManagerClock = nil
        TimeManagerClockButton:Show()
	end

    -- Restack so the buttons stop or start skipping the clock
    self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
end

function Mappy:SetHideDiel(pHide)
	if pHide then
		self.CurrentProfile.HideDiel = true
        MinimapCluster.DielFrame:Hide()
	else
		self.CurrentProfile.HideDiel = nil
        MinimapCluster.DielFrame:Show()
	end
end

function Mappy:SetHideTimeOfDay(pHide)
	if pHide then
		self.CurrentProfile.HideTimeOfDay = true
        GameTimeFrame:Hide()
	else
		self.CurrentProfile.HideTimeOfDay = nil
        GameTimeFrame:Show()
	end
end

function Mappy:SetShowCoordinates(pShow)
	if not pShow then
		self.CurrentProfile.HideCoordinates = true
		self.CoordString:SetText("")
	else
		self.CurrentProfile.HideCoordinates = nil
	end
end

function Mappy:SetCoordinatesAnchor(pAnchor)
    local vCorner = pAnchor:upper()

    if vCorner == "BOTTOM"
    or vCorner == "BOTTOMLEFT"
    or vCorner == "BOTTOMRIGHT" then
        self.CurrentProfile.CoordAnchor = vCorner
        self:LoadProfile(self.CurrentProfile)
    else
        self:ErrorMessage("Corner must be BOTTOM, BOTTOMLEFT, or BOTTOMRIGHT")
    end
end

function Mappy:SetCoordinatesSize(pSize)
    if self.DisableUpdates then
        return
    end

    self.CurrentProfile.CoordSize = pSize
    self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
end

function Mappy:SetHideZoneName(pHide)
	if pHide then
		self.CurrentProfile.HideZoneName = true
        MinimapCluster.ZoneTextButton:Hide()
	else
		self.CurrentProfile.HideZoneName = nil
        MinimapCluster.ZoneTextButton:Show()
	end
end

function Mappy:SetAddonPosition(pEnable)
    if pEnable then
        self.CurrentProfile.UseAddonPosition = true
    else
        self.CurrentProfile.UseAddonPosition = nil
    end
    self.OptionsPanel:UpdateDependentOptions()

    -- restore correct positions
    self:LoadProfile(self.CurrentProfile)
end

function Mappy:SetLockPosition(pLock)
	if pLock then
		self.CurrentProfile.LockPosition = true
	else
		self.CurrentProfile.LockPosition = nil
	end
end

function Mappy:SetHideBorder(pHide)
	self.CurrentProfile.HideBorder = pHide and true or nil
	self:AdjustBackgroundStyle()
end

function Mappy:SetWindowBorder(pEnabled)
    self.CurrentProfile.WindowBorder = pEnabled and true or nil
    self:AdjustBackgroundStyle()
end

function Mappy:SetHideZoomButtons(pHide)
    self.CurrentProfile.HideZoomButtons = pHide and true or nil
end

function Mappy:SetHideQuestRing(pHide)
	if pHide then
		self.CurrentProfile.HideQuestRing = true
	else
		self.CurrentProfile.HideQuestRing = nil
	end

    self:ApplyBlobAlpha()
end

function Mappy:SetHideTaskRing(pHide)
	if pHide then
		self.CurrentProfile.HideTaskRing = true
	else
		self.CurrentProfile.HideTaskRing = nil
	end

    self:ApplyBlobAlpha()
end

function Mappy:SetHideArchRing(pHide)
	if pHide then
		self.CurrentProfile.HideArchRing = true
	else
		self.CurrentProfile.HideArchRing = nil
	end

    self:ApplyBlobAlpha()
end

function Mappy:SetAutoArrangeButtons(pEnable)
	if pEnable then
		self.CurrentProfile.AutoArrangeButtons = true
	else
		self.CurrentProfile.AutoArrangeButtons = nil
	end

	self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
end

function Mappy:SetStackToScreen(pStackToScreen)
	if pStackToScreen then
		self.CurrentProfile.StackToScreen = true
	else
		self.CurrentProfile.StackToScreen = nil
	end

	self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
end

function Mappy:SetFadeButtons(pValue)
	if self.DisableUpdates then return end

	self.CurrentProfile.FadeButtons = pValue
    self:SetButtonsAlpha()
    self:UpdateClickThrough()
end

function Mappy:SetHideMinimapAtZeroAlpha(pValue)
    if self.DisableUpdates then return end

    self.CurrentProfile.HideMinimapAtZeroAlpha = pValue
    self:UpdateMinimapShown()
end

function Mappy:SetAutoHideButtons(pValue)
	if self.DisableUpdates then return end

	self.CurrentProfile.AutoHideButtons = pValue
	self:UpdateButtonAutoHide()
    self:SetButtonsAlpha()
    self:UpdateClickThrough()
    self.AppearancePanel:UpdateDependentOptions()
end

function Mappy:SetStackGroupFinder(pEnable)
	if pEnable then
		self.CurrentProfile.StackGroupFinder = true
	else
		self.CurrentProfile.StackGroupFinder = nil
	end

	self.SchedulerLib:ScheduleUniqueTask(0, self.ConfigureMinimap, self)
end

function Mappy:SetAlwaysShowGroupFinder(pValue)
	if self.DisableUpdates then return end

	self.CurrentProfile.AlwaysShowGroupFinder = pValue
    self:SetButtonsAlpha()
end

function Mappy:SetAlwaysShowMail(pValue)
    if self.DisableUpdates then return end

    self.CurrentProfile.AlwaysShowMail = pValue
    self:SetButtonsAlpha()
end

-- Show buttons on mouseover, hide after a delay
function Mappy:UpdateButtonAutoHide()
	if self.CurrentProfile.AutoHideButtons and not self.IsHovering then
		self.SchedulerLib:ScheduleUniqueTask(self.ButtonHideDelay, self.HideButtons, self)
	else
		self.SchedulerLib:UnscheduleTask(self.HideButtons, self)
		self:ShowButtons()
	end
end

function Mappy:HideButtons()
	if self.ButtonsHidden then return end
	self.ButtonsHidden = true
	self:FadeButtonsTo(0)
end

function Mappy:ShowButtons()
	if not self.ButtonsHidden then return end
	self.ButtonsHidden = false
	self:FadeButtonsTo(1)
end

-- Briefly show buttons when a new one appears
function Mappy:RevealButtons()
	if not self.CurrentProfile.AutoHideButtons then return end

	self:ShowButtons()
	if not self.IsHovering then
		self.SchedulerLib:RescheduleTask(self.ButtonHideDelay, self.HideButtons, self)
	end
end

-- UIFrameFade calls Show(), so fade a helper frame instead of the buttons
-- Avoids unhiding hidden buttons on accident
function Mappy:FadeButtonsTo(pTargetAlpha)
	local vFadeInfo = {}
	vFadeInfo.mode = "IN"
    vFadeInfo.startAlpha = self.ButtonFaderAlpha
	vFadeInfo.endAlpha = pTargetAlpha
	vFadeInfo.timeToFade = self.ButtonFadeDuration

	UIFrameFade(self.ButtonFader, vFadeInfo)
end

-- Minimap alpha for buttons shown only on mouseover
-- 0% counts as 100% so hovering still reveals them, and fades into or out of 0% smoothly
function Mappy:GetMouseoverButtonsAlpha()
    local vAlpha = self.MinimapFaderAlpha
    local vStart = self.FadeStart
    local vEnd = self.FadeTarget

    -- Not fading
    if not vStart or not vEnd or vStart == vEnd then
        return vAlpha == 0 and 1 or vAlpha
    end

    -- Same progress as the map's fade, with 0% swapped for 100% at both ends
    local vProgress = (vAlpha - vStart) / (vEnd - vStart)
    local vButtonStart = vStart == 0 and 1 or vStart
    local vButtonEnd = vEnd == 0 and 1 or vEnd
    return vButtonStart + (vButtonEnd - vButtonStart) * vProgress
end

function Mappy:SetButtonsAlpha()
    -- Buttons follow the minimap alpha unless they ignore the sliders
    local vMinimapAlpha = 1
    if self.CurrentProfile.FadeButtons then
        if self.CurrentProfile.AutoHideButtons then
            vMinimapAlpha = self:GetMouseoverButtonsAlpha()
        else
            vMinimapAlpha = self.MinimapFaderAlpha
        end
    end

    for _, vButton in ipairs(self.MinimapButtons) do
        -- Keep the Group Finder eye visible if enabled (Forever client)
        if vButton == QueueStatusButton and self.CurrentProfile.AlwaysShowGroupFinder then
            vButton:SetAlpha(vMinimapAlpha)
        -- Keep the mail icon visible if enabled
        elseif vButton == MinimapCluster.IndicatorFrame.MailFrame and self.CurrentProfile.AlwaysShowMail then
            vButton:SetAlpha(vMinimapAlpha)
        else
            vButton:SetAlpha(self.ButtonFaderAlpha * vMinimapAlpha)
        end
    end
end

-- Turn off LibDBIcon's mouseover hide on Mappy's buttons
function Mappy:DisableLibDBIconMouseover(pDBIcon, pName)
    local vButton = pDBIcon:GetMinimapButton(pName)
    if vButton and self.MinimapButtonsByFrame[vButton] then
        pDBIcon:ShowOnEnter(pName, false)
    end
end

function Mappy.Button_OnHide(self, ...)
	-- Only act when stacking is active (HookScript is permanent, so use flag)
	if not self.Mappy_StackingActive then
		return
	end

	Mappy.SchedulerLib:ScheduleUniqueTask(0, Mappy.ConfigureMinimap, Mappy)
end

function Mappy.Button_OnShow(self, ...)
	-- Only act when stacking is active (HookScript is permanent, so use flag)
	if not self.Mappy_StackingActive then
		return
	end

	Mappy:RevealButtons()
	Mappy.SchedulerLib:ScheduleUniqueTask(0, Mappy.ConfigureMinimap, Mappy)
end

----------------------------------------
Mappy._MinimapButton = {}
----------------------------------------

function Mappy._MinimapButton:Mappy_SetStackingEnabled(pEnable)
	if pEnable then
		if not self.Mappy_SetPoint then
			self:Mappy_SaveAnchors()
			
			self.Mappy_SetPoint = self.SetPoint
			self.Mappy_ClearAllPoints = self.ClearAllPoints
			
			self.SetPoint = self.Mappy_SaveSetPoint
			self.ClearAllPoints = self.Mappy_SaveClearAllPoints

			-- Use HookScript instead of SetScript to avoid tainting
			-- Blizzard button script chains (hook is permanent, controlled by flag)
			if not self.Mappy_HooksInstalled then
				self:HookScript("OnHide", Mappy.Button_OnHide)
				self:HookScript("OnShow", Mappy.Button_OnShow)
				self.Mappy_HooksInstalled = true
			end
		end
		self.Mappy_StackingActive = true
	else
		if self.Mappy_SetPoint and not self.Mappy_AlwaysStack then
			self.SetPoint = self.Mappy_SetPoint
			self.ClearAllPoints = self.Mappy_ClearAllPoints
			
			self.Mappy_SetPoint = nil
			self.Mappy_ClearAllPoints = nil
			-- HookScript hooks are permanent, so just disable via flag
			self.Mappy_StackingActive = false
			
			self:Mappy_RestoreAnchors()
		end
	end
end

function Mappy._MinimapButton:Mappy_SaveAnchors()
	if self.Mappy_SavedAnchors then
		return
	end
	
	self.Mappy_SavedAnchors = {}
	
	for vIndex = 1, self:GetNumPoints() do
		local vPoint, vRelativeTo, vRelativePoint, vOffsetX, vOffsetY = self:GetPoint(vIndex)
		
		self.Mappy_SavedAnchors[vPoint] = {RelativeTo = vRelativeTo, RelativePoint = vRelativePoint, OffsetX = vOffsetX, OffsetY = vOffsetY}
	end
end

function Mappy._MinimapButton:Mappy_RestoreAnchors()
	if not self.Mappy_SavedAnchors then
		return
	end
	
	self:ClearAllPoints()

	for vPoint, vAnchorInfo in pairs(self.Mappy_SavedAnchors) do
		self:SetPoint(vPoint, vAnchorInfo.RelativeTo, vAnchorInfo.RelativePoint, vAnchorInfo.OffsetX, vAnchorInfo.OffsetY)
	end
	
	self.Mappy_SavedAnchors = nil
end

function Mappy._MinimapButton:Mappy_SaveSetPoint(pPoint, pRelativeTo, pRelativePoint, pOffsetX, pOffsetY)
	if not self.Mappy_SavedAnchors then
		return
	end
	
	self.Mappy_SavedAnchors[pPoint] = {RelativeTo = pRelativeTo, RelativePoint = pRelativePoint, OffsetX = pOffsetX, OffsetY = pOffsetY}
end

function Mappy._MinimapButton:Mappy_SaveClearAllPoints()
	if not self.Mappy_SavedAnchors then
		return
	end
	
	for vKey, _ in pairs(self.Mappy_SavedAnchors) do
		self.Mappy_SavedAnchors[vKey] = nil
	end
end

function Mappy:MinimapMouseWheel(pWheelDirection)
	local	vZoom = Minimap:GetZoom()
	
	if pWheelDirection > 0 then
		if vZoom < (Minimap:GetZoomLevels() - 1) then
			Minimap:SetZoom(vZoom + 1)
		end
		
		Minimap.ZoomOut:Enable()
		
		if Minimap:GetZoom() == (Minimap:GetZoomLevels() - 1) then
			Minimap.ZoomIn:Disable()
		end
	else
		if vZoom > 0 then
			Minimap:SetZoom(vZoom - 1)
		end

		Minimap.ZoomIn:Enable()

		if Minimap:GetZoom() == 0 then
			Minimap.ZoomOut:Disable()
		end
	end
end

function Mappy:StartMovingMinimap()
	if self.CurrentProfile.LockPosition
    or not self.CurrentProfile.UseAddonPosition then
		return
	end

	-- Enable moving
    MinimapCluster:SetMovable(true)
    MinimapCluster:SetUserPlaced(true)

	-- Start moving
	MinimapCluster:StartMoving()
end

function Mappy:StopMovingMinimap()
	if self.CurrentProfile.LockPosition
    or not self.CurrentProfile.UseAddonPosition then
		return
	end

	-- Stop moving
	MinimapCluster:StopMovingOrSizing()

	MinimapCluster:SetUserPlaced(true) -- Must leave this true or UIParent will screw up laying out windows

	-- Disable moving
    MinimapCluster:SetMovable(false)

	-- Save the new position
	self:PositionChanged()
end

function Mappy:StartGatherFlash()
	if not self.enableBlips then
		return
	end

	self.EnableFlashingNodes = true

	if not self.ObjectIconsNormalCache then
		self.ObjectIconsNormalCache = MinimapCluster:CreateTexture(nil, "BACKGROUND")
		self.ObjectIconsNormalCache:SetPoint("TOPLEFT", MinimapCluster, "TOPLEFT", 0, 0)
		self.ObjectIconsNormalCache:SetWidth(1)
		self.ObjectIconsNormalCache:SetHeight(1)
		self.ObjectIconsNormalCache:SetAlpha(0.01)

		self.ObjectIconsHighlightCache = MinimapCluster:CreateTexture(nil, "BACKGROUND")
		self.ObjectIconsHighlightCache:SetPoint("TOPLEFT", MinimapCluster, "TOPLEFT", 0, 0)
		self.ObjectIconsHighlightCache:SetWidth(1)
		self.ObjectIconsHighlightCache:SetHeight(1)
		self.ObjectIconsHighlightCache:SetAlpha(0.01)
	end
	
	if self.ObjectIconsNormalCache then
		self.ObjectIconsNormalCache:SetTexture(self.ObjectIconsNormalPath)
		self.ObjectIconsHighlightCache:SetTexture(self.ObjectIconsHighlightPath)
	end

	self.SchedulerLib:ScheduleUniqueRepeatingTask(0.5, self.UpdateGatherFlash, self)
end

function Mappy:StopGatherFlash()
	self.EnableFlashingNodes = false

	if self.ObjectIconsNormalCache then
		self.ObjectIconsNormalCache:SetTexture("")
		self.ObjectIconsHighlightCache:SetTexture("")
	end
end

function Mappy:UpdateGatherFlash()
	if not Mappy.enableBlips then
		return
	end

	if not self.EnableFlashingNodes then
		self.SchedulerLib:UnscheduleTask(self.UpdateGatherFlash, self)
		Minimap:SetBlipTexture(self.ObjectIconsNormalPath)
        self.GatherFlashState = false
		return
	end

	self.GatherFlashState = not self.GatherFlashState

	if self.GatherFlashState then
		-- Re-set the texture caches because the Mac client doesn't seem to work right the first try
		-- self.ObjectIconsHighlightCache:SetTexture(self.ObjectIconsHighlightPath)

		-- Set the minimap texture
		Minimap:SetBlipTexture(self.ObjectIconsHighlightPath)
	else
		-- Re-set the texture caches because the Mac client doesn't seem to work right the first try
		-- self.ObjectIconsNormalCache:SetTexture(self.ObjectIconsNormalPath)

		-- Set the minimap texture
		Minimap:SetBlipTexture(self.ObjectIconsNormalPath)
	end
end

function Mappy:GetFramePosition(pFrame)
	local vUIScale = UIParent:GetEffectiveScale()
	
	local vUILeft = UIParent:GetLeft() * vUIScale
	local vUIRight = UIParent:GetRight() * vUIScale
	local vUICenter = 0.5 * (vUILeft + vUIRight)
	
	local vUITop = UIParent:GetTop() * vUIScale
	local vUIBottom = UIParent:GetBottom() * vUIScale
	local vUIMiddle = 0.5 * (vUITop + vUIBottom)
	
	--
	
	local vFrameScale = pFrame:GetEffectiveScale()
	
	local vFrameLeft = pFrame:GetLeft() * vFrameScale
	local vFrameRight = pFrame:GetRight() * vFrameScale
	local vFrameCenter = 0.5 * (vFrameLeft + vFrameRight)
	
	local vFrameTop = pFrame:GetTop() * vFrameScale
	local vFrameBottom = pFrame:GetBottom() * vFrameScale
	local vFrameMiddle = 0.5 * (vFrameTop + vFrameBottom)
	
	--
	
	local vTopDistance = math.abs(vFrameTop - vUITop)
	local vMiddleDistance = math.abs(vFrameMiddle - vUIMiddle)
	local vBottomDistance = math.abs(vFrameBottom - vUIBottom)
	
	local vLeftDistance = math.abs(vFrameLeft - vUILeft)
	local vCenterDistance = math.abs(vFrameCenter - vUICenter)
	local vRightDistance = math.abs(vFrameRight - vUIRight)
	
	--
	
	local vVertAnchor, vOffsetY
	
	if vTopDistance < vMiddleDistance and vTopDistance < vBottomDistance then
		vVertAnchor = "TOP"
		vOffsetY = (vFrameTop - vUITop) / vUIScale
	
	elseif vMiddleDistance < vBottomDistance then
		vVertAnchor = ""
		vOffsetY = (vFrameMiddle - vUIMiddle) / vUIScale
	
	else
		vVertAnchor = "BOTTOM"
		vOffsetY = (vFrameBottom - vUIBottom) / vUIScale
	end
	
	--
	
	local vHorizAnchor, vOffsetX
	
	if vLeftDistance < vCenterDistance and vLeftDistance < vRightDistance then
		vHorizAnchor = "LEFT"
		vOffsetX = (vFrameLeft - vUILeft) / vUIScale
	
	elseif vCenterDistance < vRightDistance then
		vHorizAnchor = ""
		vOffsetX = (vFrameCenter - vUICenter) / vUIScale
	
	else
		vHorizAnchor = "RIGHT"
		vOffsetX = (vFrameRight - vUIRight) / vUIScale
	end
	
	--
	
	local vAnchor = vVertAnchor..vHorizAnchor
	
	if vAnchor == "" then
		vAnchor = "CENTER"
	end
	
	return 	{Point = vAnchor, RelativePoint = vAnchor, OffsetX = vOffsetX, OffsetY = vOffsetY}
end

function Mappy:SetFramePosition(pFrame, pPosition)
	if not pPosition or not pFrame or (pFrame:IsProtected() and not pFrame:CanChangeProtectedState()) then
		return
	end
	
	if pFrame.Mappy_ClearAllPoints then
		pFrame:Mappy_ClearAllPoints()
		pFrame:Mappy_SetPoint(
				pPosition.Point or "TOPRIGHT",
				UIParent,
				pPosition.RelativePoint or "TOPRIGHT",
				pPosition.OffsetX or -32,
				pPosition.OffsetY or -32)
	else
		pFrame:ClearAllPoints()
		pFrame:SetPoint(
				pPosition.Point or "TOPRIGHT",
				UIParent,
				pPosition.RelativePoint or "TOPRIGHT",
				pPosition.OffsetX or -32,
				pPosition.OffsetY or -32)
	end
end

-- Move a frame to its saved Edit Mode position
-- Same math as Blizzard's ApplySystemAnchor, without calling into Edit Mode
function Mappy:ApplyEditModeAnchor(pFrame)
    local vSystemInfo = pFrame.systemInfo
    if not vSystemInfo then
        return
    end

    local vClearAllPoints = pFrame.Mappy_ClearAllPoints or pFrame.ClearAllPoints
    local vSetPoint = pFrame.Mappy_SetPoint or pFrame.SetPoint
    local vScale = pFrame:GetScale()

    vClearAllPoints(pFrame)
    for _, vAnchor in ipairs({vSystemInfo.anchorInfo, vSystemInfo.anchorInfo2}) do
        vSetPoint(pFrame, vAnchor.point, vAnchor.relativeTo, vAnchor.relativePoint,
            vAnchor.offsetX / vScale, vAnchor.offsetY / vScale)
    end
end

function Mappy:PositionChanged()
	local vPosition = self:GetFramePosition(MinimapCluster)
	
	self.CurrentProfile.Point = vPosition.Point
	self.CurrentProfile.RelativePoint = vPosition.RelativePoint
	self.CurrentProfile.OffsetX = vPosition.OffsetX
	self.CurrentProfile.OffsetY = vPosition.OffsetY
	
	self:SetFramePosition(MinimapCluster, self.CurrentProfile)
end

function Mappy.SetFrameLevel(pFrame, pLevel)
	local vOldLevel = pFrame:GetFrameLevel()
	local vLevelOffset = pLevel - vOldLevel

	-- Skip when level hasn't changed (avoids recursive traversal of children)
	if vLevelOffset == 0 then
		return
	end

	pFrame:SetFrameLevel(pLevel)
	
	local	vChildren = {pFrame:GetChildren()}
	
	for _, vChildFrame in pairs(vChildren) do
		local vNewChildLevel = vChildFrame:GetFrameLevel() + vLevelOffset
		if vNewChildLevel < 1 then vNewChildLevel = 1 end
		Mappy.SetFrameLevel(vChildFrame, vNewChildLevel)
	end
end

----------------------------------------
-- GatherMate support
----------------------------------------

-- For some reason 10.1 made this code obsolete
-- It used to reparent the MiniPin from Minimap to MinimapCluster
-- But now reparenting places them behind the minimap strata (???)
-- It works marvelously without reparenting though
-- I'm leaving this section just in case lol

----------------------------------------
-- MBB support
----------------------------------------

if MBBFrame then
    Mappy.MBBenabled = true
end

----------------------------------------
-- FarmHud support
----------------------------------------

if FarmHud then
    Mappy.FarmHudEnabled = true
end

-- Check the parent, FarmHud also hides with the UI but keeps the minimap then
function Mappy:IsMinimapInFarmHud()
    return Mappy.FarmHudEnabled and Minimap:GetParent() == FarmHud
end

----------------------------------------
-- Immersion support
----------------------------------------

if ImmersionFrame then
    Mappy.ImmersionEnabled = true
end

----------------------------------------
-- Minimap addon support
----------------------------------------

function GetMinimapShape()
	return "SQUARE"
end

----------------------------------------
Mappy._OptionsPanel = {}
----------------------------------------

function Mappy._OptionsPanel:New(pParent)
    local frame = CreateFrame("Frame", nil, pParent)

    frame.OnCommit = frame.okay
	frame.OnDefault = frame.default
	frame.OnRefresh = frame.refresh

    return frame
end

function Mappy._OptionsPanel:Construct(pParent)
	self:Hide()

	self.name = "Mappy Continued"
    local category, layout = Settings.RegisterCanvasLayoutCategory(self, self.name, self.name)
    Settings.RegisterAddOnCategory(category)
    Mappy.SettingsCategory = category

    --------------------------------
    -- title header
    --------------------------------
	self.Title = self:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	self.Title:SetPoint("TOPLEFT", self, "TOPLEFT", 20, -20)
	self.Title:SetText("Mappy Continued")

    self.Desc = self:CreateFontString(nil, "ARTWORK", "GameFontWhiteSmall")
    self.Desc:SetPoint("TOPLEFT", self.Title, 1, -30)
    self.Desc:SetText("Main settings. Please report bugs on GitHub <3")

    --------------------------------
    -- main settings header
    --------------------------------
    self.SettingsLine = self:CreateLine()
    self.SettingsLine:SetStartPoint("TOPLEFT", self, 10, -100)
    self.SettingsLine:SetEndPoint("TOPRIGHT", self, -20, -100)
    self.SettingsLine:SetColorTexture(1,1,1,0.25)
    self.SettingsLine:SetThickness(2)

    self.SettingsHeader = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.SettingsHeader:SetPoint("TOPLEFT", self.SettingsLine, 5, 13)
    self.SettingsHeader:SetText("Settings")

	-- Ghost

	self.GhostCheckbutton = CreateFrame("CheckButton", "MappyGhostCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.GhostCheckbutton:SetPoint("TOPLEFT", self.SettingsLine, "BOTTOMLEFT", 10, -15)
	self.GhostCheckbutton:SetScript("OnClick", function (self) Mappy:SetGhost(self:GetChecked()) end)
	MappyGhostCheckbuttonText:SetText("Pass clicks through")

    -- Use Addon positioning

    self.AddonPositionCheckbutton = CreateFrame("CheckButton", "MappyAddonPositionCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.AddonPositionCheckbutton:SetPoint("TOPLEFT", self.GhostCheckbutton, "TOPLEFT", 0, -25)
    self.AddonPositionCheckbutton:SetScript("OnClick", function (self) Mappy:SetAddonPosition(self:GetChecked()) end)
    MappyAddonPositionCheckbuttonText:SetText("Use Addon positioning instead of Edit Mode")

    -- Lock position

	self.LockPositionCheckbutton = CreateFrame("CheckButton", "MappyLockPositionCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.LockPositionCheckbutton:SetPoint("TOPLEFT", self.AddonPositionCheckbutton, "TOPLEFT", 0, -25)
	self.LockPositionCheckbutton:SetScript("OnClick", function (self) Mappy:SetLockPosition(self:GetChecked()) end)
	MappyLockPositionCheckbuttonText:SetText("Lock position")

    -- Gather section header
    -- 12.0.7: Blizzard removed Minimap:SetBlipTexture() from API
    -- TODO: Find a workaround. Custom blips overlapping these? Some addons seem to detect exact node names and coords just fine...

    self.GatherHeader = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.GatherHeader:SetPoint("TOPRIGHT", self.SettingsLine, "TOPRIGHT", -5, 13)
    self.GatherHeader:SetText("Blizz broke it in 12.0.7 and hotfixed a workaround in Forever...")

	-- Flash gathering nodes

	self.FlashGatherNodesCheckbutton = CreateFrame("CheckButton", "MappyFlashGatherNodesCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.FlashGatherNodesCheckbutton:SetPoint("TOPLEFT", self.GhostCheckbutton, "TOPLEFT", 340, 0)
	self.FlashGatherNodesCheckbutton:SetScript("OnClick", function (self) Mappy:SetFlashGatherNodes(self:GetChecked()) end)
	MappyFlashGatherNodesCheckbuttonText:SetText("Flash gathering nodes")

	-- Small gathering nodes

	self.SmallGatherNodesCheckbutton = CreateFrame("CheckButton", "MappySmallGatherNodesCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.SmallGatherNodesCheckbutton:SetPoint("TOPLEFT", self.FlashGatherNodesCheckbutton, "TOPLEFT", 0, -25)
	self.SmallGatherNodesCheckbutton:SetScript("OnClick", function (self) Mappy:SetSmallGatherNodes(self:GetChecked()) end)
	MappySmallGatherNodesCheckbuttonText:SetText("Small gathering nodes")

    -- Old gathering nodes

    self.OldGatherNodesCheckbutton = CreateFrame("CheckButton", "MappyOldGatherNodesCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.OldGatherNodesCheckbutton:SetPoint("TOPLEFT", self.SmallGatherNodesCheckbutton, "TOPLEFT", 0, -25)
    self.OldGatherNodesCheckbutton:SetScript("OnClick", function (self) Mappy:SetOldGatherNodes(self:GetChecked()) end)
    MappyOldGatherNodesCheckbuttonText:SetText("Classic-style gathering nodes")

    --------------------------------
    -- coords settings header
    --------------------------------
    self.CoordLine = self:CreateLine()
    self.CoordLine:SetStartPoint("TOPLEFT", self, 10, -250)
    self.CoordLine:SetEndPoint("TOPRIGHT", self, -20, -250)
    self.CoordLine:SetColorTexture(1,1,1,0.25)
    self.CoordLine:SetThickness(2)

    self.CoordHeader = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.CoordHeader:SetPoint("TOPLEFT", self.CoordLine, 5, 13)
    self.CoordHeader:SetText("Coordinates")

	-- Hide coordinates

    self.HideCoordinatesCheckbutton = CreateFrame("CheckButton", "MappyHideCoordinatesCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.HideCoordinatesCheckbutton:SetPoint("TOPLEFT", self.CoordLine, "BOTTOMLEFT", 10, -15)
    self.HideCoordinatesCheckbutton:SetScript("OnClick", function (self) Mappy:SetShowCoordinates(self:GetChecked()) end)
    MappyHideCoordinatesCheckbuttonText:SetText("Show coordinates")

    -- Coordinates corner

    self.CoordBottomLeftCheckbutton = CreateFrame("CheckButton", "MappyCoordBottomLeftCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.CoordBottomLeftCheckbutton:SetPoint("TOPLEFT", self.HideCoordinatesCheckbutton, "TOPLEFT", 30, -25)
    self.CoordBottomLeftCheckbutton:SetScript("OnClick", function (button) Mappy:SetCoordinatesAnchor("BOTTOMLEFT") self:OnShow() end)
    MappyCoordBottomLeftCheckbuttonText:SetText("Bottom-left")

    self.CoordBottomCenterCheckbutton = CreateFrame("CheckButton", "MappyCoordBottomCenterCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.CoordBottomCenterCheckbutton:SetPoint("TOPLEFT", self.CoordBottomLeftCheckbutton, "TOPLEFT", 120, 0)
    self.CoordBottomCenterCheckbutton:SetScript("OnClick", function (button) Mappy:SetCoordinatesAnchor("BOTTOM") self:OnShow() end)
    MappyCoordBottomCenterCheckbuttonText:SetText("Bottom-center")

    self.CoordBottomRightCheckbutton = CreateFrame("CheckButton", "MappyCoordBottomRightCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.CoordBottomRightCheckbutton:SetPoint("TOPLEFT", self.CoordBottomCenterCheckbutton, "TOPLEFT", 120, 0)
    self.CoordBottomRightCheckbutton:SetScript("OnClick", function (button) Mappy:SetCoordinatesAnchor("BOTTOMRIGHT") self:OnShow() end)
    MappyCoordBottomRightCheckbuttonText:SetText("Bottom-right")

    -- Size slider

    self.CoordSizeSlider = CreateFrame("Slider", "MappyCoordSizeSlider", self, "OptionsSliderTemplate")
    self.CoordSizeSlider:SetWidth(200)
    self.CoordSizeSlider:SetPoint("TOPLEFT", self.HideCoordinatesCheckbutton, "BOTTOMLEFT", 10, -50)
    -- stepping
    self.CoordSizeSlider:SetMinMaxValues(0.5, 2)
    self.CoordSizeSlider:SetValueStep(0.05)
    self.CoordSizeSlider:SetObeyStepOnDrag(true)
    self.CoordSizeSlider:SetStepsPerPage(0.05)
    MappyCoordSizeSliderLow:SetText("0.5")
    MappyCoordSizeSliderHigh:SetText("2")
    -- initial value
    MappyCoordSizeSliderText:SetText("Text size - " .. (Mappy.CurrentProfile.CoordSize or 1))
    -- action
    self.CoordSizeSlider:SetScript("OnValueChanged", function (self, value)
        local vSize = tonumber(string.format("%.2f", value))
        Mappy:SetCoordinatesSize(vSize)
        MappyCoordSizeSliderText:SetText("Text size - " .. vSize)
    end)

    -- Zoom buttons corner
    local vZoomParent = self.ScrollChild or self
    self.ZoomButtonsHeader = vZoomParent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.ZoomButtonsHeader:SetPoint("TOPLEFT", self.CoordSizeSlider, "BOTTOMLEFT", -10, -35)
    self.ZoomButtonsHeader:SetText("Zoom buttons position")

    self.ZoomTLCheckbutton = CreateFrame("CheckButton", "MappyZoomTLCheckbutton", vZoomParent, "InterfaceOptionsCheckButtonTemplate")
    self.ZoomTLCheckbutton:SetPoint("TOPLEFT", self.ZoomButtonsHeader, "BOTTOMLEFT", 0, -8)
    self.ZoomTLCheckbutton:SetScript("OnClick", function () Mappy:SetZoomButtonsCorner("TOPLEFT") self:OnShow() end)
    MappyZoomTLCheckbuttonText:SetText("Top-left")

    self.ZoomTRCheckbutton = CreateFrame("CheckButton", "MappyZoomTRCheckbutton", vZoomParent, "InterfaceOptionsCheckButtonTemplate")
    self.ZoomTRCheckbutton:SetPoint("TOPLEFT", self.ZoomTLCheckbutton, "TOPLEFT", 120, 0)
    self.ZoomTRCheckbutton:SetScript("OnClick", function () Mappy:SetZoomButtonsCorner("TOPRIGHT") self:OnShow() end)
    MappyZoomTRCheckbuttonText:SetText("Top-right")

    self.ZoomBLCheckbutton = CreateFrame("CheckButton", "MappyZoomBLCheckbutton", vZoomParent, "InterfaceOptionsCheckButtonTemplate")
    self.ZoomBLCheckbutton:SetPoint("TOPLEFT", self.ZoomTRCheckbutton, "TOPLEFT", 120, 0)
    self.ZoomBLCheckbutton:SetScript("OnClick", function () Mappy:SetZoomButtonsCorner("BOTTOMLEFT") self:OnShow() end)
    MappyZoomBLCheckbuttonText:SetText("Bottom-left")

    self.ZoomBRCheckbutton = CreateFrame("CheckButton", "MappyZoomBRCheckbutton", vZoomParent, "InterfaceOptionsCheckButtonTemplate")
    self.ZoomBRCheckbutton:SetPoint("TOPLEFT", self.ZoomBLCheckbutton, "TOPLEFT", 120, 0)
    self.ZoomBRCheckbutton:SetScript("OnClick", function () Mappy:SetZoomButtonsCorner("BOTTOMRIGHT") self:OnShow() end)
    MappyZoomBRCheckbuttonText:SetText("Bottom-right")


	self:SetScript("OnShow", self.OnShow)
	self:SetScript("OnHide", self.OnHide)
end

function Mappy._OptionsPanel:OnShow()
	Mappy.DisableUpdates = true

	self.FlashGatherNodesCheckbutton:SetChecked(Mappy.CurrentProfile.FlashGatherNodes)
	self.SmallGatherNodesCheckbutton:SetChecked(not Mappy.CurrentProfile.NormalGatherNodes)
    self.OldGatherNodesCheckbutton:SetChecked(Mappy.CurrentProfile.OldGatherNodes)
    self.AddonPositionCheckbutton:SetChecked(Mappy.CurrentProfile.UseAddonPosition)
    self.LockPositionCheckbutton:SetChecked(Mappy.CurrentProfile.LockPosition)
	self.GhostCheckbutton:SetChecked(Mappy.CurrentProfile.GhostMinimap)

    self.HideCoordinatesCheckbutton:SetChecked(not Mappy.CurrentProfile.HideCoordinates)
    self.CoordBottomLeftCheckbutton:SetChecked(not Mappy.CurrentProfile.CoordAnchor or Mappy.CurrentProfile.CoordAnchor == "BOTTOMLEFT")
    self.CoordBottomCenterCheckbutton:SetChecked(Mappy.CurrentProfile.CoordAnchor == "BOTTOM")
    self.CoordBottomRightCheckbutton:SetChecked(Mappy.CurrentProfile.CoordAnchor == "BOTTOMRIGHT")
    self.CoordSizeSlider:SetValue(Mappy.CurrentProfile.CoordSize or 1)
    self.ZoomTLCheckbutton:SetChecked(not Mappy.CurrentProfile.ZoomButtonsCorner or Mappy.CurrentProfile.ZoomButtonsCorner == "TOPLEFT")
    self.ZoomTRCheckbutton:SetChecked(Mappy.CurrentProfile.ZoomButtonsCorner == "TOPRIGHT")
    self.ZoomBLCheckbutton:SetChecked(Mappy.CurrentProfile.ZoomButtonsCorner == "BOTTOMLEFT")
    self.ZoomBRCheckbutton:SetChecked(Mappy.CurrentProfile.ZoomButtonsCorner == "BOTTOMRIGHT")

    self:UpdateDependentOptions()

	Mappy.DisableUpdates = false
end

-- Grey out options that depend on other options or the client
function Mappy._OptionsPanel:UpdateDependentOptions()
    -- 12.0.7: Blizzard removed Minimap:SetBlipTexture() from API
    setCheckbuttonEnabled(self.FlashGatherNodesCheckbutton, Mappy.enableBlips)
    setCheckbuttonEnabled(self.SmallGatherNodesCheckbutton, Mappy.enableBlips)
    setCheckbuttonEnabled(self.OldGatherNodesCheckbutton, Mappy.enableBlips)

    -- Lock position only applies to addon positioning
    setCheckbuttonEnabled(self.LockPositionCheckbutton, Mappy.CurrentProfile.UseAddonPosition)
end

function Mappy._OptionsPanel:OnHide()
end

----------------------------------------
Mappy._AppearancePanel = {}
----------------------------------------

function Mappy._AppearancePanel:New(pParent)
    local frame = CreateFrame("Frame", nil, pParent)

    frame.OnCommit = frame.okay
    frame.OnDefault = frame.default
    frame.OnRefresh = frame.refresh

    return frame
end

function Mappy._AppearancePanel:Construct(pParent)
	self:Hide()

	self.name = "Appearance"
	self.parent = "Mappy Continued"

    local category = Mappy.SettingsCategory
    local subcategory, layout = Settings.RegisterCanvasLayoutSubcategory(category, self, self.name, self.name)
    subcategory.ID = self.name

    --------------------------------
    -- title header
    --------------------------------
    self.Title = self:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    self.Title:SetPoint("TOPLEFT", self, "TOPLEFT", 20, -20)
    self.Title:SetText("Appearance")

    self.Desc = self:CreateFontString(nil, "ARTWORK", "GameFontWhiteSmall")
    self.Desc:SetPoint("TOPLEFT", self.Title, 1, -30)
    self.Desc:SetText("Size and transparency settings.")

    --------------------------------
    -- size alpha header
    --------------------------------
    self.SizeLine = self:CreateLine()
    self.SizeLine:SetStartPoint("TOPLEFT", self, 10, -100)
    self.SizeLine:SetEndPoint("TOPRIGHT", self, -20, -100)
    self.SizeLine:SetColorTexture(1,1,1,0.25)
    self.SizeLine:SetThickness(2)

    self.SizeTitle = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.SizeTitle:SetPoint("TOPLEFT", self.SizeLine, 5, 13)
    self.SizeTitle:SetText("Size and alpha")

	-- Size slider

	self.SizeSlider = CreateFrame("Slider", "MappySizeSlider", self, "OptionsSliderTemplate")
	self.SizeSlider:SetWidth(380)
	self.SizeSlider:SetPoint("TOPLEFT", self.SizeLine, "BOTTOMLEFT", 20, -30)
	MappySizeSliderLow:SetText("Small")
	MappySizeSliderHigh:SetText("Large")
    --stepping
    self.SizeSlider:SetMinMaxValues(80, 1000)
    self.SizeSlider:SetValueStep(1)
    self.SizeSlider:SetObeyStepOnDrag(true)
    self.SizeSlider:SetStepsPerPage(1)
    -- initial value
    Mappy:UpdateSizeSliderText()
    -- action
    self.SizeSlider:SetScript("OnValueChanged", function (self, value)
        local vSize = tonumber(string.format("%.2f", value))
        Mappy:SetMinimapSize(vSize)
        Mappy:UpdateSizeSliderText()
    end)

    -- Edit Mode scale (presets use the profile's local scale instead)
    self.ScaleSlider = CreateFrame("Slider", "MappyScaleSlider", self.ScrollChild or self, "OptionsSliderTemplate")
    self.ScaleSlider:SetWidth(380)
    self.ScaleSlider:SetPoint("TOPLEFT", self.SizeSlider, "BOTTOMLEFT", 0, -30)
    self.ScaleSlider:SetMinMaxValues(50, 200)
    self.ScaleSlider:SetValueStep(10)
    self.ScaleSlider:SetObeyStepOnDrag(true)
    self.ScaleSlider:SetStepsPerPage(10)
    MappyScaleSliderLow:SetText("50%")
    MappyScaleSliderHigh:SetText("200%")
    MappyScaleSliderText:SetText("Scale - 100%")
    self.ScaleSlider:SetScript("OnValueChanged", function (slider, value, userInput)
        -- Programmatic refreshes must never save an Edit Mode layout.
        if not userInput or Mappy.DisableUpdates then
            return
        end
        Mappy:SetEditModeMinimapScale(value / 100)
        local vPercent = Mappy:GetEditModeMinimapScale() * 100
        -- A blocked write must not leave the thumb at an unapplied value.
        slider:SetValue(vPercent)
        MappyScaleSliderText:SetText(string.format("Scale - %.0f%%", vPercent))
        Mappy:UpdateSizeSliderText()
    end)

	-- Alpha slider

	self.AlphaSlider = CreateFrame("Slider", "MappyAlphaSlider", self, "OptionsSliderTemplate")
	self.AlphaSlider:SetWidth(180)
	self.AlphaSlider:SetPoint("TOPLEFT", self.ScaleSlider, "BOTTOMLEFT", 0, -35)
	MappyAlphaSliderLow:SetText("0%")
	MappyAlphaSliderHigh:SetText("100%")
	-- stepping
	self.AlphaSlider:SetMinMaxValues(0, 1)
	self.AlphaSlider:SetValueStep(0.01)
	self.AlphaSlider:SetObeyStepOnDrag(true)
	self.AlphaSlider:SetStepsPerPage(1)
	-- initial value
	MappyAlphaSliderText:SetText(string.format("Alpha - %.0f%%", (Mappy.CurrentProfile.MinimapAlpha or 1) * 100))
	-- action
	self.AlphaSlider:SetScript("OnValueChanged", function (self, value)
        local vSize = tonumber(string.format("%.2f", value))
        Mappy:SetMinimapAlpha(vSize)
        MappyAlphaSliderText:SetText(string.format("Alpha - %.0f%%", vSize * 100))
    end)

	-- Combat alpha slider

	self.CombatAlphaSlider = CreateFrame("Slider", "MappyCombatAlphaSlider", self, "OptionsSliderTemplate")
	self.CombatAlphaSlider:SetWidth(180)
	self.CombatAlphaSlider:SetPoint("TOPLEFT", self.AlphaSlider, "TOPRIGHT", 20, 0)
	MappyCombatAlphaSliderLow:SetText("0%")
	MappyCombatAlphaSliderHigh:SetText("100%")
	-- stepping
	self.CombatAlphaSlider:SetMinMaxValues(0, 1)
	self.CombatAlphaSlider:SetValueStep(0.01)
	self.CombatAlphaSlider:SetObeyStepOnDrag(true)
	self.CombatAlphaSlider:SetStepsPerPage(1)
	-- initial value
	MappyCombatAlphaSliderText:SetText(string.format("Combat Alpha - %.0f%%", (Mappy.CurrentProfile.MinimapCombatAlpha or 1) * 100))
	-- action
	self.CombatAlphaSlider:SetScript("OnValueChanged", function (self, value)
        local vSize = tonumber(string.format("%.2f", value))
        Mappy:SetMinimapCombatAlpha(vSize)
        MappyCombatAlphaSliderText:SetText(string.format("Combat Alpha - %.0f%%", vSize * 100))
    end)

	-- Movement alpha slider

	self.MovingAlphaSlider = CreateFrame("Slider", "MappyMovingAlphaSlider", self, "OptionsSliderTemplate")
	self.MovingAlphaSlider:SetWidth(180)
	self.MovingAlphaSlider:SetPoint("TOPLEFT", self.CombatAlphaSlider, "TOPRIGHT", 20, 0)
	MappyMovingAlphaSliderLow:SetText("0%")
	MappyMovingAlphaSliderHigh:SetText("100%")
	-- stepping
	self.MovingAlphaSlider:SetMinMaxValues(0, 1)
	self.MovingAlphaSlider:SetValueStep(0.01)
	self.MovingAlphaSlider:SetObeyStepOnDrag(true)
	self.MovingAlphaSlider:SetStepsPerPage(1)
	-- initial value
	MappyMovingAlphaSliderText:SetText(string.format("Movement Alpha - %.0f%%", (Mappy.CurrentProfile.MinimapMovingAlpha or 1) * 100))
	-- action
	self.MovingAlphaSlider:SetScript("OnValueChanged", function (self, value)
        local vSize = tonumber(string.format("%.2f", value))
        Mappy:SetMinimapMovingAlpha(vSize)
        MappyMovingAlphaSliderText:SetText(string.format("Movement Alpha - %.0f%%", vSize * 100))
    end)

    -- Mouseover alpha slider

    self.HoverAlphaSlider = CreateFrame("Slider", "MappyHoverAlphaSlider", self, "OptionsSliderTemplate")
    self.HoverAlphaSlider:SetWidth(180)
    self.HoverAlphaSlider:SetPoint("TOPLEFT", self.AlphaSlider, "BOTTOMLEFT", 0, -35)
    MappyHoverAlphaSliderLow:SetText("0%")
    MappyHoverAlphaSliderHigh:SetText("100%")
    -- stepping
    self.HoverAlphaSlider:SetMinMaxValues(0, 1)
    self.HoverAlphaSlider:SetValueStep(0.01)
    self.HoverAlphaSlider:SetObeyStepOnDrag(true)
    self.HoverAlphaSlider:SetStepsPerPage(1)
    -- initial value
    MappyHoverAlphaSliderText:SetText(string.format("Mouseover Alpha - %.0f%%", (Mappy.CurrentProfile.MinimapHoverAlpha or 1) * 100))
    -- action
    self.HoverAlphaSlider:SetScript("OnValueChanged", function (self, value)
        local vSize = tonumber(string.format("%.2f", value))
        Mappy:SetMinimapHoverAlpha(vSize)
        MappyHoverAlphaSliderText:SetText(string.format("Mouseover Alpha - %.0f%%", vSize * 100))
    end)

    -- Mouseover alpha toggle

    self.HoverOpaqueCheckbutton = CreateFrame("CheckButton", "MappyHoverOpaqueCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.HoverOpaqueCheckbutton:SetPoint("LEFT", self.HoverAlphaSlider, "RIGHT", 20, 0)
    self.HoverOpaqueCheckbutton:SetScript("OnClick", function (self) Mappy:SetMinimapHoverOpaque(self:GetChecked()) end)
    MappyHoverOpaqueCheckbuttonText:SetText("Change alpha on mouseover")

    --------------------------------
    -- options header
    --------------------------------
    self.OptionsLine = self:CreateLine()
    self.OptionsLine:SetStartPoint("TOPLEFT", self, 10, -355)
    self.OptionsLine:SetEndPoint("TOPRIGHT", self, -20, -355)
    self.OptionsLine:SetColorTexture(1,1,1,0.25)
    self.OptionsLine:SetThickness(2)

    self.OptionsHeader = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.OptionsHeader:SetPoint("TOPLEFT", self.OptionsLine, 5, 13)
    self.OptionsHeader:SetText("Options")

	-- Alpha ignore

	self.FadeButtonsCheckbutton = CreateFrame("CheckButton", "MappyFadeButtonsCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.FadeButtonsCheckbutton:SetPoint("TOPLEFT", self.OptionsLine, "BOTTOMLEFT", 10, -15)
	self.FadeButtonsCheckbutton:SetScript("OnClick", function (self) Mappy:SetFadeButtons(not self:GetChecked()) end)
	MappyFadeButtonsCheckbuttonText:SetText("Buttons ignore minimap alpha sliders")

	-- Buttons on mouseover

	self.AutoHideButtonsCheckbutton = CreateFrame("CheckButton", "MappyAutoHideButtonsCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.AutoHideButtonsCheckbutton:SetPoint("TOPLEFT", self.FadeButtonsCheckbutton, "TOPLEFT", 0, -25)
	self.AutoHideButtonsCheckbutton:SetScript("OnClick", function (self) Mappy:SetAutoHideButtons(self:GetChecked()) end)
	MappyAutoHideButtonsCheckbuttonText:SetText("Show buttons ONLY on mouseover")
    setCheckbuttonTooltip(self.AutoHideButtonsCheckbutton, "Buttons hide a few seconds after the mouse leaves the minimap and show again on mouseover (at 100% when the minimap alpha is 0%, and at minimap alpha otherwise).")

    -- Mail icon always visible

    self.AlwaysShowMailCheckbutton = CreateFrame("CheckButton", "MappyAlwaysShowMailCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.AlwaysShowMailCheckbutton:SetPoint("TOPLEFT", self.AutoHideButtonsCheckbutton, "TOPLEFT", 30, -25)
    self.AlwaysShowMailCheckbutton:SetScript("OnClick", function (self) Mappy:SetAlwaysShowMail(self:GetChecked()) end)
    MappyAlwaysShowMailCheckbuttonText:SetText("Except the mail icon")

	-- Group Finder eye always visible (Forever client)

	if Mappy.IsForeverClient then
		self.AlwaysShowGroupFinderCheckbutton = CreateFrame("CheckButton", "MappyAlwaysShowGroupFinderCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
		self.AlwaysShowGroupFinderCheckbutton:SetPoint("TOPLEFT", self.AlwaysShowMailCheckbutton, "TOPLEFT", 0, -25)
		self.AlwaysShowGroupFinderCheckbutton:SetScript("OnClick", function (self) Mappy:SetAlwaysShowGroupFinder(self:GetChecked()) end)
		MappyAlwaysShowGroupFinderCheckbuttonText:SetText("Except the Group Finder eye")
	end

    -- Forever-style border (Forever client)

    if Mappy.IsForeverClient then
        self.WindowBorderCheckbutton = CreateFrame("CheckButton", "MappyWindowBorderCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
        self.WindowBorderCheckbutton:SetPoint("TOPLEFT", self.AlwaysShowGroupFinderCheckbutton, "TOPLEFT", -30, -35)
        self.WindowBorderCheckbutton:SetScript("OnClick", function (self) Mappy:SetWindowBorder(self:GetChecked()) end)
        MappyWindowBorderCheckbuttonText:SetText("Forever-style border")
        setCheckbuttonTooltip(self.WindowBorderCheckbutton, "The thicker border from the game's menu windows.\n\nHas no effect while \"Hide border\" (Buttons page) is ticked.")
    end

    -- Show map icons at 0% alpha

    self.HideMinimapAtZeroAlphaCheckbutton = CreateFrame("CheckButton", "MappyHideMinimapAtZeroAlphaCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.HideMinimapAtZeroAlphaCheckbutton:SetPoint("TOPLEFT", self.OptionsLine, "BOTTOMLEFT", 350, -15)
    self.HideMinimapAtZeroAlphaCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideMinimapAtZeroAlpha(not self:GetChecked()) end)
    MappyHideMinimapAtZeroAlphaCheckbuttonText:SetText("Show map icons at 0% alpha (sonar mode)")
    setCheckbuttonTooltip(self.HideMinimapAtZeroAlphaCheckbutton, "Ticked - map icons (nodes, arrows, other addons' icons) stay visible at 0% alpha, like a sonar.\n\nUnticked - the minimap is hidden completely at 0% alpha and clicks pass through.")

	-- Quest ring toggle

	self.HideQuestRingCheckbutton = CreateFrame("CheckButton", "MappyHideQuestRingCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.HideQuestRingCheckbutton:SetPoint("TOPLEFT", self.HideMinimapAtZeroAlphaCheckbutton, "TOPLEFT", 0, -25)
	self.HideQuestRingCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideQuestRing(self:GetChecked()) end)
	MappyHideQuestRingCheckbuttonText:SetText("Hide quest area edge pattern")
    setCheckbuttonTooltip(self.HideQuestRingCheckbutton, "Hides the hatched pattern along the minimap's edge where a quest area continues past the map.")

	-- World quest ring toggle (Retail client)
	-- Tentatively hidden on Forever since what would even use that?

	if not Mappy.IsForeverClient then
		self.HideTaskRingCheckbutton = CreateFrame("CheckButton", "MappyHideTaskRingCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
		self.HideTaskRingCheckbutton:SetPoint("TOPLEFT", self.HideQuestRingCheckbutton, "TOPLEFT", 0, -25)
		self.HideTaskRingCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideTaskRing(self:GetChecked()) end)
		MappyHideTaskRingCheckbuttonText:SetText("Hide world quest area edge pattern")
        setCheckbuttonTooltip(self.HideTaskRingCheckbutton, "Hides the hatched pattern along the minimap's edge where a WQ or bonus objective area continues past the map.")
	end

	-- Archaeology ring toggle (Retail client)

	if not Mappy.IsForeverClient then
		self.HideArchRingCheckbutton = CreateFrame("CheckButton", "MappyHideArchRingCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
		self.HideArchRingCheckbutton:SetPoint("TOPLEFT", self.HideTaskRingCheckbutton, "TOPLEFT", 0, -25)
		self.HideArchRingCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideArchRing(self:GetChecked()) end)
		MappyHideArchRingCheckbuttonText:SetText("Hide archaeology area edge pattern")
        setCheckbuttonTooltip(self.HideArchRingCheckbutton, "Hides the hatched pattern along the minimap's edge where a dig site continues past the map.")
	end

    --------------------------------
    -- OLED care header
    --------------------------------
    self.OledCareLine = self:CreateLine()
    self.OledCareLine:SetStartPoint("TOPLEFT", self, 10, -540)
    self.OledCareLine:SetEndPoint("TOPRIGHT", self, -20, -540)
    self.OledCareLine:SetColorTexture(1,1,1,0.25)
    self.OledCareLine:SetThickness(2)

    self.OledCareHeader = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.OledCareHeader:SetPoint("TOPLEFT", self.OledCareLine, 5, 13)
    self.OledCareHeader:SetText("OLED care")

    -- Dim the map indoors
    -- TODO: enable toggle after it's rewritten

    self.DimIndoorMapCheckbutton = CreateFrame("CheckButton", "MappyDimIndoorMapCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.DimIndoorMapCheckbutton:SetPoint("TOPLEFT", self.OledCareLine, "BOTTOMLEFT", 10, -15)
    MappyDimIndoorMapCheckbuttonText:SetText("Dim the map indoors")
    setCheckbuttonTooltip(self.DimIndoorMapCheckbutton, "Temporarily disabled while this feature is being rewritten.")
    -- Show the tooltip while it's greyed out
    self.DimIndoorMapCheckbutton:SetMotionScriptsWhileDisabled(true)

	self:SetScript("OnShow", self.OnShow)
	self:SetScript("OnHide", self.OnHide)
end

function Mappy._AppearancePanel:OnShow()
    local vDisableUpdates = Mappy.DisableUpdates
	Mappy.DisableUpdates = true

	self.SizeSlider:SetValue(Mappy.CurrentProfile.MinimapSize or 140)
    self.ScaleSlider:SetValue(Mappy:GetEditModeMinimapScale() * 100)
    MappyScaleSliderText:SetText(string.format("Scale - %.0f%%", Mappy:GetEditModeMinimapScale() * 100))
    Mappy:UpdateSizeSliderText()
	self.AlphaSlider:SetValue(Mappy.CurrentProfile.MinimapAlpha or 1)
	self.CombatAlphaSlider:SetValue(Mappy.CurrentProfile.MinimapCombatAlpha or 0.2)
	self.MovingAlphaSlider:SetValue(Mappy.CurrentProfile.MinimapMovingAlpha or 0.2)
    self.HoverAlphaSlider:SetValue(Mappy.CurrentProfile.MinimapHoverAlpha or 1)
	self.HoverOpaqueCheckbutton:SetChecked(Mappy.CurrentProfile.MinimapHoverOpaque)
	self.FadeButtonsCheckbutton:SetChecked(not Mappy.CurrentProfile.FadeButtons)
	self.AutoHideButtonsCheckbutton:SetChecked(Mappy.CurrentProfile.AutoHideButtons)
    self.AlwaysShowMailCheckbutton:SetChecked(Mappy.CurrentProfile.AlwaysShowMail)
	if self.AlwaysShowGroupFinderCheckbutton then
		self.AlwaysShowGroupFinderCheckbutton:SetChecked(Mappy.CurrentProfile.AlwaysShowGroupFinder)
	end
    if self.WindowBorderCheckbutton then
        self.WindowBorderCheckbutton:SetChecked(Mappy.CurrentProfile.WindowBorder)
    end
    self:UpdateDependentOptions()
    self.HideMinimapAtZeroAlphaCheckbutton:SetChecked(not Mappy.CurrentProfile.HideMinimapAtZeroAlpha)
	self.HideQuestRingCheckbutton:SetChecked(Mappy.CurrentProfile.HideQuestRing)
	if self.HideTaskRingCheckbutton then
		self.HideTaskRingCheckbutton:SetChecked(Mappy.CurrentProfile.HideTaskRing)
	end
	if self.HideArchRingCheckbutton then
		self.HideArchRingCheckbutton:SetChecked(Mappy.CurrentProfile.HideArchRing)
	end
    self.DimIndoorMapCheckbutton:SetChecked(Mappy.CurrentProfile.DimIndoorMap)

	Mappy.DisableUpdates = vDisableUpdates
end

-- Grey out options that depend on other options
function Mappy._AppearancePanel:UpdateDependentOptions()
    -- Mouseover alpha only applies while it's turned on
    setSliderEnabled(self.HoverAlphaSlider, Mappy.CurrentProfile.MinimapHoverOpaque)

    -- The exceptions only matter while buttons show only on mouseover
    setCheckbuttonEnabled(self.AlwaysShowMailCheckbutton, Mappy.CurrentProfile.AutoHideButtons)
    if self.AlwaysShowGroupFinderCheckbutton then
        setCheckbuttonEnabled(self.AlwaysShowGroupFinderCheckbutton, Mappy.CurrentProfile.AutoHideButtons)
    end

    -- TODO: enable "Dim the map indoors" after it's rewritten
    setCheckbuttonEnabled(self.DimIndoorMapCheckbutton, false)
end

function Mappy._AppearancePanel:OnHide()
end

----------------------------------------
Mappy._ButtonOptionsPanel = {}
----------------------------------------

function Mappy._ButtonOptionsPanel:New(pParent)
    local frame = CreateFrame("Frame", nil, pParent)

    frame.OnCommit = frame.okay
    frame.OnDefault = frame.default
    frame.OnRefresh = frame.refresh

    return frame
end

function Mappy._ButtonOptionsPanel:Construct(pParent)
	self:Hide()

	self.name = "Buttons"
	self.parent = "Mappy Continued"

    local category = Mappy.SettingsCategory
    local subcategory, layout = Settings.RegisterCanvasLayoutSubcategory(category, self, self.name, self.name)
    subcategory.ID = self.name

    --------------------------------
    -- title header
    --------------------------------
    self.Title = self:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    self.Title:SetPoint("TOPLEFT", self, "TOPLEFT", 20, -20)
    self.Title:SetText("Buttons")

    self.Desc = self:CreateFontString(nil, "ARTWORK", "GameFontWhiteSmall")
    self.Desc:SetPoint("TOPLEFT", self.Title, 1, -30)
    self.Desc:SetText("Minimap button settings.")

    --------------------------------
    -- hide header
    --------------------------------
    self.HideLine = self:CreateLine()
    self.HideLine:SetStartPoint("TOPLEFT", self, 10, -100)
    self.HideLine:SetEndPoint("TOPRIGHT", self, -20, -100)
    self.HideLine:SetColorTexture(1,1,1,0.25)
    self.HideLine:SetThickness(2)

    self.HideTitle = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.HideTitle:SetPoint("TOPLEFT", self.HideLine, 5, 13)
    self.HideTitle:SetText("Hide")

	-- Hide zone name

	self.HideZoneNameCheckbutton = CreateFrame("CheckButton", "MappyHideZoneNameCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.HideZoneNameCheckbutton:SetPoint("TOPLEFT", self.HideLine, "BOTTOMLEFT", 10, -15)
	self.HideZoneNameCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideZoneName(self:GetChecked()) end)
	MappyHideZoneNameCheckbuttonText:SetText("Hide zone name")

	-- Hide background

	self.HideBorderCheckbutton = CreateFrame("CheckButton", "MappyHideBorderCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.HideBorderCheckbutton:SetPoint("TOPLEFT", self.HideZoneNameCheckbutton, "TOPLEFT", 0, -25)
	self.HideBorderCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideBorder(self:GetChecked()) end)
	MappyHideBorderCheckbuttonText:SetText("Hide border")

	-- Hide Time Manager Clock

	self.HideTimeManagerClockCheckbutton = CreateFrame("CheckButton", "MappyHideTimeManagerClockCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.HideTimeManagerClockCheckbutton:SetPoint("TOPLEFT", self.HideBorderCheckbutton, "TOPLEFT", 0, -25)
	self.HideTimeManagerClockCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideTimeManagerClock(self:GetChecked()) end)
	MappyHideTimeManagerClockCheckbuttonText:SetText("Hide clock")

    -- Hide zoom buttons

    self.HideZoomButtonsCheckbutton = CreateFrame("CheckButton", "MappyHideZoomButtonsCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.HideZoomButtonsCheckbutton:SetPoint("TOPLEFT", self.HideTimeManagerClockCheckbutton, "TOPLEFT", 0, -25)
    self.HideZoomButtonsCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideZoomButtons(self:GetChecked()) end)
    MappyHideZoomButtonsCheckbuttonText:SetText("Hide zoom buttons")

	-- Hide calendar

	self.HideTimeOfDayCheckbutton = CreateFrame("CheckButton", "MappyHideTimeOfDayCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.HideTimeOfDayCheckbutton:SetPoint("TOPLEFT", self.HideZoneNameCheckbutton, "TOPLEFT", 340, 0)
	self.HideTimeOfDayCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideTimeOfDay(self:GetChecked()) end)
	MappyHideTimeOfDayCheckbuttonText:SetText("Hide calendar button")

	-- Hide Tracking button

	self.HideMiniMapTrackingCheckbutton = CreateFrame("CheckButton", "MappyHideMiniMapTrackingCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.HideMiniMapTrackingCheckbutton:SetPoint("TOPLEFT", self.HideTimeOfDayCheckbutton, "TOPLEFT", 0, -25)
	self.HideMiniMapTrackingCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideTracking(self:GetChecked()) end)
	MappyHideMiniMapTrackingCheckbuttonText:SetText("Hide Tracking button")

    -- Hide Addon Compartment button

    self.HideAddonCompartmentCheckbutton = CreateFrame("CheckButton", "MappyHideAddonCompartmentCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
    self.HideAddonCompartmentCheckbutton:SetPoint("TOPLEFT", self.HideMiniMapTrackingCheckbutton, "TOPLEFT", 0, -25)
    self.HideAddonCompartmentCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideAddonCompartment(self:GetChecked()) end)
    MappyHideAddonCompartmentCheckbuttonText:SetText("Hide Addon Compartment button")

	-- Hide day/night icon (Forever client)

	if MinimapCluster.DielFrame then
		self.HideDielCheckbutton = CreateFrame("CheckButton", "MappyHideDielCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
		self.HideDielCheckbutton:SetPoint("TOPLEFT", self.HideAddonCompartmentCheckbutton, "TOPLEFT", 0, -25)
		self.HideDielCheckbutton:SetScript("OnClick", function (self) Mappy:SetHideDiel(self:GetChecked()) end)
		MappyHideDielCheckbuttonText:SetText("Hide day/night icon")
	end

    --------------------------------
    -- stacking header
    --------------------------------
    self.StackingLine = self:CreateLine()
    self.StackingLine:SetStartPoint("TOPLEFT", self, 10, -250)
    self.StackingLine:SetEndPoint("TOPRIGHT", self, -20, -250)
    self.StackingLine:SetColorTexture(1,1,1,0.25)
    self.StackingLine:SetThickness(2)

    self.StackingHeader = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.StackingHeader:SetPoint("TOPLEFT", self.StackingLine, 5, 13)
    self.StackingHeader:SetText("Arrange buttons")

	-- Addon button stacking

	self.AutoStackCheckbutton = CreateFrame("CheckButton", "MappyAutoStackCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.AutoStackCheckbutton:SetPoint("TOPLEFT", self.StackingLine, "BOTTOMLEFT", 10, -15)
	self.AutoStackCheckbutton:SetScript("OnClick", function (self) Mappy:SetAutoArrangeButtons(self:GetChecked()) end)
	MappyAutoStackCheckbuttonText:SetText("Auto-arrange addon buttons")
	
	-- Starting corner
	
	self.TopLeftCheckbutton = CreateFrame("CheckButton", "MappyTopLeftCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.TopLeftCheckbutton:SetPoint("TOPLEFT", self.AutoStackCheckbutton, "TOPLEFT", 30, -25)
	self.TopLeftCheckbutton:SetScript("OnClick", function (button) Mappy:corner("TOPLEFT") self:OnShow() end)
	MappyTopLeftCheckbuttonText:SetText("Top-left")
	
	self.TopRightCheckbutton = CreateFrame("CheckButton", "MappyTopRightCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.TopRightCheckbutton:SetPoint("TOPLEFT", self.TopLeftCheckbutton, "TOPLEFT", 120, 0)
	self.TopRightCheckbutton:SetScript("OnClick", function (button) Mappy:corner("TOPRIGHT") self:OnShow() end)
	MappyTopRightCheckbuttonText:SetText("Top-right")
	
	self.BottomLeftCheckbutton = CreateFrame("CheckButton", "MappyBottomLeftCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.BottomLeftCheckbutton:SetPoint("TOPLEFT", self.TopLeftCheckbutton, "TOPLEFT", 0, -25)
	self.BottomLeftCheckbutton:SetScript("OnClick", function (button) Mappy:corner("BOTTOMLEFT") self:OnShow() end)
	MappyBottomLeftCheckbuttonText:SetText("Bottom-left")
	
	self.BottomRightCheckbutton = CreateFrame("CheckButton", "MappyBottomRightCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.BottomRightCheckbutton:SetPoint("TOPLEFT", self.TopRightCheckbutton, "TOPLEFT", 0, -25)
	self.BottomRightCheckbutton:SetScript("OnClick", function (button) Mappy:corner("BOTTOMRIGHT") self:OnShow() end)
	MappyBottomRightCheckbuttonText:SetText("Bottom-right")
	
	-- Direction

	self.CCWCheckbutton = CreateFrame("CheckButton", "MappyCCWCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.CCWCheckbutton:SetPoint("TOPLEFT", self.BottomLeftCheckbutton, "TOPLEFT", 0, -25)
	self.CCWCheckbutton:SetScript("OnClick", function (self) Mappy:SetCounterClockwise(self:GetChecked()) end)
	MappyCCWCheckbuttonText:SetText("Counter-clockwise")
	
	-- Stacking parent

	self.StackToScreenCheckbutton = CreateFrame("CheckButton", "MappyStackToScreenCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
	self.StackToScreenCheckbutton:SetPoint("TOPLEFT", self.CCWCheckbutton, "TOPLEFT", 0, -25)
	self.StackToScreenCheckbutton:SetScript("OnClick", function (self) Mappy:SetStackToScreen(self:GetChecked()) end)
	MappyStackToScreenCheckbuttonText:SetText("Stack around screen")

	-- Group Finder eye stacking (Forever client)

	if Mappy.IsForeverClient then
		self.StackGroupFinderCheckbutton = CreateFrame("CheckButton", "MappyStackGroupFinderCheckbutton", self, "InterfaceOptionsCheckButtonTemplate")
		self.StackGroupFinderCheckbutton:SetPoint("TOPLEFT", self.AutoStackCheckbutton, "TOPLEFT", 340, 0)
		self.StackGroupFinderCheckbutton:SetScript("OnClick", function (self) Mappy:SetStackGroupFinder(self:GetChecked()) end)
		MappyStackGroupFinderCheckbuttonText:SetText("Include the Group Finder eye")
	end

	self:SetScript("OnShow", self.OnShow)
	self:SetScript("OnHide", self.OnHide)
end

function Mappy._ButtonOptionsPanel:OnShow()
	Mappy.DisableUpdates = true
	self.HideZoneNameCheckbutton:SetChecked(Mappy.CurrentProfile.HideZoneName)
	self.HideBorderCheckbutton:SetChecked(Mappy.CurrentProfile.HideBorder)
	self.HideTimeOfDayCheckbutton:SetChecked(Mappy.CurrentProfile.HideTimeOfDay)
	self.HideMiniMapTrackingCheckbutton:SetChecked(Mappy.CurrentProfile.HideTracking)
	self.HideTimeManagerClockCheckbutton:SetChecked(Mappy.CurrentProfile.HideTimeManagerClock)
	if self.HideDielCheckbutton then
		self.HideDielCheckbutton:SetChecked(Mappy.CurrentProfile.HideDiel)
	end
    self.HideAddonCompartmentCheckbutton:SetChecked(Mappy.CurrentProfile.HideAddonCompartment)
    self.HideZoomButtonsCheckbutton:SetChecked(Mappy.CurrentProfile.HideZoomButtons)
	self.AutoStackCheckbutton:SetChecked(Mappy.CurrentProfile.AutoArrangeButtons)
	self.TopLeftCheckbutton:SetChecked(Mappy.CurrentProfile.StartingCorner == "TOPLEFT")
	self.TopRightCheckbutton:SetChecked(not Mappy.CurrentProfile.StartingCorner or Mappy.CurrentProfile.StartingCorner == "TOPRIGHT")
	self.BottomLeftCheckbutton:SetChecked(Mappy.CurrentProfile.StartingCorner == "BOTTOMLEFT")
	self.BottomRightCheckbutton:SetChecked(Mappy.CurrentProfile.StartingCorner == "BOTTOMRIGHT")
	self.CCWCheckbutton:SetChecked(Mappy.CurrentProfile.CCW)
	self.StackToScreenCheckbutton:SetChecked(Mappy.CurrentProfile.StackToScreen)
	if self.StackGroupFinderCheckbutton then
		self.StackGroupFinderCheckbutton:SetChecked(Mappy.CurrentProfile.StackGroupFinder)
	end

	Mappy.DisableUpdates = false
end

function Mappy._ButtonOptionsPanel:OnHide()
end

----------------------------------------
Mappy._ProfilesPanel = {}
----------------------------------------

function Mappy._ProfilesPanel:New(pParent)
    local frame = CreateFrame("Frame", nil, pParent)

    frame.OnCommit = frame.okay
    frame.OnDefault = frame.default
    frame.OnRefresh = frame.refresh

    return frame
end

function Mappy._ProfilesPanel:Construct(pParent)
	self:Hide()

	self.name = "Profiles"
	self.parent = "Mappy Continued"

    local category = Mappy.SettingsCategory
    local subcategory, layout = Settings.RegisterCanvasLayoutSubcategory(category, self, self.name, self.name)
    subcategory.ID = self.name

    --------------------------------
    -- title header
    --------------------------------
    self.Title = self:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    self.Title:SetPoint("TOPLEFT", self, "TOPLEFT", 20, -20)
    self.Title:SetText("Profiles")

    self.Desc = self:CreateFontString(nil, "ARTWORK", "GameFontWhiteSmall")
    self.Desc:SetPoint("TOPLEFT", self.Title, 1, -30)
    self.Desc:SetText("Profile selection for different conditions.")

    --------------------------------
    -- profile header
    --------------------------------
    self.ProfileLine = self:CreateLine()
    self.ProfileLine:SetStartPoint("TOPLEFT", self, 10, -100)
    self.ProfileLine:SetEndPoint("TOPRIGHT", self, -20, -100)
    self.ProfileLine:SetColorTexture(1,1,1,0.25)
    self.ProfileLine:SetThickness(2)

    self.ProfileTitle = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    self.ProfileTitle:SetPoint("TOPLEFT", self.ProfileLine, 5, 13)
    self.ProfileTitle:SetText("Change profiles")

	--
	
	self.DidCreateMenus = false
	
	self:SetScript("OnShow", self.OnShow)
	self:SetScript("OnHide", self.OnHide)
end

function Mappy._ProfilesPanel:OnShow()
	Mappy.DisableUpdates = true
	
	if not self.DidCreateMenus then
		self.DidCreateMenus = true

		self.DungeonMenu = Mappy:New(Mappy.UIElementsLib._TitledDropDownMenuButton, self, function (...) self:ProfileMenuFunc(self.DungeonMenu, "DungeonProfile", ...) end)
		self.DungeonMenu:SetTitle("Dungeon")
		self.DungeonMenu:SetWidth(150)
		self.DungeonMenu:SetPoint("TOPLEFT", self.ProfileLine, "BOTTOMLEFT", 90, -20)

		self.BattlegroundMenu = Mappy:New(Mappy.UIElementsLib._TitledDropDownMenuButton, self, function (...) self:ProfileMenuFunc(self.BattlegroundMenu, "BattlegroundProfile", ...) end)
		self.BattlegroundMenu:SetTitle("Battleground")
		self.BattlegroundMenu:SetWidth(150)
		self.BattlegroundMenu:SetPoint("TOPLEFT", self.DungeonMenu, "BOTTOMLEFT", 0, -20)

		self.MountedMenu = Mappy:New(Mappy.UIElementsLib._TitledDropDownMenuButton, self, function (...) self:ProfileMenuFunc(self.MountedMenu, "MountedProfile", ...) end)
		self.MountedMenu:SetTitle("Mounted")
		self.MountedMenu:SetWidth(150)
		self.MountedMenu:SetPoint("TOPLEFT", self.BattlegroundMenu, "BOTTOMLEFT", 0, -20)

		self.DefaultMenu = Mappy:New(Mappy.UIElementsLib._TitledDropDownMenuButton, self, function (...) self:ProfileMenuFunc(self.DefaultMenu, "DefaultProfile", ...) end)
		self.DefaultMenu:SetTitle("All others")
		self.DefaultMenu:SetWidth(150)
		self.DefaultMenu:SetPoint("TOPLEFT", self.MountedMenu, "BOTTOMLEFT", 0, -20)
	end

	self.MountedMenu:SetCurrentValueText(Mappy:GetProfileName(gMappy_Settings.MountedProfile))
	self.DungeonMenu:SetCurrentValueText(Mappy:GetProfileName(gMappy_Settings.DungeonProfile))
	self.BattlegroundMenu:SetCurrentValueText(Mappy:GetProfileName(gMappy_Settings.BattlegroundProfile))
	self.DefaultMenu:SetCurrentValueText(Mappy:GetProfileName(gMappy_Settings.DefaultProfile))
	
	Mappy.DisableUpdates = false
end

function Mappy._ProfilesPanel:OnHide()
end

function Mappy._ProfilesPanel:ProfileMenuFunc(menu, profileIndex, items)
	items:AddToggle("Don't change", function ()
		return not gMappy_Settings[profileIndex]
	end, function (item)
		gMappy_Settings[profileIndex] = nil
		menu:SetCurrentValueText(Mappy:GetProfileName(gMappy_Settings[profileIndex]))
	end)

	for profileID, profile in pairs(gMappy_Settings.Profiles) do
		items:AddToggle(Mappy:GetProfileName(profileID), function ()
			return gMappy_Settings[profileIndex] == profileID
		end, function (item)
			gMappy_Settings[profileIndex] = profileID
			menu:SetCurrentValueText(Mappy:GetProfileName(gMappy_Settings[profileIndex]))
		end)
	end
end

function Mappy:GetProfileName(profileID)
	if not profileID then
		profileID = "NONE"
	end

	local name = Mappy.ProfileNameMap[profileID]
	
	if not name then
		name = profileID
	end

	return name
end

----------------------------------------
----------------------------------------

Mappy.EventLib:RegisterEvent("ADDON_LOADED", Mappy.AddonLoaded, Mappy)
