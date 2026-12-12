-- Dev only, never packaged (the .toc's #@do-not-package@ block; release.ps1 leaves it out and check-zip.js
-- fails if it ships): /so demo shots hides the DEMO marker for listing screenshots, and shows it again.
local ADDON, ns = ...

function ns.DemoShots()
  if not ns.demo then ns.Demo.Start() end
  ns.demo.shots = not ns.demo.shots
  ns.UpdateMarkers()
  ns.Print("Screenshot mode %s: the DEMO marker is %s.", ns.demo.shots and "on" or "off", ns.demo.shots and "hidden" or "shown")
end
