local PANEL = {}
PANEL.Max = 1
PANEL.Value = 1
PANEL.Text = ""

AccessorFunc(PANEL, "Max", "Max")
AccessorFunc(PANEL, "Value", "Value")
AccessorFunc(PANEL, "Text", "Text")

function PANEL:Paint(w, h)
	local flMax = tonumber(self.Max) or 0
	local flFraction = flMax > 0 and (tonumber(self.Value) or 0) / flMax or 0
	Theme.DrawBar(0, 0, w, h, flFraction, self.BarColor)
	if self.Text and self.Text ~= "" then
		draw.SimpleText(self.Text, "UiBold", w / 2, h / 2, Theme.Ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("FPercentBar", PANEL, "Panel")
