local Connection = {}
Connection.__index = Connection

function Connection:Disconnect()
	if not self.Connected then
		return
	end

	self.Connected = false
	self._signal._handlers[self] = nil
end

Connection.Destroy = Connection.Disconnect

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_handlers = {} 
	}, Signal)
end

function Signal.is(value)
	return getmetatable(value) == Signal
end

function Signal:Connect(fn)
	local connection = setmetatable({
		Connected = true, 
		_signal = self, 
		_fn = fn
	}, Connection)

	self._handlers[connection] = true
	return connection
end

function Signal:Once(fn)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		fn(...)
	end)

	return connection
end

function Signal:Wait()
	local thread = coroutine.running()
	self:Once(function(...)
		task.spawn(thread, ...)
	end)

	return coroutine.yield()
end

function Signal:Fire(...)
	for connection in pairs(self._handlers) do
		if connection.Connected then
			local ok, err = pcall(connection._fn, ...)
			if not ok then
				warn(err)
			end
		end
	end
end

function Signal:DisconnectAll()
	for connection in pairs(self._handlers) do
		connection.Connected = false
	end
	
	table.clear(self._handlers)
end

Signal.Destroy = Signal.DisconnectAll

return Signal
