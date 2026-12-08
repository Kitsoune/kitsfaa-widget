# Fish an Anime RNG (FAA) Macro & HUD Widget v5.0

AutoHotkey v2 macro for the Roblox game **Fish an Anime RNG**, by **KITS Progress Inc.** A single version runs on any screen (desktop, laptop, any resolution): you record your own buttons once, in game.

| **Nino Nakano** | **Celestia Ludenberg** | **Tokyo Ghoul · Kaneki** |
| :---: | :---: | :---: |
| ![Nino Nakano](assets/themes/nino/widget_full_preview.png) | ![Celestia Ludenberg](assets/themes/celestia/widget_full_preview.png) | ![Tokyo Ghoul · Kaneki](assets/themes/kaneki/widget_full_preview.png) |
| **Grand Line (One Piece)** | **Kessoku Band (Bocchi the Rock!)** | **Unit-01 (Evangelion)** |
| ![Grand Line (One Piece)](assets/themes/grandline/widget_full_preview.png) | ![Kessoku Band (Bocchi the Rock!)](assets/themes/kessoku/widget_full_preview.png) | ![Unit-01 (Evangelion)](assets/themes/unit01/widget_full_preview.png) |
| **Hidden Leaf (Naruto)** | **Water Breathing (Demon Slayer)** | **Cursed Energy (Jujutsu Kaisen)** |
| ![Hidden Leaf (Naruto)](assets/themes/leaf/widget_full_preview.png) | ![Water Breathing (Demon Slayer)](assets/themes/waterbreath/widget_full_preview.png) | ![Cursed Energy (Jujutsu Kaisen)](assets/themes/cursed/widget_full_preview.png) |
| **The Walls (Attack on Titan)** | **Moon Prism (Sailor Moon)** | **Saiyan Aura (Dragon Ball)** |
| ![The Walls (Attack on Titan)](assets/themes/walls/widget_full_preview.png) | ![Moon Prism (Sailor Moon)](assets/themes/moonprism/widget_full_preview.png) | ![Saiyan Aura (Dragon Ball)](assets/themes/saiyan/widget_full_preview.png) |
| **Chainsaw (Chainsaw Man)** | **Shinigami Notebook (Death Note)** | **Mage's Journey (Frieren)** |
| ![Chainsaw (Chainsaw Man)](assets/themes/chainsaw/widget_full_preview.png) | ![Shinigami Notebook (Death Note)](assets/themes/deathnote/widget_full_preview.png) | ![Mage's Journey (Frieren)](assets/themes/frieren/widget_full_preview.png) |
| **Crows on Court (Haikyuu!!)** | **Secret Family (Spy x Family)** | **Twilight Comet (Your Name)** |
| ![Crows on Court (Haikyuu!!)](assets/themes/volley/widget_full_preview.png) | ![Secret Family (Spy x Family)](assets/themes/spyfamily/widget_full_preview.png) | ![Twilight Comet (Your Name)](assets/themes/comet/widget_full_preview.png) |

## 🚀 Quick start

1. Double-click `START_MACRO.bat` (it installs AutoHotkey v2 for you if it is missing).
2. Accept the disclaimer. On first launch the **Setup** window opens: click **▶ Record everything** and follow the instructions shown in the top-left corner of Roblox:
   * aim at the requested button with your mouse, then press **ENTER** (nothing gets clicked while you aim),
   * **↓ / ↑** scroll the shop (the macro scrolls exactly the same way when farming),
   * **BACKSPACE** skips an item, **ESC** cancels.
3. Press **F1** (or click **▶ START**).

Everything can be changed later in **⚙ SETUP** (or **F4**). Features and the potions to buy are turned on or off in **⚙ SETUP → 🔧 Options & potions to buy**.

## 🌟 Features

| | What it does |
| :--- | :--- |
| 🛒 **Boost shop & 🌙 Selene** | Buys the potions you pick right after each restock (:00, :05… / Selene at :00 and :30). Reads each Selene card before buying: a character, an ability or an OUT OF STOCK card is never clicked, and a character card in slot 1 shifts every potion by one slot. |
| 🛡 **Robux pop-up guard** | Before every click of a shop visit or a rebirth, looks for Roblox's Robux purchase window. If it is open, every click stops and the window is closed with its X. **Buy is never clicked.** |
| ♻ **Auto rebirth** | Reads the price in the rebirth menu, then your **Cash** at the bottom left, and rebirths as soon as you have the price plus one on its last digit (price $603Sx: at $604Sx, $11.4Sx: at $11.5Sx). **F9** checks right away. When you cannot afford it yet, nothing is clicked. |
| 🟢 **Fishing watchdog** | If the character stops fishing (God / Omniscient catch…) it clicks the green **Click to Fish!** button, only when its recorded green colour is really there. If Auto Fish turned grey, it turns it back on. |
| ⚡ **Rod ability** | Reads the real time left on the ability button (`[2m 47s]`), shows it on the widget and presses **V** at the end, even when the cooldown changes. If it cannot be read, it uses the green colour of the button and the backup cooldown from the setup. |
| 🎃 **Hallows Eve** | Detects the event banner and holds the event character until the event timer ends. It checks the hotbar after every press (blue border of the selected slot), with nothing to record. |
| 🔥 **Other events** | Hell's Gates, Slime Rain, Heaven's Collide… are recognised and shown on the widget, and never make the character come out. |
| 🔁 **Auto rejoin** | Notices a disconnect or a crash, presses **Reconnect**, or restarts Roblox on the same game or your private server. |
| 📸 **Event screenshots** | During Hallows Eve and Hell's Gates, keeps the last 150 screenshots of the Roblox window in the `captures` folder (one every 3 s). |
| 🔔 **Discord notifications** | Optional: Hallows Eve, Hell's Gates, Forgotten Ruins, Abyss, Starfall, disconnects and rejoins, Robux pop-up, macro paused, unexpected errors. Paste a webhook link in **⚙ SETUP → 💬 Discord notifications**. |
| 🩺 **What the macro sees** | Click the status line of the widget to see what the macro reads right now. |
| 🎨 **Themed HUD** | 18 themes, a draggable widget whose position is remembered, and click-through while the macro clicks. |
| ⬆ **Update check** | On launch and every 3 hours while paused, offers to download and install a newer release (your `config.ini` is kept). |

## ⚙️ How it works

### Recording instead of fixed coordinates
Every button you record is saved as a ratio of the Roblox window (`[Routine]` in `config.ini`), so it keeps working when the window changes size. Buttons that change colour (Auto Fish, Click to Fish, ability) are recorded with their colours: the macro compares what it sees with what you recorded instead of clicking blindly.

### Shops
Before each shop visit or rebirth, the macro closes any menu left open: the game's menus have a red cross, and the macro finds it on screen and clicks it. It then presses **E** and only scrolls once it sees the shop's red cross or its text (stock, duration): a cutscene or a flashing event is never taken for the shop, so the mouse wheel does not zoom the camera by mistake. (Until the macro has seen a red cross once, it uses the old check: the screen changes.) If the shop does not open, it tries up to 6 times, which leaves time for a cutscene to end, and resets the camera zoom before the 5th try. If the shop disappears during a visit, it clicks nothing and waits up to 30 s. After the visit it checks that the shop is closed, and checks once more 25 s later. Two failed visits in a row send one Discord alert. It scrolls to each recorded tick and clicks the recorded buy buttons. Selene's cards are read with Windows' built-in text reader before each click, and every purchase is written to `macro.log` with the stock before and after.

### Ability timer
Every 4 s, the macro looks at the ability button in the Roblox window, keeps only the white text and compares each digit with the game's font. A time is only used when two readings in a row agree, so a misread or a frozen image is ignored. It works best at 1080p and 1440p: below that, the timer can rarely be read, so the backup cooldown is used.

### Auto rebirth
The macro opens the rebirth menu once after each start to read the price. Then it reads the Cash counter every 10 s: it keeps only the green text and uses Windows' built-in text reader. The cash must be high enough, and the reading before it at least 80% of the goal. The price and the cash are read again in the menu before the click, the cash is checked afterwards to make sure the rebirth worked, and the next price is read right away. The goal is the price plus one on its last digit shown, to cover hidden decimals: $603Sx becomes $604Sx, $11.4Sx becomes $11.5Sx, $5.73Sx becomes $5.74Sx. When the cash was too low in the menu, the next look is 1 minute later. When the game refuses the rebirth, or the price cannot be read, it is 5 minutes later. If the cash cannot be read for 5 minutes, or the price after 3 tries, the macro also tries once every `RebirthIntervalMinutes` (60) without reading.

### Robux pop-up guard
Roblox's purchase window is a dark grey panel with a wide blue **Buy** button. The macro takes a screenshot of the Roblox window in memory and looks for exactly that shape (a flat blue button with the dark panel above and below it). The check runs before each click of a shop or rebirth, at most every 0.45 s, and takes about 50 to 200 ms. If the window is found, the current action stops, the X in the panel's top-right corner is clicked, and the macro checks that the window is gone. After 3 failed tries the macro pauses.

### Auto rejoin
Roblox writes every join, leave and disconnect into its own log files (`%LOCALAPPDATA%\Roblox\logs`). The macro reads only the new lines of the newest log every 5 seconds, which is almost free. When the log reports a problem, or every 15 seconds, it also looks at the Roblox window for the **Disconnected** dialog (a grey box with a white **Reconnect** button at the bottom right). It only acts after seeing that dialog twice in a row:

1. it presses **Reconnect** and waits up to 60 s for the log to say "in game",
2. otherwise it closes Roblox and opens `roblox://experiences/start?placeId=…` (the game id is read from the logs) or your private server link,
3. it retries after 20, 45 and 90 seconds, and pauses after 5 rejoins in 30 minutes.

If Roblox's process disappears while you were in game, it is treated as a crash and restarted. Leaving the game by hand (Leave, or going back to the Roblox home) is never treated as a disconnect. After a rejoin the character is back at spawn: **Click to Fish** brings it back to the water, but stand next to the shop NPC again for the shops.

### Hallows Eve and other events
The macro reads the image of the Roblox window itself, not the screen, so text from another window in front of Roblox is never taken for an event. Hallows Eve is checked in two steps:

1. **Text reader first.** The banner area is read with Windows' text reader in five passes (normal, grey, zoomed, black and white, inverted). It must first find the text of a real banner ("Event Duration", "Higher Chance", "Mutated"…): the list of catches ("Caught … [Dracula]!") and name tags are not enough. Hallows Eve is then recognised by "be **Turned** into a…", a sentence no other known event uses and that can be read on almost any background, or by its title. The other events are recognised by their title or their own sentence, not by the mutations they list (Lunar and Thunder also list Frozen and Diamond). Lunar has no sentence, so a run of mutations only it lists (Party/Frozen) is also used. Hell's Gates is recognised by its title (even read as "Getes") or by its falling stars. Heaven's Collide, which also has falling stars, is checked before it.
2. **Title shape as a backup.** If the text reader sees an event banner but cannot tell which event it is, it reads it again at the next check (about 4 s later). At most every 10 s, the macro compares the black outline of the title with the real "Hallows' Eve" title, at three sizes. This works on the orange Halloween map, where the text reader cannot read the title's font. Other titles (Hell's Gates, Slime Rain, Heaven's Collide…) score far below the 0.70 needed.

The event timer is read too, and the character stays out until it ends. To save CPU, a clear result is kept until the banner changes on screen (a 48-point fingerprint), for 30 seconds at most, or 10 when there is no banner.

The same key takes the character out and puts it away, so the macro looks at the hotbar before and after each press. It finds the blue border of the selected slot wherever it is, because slots move when a character mutates. Two readings in a row must agree, and nothing is pressed while the hotbar is hidden (catch animation, menu). After a press it waits about 2.5 s for the border to change, and presses again (4 times at most per check) only if the result is wrong. If the character is still out when the event ends, the macro keeps trying for a minute. During that minute, any character you select by hand is put away too, unless `NormalCharSlot` is set. The Discord message says what was really seen. If the blue border has never been seen since the macro started, the key is pressed once and the message says the hotbar could not be checked.

### Reliability
* `macro.log` lists everything the macro does and is moved to `macro.old.log` past 2 MB.
* Unexpected errors are written to `macro.log` instead of stopping the macro with a pop-up.
* An action that runs for more than 3 minutes is cancelled by itself.
* Before each click, the macro checks that Roblox is still the active window. If another window took the focus and Roblox cannot be brought back within a second, the action stops, so no click lands in another program.
* **F1** stops any action at once.

## ⌨️ Hotkeys

| Key | Action |
| :--- | :--- |
| **F1** | Start / Pause (stops a running action at once) |
| **F2** | Quit |
| **F3** | Shop clock offset (seconds) |
| **F4** | Setup window |
| **F5** | Run the shop now (test) |
| **F6** | Test the Hallows Eve text reader |
| **F7** | Draw the event banner zone |
| **F8** | Re-record the water spot |
| **F9** | Rebirth now, if you have enough cash |
| Click the status line | What the macro sees right now |

## 🔧 Options (⚙ SETUP → 🔧 Options)

Auto rebirth · Hallows Eve event character · Rod ability · Fishing watchdog · Auto rejoin · Robux pop-up guard · Event screenshots · Update check · Sound beeps · every Boost and Selene potion.

`config.ini` is created from `config.example.ini` on first launch and also holds advanced values (restock offset, clicks per button, Selene timing…).

## 🩺 Troubleshooting

| Problem | What to do |
| :--- | :--- |
| Something does not happen | Click the status line of the widget: it shows what the macro sees. Then look at the end of `macro.log`. |
| A colour check says "not recorded" or never changes | Record that button again in **⚙ SETUP** while it is visible. |
| "Roblox: running, but its window is not visible here" | Bring Roblox back on this desktop, colour checks need it on screen. |
| The macro paused with "CLOSE THE ROBUX POP-UP" | Close the Robux window yourself (never press Buy), then press **F1**. |
| "Roblox is no longer the active window" in `macro.log` | Another program took the focus during an action. Nothing was clicked outside Roblox; the action runs again at the next restock. |
| Rejoins keep failing | Check your internet and that Roblox opens by itself; the macro pauses after 5 rejoins in 30 minutes. |

## ⚠️ Disclaimer

FAA Macro is a free, unofficial, fan-made tool, provided as is, without any warranty.

It clicks and buys in the game for you. A game update, lag, a changed shop layout or a bug can make it click the wrong button, buy the wrong item, spend your in-game currency or open a Robux purchase window.

By using the widget and the macro, you accept to do so at your own risk. The developer is not responsible for any unwanted purchase, any loss of items or currency, or any action taken against your account.

The anime themes (from Grand Line to Twilight Comet) only borrow published colour palettes and generic objects in the spirit of these series (a kunai, a katana, a notebook, a volleyball…); no character, logo or artwork from them is included.

## 📜 Credits & License

* **Developer:** Kitsoune (Roblox: `Kitsouwune`) · **KITS Progress Inc.**
* [MIT License](LICENSE)
