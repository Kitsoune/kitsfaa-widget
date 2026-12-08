# ✦ Fish an Anime RNG · Release v5.0

The biggest update so far: safer, more reliable, Discord notifications and fifteen new themes. Everything you already use (shops, ability, setup, themes) is used the same way.

## 🛡 Robux pop-up guard
* Before each click of a shop visit or a rebirth, the macro checks whether Roblox's Robux purchase window is open.
* If it is, every click stops at once and the window is closed with its X. **Buy is never clicked.** If it cannot be closed, the macro pauses and tells you.
* Rebirth: if the Robux "skip" window still opens, it is closed and the rebirth menu is closed too.

## ⚡ Real ability timer and smarter rebirth
* **The ability timer is read on screen.** The widget shows the real time left on the ability button (`[2m 47s]`), and the macro presses the key at the end. Nothing to change when an ability has another cooldown. The cooldown in Setup is now only a backup, used when the timer cannot be read (mostly below 1080p).
* **Auto rebirth goes as soon as you have enough cash**, not every 60 minutes. The macro opens the rebirth menu once after each start to read the price, then reads your Cash at the bottom left. It waits for the price plus one on its last digit (price $603Sx: at $604Sx, $11.4Sx: at $11.5Sx), because the game can hide decimals.
* When the cash is too low, nothing is clicked, so the Robux "skip" window does not open. This also applies to **F9**. The price and the cash are read again before the click, and the cash is checked after it.
* The next price is read right after each rebirth, so rebirths can follow each other quickly after a sacrifice.
* If the game refuses the rebirth, or the price cannot be read, the macro tries again 5 minutes later. If the cash cannot be read, it goes back to one try every 60 minutes.

## 🛒 Shops, rebirth and cutscenes
* **Fix: "SHOP DID NOT OPEN" could block the shops for hours.** A cutscene or a flashing event could be taken for the open shop. The mouse wheel then zoomed the camera in, and the next visits failed too. The macro now waits to see the shop itself (its red cross or its text) before it scrolls or clicks.
* **Fix: the rebirth menu could stay open under the shop.** When the Robux window appeared during a rebirth, it was closed but the rebirth menu was not. Both are closed now, even when the Robux window appears late.
* Before each shop visit or rebirth, any menu left open is closed with its red cross, wherever it is on screen. This also closes a menu you opened yourself.
* If the shop does not open, the macro tries up to 6 times (long enough for a God cutscene), and resets the camera zoom before the 5th try.
* If the shop disappears during a visit, nothing is clicked. The macro waits up to 30 s for it to come back. It also checks that the shop is closed after the visit, and once more 25 s later.
* After a failed visit, the widget goes back to its normal status. Two failed visits in a row send one Discord alert.

## 🔁 Auto rejoin
* Disconnects and crashes are noticed from Roblox's own log files, then confirmed by seeing the **Disconnected** screen twice in a row, so being in game is never mistaken for a disconnect.
* The macro presses **Reconnect** first. If that is not enough, it restarts Roblox on the same game or on your private server (**⚙ SETUP → 🔁 Rejoin server**).
* Retries after 20, 45 and 90 s, and pauses after 5 rejoins in 30 minutes. Leaving the game by hand is never treated as a disconnect.
* After a rejoin the character is back at spawn: Click to Fish brings it back to the water. Stand next to the shop NPC again for the shops.

## 🎃 Hallows Eve and other events
* The event character key is held a little longer, after Roblox has had time to take the focus, so lag no longer swallows it.
* **Fix:** the event character could stay out after the event, even though Discord said it was put away. Starting the macro during the event could press the key twice, so the macro got it backwards and took the character out at the end. Only one press can happen at a time now.
* The macro now finds the selected slot by its blue border, even when the slots move because a character mutated. It checks before and after each press, and for a minute after the event. **There is nothing to record any more:** the "Event character slot" step is gone from Setup.
* Nothing is pressed on a single unclear frame or while the hotbar is hidden (catch animation, menu).
* Discord says what was really seen: put away (checked on the hotbar), not put away yet, macro paused, or hotbar not readable. If the character is still out after a minute, you get a warning.
* The banner is only read again when it changes on screen, so the text reader no longer runs every few seconds for nothing.
* **Hallows Eve on the orange Halloween map:** the text reader could not read the title there and misread DRACULA. The macro now also recognises the "be Turned into a DRACULA" sentence, and when a banner is visible but unclear, it compares the shape of the title with the real Hallows' Eve title.
* **Fix: Hallows Eve could be missed for the whole event when the camera did not move.** The text reader had to read DRACULA, or the title shape had to match, which depends on what is behind the title. The macro now recognises "be Turned into". On 131 real screenshots, it finds Hallows Eve in 130 (59 before). An unclear banner is also read again at each check.
* **Fix:** the list of catches ("Caught … [Dracula]!", "Halloween Pack") and the [BLOOD] name tag could be taken for an event. The text of a real banner is now needed first.
* **Fix:** Lunar and Thunder were shown as Sub Zero, Lucrative Realization as Hell's Gates, Slime Rain as Slime Shower. Party and Dreamspace are now recognised by their sentence.
* **Fix:** text from another window in front of Roblox (a chat, a web page) could be taken for an event. The banner is now read from the Roblox window itself, not from the screen.
* **Fix:** Blood and Nightmare are no longer used to spot Hell's Gates, because the Hallows Eve banner lists them too.
* **Fix:** Heaven's Collide, Blizzard and Sub Zero were shown and announced as Hell's Gates. Hell's Gates now needs its full title ("Gates") or its falling stars. Forgotten Ruins and Starfall are recognised by their sentence (their title font cannot be read), Blizzard by "Holding can get Frozen", Sub Zero by "can get Frozen". The event name stays on the widget 8 s after the banner is gone instead of 20 s.
* Hell's Gates, Slime Rain and the other events are shown on the widget (🔥 HELL'S GATES) and written to the log. They never make the character come out.

