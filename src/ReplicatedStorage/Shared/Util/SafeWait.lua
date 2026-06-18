--!strict

local SafeWait = {}

function SafeWait.Wait(seconds: number): number
	return task.wait(math.max(seconds, 0))
end

return SafeWait
