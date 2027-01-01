# Original Pack: Update 2 — v0.1.99-dev

This release promotes the full 0.1.99-dev test build to the Update_2 release branch for PAYDAY 2 250.1. Automatic updates remain enabled on the release branch; the test branch remains isolated from the public updater.

## Highlights since 0.1.22-dev

- Historical Update 2 heist geometry, mission scripts, lighting and assets for Firestarter, regular Bank Heist, Rats, Watchdogs, Big Oil, Framing Frame, Four Stores, Nightclub, Mallcrasher, Jewelry Store and Ukrainian Job, plus preliminary escape-stage ports.
- Restored classic mission asset cards and the appropriate chronological restrictions on later assets and SWAT turrets.
- Restored original Bain cooking dialogue on Rats day 1 and Cook Off; Lab Rats retains its native cooking dialogue.
- Adjusted carried engine weight, classic saw damage and blade consumption, Saiga Bulldozer combat values and movement profile, and mission boss health.
- Isolated the saved vanilla Crime.NET difficulty filter; improved Cyrillic chat, carry HUD sizing and other classic interface fixes.
- Fixed several mission interactions, including Firestarter's camera and Big Oil's safe information pickup.
- Reverted the experimental pager ringtone to the native sound. Old operator responses and the exact Update 23 ringtone are not included.

## Installation and testing

Close PAYDAY 2, back up the existing Original-Pack folder, and replace it with the new release folder named Original-Pack. Keep other mods and save files intact. Restart the game completely. The release includes experimental map restoration: static checks do not guarantee rendering, collision, multiplayer compatibility or mission completion. Some later map ports and escapes still require in-game validation; see the individual map restoration notes and CHANGELOG.md.

## Earlier feature summary (historical notes from 0.1.25-dev)

Experience the early days of PAYDAY 2 again, without having to install the original 2013 game. Original Pack recreates the gameplay, balance, progression and interface of Update 2 on modern PAYDAY 2 (targeted at Update 250.1), while keeping the current game’s heists and multiplayer infrastructure wherever possible.

## Gameplay and Equipment

- Brings back the original 26-weapon arsenal, with classic weapon and attachment statistics, damage, accuracy, recoil, ammunition capacity, pickup rates, fire rates and shotgun falloff.
- Restricts the available weapons and attachments to the Update 2 selection. Later weapons and incompatible attachments are excluded from the available arsenal and weapon-mod card rewards.
- Restores the original fixed weapon fire modes; manual fire-mode switching is disabled. Modern throwables are disabled, and fists are the only selectable melee weapon.
- Restores the original five deployables: Ammo Bag, Doctor Bag, ECM Jammer, Sentry Gun and Trip Mine. ECM jammers can no longer open ATMs; the separate ECM marker model geometry is hidden in this test build, and ammunition pickups no longer replenish cable ties.
- Brings back the original Mastermind, Enforcer, Technician and Ghost skill trees with 84 classic skills, six tiers, original Basic/Aced costs and unlock requirements.
- Restores classic armor protection, movement penalties, stamina, dodge and bag-carrying rules. Armor slows movement according to its original values without imposing a separate dodge penalty.

## Contracts, Progression and Economy

- The regular difficulty selection is limited to Normal, Hard, Very Hard and Overkill.
- Contracts unlock progressively as you level up. Original heists use their classic job ratings; later heists remain available with adapted level requirements.
- Eight classic Pro Jobs return: Big Oil, Framing Frame, Watchdogs, Rats, Firestarter, Ukrainian Job, Bank Heist: Gold and Bank Heist: Random. Pro Jobs cannot be restarted after a failed day.
- Restores classic experience and cash rewards based on the heist, difficulty, player level, crew, days and skills. Modern objective-based XP, heat and later bonus XP additions do not contribute to classic contract XP awards.
- Restores classic loot bag values, loose cash rewards, card cash and the original spending money/offshore money balance. Newer heists and loot types are adapted to the classic economy.
- Restores original Black Market prices, weapon attachment costs, resale values, mask crafting prices and skill discounts. Additional masks are obtained through card drops instead of automatic grants.
- The Contract Broker remains available without an extra contract purchase fee.

