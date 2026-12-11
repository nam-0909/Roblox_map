--[[
	Nature: 나무와 화단
	  pine(소나무) zelkova(느티나무) ginkgo(은행나무) cherry(벚나무) maple(단풍나무)
	  persimmon(감나무) tangerine(귤나무)
]]

local Core = script.Parent.Parent.Core
local Builder = require(Core.Builder)
local Palette = require(Core.Palette)

local Nature = {}
local V3 = Vector3.new
local Mat = Enum.Material
local LEAF = Mat.LeafyGrass

local function shade(c, k)
	return Color3.new(math.clamp(c.R * k, 0, 1), math.clamp(c.G * k, 0, 1), math.clamp(c.B * k, 0, 1))
end

-- base: Vector3 (나무 밑동 위치) 또는 CFrame
function Nature.tree(parent, base, kind, rng, scale)
	scale = scale or 1
	local pos = typeof(base) == "CFrame" and base.Position or base
	local s = scale * rng:range(0.85, 1.15)
	local function ball(d, off, color)
		Builder.ball(parent, d * s, pos + off * s, color, LEAF, { CastShadow = d * s > 5 })
	end
	if kind == "pine" then
		local h = 14 * s
		local lean = V3(rng:range(-1, 1), 0, rng:range(-1, 1)) * 1.2 * s
		Builder.beam(parent, pos, pos + V3(0, h, 0) + lean, 1.3 * s, 1.3 * s, Palette.pineTrunk, Mat.Wood)
		local top = pos + V3(0, h, 0) + lean
		local c = shade(Palette.pine, rng:range(0.9, 1.1))
		Builder.cylY(parent, 2.6 * s, 11 * s, CFrame.new(top + V3(0, 0.6, 0)), c, LEAF)
		Builder.cylY(parent, 2.4 * s, 8 * s, CFrame.new(top + V3(2 * s, -3.2 * s, 1 * s)), shade(c, 0.92), LEAF)
		Builder.cylY(parent, 2.2 * s, 5.5 * s, CFrame.new(top + V3(-1 * s, 2.6 * s, -0.6 * s)), shade(c, 1.08), LEAF)
	elseif kind == "ginkgo" then
		-- 은행나무: 위로 길쭉하고 가장자리가 들쭉날쭉한 수관
		Builder.cylY(parent, 12 * s, 1.2 * s, CFrame.new(pos + V3(0, 6 * s, 0)), Palette.trunk, Mat.Wood)
		local c = shade(Palette.ginkgo, rng:range(0.92, 1.05))
		local a = rng:range(0, math.pi * 2)
		ball(7.5, V3(0, 7.6, 0), shade(c, 0.95))
		ball(6.4, V3(math.cos(a) * 1.8, 10.2, math.sin(a) * 1.8), c)
		ball(6.0, V3(-math.cos(a) * 1.6, 11.4, -math.sin(a) * 1.6), shade(c, 1.03))
		ball(4.8, V3(math.sin(a) * 1.0, 14.0, -math.cos(a) * 1.0), shade(c, 1.06))
		ball(3.2, V3(0, 16.4, 0), shade(c, 1.1))
	elseif kind == "cherry" then
		Builder.cylY(parent, 6 * s, 1.1 * s, CFrame.new(pos + V3(0, 3 * s, 0)), Palette.trunk, Mat.Wood)
		local c = shade(Palette.cherry, rng:range(0.95, 1.04))
		ball(8, V3(0, 8, 0), c)
		ball(6.5, V3(3.2, 7, 1), shade(c, 1.03))
		ball(6.5, V3(-2.8, 7.4, -1.6), shade(c, 0.97))
		ball(5.5, V3(0.5, 10.5, 1.5), shade(c, 1.05))
	elseif kind == "maple" then
		Builder.cylY(parent, 7 * s, 1.1 * s, CFrame.new(pos + V3(0, 3.5 * s, 0)), Palette.trunk, Mat.Wood)
		local c = rng:chance(0.5) and Palette.maple or Color3.fromRGB(232, 120, 40)
		ball(8.5, V3(0, 9, 0), c)
		ball(6, V3(2.6, 7.4, 1.5), shade(c, 0.95))
		ball(6, V3(-2.6, 8, -1), shade(c, 1.05))
	elseif kind == "tangerine" then
		Builder.cylY(parent, 2.4 * s, 0.7 * s, CFrame.new(pos + V3(0, 1.2 * s, 0)), Palette.trunk, Mat.Wood)
		ball(5.2, V3(0, 4.4, 0), Palette.leafDark)
		for i = 1, 5 do
			local a = i * 1.26
			Builder.ball(
				parent,
				0.7 * s,
				pos + V3(math.cos(a) * 2.3, 4 + (i % 2), math.sin(a) * 2.3) * s,
				Palette.tangerine,
				Mat.SmoothPlastic
			)
		end
	else -- zelkova / persimmon
		Builder.cylY(parent, 8 * s, 1.4 * s, CFrame.new(pos + V3(0, 4 * s, 0)), Palette.trunk, Mat.Wood)
		local c = shade(Palette.leaf, rng:range(0.88, 1.08))
		ball(10, V3(0, 10, 0), c)
		ball(7.5, V3(3.4, 8.6, 1.4), shade(c, 0.93))
		ball(7.5, V3(-3, 9, -1.8), shade(c, 1.06))
		ball(6, V3(0, 13.4, 0.5), shade(c, 1.1))
		if kind == "persimmon" then
			for i = 1, 6 do
				local a = i * 1.05
				Builder.ball(
					parent,
					0.8 * s,
					pos + V3(math.cos(a) * 4.5, 9 + (i % 3), math.sin(a) * 4.5) * s,
					Palette.persimmon,
					Mat.SmoothPlastic
				)
			end
		end
	end
