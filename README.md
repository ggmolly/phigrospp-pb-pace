# PB pace

[![License](https://img.shields.io/github/license/ggmolly/phigrospp-pb-pace)](LICENSE)

A mod for [Phigros++](https://github.com/ggmolly/PhigrosPlusPlus) that races your best play of a chart: under the score, "+12,340" in gold says how far ahead of it you are after as many notes, "-4,210" in red how far behind, and "PB gone" once the rest of the chart can't make up for it.

![Under the score, +2,514 ahead of the best play, then -12,309 behind it, then PB gone](preview.gif)

## Install

Open the **Mods** tab of the game's settings and pick PB pace in the catalog, or open [this link](phigrospp://install/ggmolly/phigrospp-pb-pace) on the device.

It needs Phigros++ 1.14.0 or newer.

## How it works

Each play keeps its score after each note judged, and the one that becomes your best (or ties it) on a chart, level and set of modifiers is kept in `phigros++/data/ggmolly/phigrospp-pb-pace/`. Until a play has become the best with the mod installed, that chart shows nothing. SKIP over a long intro or after the last note keeps the race going, and the play still counts as a new best.

"PB gone" shows as soon as even a Perfect on every note left would end under the best. With **Restart once the best is out of reach** on, in the mod's own tab of the settings, the song starts again right then.

Nothing shows while a replay is watched or in a play that doesn't count, and nothing in the game's save changes. It hooks no game method, so it works on iOS without JIT.
