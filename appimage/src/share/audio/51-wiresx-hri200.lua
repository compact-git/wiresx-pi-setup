-- WIRES-X kit: WIRES-X looks for the HRI-200 audio device by this exact name (WirePlumber 0.4)
-- The HRI-200 must never become the default output/input (browser and system sounds would go to the radio).
table.insert(alsa_monitor.rules, {
  matches = { { { "node.name", "matches", "alsa_*HRI-200*" } } },
  apply_properties = {
    ["node.description"] = "HRI-200 A(CH1) USB Audio codec",
    ["node.nick"] = "HRI-200 A(CH1) USB Audio codec",
    ["priority.session"] = 1,
    ["priority.driver"] = 1,
  },
})