end

function Nature.shrub(parent, pos, size, color)
	Builder.ball(parent, size, pos + V3(0, size * 0.35, 0), color or Palette.leafDark, LEAF, { CastShadow = false })
end

-- 회양목 산울타리
function Nature.hedge(parent, cf, length, height)
	Builder.box(parent, V3(length, height or 2.4, 2.4), cf * CFrame.new(0, (height or 2.4) / 2, 0), Palette.leafDark, LEAF)
end

-- 꽃밭: 작은 블록 여러 개
function Nature.flowerBed(parent, cf, w, d, rng, colors)
	Builder.box(parent, V3(w, 0.6, d), cf * CFrame.new(0, 0.3, 0), Palette.dirt, Mat.Ground)
	colors = colors
		or { Palette.cherry, Palette.ginkgo, Color3.fromRGB(230, 70, 90), Color3.fromRGB(250, 250, 245), Color3.fromRGB(170, 110, 220) }
	local n = math.floor(w * d / 14)
	for _ = 1, n do
		local x, z = rng:range(-w / 2 + 0.6, w / 2 - 0.6), rng:range(-d / 2 + 0.6, d / 2 - 0.6)
		Builder.box(parent, V3(1.1, 0.8, 1.1), cf * CFrame.new(x, 0.9, z), rng:pick(colors), Mat.SmoothPlastic, { CastShadow = false })
	end
end

-- 산림용 가벼운 나무 (멀리서 보이는 숲: 3파트)
function Nature.forestTree(parent, pos, kind, rng, scale)
	local s = (scale or 1) * rng:range(0.8, 1.25)
	if kind == "pine" then
		local h = 13 * s
		Builder.cylY(parent, h, 1.3 * s, CFrame.new(pos + V3(0, h / 2, 0)), Palette.pineTrunk, Mat.Wood, { CastShadow = false })
		local c = shade(Palette.pine, rng:range(0.85, 1.12))
		Builder.cylY(parent, 3.4 * s, 12 * s, CFrame.new(pos + V3(0, h - 1.5 * s, 0)), c, LEAF)
		Builder.cylY(parent, 3.0 * s, 7.5 * s, CFrame.new(pos + V3(0, h + 1.8 * s, 0)), shade(c, 1.07), LEAF)
	else
		local h = 7 * s
		Builder.cylY(parent, h, 1.4 * s, CFrame.new(pos + V3(0, h / 2, 0)), Palette.trunk, Mat.Wood, { CastShadow = false })
		local base = kind == "maple" and Palette.maple or (kind == "ginkgo" and Palette.ginkgo or Palette.leaf)
		local c = shade(base, rng:range(0.82, 1.1))
		Builder.ball(parent, 11 * s, pos + V3(0, h + 3 * s, 0), c, LEAF)
		Builder.ball(parent, 7 * s, pos + V3(rng:range(-2, 2) * s, h + 7 * s, rng:range(-2, 2) * s), shade(c, 1.08), LEAF)
	end
end

--[[
	forest(parent, rect, spacing, rng, place)
	흔들린 격자 위에 숲을 심는다. place(x, z) 가 지면 높이를 돌려주면 심고, nil 이면 건너뛴다.
	높은 곳일수록 소나무가 많다.
]]
function Nature.forest(parent, rect, spacing, rng, place)
	local n = 0
	for x = rect.x0 + spacing / 2, rect.x1, spacing do
		for z = rect.z0 + spacing / 2, rect.z1, spacing do
			local px, pz = x + rng:range(-0.45, 0.45) * spacing, z + rng:range(-0.45, 0.45) * spacing
			local y = place(px, pz)
			if y then
				local kind = rng:weighted({
					{ "pine", 3 + math.min(4, y / 40) },
					{ "zelkova", 3.4 },
					{ "maple", 0.22 },
					{ "ginkgo", 0.06 },
				})
				Nature.forestTree(parent, V3(px, y - 0.6, pz), kind, rng, 1.25)
				n += 1
			end
		end
	end
	return n
end

return Nature
