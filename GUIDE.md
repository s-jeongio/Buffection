# Buffection

*Making Azeroth a little kinder, one buff at a time!*

Thank friendly buff givers outside combat in WoW Forever. Choose from Thank, Bow and Salute, or select several for randomized emote rotation. In General → Detection, emotes & cooldowns, select Shuffle to use all three without consecutive repeats. Turn Shuffle off to restore your previous selection. Picking an individual emote while shuffling switches to that emote. Private previews and /bfn test have a separate history from live responses. Whisper Shuffle is independent.

Open /bfn and choose Replies. Each eligible buff gets one response chosen at random from the enabled types. Emote and Whisper are attempted automatically in live mode. Say requires a click. Client restrictions may prevent delivery. New installations start with private preview and only Emote enabled.

Every player can resize the panel from 60% to 100% outside combat. Try /bfn size 70 for a smaller window. The default is 80%, and your choice is saved across your characters.

## 0.9.12 alpha playtest build

General now uses icons and thin separators. Peach underlines mark the active tabs.

### Separate replies by audience

1. Turn on Private preview in General → Detection, emotes & cooldowns before experimenting.
2. Enable Split replies. Party and raid members are included automatically. Use the Strangers and Party & raid tabs to pick response types. On Party & raid, turn off all three types to stop group replies. Strangers still requires one choice. This does not affect Buff Back or statistics.
3. To always whisper party members, enable Whisper alone on Party & raid. For strangers, enable Whisper and Say on Strangers to get either a whisper or a public prompt per buff. Skipping a prompt sends nothing.
4. With Split replies off, Include group controls whether party and raid members get the same choices as strangers. Your previous shared inclusion setting is restored. Buff Back excludes party and raid members in both reply modes.
5. Run /bfn test to see one template per audience. Check the choices before turning off Private preview.

The two tabs share the emote pool, whisper style, custom texts and cooldowns. Switching Split replies off applies the Strangers choices to everyone you include, even in live mode. Your group choices are saved for next time. Changing the split or inclusion setting clears pending public prompts. If a caster joins or leaves your group while a prompt is open, clicking Send cancels the outdated reply.

Royal banners center each achievement icon and its text. Regular achievements use gold, and secret achievements use silver and violet. Rank banners are unchanged. The Buffection heading is slightly heavier. Hover tips now pass a numeric opacity to the client.

Upgrade with the game closed. Replace only the Buffection folder in Interface/AddOns. Keep your saved variables. Verify /bfn status and enable private preview before testing. No reset is required.

This build prevents overlapping cast events from counting a single observed application twice. Unreadable starting auras are skipped. A genuine refresh with a later expiration or a new aura ID can still count. Character statistics show dashes when identity is unavailable. Already-earned milestones with missing dates are restored silently from lifetime totals. An unknown date displays as Earned. Missing notification fields use defaults.

See [the playtest checklist](development/PLAYTEST.md) for live tests. From the extracted source directory, run `python3 development/check-release.py` with the installation ZIP path as an optional argument to compare its files and run simulated tests. The release still needs in-game validation before publication.

## Dashboard
Open /bfn or /buffection outside combat. Choose General for detection, emotes, cooldowns, tooltips, notifications, sharing, the shortcut, About and full reset. Replies opens the response editor. The other four cards open Buff Back, Statistics, Ranks and Achievements. Use < Home to return. The Dashboard and editor remember their positions separately.

A new installation shows a one-time welcome with Explore Buffection. Upgrades keep saved preferences, including live mode, and skip the welcome. Use /bfn general or /bfn about for direct access. The About page includes Stella's message and a command reference.

## Notifications
From Buff Back, Notification settings shows only Buff Back. For all three types open /bfn notifications. Select Buff Back, Achievements or Rank-ups. Each has independent size (30–120%), opacity (30–100%), duration, drag preview and position controls. Buff Back offers 10, 15 or 20 seconds. Achievements and ranks offer 3, 5, 8 or 10 seconds. Choose Preview & drag after adjusting settings. Preview cards never grant progress or send announcements. Size settings above the new Buff Back maximum are capped at 120% on upgrade. The heart's own hover summary is independent of explanatory tooltips.

## Full reset
Under General, Full reset requires the exact uppercase word RESET and a separate button click. This deletes Buffection's preferences, appearance, messages, progress and unlocks across characters on the account. The interface reloads in private preview. Choose Cancel to keep everything. Do not confirm a reset on a profile you want to keep.

## Optional heart shortcut

