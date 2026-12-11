--[[
	export: 빌드된 모델의 모든 파트를 미리보기용 JSON 으로 내보낸다.
	tools/preview 의 three.js 렌더러가 이 파일을 읽어 스크린샷을 만든다.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Enum = roblox.Enum

local Export = {}

local function r2(x)
	return math.floor(x * 100 + 0.5) / 100
end
local function r4(x)
	return math.floor(x * 10000 + 0.5) / 10000
end

function Export.parts(root, path)
	local out = {}
	local count = 0
	for _, inst in root:GetDescendants() do
		if inst:IsA("BasePart") and inst.Transparency < 0.98 then
			local kind = 0
			if inst.ClassName == "WedgePart" then
				kind = 1
			elseif inst.ClassName == "Part" then
				if inst.Shape == Enum.PartType.Cylinder then
					kind = 2
				elseif inst.Shape == Enum.PartType.Ball then
					kind = 3
				end
			end
			local cf = inst.CFrame
			local p, rv, uv, lv = cf.Position, cf.RightVector, cf.UpVector, cf.LookVector
			local s, c = inst.Size, inst.Color
			local neon = inst.Material == Enum.Material.Neon and 1 or 0
			local line = string.format(
				"[%d,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%d,%d,%d,%s,%d]",
				kind,
				r2(p.X),
				r2(p.Y),
				r2(p.Z),
				r2(s.X),
				r2(s.Y),
				r2(s.Z),
				r4(rv.X),
				r4(rv.Y),
				r4(rv.Z),
				r4(uv.X),
				r4(uv.Y),
				r4(uv.Z),
				r4(-lv.X),
				r4(-lv.Y),
				r4(-lv.Z),
				math.floor(c.R * 255 + 0.5),
				math.floor(c.G * 255 + 0.5),
				math.floor(c.B * 255 + 0.5),
				r2(inst.Transparency),
				neon
			)
			count += 1
			out[count] = line
		end
	end
	fs.writeFile(path, "[" .. table.concat(out, ",\n") .. "]")
	return count
end

return Export
