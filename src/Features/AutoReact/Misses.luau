local Reactions = require("Features/AutoReact/Reactions")

local ON_TIME = 0.02
local TOO_EARLY = 0.5
local ACCEPTED = 0.05

local Misses = {}

local function ms(seconds)
	return math.floor(seconds * 1000 + 0.5)
end

local REASONS = {
	ignored = function()
		return "This animation is set to Ignore."
	end,
	far = function(p)
		return string.format("They were %d studs away when it started, past the %d studs it should reach.", p.distance, p.range)
	end,
	left = function(p)
		return string.format("They were %d studs away at the marker, past the %d studs it should reach.", p.distance, p.range)
	end,
	outside = function()
		return "You looked outside its hitbox at the marker. Raise Hitbox padding if this keeps happening."
	end,
	stunned = function()
		return "They had just been hit, so w_w expected the attack to be cancelled."
	end,
	group = function(p)
		return string.format('"%s" is not ticked in React to.', p.group)
	end,
	none = function()
		return "It has no marker yet. Add one in the preview, or turn on Learn from damage."
	end,
	unsure = function(p)
		return string.format("Learned from %d hit(s) so far. It reacts once %d match.", p.agree, Reactions.hitsNeeded)
	end,
	learnedOff = function()
		return "React to learned animations is off."
	end,
	guessOff = function()
		return "React to motion guesses is off."
	end,
	facing = function()
		return "They weren't facing you. Raise Facing angle or turn that check off."
	end,
	typing = function()
		return "You were typing, so nothing was pressed."
	end,
	late = function()
		return "w_w noticed this attack too late to press."
	end,
	skill = function()
		return "You were using a skill, and the game won't start a parry until it ends."
	end,
	swinging = function()
		return "You were mid swing, and the game won't start a parry until it ends."
	end,
	cooldown = function()
		return "Your last parry met nothing, so parry was still on cooldown."
	end,
	stun = function()
		return "This one can't be parried, and the game won't let you dash while you're stunned."
	end,
	disabled = function()
		return "The game wouldn't let you act at that moment."
	end
}

local function explainPress(p, now, info)
	local before = now - p.pressedAt
	local press = string.format("%s was pressed %d ms before the hit", p.action, ms(before))

	if p.action == "Parry" and p.breaksParry then
		return "This move goes through parries. Change its marker to Dash."
	end
	if before - info.ping <= ON_TIME then
		return string.format("%s, too late for your %d ms ping. Raise Press early or move the marker earlier.", press, ms(info.ping))
	end
	if before > TOO_EARLY then
		return press .. ", too early. Move the marker later."
	end
	if p.action == "Parry" and info.parrySeen and info.parryAt < p.pressedAt - ACCEPTED then
		return press .. ", but the game didn't start a parry. You may have been mid swing, using a skill or on cooldown."
	end

	return press .. ", which should be in time. It may have been on cooldown, or this attack can't be stopped that way."
end

function Misses.blocked(before, early, info)
	local press = string.format("You only blocked: parry was pressed %d ms before the hit", ms(before))
	if before - info.ping <= ON_TIME then
		return string.format("%s, too late for your %d ms ping. Raise Press early or move the marker earlier.", press, ms(info.ping))
	end
	if early then
		return press .. ", too early. Move the marker later."
	end
	if info.parrySeen and info.parryAt < info.pressedAt - ACCEPTED then
		return press .. ", but the game didn't start a parry. You may have been mid swing, using a skill or on cooldown."
	end

	return press .. ", which should be in time. Parry may have been on cooldown."
end

function Misses.explain(p, now, position, info)
	if p.pressedAt then
		return explainPress(p, now, info)
	end

	local reason = REASONS[p.reason]
	if reason then
		return reason(p)
	end
	if p.markerAt then
		return string.format("It hit at %.2fs, before the marker at %.2fs. Move the marker earlier.", position, p.markerAt)
	end

	return "w_w had no time to react to it."
end

return Misses
