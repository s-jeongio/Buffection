# Buffection 0.9.12 • Three-player playtest

## Which build to test

Test just 0.9.12 alpha. You can upgrade directly from an earlier build. Use /bfn status to confirm the version. Keep your existing saved data. You do not need to reset anything.

## Changes to verify first

- [ ] Turn on Private preview, open /bfn achievements and select an earned achievement. Both sharing buttons should be hidden. Return to live mode and check that they reappear for an ordinary earned achievement.
- [ ] With only Emote enabled in live mode, ask two eligible players with the same first name and different surnames to buff you at least six seconds apart. Keep someone else targeted. Confirm the chat names the correct recipient once per buff. Also check a normal two-part name if a matching pair is unavailable.

## Separate reply checks

- [ ] With Split replies on, disable every option on Party & raid. Check that Group replies off survives /reload. A group buff should produce no reply or Say prompt. Check a stranger still gets a reply, then enable Whisper for the group and retest.

- [ ] In Private preview, turn Split replies off and Include group off. Enable Split replies again. On Strangers, select only Whisper and Say. On Party & raid, select only Whisper.
- [ ] Run /bfn test several times. Check for one example per audience each time. Verify your choices after /reload.
- [ ] Invite A and leave B outside the party. Ask them to buff you outside combat at least six seconds apart. A should trigger a whisper preview. B should trigger a whisper or a Say preview. Wait out the per-player cooldown before repeating.
- [ ] With permission, repeat live with Diagnostics on. Confirm A receives the whisper. For B check for just one whisper or one Say prompt per buff. Say needs a click. Check that routine attempts stay out of chat. Verify /bfn status still reports the last attempt.
- [ ] Repeat with A in a raid if possible. Return to Private preview. Disable Split replies and confirm A is excluded again. Restore your preferred settings.

## Ungrouped druid retest

- [ ] Use a druid with Mark of the Wild learned. Stay outside a group, close to an unflagged friend who lacks Mark. Enable Buff Back and detection, and turn private preview off.
- [ ] Have your friend buff you. Start with someone else selected. Click Mark when the card says “Click to select target”. Check your friend is targeted and no spell has fired. If selection fails, check /bfn status, then try /targetexact followed by the same full character name in chat. Record whether the command selects your friend. Click Mark again when it says “Click to cast”. Ask your friend to check their buffs. Check /bfn status immediately if it fails. Record any red game error and whether the card stayed open. Remove player names from screenshots.
- [ ] If the first attempt failed, wait a second and run /bfn status. Record the spell ID, whether the unit was target or a nameplate, and any game error. Try again only if the card is still available. A confirmed return should advance the queue and count once.

## Buff Back and rank progress

- [ ] Open Buff Back → Notification settings. Only Buff Back should appear. Use /bfn notifications for all three tabs. Switch previews and confirm only one sample stays visible.
- [ ] With Buff Back enabled, detection on and Private preview off, have an eligible unflagged friend give you a new buff while they are missing one you can return. Check /bfn status if the card does not appear.
- [ ] Give the same player a buff twice with removal between casts. Check that the progress bar advances twice and the unique count changes at most once.

## Emote Shuffle

- [ ] In private preview, enable only Emote for strangers. Select Shuffle under General → Detection, emotes & cooldowns. Run /bfn test several times. Check that the stranger emote never repeats consecutively with Split replies off.
- [ ] Reload and confirm Shuffle stays selected. Turn it off and check your previous selection returns.

## Quick solo retest

Enable tooltips and hover over Detect buffs a few times with Lua errors visible. Check the heavier Buffection heading. In Notifications, preview an achievement and a rank-up. Check the centered icon and text on the achievement and the familiar rank-up design.

## Before you meet

Only the tester needs Buffection. Ask two friends who can cast friendly buffs to help, ideally with different spells. Meet outside combat, unflagged for PvP. For return buffs, the tester needs a supported buffing class and a suitable learned spell. Use a mage, priest, druid or paladin if possible.

