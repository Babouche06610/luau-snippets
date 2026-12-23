--!strict
--[[
Cleaner: collects what must be cleaned, then cleans it all at once.
The simple cure for memory leaks: one Cleaner per player, or per round.

	local cleaner = Cleaner.new()
	cleaner:Add(part)                               -- will be destroyed
	cleaner:Add(part.Touched:Connect(onTouched))    -- will be disconnected
	cleaner:Add(function() print("bye") end)        -- will be called
	cleaner:Clean()
]]

local Cleaner = {}
Cleaner.__index = Cleaner

function Cleaner.new()
	return setmetatable({ _items = {} :: { any } }, Cleaner)
end

-- Gives the item back, so you can write: local part = cleaner:Add(Instance.new("Part"))
function Cleaner.Add<T>(self: any, item: T): T
	table.insert(self._items, item)
	return item
end

local function clean(item: any)
	local kind = typeof(item)
	if kind == "function" then
		item()
	elseif kind == "thread" then
		if coroutine.status(item) == "suspended" then
			coroutine.close(item)
		end
	elseif kind == "RBXScriptConnection" then
		item:Disconnect()
	elseif kind == "Instance" then
		item:Destroy()
	else
		for _, name in { "Disconnect", "Destroy", "Clean" } do
			local method = item[name]
			if method then
				(method :: any)(item)
				return
			end
		end
		error("Cleaner doesn't know how to clean this " .. kind)
	end
end

-- Last added, first cleaned.
function Cleaner.Clean(self: any)
	while #self._items > 0 do
		clean(table.remove(self._items))
	end
end

return Cleaner
