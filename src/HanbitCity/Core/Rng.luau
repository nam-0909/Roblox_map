--[[
	Rng: 시드 고정 난수 (Park-Miller)
	Studio 와 Lune 어디서 돌려도 같은 맵이 나오도록 math.random 대신 사용한다.
]]

local Rng = {}
Rng.__index = Rng

local MOD = 2147483647
local MUL = 48271

function Rng.new(seed)
	local s = math.floor(math.abs(seed or 1)) % MOD
	if s == 0 then
		s = 1
	end
	local self = setmetatable({ s = s }, Rng)
	-- 초기 몇 번 버려서 작은 시드의 편향을 줄인다
	for _ = 1, 4 do
		self:next()
	end
	return self
end

-- [0, 1)
function Rng:next()
	self.s = (self.s * MUL) % MOD
	return self.s / MOD
end

function Rng:range(a, b)
	return a + (b - a) * self:next()
end

function Rng:int(a, b)
	return math.floor(a + (b - a + 1) * self:next())
end

function Rng:chance(p)
	return self:next() < p
end

function Rng:pick(list)
	return list[self:int(1, #list)]
end

function Rng:sign()
	return self:next() < 0.5 and -1 or 1
end

-- 같은 시드에서 갈라져 나온 독립 난수열
function Rng:fork(salt)
	return Rng.new(self.s + (salt or 0) * 7919)
end

return Rng
