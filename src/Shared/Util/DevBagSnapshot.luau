--!strict
local Types = if script then require(script.Parent.Parent.Contracts.Types) else require("../Contracts/Types")

local Snapshot = {}

function Snapshot.key(cells: { [number]: Types.Stack }): string
	local rows = {}
	for index, stack in cells do
		local parts = {}
		for slot, attachment in stack.attachments or {} do
			table.insert(parts, `{slot}:{attachment.id}`)
		end
		table.sort(parts)
		table.insert(
			rows,
			`{index}:{stack.uid}:{stack.count}:{stack.mag}:{stack.lock}:{stack.quest}:{stack.durability}:{table.concat(
				parts,
				","
			)}`
		)
	end
	table.sort(rows)
	return table.concat(rows, "|")
end

return Snapshot
