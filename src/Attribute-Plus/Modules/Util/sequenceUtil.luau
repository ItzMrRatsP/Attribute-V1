local sequenceUtil = {
	MAX_KEYPOINTS = 20,
}

function sequenceUtil.evalNumberSequence(seq: NumberSequence, time: number): (number, number)
	local kps = seq.Keypoints
	local count = #kps
	if count == 0 then return 0, 0 end

	local t = math.clamp(time, 0, 1)
	if t <= kps[1].Time then
		return kps[1].Value, kps[1].Envelope
	elseif t >= kps[count].Time then
		return kps[count].Value, kps[count].Envelope
	end

	for i = 1, count - 1 do
		local a = kps[i]
		local b = kps[i + 1]
		if t >= a.Time and t <= b.Time then
			local span = b.Time - a.Time
			if span <= 1e-6 then
				return a.Value, a.Envelope
			end
			local alpha = (t - a.Time) / span
			local val = a.Value + (b.Value - a.Value) * alpha
			local env = a.Envelope + (b.Envelope - a.Envelope) * alpha
			return val, env
		end
	end

	return kps[count].Value, kps[count].Envelope
end

function sequenceUtil.evalColorSequence(seq: ColorSequence, time: number): Color3
	local kps = seq.Keypoints
	local count = #kps
	if count == 0 then return Color3.new(1, 1, 1) end

	local t = math.clamp(time, 0, 1)
	if t <= kps[1].Time then
		return kps[1].Value
	elseif t >= kps[count].Time then
		return kps[count].Value
	end

	for i = 1, count - 1 do
		local a = kps[i]
		local b = kps[i + 1]
		if t >= a.Time and t <= b.Time then
			local span = b.Time - a.Time
			if span <= 1e-6 then
				return a.Value
			end
			local alpha = (t - a.Time) / span
			return a.Value:Lerp(b.Value, alpha)
		end
	end

	return kps[count].Value
end

function sequenceUtil.getNumberBounds(seq: NumberSequence): (number, number)
	local minVal = 0
	local maxVal = 1
	for _, kp in seq.Keypoints do
		local low = kp.Value - kp.Envelope
		local high = kp.Value + kp.Envelope
		if low < minVal then minVal = low end
		if high > maxVal then maxVal = high end
	end
	if maxVal - minVal < 1e-4 then
		maxVal = minVal + 1
	end
	return minVal, maxVal
end

return sequenceUtil
