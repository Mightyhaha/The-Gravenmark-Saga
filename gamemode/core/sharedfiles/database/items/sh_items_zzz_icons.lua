GM.GeneratedIconFolder = "gravenmark_icons"

local function FileSet(strPattern, strPath)
	local tblSet = {}
	for _, strFile in ipairs(file.Find(strPattern, strPath) or {}) do tblSet[string.lower(strFile)] = true end
	return tblSet
end

function GM:ApplyGeneratedIcons()
	local tblContent = FileSet("materials/icons/gen/*.png", "GAME")
	local tblData = CLIENT and FileSet(self.GeneratedIconFolder .. "/*.png", "DATA") or {}
	for strName, tblItem in pairs(self.DataBase.Items) do
		for _, strIconName in ipairs({strName, tblItem.BaseItem}) do
			local strFile = string.lower(strIconName) .. ".png"
			if tblContent[strFile] then
				tblItem.Icon = "icons/gen/" .. strIconName .. ".png"
				break
			elseif tblData[strFile] then
				tblItem.Icon = "../data/" .. self.GeneratedIconFolder .. "/" .. strIconName .. ".png"
				break
			end
		end
	end
end

GM:ApplyGeneratedIcons()
