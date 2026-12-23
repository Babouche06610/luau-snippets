--!strict
--[[
Retry: tries again when something fails, waiting longer each time.
For DataStores, HttpService, and everything that depends on a server.

	local ok, data = Retry(function()
		return store:GetAsync(key)
	end)
	if not ok then
		warn("gave up:", data)
	end
]]

export type Options = { times: number?, wait: number?, sleep: ((number) -> ())? }

return function<T>(action: () -> T, options: Options?): (boolean, T | string)
	local settings: Options = options or {}
	local times = settings.times or 5
	local wait = settings.wait or 1
	local sleep = settings.sleep or (task :: any).wait -- another one is only useful in tests

	local ok: boolean, result: any = false, nil
	for attempt = 1, times do
		ok, result = pcall(action)
		if ok then
			break
		end
		if attempt < times then
			sleep(wait * 2 ^ (attempt - 1)) -- 1, 2, 4, 8 seconds
		end
	end
	return ok, result
end
