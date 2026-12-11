--[[
	LightingPreset: 한낮의 맑은 서울 하늘 느낌 조명
	맵 모델(.rbxm)에는 조명이 들어가지 않으므로, 게임에 넣은 뒤 한 번 실행한다.
		require(game.ServerStorage.HanbitCity).ApplyLighting(game:GetService("Lighting"))
	Future 조명은 가로등·가게 조명(PointLight)을 제대로 보여 주고,
	지원하지 않는 기기에서는 Roblox 가 자동으로 낮은 단계로 내려 준다.
]]

local LightingPreset = {}

local function child(parent, className, name)
	local existing = parent:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = parent
	return inst
end

function LightingPreset.apply(lighting, options)
	options = options or {}
	lighting.Technology = Enum.Technology.Future
	lighting.ClockTime = options.clockTime or 14.5
	lighting.GeographicLatitude = 37.5 -- 서울 위도
	lighting.Brightness = 2.6
	lighting.Ambient = Color3.fromRGB(70, 72, 80)
	lighting.OutdoorAmbient = Color3.fromRGB(128, 132, 140)
	lighting.EnvironmentDiffuseScale = 1
	lighting.EnvironmentSpecularScale = 1
	lighting.ShadowSoftness = 0.25
	lighting.ExposureCompensation = 0.1

	local atmosphere = child(lighting, "Atmosphere", "HanbitAtmosphere")
	atmosphere.Density = 0.3
	atmosphere.Offset = 0.15
	atmosphere.Color = Color3.fromRGB(199, 214, 230)
	atmosphere.Decay = Color3.fromRGB(110, 132, 156)
	atmosphere.Glare = 0.25
	atmosphere.Haze = 1.4

	local bloom = child(lighting, "BloomEffect", "HanbitBloom")
	bloom.Intensity = 0.6
	bloom.Size = 28
	bloom.Threshold = 1.6

	local cc = child(lighting, "ColorCorrectionEffect", "HanbitColor")
	cc.Brightness = 0.02
	cc.Contrast = 0.08
	cc.Saturation = 0.08
	cc.TintColor = Color3.fromRGB(255, 252, 246)

	local rays = child(lighting, "SunRaysEffect", "HanbitSunRays")
	rays.Intensity = 0.06
	rays.Spread = 0.6
	return lighting
end

return LightingPreset
