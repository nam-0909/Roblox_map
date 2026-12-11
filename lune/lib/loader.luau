--[[
	loader: Roblox 스타일 ModuleScript 트리를 Lune 에서 그대로 실행한다.

	src/HanbitCity 아래 코드는 Studio 와 똑같이 `require(script.Parent.X)` 로 서로를 부른다.
	여기서는 폴더 구조를 Rojo 규칙(init.luau = 폴더 자체가 ModuleScript)대로 읽어
	가짜 `script` 객체와 `require` 를 만들어 준다. 덕분에 같은 소스가
	Studio(명령줄/플러그인)와 Lune(오프라인 빌드) 양쪽에서 돈다.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Loader = {}

local NodeMeta = {}
NodeMeta.__index = function(self, key)
	if key == "Name" then
		return rawget(self, "_name")
	elseif key == "Parent" then
		return rawget(self, "_parent")
	elseif key == "FindFirstChild" or key == "WaitForChild" then
		return function(_, name)
			return rawget(self, "_children")[name]
		end
	elseif key == "GetChildren" then
		return function()
			local list = {}
			for _, child in rawget(self, "_children") do
				table.insert(list, child)
			end
			return list
		end
	end
	local child = rawget(self, "_children")[key]
	if child == nil then
		error(`"{key}" is not a valid member of {rawget(self, "_name")}`, 2)
	end
	return child
end
NodeMeta.__tostring = function(self)
	return "Module<" .. rawget(self, "_name") .. ">"
end

local function newNode(name, parent, path)
	local node = setmetatable({ _name = name, _parent = parent, _path = path, _children = {} }, NodeMeta)
	if parent then
		rawget(parent, "_children")[name] = node
	end
	return node
end

local function stripExt(file)
	return file:match("^(.-)%.server%.luau$")
		or file:match("^(.-)%.client%.luau$")
		or file:match("^(.-)%.luau$")
		or file:match("^(.-)%.lua$")
end

local function scan(dir, node)
	local entries = fs.readDir(dir)
	table.sort(entries)
	for _, entry in entries do
		local full = dir .. "/" .. entry
		if fs.isDir(full) then
			local initPath = nil
			for _, candidate in { "init.luau", "init.lua" } do
				if fs.isFile(full .. "/" .. candidate) then
					initPath = full .. "/" .. candidate
				end
			end
			scan(full, newNode(entry, node, initPath))
		elseif entry ~= "init.luau" and entry ~= "init.lua" then
			local name = stripExt(entry)
			if name then
				newNode(name, node, full)
			end
		end
	end
end

local GLOBALS = {
	Instance = roblox.Instance,
	Vector3 = roblox.Vector3,
	Vector2 = roblox.Vector2,
	CFrame = roblox.CFrame,
	Color3 = roblox.Color3,
	Enum = roblox.Enum,
	UDim = roblox.UDim,
	UDim2 = roblox.UDim2,
	Font = roblox.Font,
	ColorSequence = roblox.ColorSequence,
	ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
	NumberSequence = roblox.NumberSequence,
	NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
	NumberRange = roblox.NumberRange,
	BrickColor = roblox.BrickColor,
	PhysicalProperties = roblox.PhysicalProperties,
}

local cache = {}

local function requireNode(node)
	if type(node) ~= "table" or getmetatable(node) ~= NodeMeta then
		error("require() expects a module from the script tree, got " .. tostring(node), 2)
	end
	local cached = cache[node]
	if cached ~= nil then
		return cached.value
	end
	local path = rawget(node, "_path")
	if not path then
		error("Folder " .. rawget(node, "_name") .. " has no init.luau and cannot be required", 2)
	end
	local env = table.clone(GLOBALS)
	env.script = node
	env.require = requireNode
	local chunk = luau.load(fs.readFile(path), { debugName = path, environment = env })
	local value = chunk()
	cache[node] = { value = value }
	return value
end

-- dir 폴더를 Rojo 규칙대로 읽어 루트 노드를 돌려준다
function Loader.tree(dir, name)
	local initPath = fs.isFile(dir .. "/init.luau") and (dir .. "/init.luau") or nil
	local root = newNode(name or dir:match("([^/]+)$"), nil, initPath)
	scan(dir, root)
	return root
end

Loader.require = requireNode
Loader.globals = GLOBALS

return Loader
