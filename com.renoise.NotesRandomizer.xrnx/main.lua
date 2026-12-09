--[[
  Entry point. Renoise runs this file once every time the tool is (re)loaded.

  Keep it thin and idempotent:
  * Preferences are created here, once. `src/` reads them through
    `renoise.tool().preferences`, so a dev-bridge soft reload (which re-requires
    `src/` without re-running this file) never creates a second document.
  * Behaviour lives in `src/app.lua` and is started with `APP.start()`.
  * The dev bridge in `dev/` is loaded only when present. `just package` strips
    `dev/`, so released builds never reference it.
]]

local bundle_path = renoise.tool().bundle_path
local DEV = io.exists(bundle_path .. "dev/bridge.lua")

-- Find modules in this bundle first: `require "src.x"` loads src/x.lua or
-- src/x/init.lua, whatever the LUA_PATH environment variable says. `just test`
-- uses the same patterns; tests/module_path_test.lua checks that they match.
package.path = bundle_path .. "?.lua;" .. bundle_path .. "?/init.lua;" .. package.path

-- Renoise can reload this tool by itself whenever its window regains focus after
-- a file changed (`_AUTO_RELOAD_DEBUG = true`). It is off here because opening a
-- dialog counts as "regaining focus", which makes `just reload-soft` unreliable;
-- `just reload` does a full reload through OSC instead. Set it to `true` if you
-- edit in an external editor and like alt-tab reloads.

-- Preferences: created once per tool load; Renoise persists them as
-- preferences.xml inside the tool folder.
if not renoise.tool().preferences then
  renoise.tool().preferences = renoise.Document.create "NotesRandomizerPreferences" {
    -- How: Shuffle, Chaos, Custom or a scale name (see src/scales.lua).
    how = "Natural Major",
    -- Key popup index: 1 = C ... 12 = B.
    key = 1,
    -- Custom scale: 12 characters, "1" for each note, C first.
    custom = "000000000000",
    -- Where, one choice per editor (ids from src/scopes.lua).
    where_pattern = "pattern_selection",
    where_phrase = "phrase_selection",
    neighbour = false,
    -- Nearest neighbour direction: 1 = Rand, 2 = Up, 3 = Down.
    neighbour_shift = 1,
    preserve_notes = false,
    preserve_octaves = true,
    octave_min = 0,
    octave_max = 9,
    ignore_muted = false,
  }
end

-- The application module is a deliberate global so the dev bridge can reach it
-- (`APP.dialogs`, `APP.stop()`, `APP.start()`).
APP = require "src.app"
APP.start()

if DEV then
  require("dev.bridge").start()
end
