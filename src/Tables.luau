--!strict
--[[
Tables: what the table library forgot.

	Tables.copy(t)                      -- a full copy, inner tables included
	Tables.fill(saved, DEFAULTS)        -- adds what is missing: for old player saves
	Tables.equal(a, b)                  -- same content?
	Tables.map / filter / find / shuffle / keys / count
]]

local Tables = {}

function Tables.copy<T>(value: T): T
	if type(value) ~= "table" then
		return value :: any
	end
	local new = {}
	for key, inner in value :: any do
		new[key] = Tables.copy(inner)
	end
	return new :: any
end

-- Changes `target` and gives it back. What the player already has is never touched.
function Tables.fill(target: any, defaults: any): any
	for key, default in defaults do
		if target[key] == nil then
			target[key] = Tables.copy(default)
		elseif type(target[key]) == "table" and type(default) == "table" then
			Tables.fill(target[key], default)
		end
	end
	return target
end

function Tables.equal(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for key, value in a do
		if not Tables.equal(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

function Tables.map<T, U>(list: { T }, change: (T, number) -> U): { U }
	local new = table.create(#list)
	for i, value in ipairs(list) do
		new[i] = change(value, i)
	end
	return new
end

function Tables.filter<T>(list: { T }, keep: (T, number) -> boolean): { T }
	local new = {}
	for i, value in ipairs(list) do
		if keep(value, i) then
			table.insert(new, value)
		end
	end
	return new
end

function Tables.find<T>(list: { T }, wanted: (T) -> boolean): (T?, number?)
	for i, value in ipairs(list) do
		if wanted(value) then
			return value, i
		end
	end
	return nil, nil
end

-- A new list in random order. Every order has the same chance.
function Tables.shuffle<T>(list: { T }): { T }
	local new = table.clone(list)
	for i = #new, 2, -1 do
		local j = math.random(i)
		new[i], new[j] = new[j], new[i]
	end
	return new
end

function Tables.keys<K>(t: { [K]: any }): { K }
	local keys = {}
	for key in t do
		table.insert(keys, key)
	end
	return keys
end

-- # does not count dictionaries. This does.
function Tables.count(t: { [any]: any }): number
	local count = 0
	for _ in t do
		count += 1
	end
	return count
end

return Tables