Exit WoW, replace the Buffection folder under Interface/AddOns, then launch the game. Check your current mode after upgrading. Open /bfn → General → Detection, emotes & cooldowns. Turn private preview on. Make sure detection is on. Under /bfn sharing leave all sharing off. Record /bfn status and /bfn stats. Never complete Full reset on a profile you want to keep.

## Solo checks

- [ ] On upgrade, check the old totals and saved messages. A fresh install shows one welcome. Explore opens six cards. Check /reload does not show the welcome again.
- [ ] Open each Dashboard card, return Home and check for clipped text. Drag the window, change /bfn size 70 and /reload. Check its position.
- [ ] In General turn explanatory tooltips off and back on. Check /bfn about and the creator message.
- [ ] In /bfn notifications, preview each type at different sizes and lengths. Drag each to a different position. Try 30% and then choose a comfortable size. Confirm no spell, sound, chat or new unlock from previews. Check settings after /reload.
- [ ] Try /bfn heart with minimap and floating placement. Shift-drag, lock, hover, left-click for Statistics and right-click for General. Hide it. Verify /bfn still opens.
- [ ] Optional reset check: type lowercase reset and check that the confirmation stays disabled. Click Cancel. Never confirm on your main account.

## Counting checks for 0.9.12

- [ ] Before casting, record lifetime buffs given and unique players. Use the same character and account filters for every comparison.
- [ ] One successful new buff should add one to the given count. A failed cast should add zero. If a repeat cast extends the same buff, check for one additional credit and no extra unique player. Record any missed casts.
- [ ] Confirm old milestones stay quiet after upgrading, including after the first new buff. No need to unlock all ranks or enable guild sharing.

## Message to your friends

“Please help me test Buffection outside combat. Wait for my cue between casts. Friend A, please give me a single buff such as Arcane Intellect. Friend B, give me a different buff such as Mark of the Wild when I ask. Later I’ll ask you to cast close together. Tell me exactly what you receive, including any repeated whispers, emotes or return buffs.”

## Together

1. Start ungrouped. Have A cast while private preview is on. Check the local preview. A should receive nothing. Remove the buff before each repeat, and wait out the per-player cooldown.
2. Form a party. With Party & raid off, ask B to cast. Check there is no automatic thanks. Enable Party & raid and repeat with a missing buff. Verify the preview names the right person.
3. In Replies enable only Emote. With both friends ready, turn private preview off and repeat. Ask A to confirm what arrived. Test one whisper separately with {name}, {fullname} and {buff}. Wait at least five seconds between replies and observe the per-player cooldown.
4. Enable Buff Back in live mode. Check that party and raid members never trigger a card. Leave the group. Ask A and B to cast close together while both are eligible for a return buff. Check for one card followed by the other. Verify the countdown and try dismissing one. Use the same icon to select the giver and then cast. Confirm the right friend receives it. Skip unavailable offers. No spell should cast without a click.
5. Check /bfn stats. Give A a missing buff, then repeat after removal. The given count should increase on confirmed casts. The lifetime unique count increases only for a new recipient. Try your usual buff addon with a visible nameplate and compare results.
6. In /bfn ranks, browse locked hearts and equip an unlocked one. Reload and verify the favorite. Actual promotions require crossing a new threshold. Repeat buffs on the same friend count toward ranks.
7. Only with permission, test party sharing at a new unlock. Check for no retroactive announcement, no duplicate, and five seconds between queued announcements. Leave guild sharing off unless your guild agrees. Enter combat and verify that the UI and offers disappear.
8. Return to private preview and switch sharing off. Record blocked actions or errors, expected and actual behavior, class, level, spell, party status, target method and /bfn status. Remove player names from screenshots.

## Bring back your results

- Build shown by /bfn status and class/level
- Which checks worked, which failed and which you skipped
- For a failure, include the spell, settings, steps, expected result and actual result
- For messages, include what the friend actually saw
- Include the first error or a screenshot if possible, with names hidden