The raspberry heart starts hidden, including after an upgrade. Type /bfn heart outside combat or open /bfn → Heart shortcut. Turn on Show heart icon to place it on the minimap. Click Minimap to switch to Floating. Shift + left-drag moves the heart, unless Lock position is on. The two placements remember separate positions across characters. Reset positions restores both locations. Size ranges from 16 to 48 UI pixels (default 24), and opacity ranges from 20% to 100% (default 100%).

Left-click opens Statistics. Right-click opens the main Buffection settings. Hover for your current rank and today's account-wide buffs given, buffs received and unique players buffed. You can turn the tooltip off. The shortcut hides in combat, while dead and during loading. All slash commands remain available without the shortcut.

For a solo check, enable the heart, try both clicks and Shift-drag in both placements, then /reload. Check that the selected position persists. Test the lock, enter and leave combat, then turn the icon off and open /bfn stats. The minimap placement assumes a round minimap. If another addon changes its shape, try Floating.

## Lifetime ranks

Use /bfn ranks outside combat. Browse all ten hearts with the arrows or click a thumbnail. Gray hearts show their requirements. Equip a favorite, or click Equipped • Pin to keep your current emblem through future promotions. Auto-equip restores automatic upgrades. Your choice applies across characters. The small heart in the Statistics header shows your equipped emblem. The bar always follows account lifetime progress between the current and next thresholds, regardless of filters or cosmetics.

Your saved account-wide lifetime buffs given count carries over on upgrade. Earlier milestones unlock silently without invented dates. Each tracked buff counts, including repeats on the same player. Existing progress never triggers retroactive announcements on upgrade.

Use /bfn sharing to manage the silent rank banner and separate guild and party switches. Both sharing switches start off. Rank and achievement announcements share one queue. You can earn both from one buff. The original achievement named Certified Buff Dealer still requires 500 players, while the rank of the same name starts at 250 buffs.

For live testing, check your old count after updating, browse a locked heart, pin an unlocked one and /reload. Check that a tracked repeat buff moves the bar. At the next new threshold, check the banner, favorite and progress. Test each sharing setting separately with willing players. Keep checking the unique-player statistic separately.

The ten TGA textures are included. To rebuild them from the approved artwork, run node ranks.cjs with sharp installed.
## Statistics and achievements • 0.9.12 alpha

Choose Statistics on the Dashboard or use /bfn stats, /bfn achievements and /bfn sharing. Use these commands while alive outside combat. Account and character filters apply to statistics. Today and This week use local calendar days and Monday as the start of the week. The streak counts consecutive days within the chosen period, including an unbroken streak through yesterday.

Tracking starts with installation. There is no import of past activity. Statistics and unlocks are stored locally in BuffectionDB on this WoW account. The addon stores identifiers to deduplicate players, leading players' names for the dashboard, per-spell and per-player counts, and unlock times. It does not record chat transcripts. Full reset is the only data reset. It removes all saved data, including earned achievements and emblems.

### What gets counted

- Outside combat, incoming supported buffs are recorded before the thanks cooldown. Detect buffs and the group filter apply. Private preview counts real buffs without sending thanks. /bfn test and the Buff Back demo give no credit.
- Outgoing tracking is independent of Buff Back and reply toggles. A supported cast needs a readable target name and cast ID, a success event, and a matching new or refreshed aura from you on a friendly player. No self or NPC credit. A group cast counts only the confirmed named target. Unreadable targets, players who leave view, and some refreshes may be missed. Other buffing addons need no hooks or keybind changes. Live compatibility testing is pending.
- A Buff Back click alone gives no credit. Confirmed returns are a subset of buffs given. Unique counters use player identifiers. The first player to reach a tied top count stays in first place.
- Emotes, whispers and social thank-you progress count requests that did not immediately fail. The client cannot guarantee delivery. Multiple replies to one player count once towards the unique thank-you achievements.

### Sharing

The journal has 19 regular and 5 hidden achievements. Unlocks are account-wide. Celebrations last five seconds by default outside combat. Notifications start on. Sound and all automatic chat sharing start off. The notification sound uses the game's SFX channel. Buff Back stays silent.

Private preview blocks manual and automatic sharing. To share manually in live mode, select an earned achievement and click the destination button. This intentionally posts to that channel even with automatic sharing off. Locked achievements cannot be shared. Enable secret sharing separately before sharing an unlocked secret. Both chat channels use the same five-second interval. Optional automatic announcements apply only to new unlocks in live mode, never on login or when enabling a setting. Pending posts are discarded on leaving the world or when the destination roster changes. Party sharing excludes raids. WoW can block delayed guild chat. No failed message is retried.

