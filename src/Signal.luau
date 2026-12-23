--!strict
--[[
Signal: your own events. Lets scripts talk without knowing each other.

	local scored = Signal.new()
	local connection = scored:Connect(function(player, points)
		print(player, points)
	end)
	scored:Fire("Ada", 10)
	connection:Disconnect()
]]

type Callback = (...any) -> ()
export type Connection = { Connected: boolean, Disconnect: (self: Connection) -> () }

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _listeners = {} :: { [Connection]: Callback }, _order = {} :: { Connection } }, Signal)
end

function Signal.Connect(self: any, callback: Callback): Connection
	local connection = { Connected = true } :: any
	function connection.Disconnect()
		if not connection.Connected then
			return
		end
		connection.Connected = false
		self._listeners[connection] = nil
		table.remove(self._order, table.find(self._order, connection))
	end
	self._listeners[connection] = callback
	table.insert(self._order, connection)
	return connection
end

-- Runs the function the first time only.
function Signal.Once(self: any, callback: Callback): Connection
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		callback(...)
	end)
	return connection
end

-- A listener that crashes does not stop the others.
function Signal.Fire(self: any, ...: any)
	for _, connection in table.clone(self._order) do -- a copy: listeners may disconnect meanwhile
		local callback = self._listeners[connection]
		if callback then
			local thread = coroutine.create(callback)
			local ok, message = coroutine.resume(thread, ...)
			if not ok then
				warn(debug.traceback(thread, tostring(message)))
			end
		end
	end
end

function Signal.DisconnectAll(self: any)
	for _, connection in table.clone(self._order) do
		connection:Disconnect()
	end
end

return Signal
