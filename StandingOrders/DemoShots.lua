-- Dev only, never packaged (the .toc's #@do-not-package@ block; release.ps1 leaves it out and check-zip.js
-- fails if it ships). /so demo shots hides the DEMO marker for listing screenshots, and shows it again;
-- /so demo shots clean also hides the tour panel, for a shot of the window alone. Both stay through step jumps.
local ADDON, ns = ...

function ns.DemoShots(how)
  if not ns.demo then ns.Demo.Start() end
  if how == "clean" then
    ns.demo.shots, ns.demo.noPanel = true, not ns.demo.noPanel
  else
    ns.demo.shots, ns.demo.noPanel = not ns.demo.shots, false
  end
  ns.SO.Refresh() -- the heading drops " dev" in screenshot mode
  ns.Demo.ShowPanel()
  ns.Print("Screenshot mode %s: the DEMO marker is %s, the tour panel %s.", ns.demo.shots and "on" or "off",
    ns.demo.shots and "hidden" or "shown", ns.demo.noPanel and "hidden" or "shown")
end