### First in-game checks

1. Leave all auto-share options off. Open /bfn stats. Buff another player with a missing class buff outside combat. Verify one buff given and one unique player, then repeat after removal. The total should rise while the unique count stays fixed.
2. Repeat through your usual buff addon with its nameplate visible. Compare the count before and after a failed cast and a successful cast. If a cast goes missing, enable Diagnostics and record the spell, targeting method and /bfn status.
3. Check that the first unlock appears for five seconds and survives /reload. Switch characters and compare filters. Test sharing only in a willing group, one channel at a time.

## Updating to 0.9.12 alpha • Embers
Exit WoW and replace the old Buffection folder with the one from the installation ZIP. Saved settings carry over, including live mode. Buff Back starts off. Open /bfn back to configure it. Check the mode at the top of the panel before testing. Use /bfn test to print a private sample from your selection.

## Responses
If an older reply profile loses its only response during upgrade, Emote is selected and Private preview turns on. Otherwise your existing preview or live setting is kept. New channels start off. With preview on, enable the response types you want. To isolate one type, enable it before disabling the last other type. Edit Say message in Responses or open Whispers to choose a preset or write your own whisper. Click Save or press Enter before switching tabs. Use {name} for the giver’s first name, {fullname} for their full name, {buff} for the spell and {player} for yourself. Use plain text up to 180 bytes. Expanded messages over 255 bytes are skipped.

The Whispers panel and /bfn test show literal placeholders. Names and buffs are filled in automatically when a real buff arrives, including in Private preview. A live response needs a new buff or a readable duration extension. Cooldowns apply across all response types. Only one Say prompt is held at once. Click Send or Skip within 25 seconds. Combat, death, loading, switching channels and changing modes clear pending messages. Lost or changed caster references cancel public sends. Public replies are visible nearby.

## Verify with a friend
1. Stand together outside combat. Turn on Diagnostics and allow party members if grouped. Check /bfn status for the version. Start with Private preview on.
2. Select Whisper alone. Save a distinctive message and check /bfn test. This prints locally and never proves delivery.
3. Turn preview off only when ready. Have your friend cast a supported buff. Do not click or type during the buff. Check whether your friend receives the exact whisper and whether WoW reports a blocked action. Turn preview back on after testing. If /bfn status shows no attempt, check the caster, group filter and cooldown before drawing conclusions.
4. Repeat with each channel alone after the cooldown. Public responses should wait for a click. Check visibility with your friend. Record client build and location. A successful click does not establish automatic permission.
5. Select two types in preview and check that each buff gets just one response. An attempted send is not a receipt. No failed channel is retried automatically.

## Buff Back
Open /bfn back, or choose Buff Back on the Dashboard. The feature starts off. Use /bfn back preview for a silent, non-casting sample on any class. Drag the sample by its header. The position and size (30–120%) are saved independently of the main panel. Reset position moves it back above the bottom of the screen.

Turn on Buff Back and Detect buffs, then turn off Private preview for real offers. This also makes your selected thank-you responses live. Check your choices in Responses first. Only players outside your party and raid can trigger a return offer. If a card is missing after a new buff, check /bfn status for the latest Buff Back check. No automatic casting. Follow “Click to select target” and “Click to cast” on the same spell icon. The first click requests the giver by full name with /targetexact. It does not create a saved macro. If selection fails, check /bfn status and select the giver manually. Wait for “Click to cast” before clicking again. The second checks their identity and eligibility before casting. Your previous target is not restored. Clicking alone does not dismiss the card. If the cast fails, you can retry while the offer remains eligible and the countdown is running. Nothing retries automatically. The game can reject a spell due to range, resources, cooldowns or restrictions.

Each identified giver gets one card. Up to two received buffs are named and a count indicates extras. Repeated buffs merge without restarting the timer. New cards wait in arrival order. Cards appear for 10 seconds by default, with 15 and 20 seconds available. The number turns raspberry for the last three seconds and stays the same size and opacity. Dismiss with ×. If the player disappears from view, casting is disabled until the same player is available again. A confirmed return, a change in eligibility, combat, death or loading can end an offer early.

- Mage offers Arcane Intellect to mana classes.
- Druid offers Mark of the Wild and, for physical or hybrid classes, Thorns.
- Priest offers Fortitude, Divine Spirit for mana classes, and Shadow Protection.
- Paladin offers Might for physical classes, Wisdom for mana classes, and Kings if learned. Hybrid classes can get multiple choices.

