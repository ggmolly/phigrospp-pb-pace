-- pb pace: under the score, how far ahead or behind the best play of the chart (same level and modifiers) the player
-- is at the same song time, or "PB gone" once the rest of the chart can't make up for it

local ui, IO = phigrospp.ui, CS.System.IO

local DIR = phigrospp.root .. "/pb-pace/"
local AHEAD, BEHIND, GONE = { 1, 0.925, 0.627, 1 }, { 0.886, 0.412, 0.427, 1 }, { 0.627, 0.627, 0.627, 1 }

local TAB, SONG = "PB pace", "During a song"
category(SONG, "play", { tab = TAB })
local restartGone = setting("Restart once the best is out of reach", false, { tab = TAB, category = SONG,
  hint = "When Perfects on every note left can't beat it" })

IO.Directory.CreateDirectory(DIR)

local file -- where the best's curve of the chart, level and modifiers being played is kept, nil when not tracked
local curve -- the play's score by song time, { { ms, score }... }, nil once it jumped
local target, at, gone -- the best's curve, its last point passed and whether it can't be beaten any more
local notes, label

local function commas(n)
  return tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function show(text, colour)
  label.text, label.color = text, colour
end

on("song", function(chart)
  file, curve, label = nil, nil, nil
  if replaying() or not phigrospp.counts() then return end
  file = ("%s%s.%s.%d.json"):format(DIR, chart.id, chart.difficulty, (phigrospp.modifiers.play()))
  notes, curve, at, gone = chart.notes, {}, 0, false
  target = IO.File.Exists(file) and phigrospp.json.decode(phigrospp.read(file))
  if not target then return end
  local Screen = CS.UnityEngine.Screen
  local u = Screen.height / 1080
  local canvas = ui.overlay("pb-pace", 32000).transform
  label = ui.text(canvas, "pb-pace-label", ui.scoreFont(), { Screen.width - 46 * u, 920 * u }, { 0, 0 }, 28 * u, 5)
end)

on("hit", function(hit)
  if not curve or not phigrospp.counts() then return end
  local ms = math.floor(phigrospp.time() * 1000 + 0.5)
  curve[#curve + 1] = { ms, hit.score }
  if not label or gone then return end
  -- the best score the play can still reach: every note left a Perfect, its combo going on from the current one
  local s = stats()
  local left = notes - s.perfect - s.good - s.bad - s.miss
  local reach = (900000 * (s.perfect + 0.65 * s.good + left) + 100000 * math.max(s.maxcombo, s.combo + left)) / notes
  if math.floor(reach + 0.5) < target[#target][2] then
    gone = true
    show("PB gone", GONE)
    if restartGone() then after(0, phigrospp.restart) end
    return
  end
  while target[at + 1] and target[at + 1][1] <= ms do at = at + 1 end
  local delta = hit.score - (at > 0 and target[at][2] or 0)
  show((delta < 0 and "-" or "+") .. commas(math.abs(delta)), delta < 0 and BEHIND or AHEAD)
end)

-- a jump leaves notes unjudged or judged by the game, the play no longer runs like the best did
on("jump", function()
  curve = nil
  if label then label.text = "" end
end)

on("restart", function()
  if not file then return end
  curve, at, gone = {}, 0, false
  if label then label.text = "" end
end)

-- the pause menu blurs the game's own texts, this one would stay sharp over it
on("pause", function() if label then label.enabled = false end end)
on("resume", function() if label then label.enabled = true end end)

-- a best without modifiers is told on the result screen, the play's curve is kept until then
on("best", function()
  if file and curve then phigrospp.write(file, phigrospp.json.encode(curve)) end
end)
