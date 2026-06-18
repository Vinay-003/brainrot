# Roll for Brainrot — Manual Test Plan

## Setup

1. Serve the project with `rojo serve`
2. Open the place in Roblox Studio
3. Start a playtest with 1+ clients (Test → Start, or Clients & Players → Start 2 clients for multi-player tests)
4. Open the Output window (View → Output) to watch for errors

---

### 1. New player joins and receives default data

**Steps:**
- Start a single-client playtest
- Open the Developer Console (F9) or watch Output

**Expected:**
- Player spawns on the green spawn pad
- No errors in Output
- Coins display shows "Coins: 0"
- Gems display shows "Gems: 0"
- Zone label shows "Zone: Meme Meadow"

---

### 2. Player can roll a character

**Steps:**
- Click the red "ROLL" button

**Expected:**
- Button text changes to "ROLLING..." briefly
- Roll result popup appears showing character name, rarity, and coins/sec
- Coins remain at 0 (rolling does not cost coins)
- No errors in Output

---

### 3. Roll cooldown prevents spam

**Steps:**
- Click ROLL
- Wait for button to re-enable (about 1 second)
- Click ROLL again immediately
- Click ROLL a third time rapidly

**Expected:**
- First roll succeeds (popup appears)
- Second roll may succeed if cooldown has passed, or show notification "Rolling too fast"
- Rapid third click shows "Rolling too fast" notification
- Button never gets stuck disabled

---

### 4. Inventory fills according to storage limit

**Steps:**
- Roll 30+ times to fill inventory
- Open inventory with the INVENTORY button

**Expected:**
- Storage label shows count like "30 / 30" at default limit
- After filling, further rolls show "Inventory full" notification
- Characters appear as cards in the inventory grid
- Each card shows name, rarity, and coins/sec

---

### 5. Player can equip owned character

**Steps:**
- Open inventory
- Click "EQUIP" on a character card

**Expected:**
- Button text changes to "UNEQUIP"
- No error notification
- Inventory refreshes cleanly

---

### 6. Player cannot equip fake Uid

**Steps:**
- Open Developer Console
- Run in the command bar: `game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("RequestEquip"):InvokeServer("fake_uid_123")`

**Expected:**
- Returns `{ Success = false, Error = "Item not found" }`
- No crash on server or client
- No change to inventory/equipped state

---

### 7. Equipped characters generate coins

**Steps:**
- Equip at least one character
- Wait 2–3 seconds

**Expected:**
- Coins counter increases over time
- Each equipped character's CPS is added per second
- Coins update in real time via CoinsUpdated event

---

### 8. Player can buy Luck upgrade if they have coins

**Steps:**
- Equip high-CPS characters and wait to accumulate at least 250 coins (cost of Luck level 1)
- Open Shop with the SHOP button
- Click "BUY" next to Luck

**Expected:**
- Notification: "Luck upgraded!"
- Shop refreshes showing Luck level 1 / 20
- Coins decrease by 250

---

### 9. Player cannot buy upgrade without coins

**Steps:**
- Spend all coins (or start fresh with 0 coins)
- Open Shop
- Click "BUY" on any upgrade

**Expected:**
- Notification: "Not enough coins" (or "Purchase failed")
- Level and coins remain unchanged
- No crash

---

### 10. Player can unlock Zone2 after enough coins

**Steps:**
- Accumulate 10,000 coins
- Walk to the Zone2 gate near the zone platforms (north-west area)
- Approach the gate until the ProximityPrompt appears
- Press E (or tap on mobile) to activate

**Expected:**
- Notification: "Zone unlocked!"
- Zone2 is now available for use
- Coins decrease by 10,000

---

### 11. Player can touch Zone2 pad after unlocking and CurrentZone changes

**Steps:**
- After unlocking Zone2, walk onto the yellow Zone2 platform (position -35, 1, -80)

**Expected:**
- Notification: "Switched to Snack Desert"
- Zone label in HUD updates to "Zone: Snack Desert"
- Subsequent rolls use Zone2's improved multipliers

---

### 12. Player data saves and reloads

**Steps:**
- Play for a while: roll characters, equip, buy upgrades, unlock a zone
- Note your coins, inventory count, equipped items, and upgrades
- Stop the playtest
- Start a new playtest

**Expected:**
- Player data is restored:
  - Coins match last known value
  - Inventory contains previously rolled characters
  - Equipped items are restored
  - Upgrades (Luck/RollSpeed/Storage levels) are restored
  - Unlocked zones are restored

---

### 13. Two players can roll independently

**Steps:**
- Start playtest with 2 clients
- On Client 1, roll 3 times
- On Client 2, roll 5 times

**Expected:**
- Each client sees their own roll results
- Each client has independent cooldowns
- Each client has independent inventory
- No cross-contamination of data
- No errors in Output

---

### 14. Client cannot directly set coins

**Steps:**
- Open Developer Console on the client
- Run in command bar:
  `local plr = game:GetService("Players").LocalPlayer; game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CoinsUpdated"):FireServer(999999)`

**Expected:**
- Coins do NOT change
- If the server errors, it should only warn, not crash
- The player cannot cheat coins

---

### 15. No errors in Output after 5 minutes of playtest

**Steps:**
- Start a single-client playtest
- For 5 minutes, exercise all features:
  - Roll repeatedly
  - Open/close inventory
  - Equip/unequip characters
  - Open/close shop
  - Walk on zone pads
  - Try to unlock zones with insufficient coins

**Expected:**
- Output window shows no errors (warnings from intentional validation like "Rolling too fast" are acceptable)
- No script runtime errors

---

### 16. Map generates only under Workspace.GeneratedMap

**Steps:**
- Start playtest
- Examine the Workspace hierarchy

**Expected:**
- A folder named "GeneratedMap" exists under Workspace
- All map parts (baseplate, platforms, walls, NPCs, statues, signs) are children of GeneratedMap
- No unrelated Workspace contents are destroyed
- If the playtest is stopped and restarted, GeneratedMap is cleared and recreated cleanly

---

### 17. Inventory UI opens and equips/unequips without client errors

**Steps:**
- Click INVENTORY button to open
- Click EQUIP on a card
- Wait for refresh
- Click UNEQUIP on the same card

**Expected:**
- Inventory frame opens/closes smoothly
- Equip button toggles to UNEQUIP
- Unequip toggles back to EQUIP
- No client script errors

---

### 18. Shop UI opens and buys upgrades without client errors

**Steps:**
- Click SHOP button to open
- Verify upgrade rows display correctly (name, level, cost, BUY button)
- If you have coins, click BUY on an upgrade
- Observe refresh

**Expected:**
- Shop frame opens/closes smoothly
- Upgrade information is displayed correctly
- After buying, the level and cost update
- No client script errors

---

### 19. Locked zone touch does not switch current zone

**Steps:**
- Without unlocking Zone2, Zone3, or Zone4
- Walk onto the Zone2 pad (yellow, at -35, 1, -80)

**Expected:**
- Zone label remains "Zone: Meme Meadow"
- No "Switched to..." notification
- No error in Output

---

### 20. Server shuts down and BindToClose saves all data

**Steps:**
- Play for a while with modifications (rolled characters, earned coins, bought upgrades)
- Stop the playtest abruptly (click Stop in Studio)

**Expected:**
- The BindToClose handler fires DataService.SaveAll()
- On next playtest, data from before the shutdown is restored
- No data loss from the last session