Checks cover the learned ranks listed in BuffBack.lua, recipient class and level, readable existing buffs and group equivalents, target identity, PvP flag and available range information. The unit must remain accessible. Some passersby will not be available. The addon uses class rather than specialization. It uses each rank's trainer level as a conservative floor, so a lower-level player may be eligible for a stronger rank than offered. No offer when the level is unknown. Other classes still get the usual thank-you features.

### Live checks before release
1. Test the preview, drag, scale and timer. Confirm that the icons in preview cannot cast.
2. On a supported caster with a friend outside combat and PvP, test a missing buff. Start with someone else targeted and the giver outside your party and raid. Verify the first click selects the giver and only the second can cast.
3. Test a lower-level recipient, existing buffs, two givers, expiration, and combat entry. Confirm that a changed or missing unit cannot receive an old offer. Check /bfn status and report the client build and any blocked action. Simulated tests inspect the secure button attributes only.

## Window size
The panel opens at 80% of its original size. Out of combat, use /bfn size 70 for a smaller panel or /bfn size 100 for the original size. Whole numbers from 60 through 100 work. The setting is saved account-wide. Use /bfn size to see the current value.

## First run
1. Extract the release ZIP into your Forever client's Interface/AddOns directory. Check for Interface/AddOns/Buffection/Buffection_Forever.toc. Restart the client and enable Buffection.
2. Enter /bfn and choose General → Detection, emotes & cooldowns. Click a switch to toggle it. Peach underlines show your selections. Each emote has its own icon above the label. Choose one cooldown. Select multiple emotes for random replies. To switch from Thank to Bow, select Bow first, then deselect Thank. At least one stays selected. Escape closes it. /buffection is equivalent.
3. With Private preview ON, stand outside combat and ask a player outside your group for Arcane Intellect, Mark of the Wild or Power Word Fortitude. Check your chat for the caster, spell and emote. If testing with a party member, enable the group option first.
4. To try a real THANK, turn Private preview OFF and ask for a fresh buff immediately after the preview. Confirm with the other player that the emote targeted them. If blocked, restore preview and note the error.
5. Use /bfn status for the client build, interface, mode and last live result. An attempt does not confirm delivery. If blocked, select the caster and use /thank manually. /bfn test prints sample text only. If detection fails, enable Diagnostics and repeat with the caster selected. Report the spell, group status, whether the caster was selected, and any error. Remove personal identifiers.

## Behavior
- Replies use THANK, BOW, SALUTE or a random choice. Five seconds between any responses and 30, 60, 120 or 300 seconds per giver. Previews have independent timers. Switching modes does not reset live cooldowns. Timers reset on reload.
- Party and raid members are excluded by default. Self, NPC, missing or unreadable sources are skipped. A caster without a usable unit reference may go undetected, particularly a passing stranger.
- Entering combat, loading or dying drops the snapshot. No backlog. Settings and attempted live emote count are account-wide. See Statistics for local player data. Anything you type in a template is saved.
- This alpha does not cover every spell or rank. Only verified outgoing buffs count. Client restrictions may prevent emotes. Live thanking was reported working in 0.1.1 on build 71619. Earlier builds were playtested in game. This update uses the same First-Surname address for emotes and whispers. Verify emote targeting and sharing controls in game before release.

## Development
Original Lua implementation inspired by BuffyLove. No dependencies. Run `texlua development/test.lua`, `texlua development/test-back.lua` and `texlua development/test-journal.lua` from the repository root. Tests simulate the client. Before publishing, verify fresh install, reload, combat transitions, grouped and ungrouped casters, a passing untargeted caster and live emote delivery. Record the tested build and any limitations.

## Embers graphics
Keep the Media folder inside Buffection. The settings panel uses Cormorant Garamond Regular and Bold, plus DM Sans Regular. Each family includes its own OFL notice in Media. No system font installation is required. Hover over the settings to see explanations. Diagnostics shows cooldowns, group filters and unknown casters. Check /bfn status for the last attempt. An unconfirmed emote result stays there without a retry, chat warning or statistics credit. The reply editor footer counts attempts rather than confirmed deliveries.
The release archive includes prebuilt 32-bit TGA textures. To rebuild them from the source archive, install Node.js and sharp, then run node media.cjs from the repository root.

## Whispers
Open /bfn and choose Replies → Whispers. Preview Sassy, Flirty, Wholesome, Chaotic, Friendly, Roleplay or Rough Times, then click Save. Shuffle draws from all seven, including Flirty. Custom keeps your own message separate. Upgrading from 0.3.1 starts with your saved whisper under Custom. Enable Whisper under Responses and turn off Private preview for live replies.
