-- Modern clients can return secret absorb amounts. Keep them inside a native
-- StatusBar; addon Lua must not compare or calculate with those values.
if not (NEATPLATES_IS_RETAIL or issecretvalue) or not UnitGetTotalAbsorbs then return end

local WidgetUnits = 2 -- 1: target only; 2: all units
local Widgets = {}

local function UpdateAbsorbs(frame)
	if not frame.unitid then return end
	frame:SetMinMaxValues(0, UnitHealthMax(frame.unitid))
	frame:SetValue(UnitGetTotalAbsorbs(frame.unitid))
end

local function ClearContext(frame)
	frame:UnregisterAllEvents()
	frame.unitid = nil
	frame:SetValue(0)
	frame:_Hide()
end

local function UpdateContext(frame, unit)
	local unitid = unit and unit.unitid
	if not unitid or unit.style ~= "Default" or (WidgetUnits == 1 and not unit.isTarget) then
		ClearContext(frame)
		return
	end

	if frame.unitid ~= unitid then
		frame:UnregisterAllEvents()
		frame.unitid = unitid
		frame:RegisterUnitEvent("UNIT_ABSORB_AMOUNT_CHANGED", unitid)
		frame:RegisterUnitEvent("UNIT_MAXHEALTH", unitid)
		frame:RegisterUnitEvent("UNIT_AURA", unitid)
	end
	UpdateAbsorbs(frame)
	frame:Show()
end

local function UpdateConfig(frame, config)
	config = config or frame.config
	if not config then return end
	frame.config = config
	frame:SetSize(config.w or 100, config.h or 10)
	frame:SetOrientation(config.o or "HORIZONTAL")
	if frame.unitid then UpdateAbsorbs(frame) end
end

local function CreateWidgetFrame(parent)
	local frame = CreateFrame("StatusBar", nil, parent)
	frame:SetFrameLevel(parent:GetFrameLevel() + 2)
	frame:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
	frame:SetStatusBarColor(0.52, 0.82, 1, 0.75)
	frame:SetMinMaxValues(0, 1)
	frame:SetValue(0)
	frame:SetReverseFill(true)
	frame:SetScript("OnEvent", UpdateAbsorbs)
	frame.UpdateContext = UpdateContext
	frame.Update = UpdateAbsorbs
	frame.UpdateConfig = UpdateConfig
	frame.ClearContext = ClearContext
	UpdateConfig(frame, parent.config)
	frame:Hide()
	frame._Hide = frame.Hide
	frame.Hide = ClearContext
	Widgets[frame] = true
	return frame
end

local function SetAbsorbType(mode, units)
	WidgetUnits = units == 2 and 2 or 1
	for frame in pairs(Widgets) do
		frame:SetReverseFill(mode ~= 2)
	end
	NeatPlates:ForceUpdate()
end

NeatPlatesWidgets.CreateAbsorbWidget = CreateWidgetFrame
NeatPlatesWidgets.SetAbsorbType = SetAbsorbType
