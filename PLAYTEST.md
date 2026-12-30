# Buffection 0.9.0 • Three-player playtest

## Which build to test

Test just 0.9.0 alpha. You can upgrade directly from an earlier build. Use /bfn status to confirm the version. Keep your existing saved data. You do not need to reset anything.

## Before you meet

Only the tester needs Buffection. Ask two friends who can cast friendly buffs to help, ideally with different spells. Meet outside combat, unflagged for PvP. For return buffs, the tester needs a supported buffing class and a suitable learned spell. Use a mage, priest, druid or paladin if possible.

Exit WoW, replace the Buffection folder under Interface/AddOns, then launch the game. Existing settings carry over, including live mode. Open /bfn → General → Detection, emotes & cooldowns. Turn private preview on. Make sure detection is on. Under /bfn sharing leave all sharing off. Record /bfn status and /bfn stats. Never complete Full reset on a profile you want to keep.

## Solo checks

- [ ] On upgrade, check the old totals and saved messages. A fresh install shows one welcome. Explore opens six cards. Check /reload does not show the welcome again.
- [ ] Open each Dashboard card, return Home and check for clipped text. Drag the window, change /bfn size 70 and /reload. Check its position.
- [ ] In General turn explanatory tooltips off and back on. Check /bfn about and the creator message.
- [ ] In /bfn notifications, preview each type at different sizes and lengths. Drag each to a different position. Try 30% and then choose a comfortable size. Confirm no spell, sound, chat or new unlock from previews. Check settings after /reload.
- [ ] Try /bfn heart with minimap and floating placement. Shift-drag, lock, hover, left-click for Statistics and right-click for General. Hide it. Verify /bfn still opens.
- [ ] Optional reset check: type lowercase reset and check that the confirmation stays disabled. Click Cancel. Never confirm on your main account.

## Counting checks for 0.9.0

- [ ] Before casting, record lifetime buffs given and unique players. Use the same character and account filters for every comparison.
- [ ] One successful new buff should add one to the given count. A failed cast should add zero. If a repeat cast extends the same buff, check for one additional credit and no extra unique player. Record any missed casts.
- [ ] Confirm old milestones stay quiet after upgrading, including after the first new buff. No need to unlock all ranks or enable guild sharing.

## Message to your friends

“Please help me test Buffection outside combat. Wait for my cue between casts. Friend A, please give me a single buff such as Arcane Intellect. Friend B, give me a different buff such as Mark of the Wild when I ask. Later I’ll ask you to cast close together. Tell me exactly what you receive, including any repeated whispers, emotes or return buffs.”

## Together

1. Start ungrouped. Have A cast while private preview is on. Check the local preview. A should receive nothing. Remove the buff before each repeat, and wait out the per-player cooldown.
2. Form a party. With Party & raid off, ask B to cast. Check there is no automatic thanks. Enable Party & raid and repeat with a missing buff. Verify the preview names the right person.
3. In Replies enable only one built-in emote. With both friends ready, turn private preview off and repeat. Ask A to confirm what arrived. Test one whisper separately with {name}, {fullname} and {buff}. Wait at least five seconds between replies and observe the per-player cooldown.
4. Enable Buff Back in live mode. Ask A and B to cast close together while both are eligible for a return buff. Check for one card followed by the other. Verify the countdown and try dismissing one. Click one valid return spell and confirm the right friend receives it without changing your target. Skip unavailable offers. No spell should cast without a click.
5. Check /bfn stats. Give A a missing buff, then repeat after removal. The given count should increase on confirmed casts. The lifetime unique count increases only for a new recipient. Try your usual buff addon with a visible nameplate and compare results.
6. In /bfn ranks, browse locked hearts and equip an unlocked one. Reload and verify the favorite. Actual promotions require crossing a new threshold. Two friends alone may not trigger one.
7. Only with permission, test party sharing at a new unlock. Check for no retroactive announcement, no duplicate, and five seconds between queued announcements. Leave guild sharing off unless your guild agrees. Enter combat and verify that the UI and offers disappear.
8. Return to private preview and switch sharing off. Record blocked actions or errors, expected and actual behavior, class, level, spell, party status, target method and /bfn status. Remove player names from screenshots.

## Bring back your results

- Build shown by /bfn status and class/level
- Which checks worked, which failed and which you skipped
- For a failure, include the spell, settings, steps, expected result and actual result
- For messages, include what the friend actually saw
- Include the first error or a screenshot if possible, with names hidden
