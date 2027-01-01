-- pb pace: under the score, how far ahead or behind the best play of the chart (same level and modifiers) the player
-- is after as many notes, or "PB gone" once the rest of the chart can't make up for it

local say = phigrospp.ui.hud("right")

local DIR = phigrospp.root .. "/pb-pace/"
local AHEAD, BEHIND, GONE = { 1, 0.925, 0.627, 1 }, { 0.886, 0.412, 0.427, 1 }, { 0.627, 0.627, 0.627, 1 }

local TAB, SONG = "PB pace", "During a song"
category(SONG, "play", { tab = TAB })
local restartGone = setting("Restart once the best is out of reach", false, { tab = TAB, category = SONG,
  hint = "When Perfects on every note left can't beat it" })

local file -- where the best's curve of the chart, level and modifiers being played is kept, nil when not tracked
local curve -- the play's score after each note judged, nil once a jump went over a note
local target, gone -- the best's curve and whether it can't be beaten any more
local notes, last, jumped -- the chart's, the time of the last one judged and where the song last jumped to

local function commas(n)
  return tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function begin() curve, gone, last, jumped = {}, false, -1, 0 end

local function stop()
  curve = nil
  say()
end

on("song", function(chart)
  file, curve = nil, nil
  if replaying() or not phigrospp.counts() then return end
  file = ("%s%s.%s.%d.json"):format(DIR, chart.id, chart.difficulty, (phigrospp.modifiers.play()))
  notes, target = chart.notes, phigrospp.exists(file) and phigrospp.json.decode(phigrospp.read(file))
  -- 1.3.0 and older kept { ms, score } for each note
  for i, point in ipairs(target or {}) do target[i] = type(point) == "table" and point[2] or point end
  begin()
end)

on("hit", function(hit)
  if not curve or not phigrospp.counts() then return end
  if hit.t < jumped then return stop() end -- the game misses the notes jumped over
  last = math.max(last, hit.t)
  curve[#curve + 1] = hit.score
  if not target or gone then return end
  -- the best score the play can still reach: every note left a Perfect, its combo going on from the current one
  local s = stats()
  local left = notes - s.perfect - s.good - s.bad - s.miss
  local reach = (900000 * (s.perfect + 0.65 * s.good + left) + 100000 * math.max(s.maxcombo, s.combo + left)) / notes
  if math.floor(reach + 0.5) < target[#target] then
    gone = true
    say("PB gone", GONE)
    if restartGone() then after(0, phigrospp.restart) end
    return
  end
  -- a chart updated since may have more notes than the best was played with
  local delta = hit.score - target[math.min(#curve, #target)]
  say((delta < 0 and "-" or "+") .. commas(math.abs(delta)), delta < 0 and BEHIND or AHEAD)
end)

-- over an intro or an ending without notes (SKIP) the race goes on. a jump back to notes already judged brings them
-- back: the play no longer runs like the best did
on("jump", function(t)
  if curve and t <= last then return stop() end
  jumped = t
end)

on("restart", function()
  if not file then return end
  begin()
  say()
end)

-- a best without modifiers is told on the result screen, the play's curve is kept until then
on("best", function()
  if file and curve then phigrospp.write(file, phigrospp.json.encode(curve)) end
end)