## 📸 Event screenshots
* During Hallows Eve and Hell's Gates, the macro keeps the last 150 screenshots of the Roblox window in the `captures` folder (one every 3 s, about 300 KB each). They show the hotbar, the mutation tags and the falling stars, so the next updates can learn to read them. Turn it off in **⚙ SETUP → 🔧 Options**.

## 🎨 Fifteen new themes
Each theme uses a published colour palette of its series and detailed, shaded objects (no character, no logo):

| Theme | Colours and objects |
| :--- | :--- |
| **Grand Line** (One Piece) | Ocean blues and gold, a ship's wheel, an anchor with its rope, a rope border, a compass rose |
| **Kessoku Band** (Bocchi the Rock!) | Pink, yellow, blue and red, an electric guitar, guitar picks, an equalizer, a cardboard box |
| **Unit-01** (Evangelion) | Purple, green and orange, a hexagon field, warning stripes, sync gauges, HUD brackets |
| **Hidden Leaf** (Naruto) | Orange and navy, a spiral, a kunai with a wrapped grip and a paper tag, a shuriken, a scroll, leaves |
| **Water Breathing** (Demon Slayer) | Green and black checks, a katana with a wavy temper line, breaking waves, wave pattern, wisteria |
| **Cursed Energy** (Jujutsu Kaisen) | Blue flames, sealing talismans, faint ritual circles, sparks |
| **The Walls** (Attack on Titan) | A stone wall, steel blades, gas canisters, grappling wires, steam |
| **Moon Prism** (Sailor Moon) | A golden crescent with a pink heart, twisted ribbons, sparkles, hearts |
| **Saiyan Aura** (Dragon Ball) | A golden flame aura, blue lightning, a glowing energy ball, a golden cloud |
| **Chainsaw** (Chainsaw Man) | A chainsaw with its orange engine, a chain border with teeth, a saw blade, splatters |
| **Shinigami Notebook** (Death Note) | A black notebook with silver corners, a quill, a red apple, gothic corners, ruled lines |
| **Mage's Journey** (Frieren) | Glowing magic circles, a staff with a red gem, small blue flowers, light motes |
| **Crows on Court** (Haikyuu!!) | Orange and black, crow feathers, a shaded volleyball, a net |
| **Secret Family** (Spy x Family) | Sage and pink, peanuts, star medals, a magnifying glass |
| **Twilight Comet** (Your Name) | A twilight sky, comets with two-colour tails, a braided cord, a shrine gate |

Pick one in **⚙ SETUP → 🎨 Widget theme**.

## 🔔 Discord notifications
* Paste a Discord webhook link in **⚙ SETUP → 💬 Discord notifications** to get a message when Hallows Eve starts or ends, Hell's Gates, Forgotten Ruins, Abyss or Starfall starts (once per event), the connection is lost or back, a Robux pop-up is closed, the shop fails to open twice in a row, the macro pauses or an unexpected error happens.
* Leave the link empty to turn it off. Only real Discord webhook links are accepted.

## 🩺 Diagnostics and logs
* Click the status line of the widget (or **⚙ SETUP → 🩺**) to see what the macro reads right now: Roblox window, Robux pop-up, Disconnected screen, Auto Fish, Click to Fish, ability button and its timer, cash and rebirth price, event character, connection, current event. The same report goes to `macro.log`.
* `macro.log` is moved to `macro.old.log` past 2 MB. Unexpected errors are written there instead of stopping the macro with a pop-up.
* An action stuck for more than 3 minutes is cancelled by itself.
* Before each click, the macro checks that Roblox is still the active window. If another window took the focus, the action stops instead of clicking in it.
* The update check also runs every 3 hours while the macro is paused (each new version is offered once).

## 📦 Download

**[FAA-Macro-v5.0.zip](FAA-Macro-v5.0.zip)**: unzip anywhere, then double-click `START_MACRO.bat` (it installs AutoHotkey v2 if needed). If you already have v4.4 or later, the macro offers to update itself on launch.
