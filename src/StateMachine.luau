--!strict
--[[
StateMachine: for anything that is always in exactly one state: a round, a
monster, a door. Impossible jumps are refused instead of making strange bugs.

	local round = StateMachine.new("Waiting", {
		Waiting = { to = { "Playing" } },
		Playing = { to = { "Ended" }, enter = function() print("go!") end },
		Ended = { to = { "Waiting" } },
	})
	round:Go("Playing")   --> go!
	round:Go("Waiting")   --> error: can't go from Playing to Waiting
]]

export type State = { to: { string }, enter: ((from: string) -> ())?, leave: ((to: string) -> ())? }

local StateMachine = {}
StateMachine.__index = StateMachine

function StateMachine.new(first: string, states: { [string]: State })
	assert(states[first], "unknown state: " .. first)
	for name, state in states do
		for _, target in state.to do
			assert(states[target], `{name} leads to an unknown state: {target}`)
		end
	end
	return setmetatable({ State = first, _states = states }, StateMachine)
end

function StateMachine.Can(self: any, state: string): boolean
	return table.find(self._states[self.State].to, state) ~= nil
end

function StateMachine.Go(self: any, state: string)
	local from = self.State
	if not self:Can(state) then
		error(`can't go from {from} to {state}`, 2)
	end
	local old: State, new: State = self._states[from], self._states[state]
	if old.leave then
		old.leave(state)
	end
	self.State = state
	if new.enter then
		new.enter(from)
	end
end

return StateMachine
