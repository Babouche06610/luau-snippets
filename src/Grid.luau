--!strict
--[[
Grid: positions on a grid, and the shortest path between two squares.
For building systems, tower defense and board games.

	local grid = Grid.new(10, 10)
	grid:Block(5, 5)
	local path = grid:Path(1, 1, 10, 10)   --> { {x=1,y=1}, ... } or nil
	Grid.snap(17.3, 4)                     --> 16, the closest multiple of 4
]]

export type Square = { x: number, y: number }

local Grid = {}
Grid.__index = Grid

function Grid.new(width: number, height: number)
	return setmetatable({ Width = width, Height = height, _blocked = {} :: { [number]: boolean } }, Grid)
end

function Grid.snap(value: number, size: number): number
	return math.floor(value / size + 0.5) * size
end

local function index(self: any, x: number, y: number): number
	return (y - 1) * self.Width + x
end

function Grid.Block(self: any, x: number, y: number, blocked: boolean?)
	self._blocked[index(self, x, y)] = blocked ~= false
end

function Grid.IsFree(self: any, x: number, y: number): boolean
	return x >= 1 and y >= 1 and x <= self.Width and y <= self.Height and not self._blocked[index(self, x, y)]
end

-- Spreads like water from the start, so the first time it touches the end is the shortest way.
function Grid.Path(self: any, x1: number, y1: number, x2: number, y2: number): { Square }?
	if not (self:IsFree(x1, y1) and self:IsFree(x2, y2)) then
		return nil
	end
	local queue: { Square } = { { x = x1, y = y1 } }
	local from: { [number]: Square | false } = { [index(self, x1, y1)] = false }
	local at = 1
	while queue[at] do
		local here = queue[at]
		at += 1
		if here.x == x2 and here.y == y2 then
			local path = {}
			local step: Square | false = here
			while step do
				table.insert(path, 1, step)
				step = from[index(self, step.x, step.y)]
			end
			return path
		end
		for _, move in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local x, y = here.x + move[1], here.y + move[2]
			if self:IsFree(x, y) and from[index(self, x, y)] == nil then
				from[index(self, x, y)] = here
				table.insert(queue, { x = x, y = y })
			end
		end
	end
	return nil
end

return Grid