## Stealth and Combat

- Replaces Concealment with the original Visibility system. Weapons, attachments, armor and skills affect suspicion and detection according to classic rules.
- Restores classic guard and security camera detection ranges, suspicion timing, line-of-sight behavior and detection indicators.
- Sprinting near civilians or guards once again alerts them before an assault; walls block the sound alert.
- Restores three-step guard surrender in stealth: hands up, kneel, then cuffs. Living surrendered guards do not trigger a pager; dead guards retain the usual pager behavior.
- Removes the ability to order tied hostages to follow or move.
- Restores classic enemy combat balance, assault waves, special-unit limits and retreat behavior for the original enemy types. Known later Cloaker variants are replaced with ordinary enemies, and known vent/manhole/hatch enemy spawns are blocked. Modern scripted enemies and mission sequences remain available where required.
- Removes the later automatic SWAT, ceiling and crate turrets, retaining special objective turrets and player sentries.
- Removes anniversary statues, Enter the Gungeon collectibles, Gage packages, and Arbiter keys and cases from heists; regular contract items remain.
- Restores classic police flashbang behavior, the blinding effect, tinnitus and directional hit feedback.
- Team AI is limited to two bots from the original Dallas, Wolf, Chains and Hoxton crew. Restores classic AI health, regeneration and combat balance; bots no longer catch or carry bags, use modern flashbangs or provide later crew abilities. Four-player human co-op remains available.

## Classic Interface and Presentation

- Restores the classic main menu, pause menu, lobby, inventory, Black Market, Skills interface, Crime.NET, contract selection and mission briefing screens.
- Brings back the original in-heist weapon and equipment HUD, teammate panels, white player names with colored dots, the classic assault bar and suspicion/detection indicators. Later down counters, throwable and weapon fire-mode indicators are hidden. The hostage count is hidden during assaults.
- Restores the classic TAB statistics screen, including objectives, contract information, loot, difficulty and experience progress. Also restores the smaller carried-loot frame and right-facing weapon icons.
- Brings back the classic generic loading screen and black mission introduction with gold difficulty skulls, without modern loading tips or contract backgrounds.
- Restores the classic stage-end results screen, cash and experience animations, and card-drop presentation. Original card-back artwork is included while modern cosmetic reward faces remain supported.
- Includes the four original Update 2 lobby idle animations, converted for the 64-bit game, and removes later weapon and Infamy-card props from lobby poses. Modern outfits and cosmetics remain supported.
- Places menu chat above the classic three-row wallet showing money, level and available skill points.
- Restores classic map color-grading behavior on 26 original playable stages and the original default escape van appearance where compatible.
- Suppresses optional modern feature announcements and Safehouse invitations while retaining important system dialogs. SuperBLT Mods, Mod Options, keybinds and the built-in ModWorkshop browser remain accessible from Options.

## Save Files and Multiplayer

- Original Pack uses the separate progress and local backup slot `save090.sav`, leaving vanilla progress in `save098.sav` unchanged.
- The mod uses its own matchmaking pool so players running Original Pack can play together without mixing with vanilla lobbies. It retains the modern network protocol and does not support joining the original 2013 Update 2 executable.
- The current game's heists, mission assets, DLC ownership checks, human character choices and cosmetic rewards are preserved wherever possible. Newer content without a 2013 equivalent is adapted to fit the classic experience.

## Installation and Important Notes

- Requires modern PAYDAY 2 (targeted at Update 250.1) and a current SuperBLT build. Install only one version of Original Pack at a time.
- Back up your saves. Earlier development builds used slot 99; progress is not automatically transferred to slot 90. Make sure `save090.sav` is not already used by another mod before launching.
- Full original map lighting has not yet been recreated. Classic color grading is restored, but original lighting assets are still required for exact visual fidelity.
- This is a development build. Automated regression and asset-conversion tests have passed, but complete live-game, multiplayer and animation playback testing remains pending.
- If the original lobby animations cause a startup crash, create an empty file named `disable_lobby_animations.txt` in the mod’s root folder and restart. This disables only the animation replacements.
