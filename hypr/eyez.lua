-- Stronger window transparency control (also works for Chrome/Firefox/etc.).
-- Replaces Omarchy's default SUPER+BACKSPACE "Toggle window transparency".
-- Part of ~/Projects/eyez. Tune opacity/step in ~/Projects/eyez/bin/window-transparency.
--
-- SUPER+BACKSPACE  toggles transparency AND enters an adjust mode where:
--   LEFT  = less transparent        RIGHT = more transparent
--   0     = reset to normal         SUPER+BACKSPACE = toggle again
--   ESC / ENTER / BACKSPACE = leave adjust mode
hl.unbind("SUPER + BACKSPACE")

local function wt_exit()
  hl.dispatch(hl.dsp.submap("reset"))
end
local function wt(action)
  return function() hl.dispatch(hl.dsp.exec_cmd("window-transparency " .. action)) end
end

hl.define_submap("transparency", function()
  hl.bind("LEFT", wt("less"), { description = "Less transparent" })
  hl.bind("RIGHT", wt("more"), { description = "More transparent" })
  hl.bind("0", wt("reset"), { description = "Reset transparency" })
  hl.bind("SUPER + BACKSPACE", wt("toggle"), { description = "Toggle transparency" })
  hl.bind("ESCAPE", wt_exit, { description = "Exit adjust mode" })
  hl.bind("RETURN", wt_exit, { description = "Exit adjust mode" })
  hl.bind("BACKSPACE", wt_exit, { description = "Exit adjust mode" })
end)

o.bind("SUPER + BACKSPACE", "Toggle window transparency", function()
  hl.dispatch(hl.dsp.exec_cmd("window-transparency toggle"))
  hl.dispatch(hl.dsp.submap("transparency"))
end)
