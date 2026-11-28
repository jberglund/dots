-- Migrated to Rex from kitty and Ghostty configs
-- cmd+k: kept as session picker (session.switch) per user choice

-- kitty: cmd+9 -> go to tab 9 (replaces Rex default: go to last tab)
rex.bind("cmd+9", "client.tab.goto", { index = 9 })

-- kitty: cmd+right -> next tab (replaces Rex default: shell end-of-line)
rex.bind("cmd+right", "client.tab.next")

-- kitty: cmd+left -> previous tab (replaces Rex default: shell start-of-line)
rex.bind("cmd+left", "client.tab.previous")
