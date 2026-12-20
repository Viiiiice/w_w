local Trove = {}
Trove.__index = Trove

local function cleanup(item, method)
	if method then
		item[method](item)
	elseif type(item) == "function" then
		item()
	elseif type(item) == "thread" then
		if coroutine.status(item) ~= "dead" then
			task.cancel(item)
		end
	elseif typeof(item) == "RBXScriptConnection" then
		item:Disconnect()
	elseif typeof(item) == "Instance" then
		item:Destroy()
	elseif type(item) == "table" then
		if item.Destroy then
			item:Destroy()
		elseif item.Clean then
			item:Clean()
		elseif item.Disconnect then
			item:Disconnect()
		end
	end
end

function Trove.new()
	return setmetatable({
		_tasks = {}, 
		_keyed = {}, 
		_cleaning = false 
	}, Trove)
end

function Trove.is(value)
	return getmetatable(value) == Trove
end

function Trove:Add(item, method)
	if self._cleaning then
		task.defer(cleanup, item, method)
		return item
	end

	table.insert(self._tasks, {
		item, method
	})
	
	return item
end

function Trove:Connect(signal, handler)
	return self:Add(signal:Connect(handler))
end

function Trove:Once(signal, handler)
	return self:Add(signal:Once(handler))
end

function Trove:BindToRenderStep(name, priority, handler)
	local RunService = game:GetService("RunService")
	RunService:BindToRenderStep(name, priority, handler)
	self:Add(function()
		RunService:UnbindFromRenderStep(name)
	end)
end

function Trove:Spawn(fn, ...)
	return self:Add(task.spawn(fn, ...))
end

function Trove:Delay(seconds, fn, ...)
	return self:Add(task.delay(seconds, fn, ...))
end

function Trove:Extend()
	return self:Add(Trove.new())
end

function Trove:Set(key, item, method)
	local old = self._keyed[key]
	self._keyed[key] = nil
	if old then
		pcall(cleanup, old[1], old[2])
	end
	if item ~= nil then
		if self._cleaning then
			task.defer(cleanup, item, method)
		else
			self._keyed[key] = {
				item, method
			}
		end
	end
	return item
end

function Trove:Get(key)
	local entry = self._keyed[key]
	return entry and entry[1]
end

function Trove:Remove(item, keep)
	for i = #self._tasks, 1, -1 do
		local entry = self._tasks[i]
		if entry[1] == item then
			table.remove(self._tasks, i)
			if not keep then
				pcall(cleanup, entry[1], entry[2])
			end
			return true
		end
	end
	return false
end

function Trove:AttachToInstance(instance)
	return self:Add(instance.Destroying:Connect(function()
		self:Clean()
	end))
end

function Trove:Count()
	local count = #self._tasks
	for _ in pairs(self._keyed) do
		count += 1
	end
	return count
end

function Trove:Clean()
	if self._cleaning then
		return
	end
	self._cleaning = true

	local keyed = self._keyed
	self._keyed = {}
	for _, entry in pairs(keyed) do
		local ok, err = pcall(cleanup, entry[1], entry[2])
		if not ok then
			warn("[Trove] cleanup failed:", err)
		end
	end

	local tasks = self._tasks
	self._tasks = {}
	for i = #tasks, 1, -1 do
		local ok, err = pcall(cleanup, tasks[i][1], tasks[i][2])
		if not ok then
			warn("[Trove] cleanup failed:", err)
		end
	end

	self._cleaning = false
end

Trove.Destroy = Trove.Clean

return Trove
