# Alien Invasion

## Summary

Will you help save the world from the alien invaders? *Alien Invasion* is a 2D tower-defense game that challenges you to defend your house from different types of aliens. Their goal is to destroy your house and ruin your life, but you need to stop them. You can fight these aliens using your cursor or with the help of allies. You can recruit allies such as henchmen, nurses, and wizards, and unlock opportunities to evolve and strengthen your allies as you progress through the waves. You can also unlock and upgrade abilities and defenses, including bombs, knockback, tower health, cursor fire rate, cursor damage range, and the coin magnet. You can purchase two additional defensive buildings, the sprinkler and zapper, to help protect your house. Both must be placed in designated areas. Each enemy you defeat drops a coin, and completing a wave rewards you with alien scrap. You can spend coins in the shop to upgrade allies, improve abilities, and purchase additional buildings. Alien scrap can be used to recruit additional aliens to help fight the invading forces. Will you survive until the final wave and fend off the aliens?

## Run

### Web version: [Play Alien Invasion](https://fydakin.itch.io/alien-invasion)

### Godot version: Godot 4.7.2

To run the project locally:
1. Clone or download the GitHub repository.
2. Open the project in Godot 4.7.2.
3. Open the battle scene at `Scenes/battle_scene.tscn`.
4. Press **F6** to run the battle scene directly.

## Play

1. Defend your house against waves of invading aliens.
2. Fight enemies using your cursor and recruitable allies.
3. Recruit and evolve henchmen, nurses, and wizards.
4. Unlock bomb and knockback abilities.
5. Upgrade tower health, cursor damage, fire rate, and coin magnet.
6. Unlock buildings such as the sprinkler and zapper that help fight against the aliens.
7. Earn coins from defeated enemies and alien scrap by completing waves.
8. Survive increasingly challenging waves until the final round.

## Development and Docs

- Open the battle scene and press **F6** to test it directly. Edit **Waves** on `WaveSpawner` in the Inspector. [Battle scene](Scenes/battle_scene.tscn)
- [All 15 waves and their timing](docs/waves.md)
- [Wave spawner script](Scripts/Core/Spawner.gd)

## Project Resources

[Web-playable version of your game](https://fydakin.itch.io/alien-invasion)  
[Trailer](https://www.youtube.com/watch?v=0QkIBDABtXQ&t=6s)  
[Press Kit](https://samuel-greene.github.io/ecs-179-project/product/)  
[Proposal](https://docs.google.com/document/d/1qwWCpMwKJGOLQ-rRJt8G8zisCa2XHFhv6zSWars0eWM/edit?usp=sharing)

## Gameplay Explanation

The goal of the game is to survive all 15 waves while protecting your base, which is your house. The game is intentionally challenging, and players may need multiple attempts to discover effective strategies. With enough upgrades, buildings, and allies, however, you can eventually defeat the invasion.

You start with 100 coins and 1 alien scrap. These resources can be used to recruit an ally, unlock an ability, or upgrade your existing mouse attack. During each wave, try to collect as many coins and as much alien scrap as possible so you can strengthen your character and army. Continue purchasing upgrades, buildings, and allies to improve your defenses and prepare for upcoming waves.

### Controls

- **A:** Activates the bomb ability (must be unlocked first).
- **D:** Activates the knockback ability (must be unlocked first).
- **Mouse:** Move the cursor over enemies to deal damage using your attack radius.

### Collecting Resources

- **Coins:** Defeated enemies drop coins. Move your cursor over them to collect them.
- **Alien Scrap:** Awarded automatically when a wave is completed.

There may be effective strategies for beating the game by choosing certain allies and upgrades. However, there is no single correct way to play. Players can decide which allies to recruit and which upgrades to purchase, making each run an opportunity to experiment with different strategies and discover their preferred way to win.

## External Code, Ideas, and Structure

If your project contains code that: 1) your team did not write, and 2) does not fit cleanly into a role, please document it in this section. Please include the author of the code, where to find the code, and note which scripts, folders, or other files that comprise the external contribution. Additionally, include the license for the external code that permits you to use it. You do not need to include the license for code provided by the instruction team.

If you used tutorials or other intellectual guidance to create aspects of your project, include reference to that information as well.

## Team Member Contributions

### Adam Geyer, GitHub username: adamgeyer

**Main Role:** Animation and Visuals

My main role was Animation and Visuals. I made the units, effects, and menus move and react so the player can see what's happening in every fight. Most of the art was single frame pixel sprites, so I built the motion in code instead of drawing frame by frame animations.

**Unit Animation** (Commits [c03b93a](https://github.com/samuel-greene/ecs-179-project/commit/c03b93a9f71da08239adc43a7432382c3140786a), [0e06ca2](https://github.com/samuel-greene/ecs-179-project/commit/0e06ca223a5955315f2532d00fc1e254cff757b2)):
- Implemented [SpriteAnimator.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Visuals/SpriteAnimator.gd), a component that gives any single frame sprite an idle bob, a walk bounce and an attack lunge, using tweens on position, scale and rotation.
- Any ally or alien gets animated by adding the component so new units didn't need new animation work.
- tied in to combat through a new `attacked` signal in `Attack.gd`, so the animation plays exactly when an attack fires without me changing anyones combat logic.
- Added a white hit flash when a unit takes damage, and a pixel burst when it dies, so players can tell what got hit and what died even in a crowded fight.
- Reduced the walk bob and removed a death spin after seeing them in game because they looked wrong in action

**Coins** (Commit [c03b93a](https://github.com/samuel-greene/ecs-179-project/commit/c03b93a9f71da08239adc43a7432382c3140786a)):
- Implemented [CoinDrop.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Visuals/CoinDrop.gd): when an alien dies, its coin pops out, hovers, then drops and bounces.
- The first version dropped and then hovered. I reversed it to hover first so the player sees the coin right at the kill, and shortened it to about 1.1 seconds so collecting doesn't slow down the fight.

**Ability and Placement Effects** (Commits [ff6e020](https://github.com/samuel-greene/ecs-179-project/commit/ff6e0206b2cb83465bc98c05cf8e313d2f185d20), [6ad3acb](https://github.com/samuel-greene/ecs-179-project/commit/6ad3acbdc8713c9b615c84787f9cbf73e7428413)):
- Made a beam in effect when a unit is placed ([PlacementFX.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Visuals/PlacementFX.gd)), so placement feels like the alien defense theme.
- Made the mushroom cloud explosion for the bomb, the shockwave for knockback, and the attack circle that follows the cursor.
- Made pixel countdown rings that showed ability cooldowns. They were later replaced by the ability panel.

**Ability Panel** (Commits [624e7a5](https://github.com/samuel-greene/ecs-179-project/commit/624e7a5c236dff8bb79ed33a7a30e6d57e417db6), [79a051e](https://github.com/samuel-greene/ecs-179-project/commit/79a051e891bf8f768b1ef5773dfab42dc2254d73)):
- Implemented [AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Visuals/AbilityPanel.gd), a top right panel where each ability's square fills from the bottom as it charges.
- When an ability is ready, the square pops, plays a blip, glows gold, and a key tag appears next to the cursor where the player is looking.
- Pressing an ability too early shakes the square and flashes it red, so the player knows it isn't ready instead of thinking the key did nothing
- Moved the abilities to the A and D keys, I originally did B for bomb and H for "hand" or knockback, but this just did not feel right and moving them to A and D was much more familiar.


**Shop and UI Visuals** (Commits [2cd02bc](https://github.com/samuel-greene/ecs-179-project/commit/2cd02bc9623d2dce52906cc95710cf7e90b3599f), [0e1277f](https://github.com/samuel-greene/ecs-179-project/commit/0e1277f58bb1017b51c482cee871c3136bfc524e), [b98f232](https://github.com/samuel-greene/ecs-179-project/commit/b98f23258c34f1d1021cfb6657dc5d77f9790528), [2dccb58](https://github.com/samuel-greene/ecs-179-project/commit/2dccb580e9cff3a53f3f80e26eaf15ccf173bf98), [ae42f76](https://github.com/samuel-greene/ecs-179-project/commit/ae42f76986874b60389b1a18d9e883509378308c), [a4a7545](https://github.com/samuel-greene/ecs-179-project/commit/a4a7545fc824bd8af96ca3e9b366d04961e88891)):
- Added shop card animations: cards lift and their icons wiggle on hover, squish on click, and show different feedback for a purchase and for not having enough money.
- Picked and added the Silkscreen pixel font so the UI matches the pixel art game.
- Fixed the shop layout so buy buttons line up no matter how long an item's text is.
- Built the shop wallet: coin and scrap counts in big color coded pills, made because players told us they couldn't find their money. It started centered then moved to the top-right when the Buildings tab needed the space.
- Made a bigger pixel art mouse cursor so it's easy to follow in a busy fight.

**Wave Banners and End Screen** (Commit [33295af](https://github.com/samuel-greene/ecs-179-project/commit/33295af6129bdfe691d99a81ccc7cc5bfde00777)):
- Added banners that announce the start and end of each wave.
- Added an end screen that slows the game down when you lose, and shows a high score that is saved between sessions.

**Sub Role:** Gameplay Testing

My sub role was gameplay testing. I played our builds and watched other people play them, then turned what I saw into notes and then fixes. 
- every time there was a major change to the game, I had somebody play the game and give me any and all feedback that they had. I kept a note and shared it with the Discord group, people in the group then took the advice and used it to make ourt game better.
- Players said they couldn't find their coin and scrap counts in the shop, which led to the wallet redesign above
- Bought henchmen stacked on top of each other and jittered, which led to the henchman spacing fix below
- After testing, I zoomed the camera out, set tower health to 100 and slowed movement in [0e1277f](https://github.com/samuel-greene/ecs-179-project/commit/0e1277f58bb1017b51c482cee871c3136bfc524e).

**Contributions outside of roles:**

**Buildings** (Commits [c1facb5](https://github.com/samuel-greene/ecs-179-project/commit/c1facb531c2b50a8d6b7e3e5982681b97891afb9), [ae42f76](https://github.com/samuel-greene/ecs-179-project/commit/ae42f76986874b60389b1a18d9e883509378308c)):
- Implemented two buildings the player buys in the shop: the Bug Zapper, which chains lightning across up to 3 nearby aliens and the Sprinkler which slows and damages every alien in its spray radius
- Made a shared [Building.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Building.gd) base class so a new building only needs its stats and its attack.
- Implemented [BuildingPlacer.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/BuildingPlacer.gd): buildings are placed on fixed lots once and stay there every battle until New Game. The lots are saved in `GameData.gd`.
- Buildings keep their damage between waves, and aliens target them just like units so protecting them is part of the strategy.
- Added range and damage upgrade tracks for both buildings to the skill tree plus a cap for each.
- Drew the pixel art for both buildings, including an 8-direction sprinkler head that turns toward where it sprays and the grass for used lots.

**Henchman Spacing** (Commit [869cac3](https://github.com/samuel-greene/ecs-179-project/commit/869cac3a01b5bf0bdf0fd0003892f14ad19c7159)):
- Henchmen used to pile up and jitter because they collided with each other.
- Turned off collisions between allies and added a force that gently pushes nearby allies apart so that they spread out across the lawn.

**Joint Contributions:**

My visuals sit on top of my teammates' systems. The shop and ShopItem are Felix's, and I added the animations, font, layout fixes and wallet. The building upgrade tracks extend Colin's skill tree. The ability panel shows Ivan's `AbilityManager` timers. The `attacked` signal went into Samuel's and Ivan's `Attack.gd`, and I coordinated it with Ivan instead of rewriting their attack logic. Building placement runs before Felix's Friendly Placer, which waits for it to finish.

---

**Adam Geyer's Competency Claims**

### Claim 1: Interaction Design — Mastered

**Name:** Adam Geyer  
**GitHub Username:** adamgeyer  
**Competency:** Interaction Design, Mastered  
**Relevant Game Systems:** Shop wallet, ability panel, ability key bindings, shop cards, cursor and attack circle

**Claim**

I claim Mastered in Interaction Design. I made several interaction changes based on what players actually did, and revised them after seeing the results. The main example is the shop currency display, which players could not find, and which I redesigned twice. I also built the ability panel which tells players when an ability is ready and why a key press did nothing.

**Technical Approach**

- **Shop wallet** ([Shop.gd `_build_wallet_bar`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/Shop.gd#L226-262)). Players kept saying they did not see their coin and scrap counts in the shop which matters because every shop decision depends on them. I moved both counters into one wallet bar of large pills with color coded borders (gold for coins, green for scrap) and 40 px icons with 36px numbers. The change only applies in the shop scene, so the battle HUD stays uncluttered. The counter nodes are re-parented rather than duplicated, so the existing counter code keeps updating them.
- **Ability panel** ([AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd), [624e7a5](https://github.com/samuel-greene/ecs-179-project/commit/624e7a5)). Bomb and knockback have cooldowns and before this the player had no way to tell when they were usable. Each square fills from the bottom as it charges. When it becomes ready it pops, plays one quiet blip, glows gold and a small key tag appears next to the cursor ([L60-90](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd#L60-90), [L187](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd#L187)). The tag sits next to the cursor because that is where the player is looking. Pressing a key too early shakes the square and flashes it red ([`deny()`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd#L49-53), called from [AbilityManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/AbilityManager.gd#L98-110)).
- **Key bindings** ([79a051e](https://github.com/samuel-greene/ecs-179-project/commit/79a051e)). The abilities moved from B/H to A and D. They were originally on B and H but when gameplay testing, it did not feel right at all and was awkward, so I moved them to a more familiar place.
- **Shop cards** ([2cd02bc](https://github.com/samuel-greene/ecs-179-project/commit/2cd02bc), [ShopItem.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/ShopItem.gd#L56-64)). Hover lift and icon wiggle, a press squish, and different success and failure feedback so buying or not having enough money is acknowledged immediately.

Alternatives I considered for the wallet:
- Keep the counters where they were and enlarge them: did not do this because they were still beside the cards people were reading.
- Flash the counter on every purchase: helps after buying, but not when deciding what to buy

**Relevant Implementation**

- [Shop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/Shop.gd#L226-262) — `_build_wallet_bar()`, the shop wallet
- [AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd) — charge, ready alert and deny feedback
- [AbilityManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/AbilityManager.gd#L98-110) — where `deny()` is called on an early key press
- [ShopItem.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/ShopItem.gd#L56-64) — shop card hover, press and purchase feedback

**Development and Iteration**

1. **First fix: centered wallet bar** ([2dccb58](https://github.com/samuel-greene/ecs-179-project/commit/2dccb58)). I was shown a few mockups and picked the centered bar.
2. **Second revision: top-right** ([ae42f76](https://github.com/samuel-greene/ecs-179-project/commit/ae42f76)). Once the Buildings tab was added, the shop needed that center space. I moved the wallet to the top-right corner, where players already look for currency in most games, and made it grow leftward as numbers get longer.
3. **Ability feedback.** The first version showed charge as countdown rings around the cursor ([6ad3acb](https://github.com/samuel-greene/ecs-179-project/commit/6ad3acb)). I replaced them with the top-right panel with ready alerts and a key tag at the cursor ([624e7a5](https://github.com/samuel-greene/ecs-179-project/commit/624e7a5)) [FILL: what you saw that made you change it], then changed the keys ([79a051e](https://github.com/samuel-greene/ecs-179-project/commit/79a051e)).
4. **Shop button alignment.** Fixed after the Buy buttons ended up at different heights for different text lengths ([0e1277f](https://github.com/samuel-greene/ecs-179-project/commit/0e1277f), [b98f232](https://github.com/samuel-greene/ecs-179-project/commit/b98f232)).

**Testing and Evaluation**

- There was a lot of testing and evaluation throughout the entire process of making this game, and I believe that is where the best feedback came from. After the wallet moved, no players were asking where the money was or how much they had or what they could buy with it.
- One example is moving the B and H to A and D, many people even said "this is much better"


**Why This Is Mastered**
ign for a reason (Nielsen's visibility of system status; putting feedback where the player is already looking) weighed and re
The changes came from watching what players did, not just from building features. I chose each alternative and revised the wallet a second time when the game changed around it. The before and after play testing results above show whether each change worked.

**Your Contribution**

I found the counter problem through playtesting and player comments, chose the centered wallet from the options, asked for it to be moved top-right once the Buildings tab needed the space, chose the key bindings, and tested each version in game. I wrote the code for the wallet, the ability panel and the shop card animations and I integrated and committed it. The shop and ability systems underneath are Felix's, Colin's and Ivan's.

**Supporting Evidence**

- [Commit 2dccb58](https://github.com/samuel-greene/ecs-179-project/commit/2dccb58) — First wallet version (centered).
- [Commit ae42f76](https://github.com/samuel-greene/ecs-179-project/commit/ae42f76) — Wallet moved to the top right.
- [Commit 624e7a5](https://github.com/samuel-greene/ecs-179-project/commit/624e7a5) — Ability panel with ready alerts and deny feedback.
- [Commit 79a051e](https://github.com/samuel-greene/ecs-179-project/commit/79a051e) — Ability keys moved to A and D.
- [Commit 2cd02bc](https://github.com/samuel-greene/ecs-179-project/commit/2cd02bc) — Shop card animations and Silkscreen font.

### Claim 2: Evaluation and Iteration — Mastered

**Name:** Adam Geyer  
**GitHub Username:** adamgeyer  
**Competency:** Evaluation and Iteration — Mastered  
**Relevant Game Systems:** Ally movement, buildings, balance, animation feel

**Claim**

I claim Mastered in Evaluation and Iteration. My sub role was gameplay testing. I repeatedly played and watched others play, identified specific problems, changed the game, and checked whether the change worked sometimes needing a second revision when the first was not enough.

**Technical Approach**

- **Henchmen stacking** ([869cac3](https://github.com/samuel-greene/ecs-179-project/commit/869cac3)). Bought henchmen piled on top of each other and jittered. The cause was that allies collided with each other, and with several patrolling the same point they kept pushing each other in place. My fix had three parts:
  - Allies ignore collisions with each other ([`_ignore_ally_collisions`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L37-44)).
  - A separation force pushes nearby allies apart scaled by how close they are ([`_get_separation`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L46-60)).
  - Each ally's patrol center drifts with that push so they settle in different spots instead of fighting over one ([L104-109](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L104-109)).

  I considered keeping collisions and using random patrol offsets but random off sets still overlap with enough units, and collisions were the source of the jitter.
- **Balance and camera** ([0e1277f](https://github.com/samuel-greene/ecs-179-project/commit/0e1277f)). After testing I zoomed the camera out, set tower health to 100 and slowed movement. Towards the end rounds, the game felt very cluttered and you could not see the aliens on the screen anymore because you would have so many allies that they would beat them before they actually entered, so I just zoomed out to fix this problem and it worked much better and felt much better.
- **Building readability** ([c1facb5](https://github.com/samuel-greene/ecs-179-project/commit/c1facb5)). The first sprinkler used painted on water, which did not show what it was doing. I replaced it with an animated arcing jet, then an 8-direction sprite strip so the head visibly turns toward where it sprays and then removed the range ring which cluttered the battle field once the spray itself showed the area.

**Relevant Implementation**

- [Friendly.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L37-60) — ally collision exceptions and separation force
- [Friendly.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L104-109) — drifting patrol centers
- [Sprinkler.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Sprinkler.gd) — the sprinkler's spray visuals
- [CoinDrop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/CoinDrop.gd) — the reversed shortened coin animation

**Development and Iteration**

- **Separation took two passes.** The first strength and radius still left groups overlapping, so I increased both and added the drifting patrol centers (the final values are [`SEPARATION_RADIUS`/`SEPARATION_STRENGTH`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L10-12)).
- **Animation feel.** The coin first dropped and then hovered. I reversed it to hover then drop because players should see the coin before it lands and shortened it to about 1.1 s so collecting stays fast. I reduced the walk bob, and removed a death spin from the death effect because it looked wrong in play.
- **Currency visibility.** Two revisions... see the Interaction Design claim.

**Testing and Evaluation**
- I tested all of these changed by playing the game and trying to replicate the problem after I had made the fixes, if the problem persisted or the game did not feel right, i changed more, but if it felt right, I moved onto the next thing.
- more importantly, I tested each of these changes with other people actually playing the game, because what really matters is if they enjoy the game or not.


**Why This Is Mastered**

Each change follows the same cycle: observe a specific problem, find its cause, change the game, then check again. More than one fix took a second pass when the first was not enough (separation strength, the sprinkler visuals, the wallet). I also removed things that tested badly (the death spin, the range ring) not only added things.

**Your Contribution**

The testing, the observations and the decisions about what to change are mine: what to fix, when a fix was not enough, what to keep and what to remove. `Friendly.gd` is Samuel's script. my change added the spacing behavior.

**Supporting Evidence**

- [Commit 869cac3](https://github.com/samuel-greene/ecs-179-project/commit/869cac3) — Henchman spacing fix.
- [Commit 0e1277f](https://github.com/samuel-greene/ecs-179-project/commit/0e1277f) — Camera zoom, tower health and movement speed changes.
- [Commit c1facb5](https://github.com/samuel-greene/ecs-179-project/commit/c1facb5) — Sprinkler visual iterations.
- [Commit 2dccb58](https://github.com/samuel-greene/ecs-179-project/commit/2dccb58) and [Commit ae42f76](https://github.com/samuel-greene/ecs-179-project/commit/ae42f76) — Two revisions of the shop wallet.

### Claim 3: Game Systems — Mastered

**Name:** Adam Geyer  
**GitHub Username:** adamgeyer  
**Competency:** Game Systems — Mastered  
**Relevant Game Systems:** Buildings (Bug Zapper, Sprinkler), lots, skill tree upgrades, save data, alien targeting

**Claim**

I claim Mastered in Game Systems for the buildings system. Buildings are bought in the shop, placed on fixed lots, fight on their own, can be attacked and destroyed, carry damage between waves, remember their lot between battles, and are upgraded through the skill tree. Changing one of these rules has consequences for the others, which shaped the design.

**Technical Approach**

- **Shared base class** ([Building.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Building.gd#L1-36)). Each building builds its own collision, health bar and sprite in code, so a new building only needs a subclass with stats and an attack. Buildings join the `friendlies` group, so aliens target them the same way they target units and the house.
- **Bug Zapper** ([BugZapper.gd `_zap`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BugZapper.gd#L38-64)): every 1.4 s it hits the closest alien, then chains to the closest unhit alien within 130 px, up to 3 targets (5 with the Overload capstone), with damage falling 10 to 7 to 5. It's strong against groups and weak against one tough alien.
- **Sprinkler** ([Sprinkler.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Sprinkler.gd#L75-85)): every 0.5 s it damages and slows every alien in its radius. I added a slow to aliens ([Alien.gd `apply_slow`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Alien.gd#L116)) that keeps the strongest slow and lasts slightly longer than one tick, so it stays on while aliens are inside.
- **Lots and saving** ([BuildingPlacer.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BuildingPlacer.gd#L1-8)). A building is placed by hand once. Its lot is saved in [`GameData.building_lots`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/GameData.gd#L24-25) ([save and load](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/GameData.gd#L57-82)), it returns there every battle until New Game ([`_begin`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BuildingPlacer.gd#L45-68)), and a built on lot turns to grass. Placement runs before unit placement, and `FriendlyPlacer` waits for the `finished` signal.
- **Upgrades** ([SkillTree.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd#L39-44), [L271-283](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd#L271-283)): range +12% and damage +15% per level, with capstones: Overload (Zapper chains to 5 targets) and Deep Freeze (the Sprinkler's slow goes from 0.6× to 0.35× speed).

**Relevant Implementation**

- [Building.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Building.gd#L1-36) — shared building base class
- [BugZapper.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BugZapper.gd#L38-64) — chain lightning
- [Sprinkler.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Sprinkler.gd#L75-85) — area damage and slow
- [BuildingPlacer.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BuildingPlacer.gd) — lot placement and saved lots
- [GameData.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/GameData.gd#L57-82) — saving and loading building lots
- [SkillTree.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd#L271-283) — building upgrade tracks and capstones
- [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Alien.gd#L116) — `apply_slow()`

**Development and Iteration**

The rules interact, and each decision was made with its consequences in mind:
- **Damage carries over between waves, and a destroyed building is gone until the next battle.** If health refilled every wave, buildings would be a one-time purchase with no ongoing cost. Carrying damage makes protecting them part of the strategy. Because aliens target them, they also pull aliens away from the house, which is a real tradeoff: they help the house, but you can lose them.
- **Lots are remembered until New Game.** At first, buildings had to be placed again every battle. That added a placement step to every battle for no new decision, so I chose to keep the lot and only clear it on New Game. Consequence: the save data had to store lots by name, and placement had to skip buildings whose lot is still free.
- **Buildings use the battle scene's fixed lots, not free placement.** Buildings have collision, so free placement could block alien paths or the unit placement area. Lots make the choice about *which* lot, not pixel-perfect positioning.
- **Slow plus damage.** The Sprinkler's slow keeps aliens inside the Zapper's range and the cursor's attack circle longer, so the two buildings combine. The slow uses "strongest wins" rather than stacking, so several slows cannot freeze aliens completely.

**Testing and Evaluation**

[FILL: how you tested, e.g. "placed both buildings, played waves 1-5, and checked that damage carried over, that a destroyed building came back next battle, that buildings returned to their lot after quitting and relaunching, and that New Game cleared the lots." Add any balance observations, e.g. how much the Sprinkler helped on a specific wave.]

Known limits: the lot list comes from the battle scene so renaming a lot node breaks a saved lot (the building then asks to be placed again). Upgrade values were tuned by feel.

**Why This Is Mastered**

The buildings system is not one feature but a set of connected rules: targeting, damage carry-over, saved lots, upgrades and the slow. Each rule was chosen for its effect on the others and on player strategy, and those decisions and their costs are explained above. I also tested the edge cases (destroyed buildings, relaunching, New Game) and named the system's known limits.

**Your Contribution**

I designed how buildings should behave in the game and made the rule decisions above: damage carries over, lots are kept until New Game, buildings go on the existing lots, and what each building is good against. I tested them in play and committed them. The skill tree and its panel are Colin's, and I added the building tracks. `FriendlyPlacer` is Felix's, and I made it wait for building placement.

**Supporting Evidence**

- [Commit c1facb5](https://github.com/samuel-greene/ecs-179-project/commit/c1facb5) — Buildings, lots, upgrades and pixel art.
- [Commit ae42f76](https://github.com/samuel-greene/ecs-179-project/commit/ae42f76) — Lots saved until New Game, grass on used lots.
- [FILL: a screenshot or clip of both buildings in a wave.]

### Claim 4: Versioning and Team Development — Mastered

**Name:** Adam Geyer  
**GitHub Username:** adamgeyer  
**Competency:** Versioning and Team Development — Mastered  
**Relevant Game Systems:** Animation, combat effects, placement effects, buildings, and all cross-team integration

**Claim**

I claim Mastered in Versioning and Team Development. I was a visuals and testing member adding work on top of four teammates' systems. I chose how to branch, merge and mark my changes so that the work stayed reviewable and never overwrote a teammate's code.

**Technical Approach**

- **Feature branches merged through pull requests:** `animation` to [PR #1](https://github.com/samuel-greene/ecs-179-project/pull/1), `combat-fx` to [PR #2](https://github.com/samuel-greene/ecs-179-project/pull/2), `placement-and-mushroom` to [PR #7](https://github.com/samuel-greene/ecs-179-project/pull/7) (merged by Colin). 
- **Merging `main` into my branch before opening a PR,** so conflicts were fixed on my side and the reviewer only saw my changes ([81ac77d](https://github.com/samuel-greene/ecs-179-project/commit/81ac77d)).
- **Separating my files from my teammates':** my scripts live in their own `Scripts/Visuals/` folder. Animation ties in to combat through one new `attacked` signal instead of edits to combat logic so my branches rarely touched files other people were changing.
- **Marking every edit to a teammate's file:** each of the 42 lines I changed in someone else's script carries a `# NEW` comment, for example in [Shop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/Shop.gd), [SkillTree.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd#L39-44), [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Alien.gd#L20) and [Friendly.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L10-12). The owner can find and review exactly what I added to their file.
- **Respecting ownership:** when the gun alien's shooting needed gameplay fixes, I kept my part to visuals and sent Ivan the list instead of changing his systems.

**Relevant Implementation**

- [Scripts/Visuals/](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals) — my separate visuals folder
- [SpriteAnimator.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/SpriteAnimator.gd) — hooks into combat through the `attacked` signal
- [Shop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/Shop.gd), [SkillTree.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd), [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Alien.gd), [Friendly.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd) — teammates' files with my `# NEW` markers

**Development and Iteration**

My first local copy was a ZIP download, not a clone, so it couldn't pull teammates' changes. I recloned and moved my work over. When a `Attack.gd` rewrite and new scene variants broke my animation hookup, I rebuilt it on the new version instead of overwriting theirs.

For the later smaller pieces (like the ability panel, cursor, key rebind, wave banners, henchman spacing, wallet and buildings), I committed on `main` after pulling and merging teammates' work first ([c1b2fc0](https://github.com/samuel-greene/ecs-179-project/commit/c1b2fc0)). I did this honestly because we had little time and our team agreed that pushing and testing right away would make things go much faster.

**Testing and Evaluation**

Before asking for a merge, I checked that each PR merged with no conflicts. After every merge I pulled and ran the project to confirm nothing broke.

**Why This Is Mastered**

I didn't just use branches. I chose a workflow that fit my role of adding a layer across everyone else's code: separate folders, a signal hook instead of editing combat, and `# NEW` markers so every edit to a teammate's file can be reviewed. I adapted that workflow when the project changed underneath me.

**Your Contribution**

The branching, PRs, merge decisions, markers and coordination were mine. I used Claude to learn more git commands and to check that branches would merge cleanly.

**Supporting Evidence**

- [Pull Request #1](https://github.com/samuel-greene/ecs-179-project/pull/1) — `animation` branch.
- [Pull Request #2](https://github.com/samuel-greene/ecs-179-project/pull/2) — `combat-fx` branch.
- [Pull Request #7](https://github.com/samuel-greene/ecs-179-project/pull/7) — `placement-and-mushroom` branch, merged by Colin.
- [Commit 81ac77d](https://github.com/samuel-greene/ecs-179-project/commit/81ac77d) — Merging `main` into my branch before opening a PR.
- [Commit c1b2fc0](https://github.com/samuel-greene/ecs-179-project/commit/c1b2fc0) — Pulling teammates' work before pushing.

### Claim 5: Code Standards and Review — Mastered

**Name:** Adam Geyer  
**GitHub Username:** adamgeyer  
**Competency:** Code Standards and Review — Mastered  
**Relevant Game Systems:** Shop, skill tree, aliens, allies, save data, ability manager, and my own visuals and buildings code

**Claim**

I claim Mastered in Code Standards and Review. Most of my work had to plug into code other people wrote: Felix's shop and placer, Colin's skill tree, Ivan's ability manager and aliens, and Samuel's allies and attacks. I read and reviewed that code first, followed each file's existing conventions, and kept my own code to standards that let teammates review and extend it.

**Technical Approach**

- **Reviewing before extending.** Before adding building tracks to Colin's `SkillTree.gd`, I read how existing tracks store levels and capstones and reused the same `mult()` and `has_capstone()` pattern instead of a parallel system ([SkillTree.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd#L271-283)). Before adding the alien slow I read Ivan's movement code and applied the slow at the single place where velocity is set ([Alien.gd L105](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Alien.gd#L105)), so nothing else changed. Before making `FriendlyPlacer` wait for building placement I read Felix's placement flow and used a `finished` signal rather than reordering his code.
- **Reviewing teammates' code for problems.** While wiring up the gun alien's visuals, I found gameplay bugs in code I didn't own: the wrong script on its attack node and a bug in how velocity was read. I reported them to Ivan instead of patching them silently. [FILL: any teammate PRs you formally reviewed or approved, with links, and what you commented.]
- **Standards in my own code:**
  - Static types and return types throughout (e.g. [CoinDrop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/CoinDrop.gd), [AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd)).
  - Named constants instead of magic numbers ([`SEPARATION_RADIUS`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd#L10-12), [`BUILDING_RANGE_STEP`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd#L39-44)).
  - `##` doc comments on public functions.
  - One shared [Building.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Building.gd#L1-36) base class, so a new building is a short subclass instead of copied code.
  - `# NEW` comments on all 42 lines I added to teammates' files, so each owner can review my changes.

**Relevant Implementation**

- [SkillTree.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd#L271-283) — building tracks reusing the existing `mult()` / `has_capstone()` pattern
- [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Alien.gd#L105) — slow applied at the one place velocity is set
- [Building.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Building.gd#L1-36) — shared base class instead of copied code
- [CoinDrop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/CoinDrop.gd), [AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd) — typed GDScript with named constants and doc comments

**Development and Iteration**

My first animation hookup edited combat logic directly. After reading Samuel's and Ivan's `Attack.gd`, I replaced that with one `attacked` signal so their code stayed theirs. When their rewrite of `Attack.gd` landed, I rebuilt my hook on the new version rather than keeping my old copy.

**Testing and Evaluation**

After each integration I ran the game to check that the teammate's feature still behaved as before: shop purchases, skill tree levels and alien movement without a slow.

**Why This Is Mastered**

I made judgment calls about someone else's code: reuse their pattern or add my own, where to hook in, and what to change versus report back. I also held my own code to standards (types, constants, a base class, review markers) that i chose so that the team could review it.

**Your Contribution**

The reviewing, the integration decisions and the bug reports were mine. Claude helped write some of the code, I checked, tested and committed it.

**Supporting Evidence**

- [Shop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/Shop.gd), [SkillTree.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/SkillTree.gd), [GameData.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Components%20(Data)/GameData.gd), [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Alien.gd), [Friendly.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Friendly.gd) — All 42 of my `# NEW` markers in teammates' files.
- [Commit c1facb5](https://github.com/samuel-greene/ecs-179-project/commit/c1facb5) — Buildings integrated into Colin's skill tree and Felix's placer.
- [Commit 869cac3](https://github.com/samuel-greene/ecs-179-project/commit/869cac3) — Spacing added to Samuel's `Friendly.gd`.

### Claim 6: Interaction Loops — Mastered

**Name:** Adam Geyer  
**GitHub Username:** adamgeyer  
**Competency:** Interaction Loops — Mastered  
**Relevant Game Systems:** Ability charge-and-use cycle, coin collection, battle → shop → battle

**Claim**

I claim Mastered in Interaction Loops. I designed and revised the feedback for the game's repeated cycles so that each step tells the player what just happened and what they can do next.

**Technical Approach**

- **Ability loop:** use: cooldown (the square fills) ... ready (pop, blip, gold glow, key tag at the cursor) ... use again ([AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd#L60-90)). Pressing too early shakes the square and flashes it red ([`deny`](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd#L49-53)). The player has to track two timers while fighting with the mouse, so the "ready" signal comes to where they're already looking instead of making them check the corner.
- **Coin loop:** an alien dies ... its coin pops out and hovers, then drops ([CoinDrop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/CoinDrop.gd#L66-104)) ... the player sweeps the cursor over it ... the coin is spent in the shop. The cursor is also the weapon, so collecting coins pulls the player toward where fights just happened. The hover makes the reward visible right at the kill.
- **Battle → shop → battle loop:** wave banners mark the start and end of each wave ([33295af](https://github.com/samuel-greene/ecs-179-project/commit/33295af)), the shop wallet makes spending decisions readable (see Interaction Design), and buildings keep their lot and damage between waves (see Game Systems). Each battle's result therefore carries into the next.

**Relevant Implementation**

- [AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd#L60-90) — the ready step of the ability loop
- [AbilityPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/AbilityPanel.gd#L49-53) — `deny()` for early presses
- [CoinDrop.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Visuals/CoinDrop.gd#L66-104) — coin pop, hover and drop
- [BuildingPlacer.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BuildingPlacer.gd#L45-68) — buildings return to their lot each battle

**Development and Iteration**

- **Coin:** the first version dropped and then hovered. I reversed it to hover then drop, so the player sees the coin before it lands and cut it to about 1.1 s so collecting doesn't slow the fight down.
- **Abilities:** countdown rings around the cursor ([6ad3acb](https://github.com/samuel-greene/ecs-179-project/commit/6ad3acb)) → the top-right panel with ready alerts and a cursor tag ([624e7a5](https://github.com/samuel-greene/ecs-179-project/commit/624e7a5))  keys moved to A and D ([79a051e](https://github.com/samuel-greene/ecs-179-project/commit/79a051e)). [FILL: what you saw that made you replace the rings.]
- **Buildings:** at first they had to be placed again every battle. I removed that step because it added work to every loop with no new decision.

**Testing and Evaluation**
- testing for all of this again ties into gameplay testing. I would have people play it and watch their behavior to see if things were intuitive to them or not.

**Why This Is Mastered**

I treated each cycle as a loop... what the player does, what the game shows, and what that leads the player to do next. I changed specific steps after seeing them in play, reversed the coin, replaced the rings, and removed the replacement step.

**Your Contribution**

I designed how these cycles should work and feel, decided each revision, and tested them. The ability timers are Ivan's `AbilityManager`, and coin value and pickup range belong to the team's coin system.

**Supporting Evidence**

- [Commit 6ad3acb](https://github.com/samuel-greene/ecs-179-project/commit/6ad3acb) — First version: countdown rings around the cursor.
- [Commit 624e7a5](https://github.com/samuel-greene/ecs-179-project/commit/624e7a5) — Replaced by the ability panel.
- [Commit 79a051e](https://github.com/samuel-greene/ecs-179-project/commit/79a051e) — Keys moved to A and D.
- [Commit c03b93a](https://github.com/samuel-greene/ecs-179-project/commit/c03b93a) — Coin animation.
- [Commit 33295af](https://github.com/samuel-greene/ecs-179-project/commit/33295af) — Wave banners.
- [FILL: a short clip of the ability panel and coins during a wave.]

### Claim 7: Design Context — Mastered

**Name:** Adam Geyer  
**GitHub Username:** adamgeyer  
**Competency:** Design Context — Mastered  
**Relevant Game Systems:** Buildings and lots, visual style

**Claim**

I claim Mastered in Design Context. I studied how tower defense games handle building placement and turned that into specific rule decisions. I compared alternatives and say why I chose what I chose.

**Technical Approach**

- **Precedent: fixed build spots.** In *Kingdom Rush*, you choose *which* spot to build on, not exact positions. Our buildings go on the battle scene's fixed lots for the same reason (see the Game Systems claim): the decision is strategic, and buildings can't block paths.
- **Rejected alternative: free placement,** as in *Bloons TD*. Our buildings have collision, so free placement could block alien paths or overlap units and placement becomes a precision task instead of a choice.
- **Setting-driven rules.** The defenses are things a house would have, and their mechanics come from what they are:
  - A **sprinkler** slows and damages in an area, because water spreads.
  - A **bug zapper** chains lightning between nearby aliens, because electricity jumps.

  Players can guess what each one does from its look.
- **Persistence.** Many tower-defense games reset towers each level. Ours keep their lot and damage until a New Game because in our game you're defending the same house night after night.
- **Presentation:** pixel-art effects, the Silkscreen font and arcade-style feedback match the Space-Invaders-style aliens.

**Relevant Implementation**

- [BuildingPlacer.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BuildingPlacer.gd) — fixed lot placement
- [BugZapper.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/BugZapper.gd#L38-64) — chain lightning, from what a bug zapper is
- [Sprinkler.gd](https://github.com/samuel-greene/ecs-179-project/blob/1adc22d29f1a3d61fb3eb68204a4cce6c86db31b/Scripts/Core/Sprinkler.gd#L75-85) — area spray and slow, from what a sprinkler is

**Development and Iteration**

At first buildings had to be placed again at the start of every battle, like towers that reset each level. That made sense in a genre where every level is a new map but our game is the same house every night. I changed it so buildings keep their lot until New Game. The sprinkler's look also went through several versions (painted-on water, an animated jet, then an 8-direction head that turns as it sprays) until its mechanic, an area spray, was readable from the art alone.

**Testing and Evaluation**

- again, I tested all of this with people actually playing the game as well as playing it myself.

**Why This Is Mastered**

I didn't copy a genre feature. I compared two precedents (fixed spots vs. free placement), picked one for reasons specific to our game (collision and paths), departed from the genre where our setting called for it (persistence), and derived mechanics from the setting.

**Your Contribution**

The research, comparisons and rule choices are mine. Claude helped outline and write some code, I filled in NUMEROUS outlines and also checked all of the code that Claude made.

**Supporting Evidence**

- [Commit c1facb5](https://github.com/samuel-greene/ecs-179-project/commit/c1facb5) — Buildings on fixed lots.
- [Commit ae42f76](https://github.com/samuel-greene/ecs-179-project/commit/ae42f76) — Buildings stay until New Game.
- [Commit 2cd02bc](https://github.com/samuel-greene/ecs-179-project/commit/2cd02bc) — Silkscreen pixel font matching the arcade style.


### Samuel Greene, GitHub username:

**Main Role: Systems and Tools Engineer**

**Sub Role: Game Feel**

**Contributions outside of roles:**

**Joint contributions:**

### Colin Daugherty, GitHub username:

**Main Role:** Technical Artist

**Sub Role:** Audio

**Contributions outside of roles:**

**Joint contributions:**

### Ivan Savkin, GitHub username:

**Main Role:** Movement/Physics

**Sub Role:** Press Kit and Trailer

**Contributions outside of roles:**

**Joint contributions:**

### Felix Walden, GitHub username: fjwalden

**Main Role:** Game Logic

My main role was Game Logic. I implemented several core systems that were used throughout the development of the game. 

**Shop/ShopItem** (Commit [d5ffbaf](https://github.com/samuel-greene/ecs-179-project/commit/d5ffbaff498927787e3d3dfc0623585bf52a07eb), [4c81ff0](https://github.com/samuel-greene/ecs-179-project/commit/4c81ff060284ce21ff1e7968fccc25c478872cad)): 
- Implemented the basic functionality of the Shop. The Shop is filled with different ShopItems.
- The Shop Containers allowed us to expand the shop with additional items without needing to manually add them to the Shop scene. Instead of needing to update the UI by hand when introducing a new item, ShopItem allowed us to create a new item with a price, name, item type, and description. Then, it would add the item to the shop seamlessly using the add_item function.
- ShopItems have their own name, price, and description fields. They also have a buy button. The player can add ShopItems to the shop through the add_item() function, which creates a new ShopItem with a set name, description, price, item type, and a link to where the icon lives in the file system. This item then gets added to the Shop’s UI through the ‘Content’ HFlowContainer.
- Implemented the functionality that reduced a player's coin count by the correct amount when they pressed the buy button on the ShopItem.
- Implemented the basic UI functionality of the Shop with separate categories for upgrades and allies. This was later expanded upon heavily by the art team.

<img width="395" height="217" alt="Screen Shot 2026-12-10 at 4 17 33 PM" src="https://github.com/user-attachments/assets/dbee9b05-3b11-4d7d-947a-27fa57241674" />

ShopItem.tcsn.


**Wizard/Nurse Friendlies** (Commit [b21b25a](https://github.com/samuel-greene/ecs-179-project/commit/b21b25a11341188ad3b74c67d7dbe78eb7a9ec6e), [2db7f2a](https://github.com/samuel-greene/ecs-179-project/commit/2db7f2a42b8b15ee2242009a64496948cba60f84)):
Implemented both the Wizard friendly and the Nurse friendly characters.
- Utilized the RangeAttack for the Wizard with a fireball projectile in order to damage aliens from a distance.
- Wizard initially had a system to target hordes of enemies instead of individual ones, but this was later changed. 
- Created the original Wizard and Fireball art using Piskel. These were later changed.
- The Nurse is implemented to heal allies from a range, but does not have her own attack. The Nurse decides on an ally to heal based on their relative distance to the Nurse and how much damage they have taken. The Nurse will move towards allies in order to get close enough to heal them.
- Created the art for the Nurse using Piskel.
- Implemented the particle effect that surrounds the Nurse when she heals. I did this using the built-in GPUParticles2D that Godot offers with a custom HealSpark art that I created in Piskel. This adds some more game-juice to the game and actively communicates that the Nurse is healing. 

<img width="96" height="96" alt="Healer" src="https://github.com/user-attachments/assets/8297cb66-3fdd-49b6-8a53-8de31520ad83" />

Nurse Sprite.


**Friendly Placer** (Commit [4611124](https://github.com/samuel-greene/ecs-179-project/commit/4611124010ca0ac49920254666925a4645356363)):
- Implemented the Friendly Placer. The player uses the Friendly Placer immediately after they press the shop's Start Game button to place their friendlies all over the map. 
- There needed to be a system to keep track of the number of friendlies the player had purchased and had available to place. I used the GameData.gd file to store information about how many of each friendly had been purchased.
- The Friendly Placer alerts players how many friendlies they have by adding up the individual number of friendlies purchased in GameData.
- The Friendly Placer shows a preview of the current friendly the player can place through the create_preview() function, which creates a preview with a modulated transparency. This transparent sprite follows the player's cursor so that they know where they are placing the friendly on the battle scene.
- Once a friendly is placed, it decrements the value in GameData and adds the friendly to the scene.
- This friendly placer supports every different type of friendly, and therefore can be reused easily when new friendlies are added to the game.

Relevant Files: 

<img width="324.5" height="238.5" alt="Screen Shot 2026-12-10 at 3 51 05 PM" src="https://github.com/user-attachments/assets/884b4e35-0efc-4884-963b-93303b3791f8" />

Preview of the Friendly Placer.


**Coins and Health Bar** (Commit [d19666b](https://github.com/samuel-greene/ecs-179-project/commit/d19666b541ba355d8bb646c0c7da43311b741f83)):
- Implemented the basic coin functionality and Health Bar functionality.
- Implemented a basic coin that instantiated as a new scene on enemy death.
- Created the GameData.gd file, which is used to keep track of the number of coins the player has. This was later expanded to keep track of even more data, including how many of each friendly a player purchases.
- Additionally implemented a basic health bar functionality into HealthBar.gd, which allowed us to assign an automatically updating health bar to the house, aliens, and allies.

**Damage Numbers and Healing Numbers** (Commit [621dad3](https://github.com/samuel-greene/ecs-179-project/commit/621dad330a0d622a96cfb560e065717c26408667)):
- Added damage and healing numbers to the game, which allowed for a visual representation of damage and health gained.
- Created a new DamageNumbers scene with a red text label. HealthComponent then uses the show_damage_number() to instantiate a new DamageNumbers scene.
- A similar implementation was created in order to show the Healing numbers as well, using a green label instead. This was created for the Nurse, as she is the only one with healing capabilities. 

**Sub Role:** Tutorial Design (Commit [39e487](https://github.com/samuel-greene/ecs-179-project/commit/39e4870c865b167e717835e4555a109026c7e20d)):

My subrole consisted of creating the tutorial for the player.  I wanted the Henchman to introduce the player to the game. My choice in implementing it this way was to make the friendlies feel more personable to the player. The Henchman welcomes the player to Alien Invasion and introduces the player to the core concepts by highlighting certain areas of the screen. 

Whenever the Henchman introduces a certain topic, it gets highlighted. For example, when the Henchman says “Purchase a troop and press Begin Game to begin the fight!”, the Begin Game button in the bottom right corner is highlighted.

I wrote the Henchman dialogue, which goes through buying allies, introducing coins and scraps, the Start Game button, and the different tabs within the shop. 

<img width="424" height="511" alt="Screen Shot 2026-12-10 at 3 52 01 PM" src="https://github.com/user-attachments/assets/d144ed36-9465-4c2e-8311-7899704af0ba" />

Joint Contributions:

I implemented the basic implementation of the Shop and the ShopItem; However, the whole Shop.tcsn was a joint project. The Shop was expanded upon by the UI team to implement the art into the shop. I additionally did not implement the Buildings or Abilities section of the Shop.

### Emily Nguyen, GitHub username: Heybobcat754

**Main Role: Level and World Designer**

I worked on the game's level progression and encounter design. My contributions included designing and configuring environmental events within the wave progression and implementing gameplay effects that interact with invading aliens.

I created a reusable environmental event system with two events: Meteor Shower and Freeze. I configured Meteor Shower to activate on Waves 4 and 8 and Freeze to activate on Wave 6. These events introduce variation into encounters and interact with the existing wave-spawning and alien behavior systems.

**Sub-Role: Narrative Design**

I worked on introducing the game's narrative through the opening Emergency Alert panel. The introduction establishes the situation by explaining that an unidentified alien force has entered the neighborhood and threatens the player's home.

I implemented the panel and its start button so players can read the introduction before choosing to begin the first wave. I also disabled automatic wave starting to give players control over when gameplay begins.

Additionally, I added environmental event announcements that communicate Meteor Shower and Freeze events during gameplay. These announcements connect the game's narrative presentation with its gameplay systems by informing players about important environmental changes.

**Contributions Outside of Roles**

I did not have a separate major contribution outside my assigned roles. I also participated in integrating and testing my features within the shared project.

**Joint Contributions**

I developed my environmental event system and introduction panel as my individual contributions. However, these features depended on integration with the team's existing wave progression, alien behavior, and battle scene systems.

I connected my environmental event manager to the existing `WaveSpawner` signal and used the team's `WaveData` configuration. My implementation was then integrated into the shared project through [Pull Request #16](https://github.com/samuel-greene/ecs-179-project/pull/16).

## Competency Claims

### Claim 1: Game Systems — Developed

**Name:** Emily Nguyen  
**GitHub Username:** Heybobcat754  
**Competency:** Game Systems — Developed  
**Relevant Game Systems:** Environmental Events, Wave Progression, Alien Behavior

**Claim**

I am claiming Developed in Game Systems for my implementation of a reusable environmental event system in *Alien Invasion*. I designed and implemented wave-based environmental events that change combat conditions and make encounters more varied.

I implemented two environmental events: Meteor Shower and Freeze. These events interact with the existing wave progression and alien behavior systems to affect gameplay during specific waves.

**Technical Approach**

I created an `EnvironmentalEventManager` that listens for the `wave_started` signal from the existing `WaveSpawner`. When a new wave begins, the manager checks the corresponding `WaveData` configuration and activates any environmental events enabled for that wave.

I implemented two environmental events:

- **Meteor Shower:** Periodically creates meteor impacts that target invading aliens and deal damage within an impact radius.
- **Freeze:** Temporarily stops alien movement and attacks. After the configured duration, aliens regain their normal behavior and appearance.

I configured the events to occur at specific points in the game's progression:

- **Wave 4:** Meteor Shower.
- **Wave 6:** Freeze.
- **Wave 8:** Meteor Shower.

The system also supports configurable properties, including meteor duration, impact interval, impact radius, damage, and freeze duration.

I chose to implement a separate `EnvironmentalEventManager` rather than placing all environmental event logic directly inside the `WaveSpawner`. This separates the responsibility of managing wave progression from the responsibility of handling environmental effects. It also allows event behavior to be configured through `WaveData` instead of requiring changes to the wave-spawning logic whenever an event is added or adjusted.

The system connects several existing game components:

1. `WaveSpawner` signals when a new wave begins.
2. `EnvironmentalEventManager` responds to that signal and checks the event configuration.
3. `WaveData` determines which events are enabled and their settings.
4. `Alien` provides the behavior needed for effects such as freezing and restoring alien movement.

This approach makes the environmental event system reusable and allows it to interact with the game's existing mechanics.

**Relevant Implementation**

- [EnvironmentalEventManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/EnvironmentalEventManager.gd)
- [WaveData.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20%28Data%29/WaveData.gd)
- [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Alien.gd)
- [WaveSpawner script](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Spawner.gd)
- [battle_scene.tscn](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/battle_scene.tscn)

**Development and Iteration**

I created `EnvironmentalEventManager.gd` and integrated it into the battle scene. I also modified `WaveData.gd` to support environmental event settings and updated `Alien.gd` with freeze and unfreeze functionality.

During development, I addressed issues involving property names, type inference, restoring alien movement and appearance after freezing, and positioning event announcements so they would not overlap with other HUD elements.

The final implementation keeps event behavior separate from the main wave-spawning logic while allowing the events to interact with existing game systems.

My implementation was submitted through [Pull Request #16](https://github.com/samuel-greene/ecs-179-project/pull/16), which was approved and merged into the main branch.

**Testing and Evaluation**

I tested the environmental events in the game and verified that:

- Meteor Showers activate on their configured waves and damage nearby aliens.
- Freeze temporarily prevents aliens from moving and attacking.
- Aliens return to normal movement, attacks, and appearance after the freeze duration ends.
- Environmental event announcements appear correctly in the HUD.
- The integrated project runs from a fresh GitHub clone.

These tests helped verify that the events work during gameplay and integrate with the existing wave and alien systems.

**Your Contribution**

My main role was **Level and World Designer**, and my sub-role was **Narrative Design**. I personally implemented the environmental event manager, configured the events for specific waves, integrated the system into the battle scene, and tested the resulting gameplay behavior.

I used ChatGPT for programming guidance and debugging assistance, then reviewed and applied the changes and tested the implementation in Godot.

**Supporting Evidence**

- [EnvironmentalEventManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/EnvironmentalEventManager.gd) — Reusable environmental event implementation.
- [WaveData.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20%28Data%29/WaveData.gd) — Configuration for environmental events.
- [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Alien.gd) — Alien freeze and unfreeze behavior.
- [battle_scene.tscn](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/battle_scene.tscn) — Integration into the main battle scene.
- [Pull Request #16](https://github.com/samuel-greene/ecs-179-project/pull/16) — Review and merge history.
- [Commit 1a8e958](https://github.com/samuel-greene/ecs-179-project/commit/1a8e958) — Implementation commit.

### Claim 2: Engine Usage — Developed

**Name:** Emily Nguyen  
**GitHub Username:** Heybobcat754  
**Competency:** Engine Usage — Developed  
**Relevant Engine Features:** Godot Nodes, Scenes, Signals, GDScript, and Resource Configuration

**Claim**

I am claiming Developed in Engine Usage for my work integrating new gameplay and narrative features into *Alien Invasion* using Godot. I used the engine's scene and node structure, signals, GDScript, and resource configuration to implement features that work within the existing game.

My contribution involved more than creating standalone scripts. I integrated the environmental event system into the battle scene, connected it to the existing wave progression system, and used Godot's scene structure to introduce the game's opening narrative.

**Technical Approach**

I used Godot's node-based architecture to organize and integrate my features.

For the environmental event system, I created an `EnvironmentalEventManager` node and integrated it into `battle_scene.tscn`. The manager connects to the existing `WaveSpawner` through its `wave_started` signal, allowing it to respond when a new wave begins.

I also used the `WaveData` resource to configure environmental events. This allowed me to specify which waves activate Meteor Shower or Freeze without placing all event settings directly inside the wave-spawning script.

For alien behavior, I modified `Alien.gd` to support freezing and unfreezing. This allowed the environmental event manager to temporarily change alien behavior while preserving the ability to restore the aliens afterward.

I also created an `IntroPanel` using a separate GDScript file and integrated it into the battle scene. The panel displays the opening emergency alert and uses a button to begin the first wave.

**Relevant Implementation**

- [EnvironmentalEventManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/EnvironmentalEventManager.gd) — Event manager implemented as a Godot node.
- [IntroPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/IntroPanel.gd) — Controls the opening narrative panel and starts gameplay.
- [battle_scene.tscn](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/battle_scene.tscn) — Integrates the new nodes and features into the battle scene.
- [WaveData.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20%28Data%29/WaveData.gd) — Defines the environmental event configuration.
- [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Alien.gd) — Implements alien freeze and unfreeze behavior.
- [Pull Request #16](https://github.com/samuel-greene/ecs-179-project/pull/16) — Shows the implementation and integration of these features.

**Development and Iteration**

During development, I worked with Godot's scene and script structure to integrate my features into the existing project. I addressed issues involving script properties, type inference, signal connections, and restoring alien behavior after freezing.

I also adjusted the battle scene's HUD layout so environmental event announcements would display without overlapping the existing wave indicator.

These changes required me to understand how my scripts interacted with existing nodes and scenes, rather than treating each feature as an isolated implementation.

**Testing and Evaluation**

I tested the integrated features in Godot and verified that:

- The opening narrative panel appears when the battle scene starts.
- Pressing the start button hides the introduction and begins Wave 1.
- The environmental event manager responds to wave-start signals.
- Event configurations activate the appropriate events on Waves 4, 6, and 8.
- Frozen aliens return to their normal behavior and appearance after the configured duration.
- The integrated project runs from a fresh GitHub clone.

**Your Contribution**

My main role was **Level and World Designer**, and my sub-role was **Narrative Design**. I personally created and integrated the environmental event manager and introduction panel, modified the relevant scripts and resources, and tested the features in the Godot project.

I used ChatGPT for programming guidance and debugging assistance, then reviewed and applied the changes and tested the implementation in Godot.

**Supporting Evidence**

- [Pull Request #16](https://github.com/samuel-greene/ecs-179-project/pull/16) — Implementation and integration of my features.
- [Commit 1a8e958](https://github.com/samuel-greene/ecs-179-project/commit/1a8e958) — My implementation commit.
- [battle_scene.tscn](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/battle_scene.tscn) — Scene integration.
- [EnvironmentalEventManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/EnvironmentalEventManager.gd) — Node and signal-based event implementation.
- [IntroPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/IntroPanel.gd) — Introduction panel behavior.

### Claim 3: Interaction Design — Developed

**Name:** Emily Nguyen  
**GitHub Username:** Heybobcat754  
**Competency:** Interaction Design — Developed  
**Relevant Features:** Opening Introduction, Start Button, Environmental Event Announcements, and HUD Feedback

**Claim**

I am claiming Developed in Interaction Design for my work improving how players receive information and interact with *Alien Invasion*. I implemented an opening introduction that explains the game's situation and gives players a clear way to begin defending their home.

I also implemented environmental event announcements that communicate important gameplay changes to the player. These additions help make the game's progression and environmental events more understandable during gameplay.

**Technical Approach**

I designed an Emergency Alert introduction panel to establish the game's situation before the first wave begins.

The panel includes:

- **Title:** EMERGENCY ALERT
- **Story introduction:** Explains that an unidentified alien force has entered the neighborhood and threatens the player's home.
- **Start button:** DEFEND YOUR HOME

I implemented the panel in `IntroPanel.gd` and integrated it into `battle_scene.tscn`. The player presses the start button to dismiss the introduction and begin Wave 1. I also disabled the wave spawner's automatic start so the player has an opportunity to read the introduction before gameplay begins.

I also added announcements for environmental events so players receive information when special hazards occur.

The announcements include:

- **Meteor Shower:** Warns players about incoming meteor activity and explains that the impacts can damage invading aliens.
- **Freeze:** Notifies players about the extreme cold event and explains that alien movement and attacks are temporarily frozen.

I integrated these messages into the battle scene's HUD and adjusted their positioning so they would not overlap with the existing wave indicator.

These additions provide information at important moments instead of requiring players to figure out every new gameplay event without explanation.

**Development and Iteration**

During development, I worked on the introduction panel's behavior and its integration with the existing battle scene.

One important change was disabling automatic wave progression at the beginning of the battle. This ensures that the introduction appears before the first wave starts and that the player controls when to begin.

I also adjusted the environmental event announcement layout after identifying that the messages could overlap with the existing wave indicator. I repositioned the announcements to make the information easier to read during gameplay.

**Testing and Evaluation**

I tested the interaction and feedback features in Godot and verified that:

- The Emergency Alert panel appears when the battle scene starts.
- The introduction explains the game's situation.
- The start button dismisses the panel and begins Wave 1.
- The game does not automatically start the first wave before the player presses the button.
- Meteor Shower and Freeze announcements appear when their corresponding events activate.
- Event announcements display without overlapping the wave indicator.

These tests helped verify that the new interface elements communicate the intended information and work correctly within the existing gameplay experience.

**Your Contribution**

My main role was **Level and World Designer**, and my sub-role was **Narrative Design**. I personally implemented the Emergency Alert introduction, connected its start button to the beginning of gameplay, added environmental event announcements, and adjusted the HUD layout.

I used ChatGPT for programming guidance and debugging assistance, then reviewed and applied the changes and tested the implementation in Godot.

**Supporting Evidence**

- [IntroPanel.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/IntroPanel.gd) — Introduction panel and start-button behavior.
- [battle_scene.tscn](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/battle_scene.tscn) — Integration of the introduction panel and event announcements.
- [EnvironmentalEventManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/EnvironmentalEventManager.gd) — Environmental event activation and announcement behavior.
- [Pull Request #16](https://github.com/samuel-greene/ecs-179-project/pull/16) — Review and integration of my implementation.
- [Commit 1a8e958](https://github.com/samuel-greene/ecs-179-project/commit/1a8e958) — Implementation commit.

### Claim 4: Game Design Reasoning — Developed

**Name:** Emily Nguyen  
**GitHub Username:** Heybobcat754  
**Competency:** Game Design Reasoning — Developed  
**Relevant Design Elements:** Encounter Pacing, Environmental Events, Wave Progression, and Gameplay Variety

**Claim**

I am claiming Developed in Game Design Reasoning for my work designing and integrating environmental events into the wave progression of *Alien Invasion*.

As the Level and World Designer, I wanted to introduce environmental events that would make encounters more varied as players progressed through the game. I designed two events, Meteor Shower and Freeze, to affect invading aliens in different ways and create additional gameplay situations.

Rather than activating these events continuously, I configured them to occur during selected waves. This allowed environmental events to become part of the game's encounter progression without changing every wave with additional effects.

**Technical Approach**

I designed two environmental events with different gameplay effects:

- **Meteor Shower:** Periodically creates meteor impacts that damage invading aliens within an impact radius.
- **Freeze:** Temporarily stops alien movement and attacks before allowing them to return to normal behavior.

These events provide different forms of gameplay interaction. Meteor Shower introduces periodic damage to enemies, while Freeze temporarily changes enemy behavior by preventing them from moving and attacking.

I placed the events at specific points in the wave progression:

- **Wave 4:** Meteor Shower.
- **Wave 6:** Freeze.
- **Wave 8:** Meteor Shower.

I used this arrangement to introduce environmental events at selected points rather than making every wave follow the same encounter pattern. The alternating event types also provide variation between the waves that feature special environmental effects.

I configured the events through `WaveData` so their timing and properties could be adjusted independently of the main wave-spawning logic. This made it easier to experiment with event placement and settings as part of the game's encounter design.

**Design Decisions**

Several design decisions influenced my implementation:

- **Variety between encounters:** I introduced two different environmental events instead of relying on a single repeated effect. This gives players different situations to encounter as they progress.
- **Selective event placement:** I assigned environmental events to Waves 4, 6, and 8 instead of activating them on every wave. This makes their appearances more distinct within the progression.
- **Different effects on enemies:** Meteor Shower damages invading aliens, while Freeze temporarily prevents their movement and attacks. These different effects create distinct gameplay situations.
- **Integration with existing mechanics:** I connected the environmental events to the existing wave progression and alien behavior systems so they would affect actual gameplay rather than function only as visual effects.

These decisions helped make environmental events part of the game's encounter design and progression.

**Development and Iteration**

During development, I implemented the event manager and configured the environmental events for their respective waves.

I also addressed issues that affected the intended gameplay experience. For example, I improved the freeze and unfreeze behavior so aliens could return to their normal movement, attacks, and appearance after the event ended.

I adjusted the environmental event announcements in the HUD so players could receive information about incoming events without the messages overlapping with the existing wave indicator.

These improvements helped ensure that the environmental events functioned as intended and communicated their effects during gameplay.

**Testing and Evaluation**

I tested the environmental events in Godot and verified that:

- Meteor Shower activates on Waves 4 and 8.
- Meteor impacts damage nearby invading aliens.
- Freeze activates on Wave 6 and temporarily stops alien movement and attacks.
- Frozen aliens return to their normal behavior and appearance after the event ends.
- Environmental event announcements appear when their corresponding events activate.
- The events function alongside the existing wave progression and alien behavior systems.

These tests helped verify that the environmental events produced the intended gameplay effects and were integrated into the existing encounters.

**Your Contribution**

My main role was **Level and World Designer**, and my sub-role was **Narrative Design**. I personally designed the placement of environmental events within the wave progression, implemented the event manager, configured the events, and tested their effects on gameplay.

I used ChatGPT for programming guidance and debugging assistance, then reviewed and applied the changes and personally tested the implementation in Godot.

**Supporting Evidence**

- [EnvironmentalEventManager.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/EnvironmentalEventManager.gd) — Implementation of the environmental events and their gameplay effects.
- [WaveData.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20%28Data%29/WaveData.gd) — Configuration of environmental events within the wave progression.
- [Alien.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Alien.gd) — Alien behavior changes during the Freeze event.
- [Spawner.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Spawner.gd) — Existing wave progression system.
- [battle_scene.tscn](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/battle_scene.tscn) — Integration of environmental events into the gameplay scene.
- [Pull Request #16](https://github.com/samuel-greene/ecs-179-project/pull/16) — Implementation and review history.
- [Commit 1a8e958](https://github.com/samuel-greene/ecs-179-project/commit/1a8e958) — Implementation commit.


## 
## Claim 1: Game Design Reasoning — Developed

**Name:** Felix Walden  
**GitHub Username:** fjwalden  
**Competency:** Versioning and Team Development at Developed  

I am claiming Developed in Versioning and Team Development. 

Throughout the game development process, I updated our team’s Discord server on what I was working on and the dates I was planning to finish certain aspects of the game. I wrote detailed Git commit descriptions to describe what aspects of the game I had updated. This allowed my teammates to easily understand the updates that I made to the project. Team communication throughout the project was very important. 

Throughout the length of the project, we had two separate group meetings over Discord and Zoom. We discussed as a team the direction that we wanted the game to go in and clarified what our separate roles should do. 

I additionally solved merge conflicts. While I was working on my Wizard character, there were merge conflicts with the Shop because I had not pulled from the origin for so long. I had to go in and solve the merge conflict by deciding which conflicting code to remove and which to keep to make sure the game still ran as intended.

I learned how to manually approve branches and merge them when I needed to merge a separate branch into the main branch for a team member. Changes were not showing up in the main branch, so I had to go into the branches of our project and manually approve the merge. [The merge request can be found here.](https://github.com/samuel-greene/ecs-179-project/commit/284143a16ac360d76da7df90fcd275f4065ab32d). 

Throughout this project, I have become technically advanced in using Git, GitHub Desktop, and Discord to coordinate my own workflow with the team.


<img width="458" height="770" alt="Screen Shot 2026-12-10 at 9 21 14 PM" src="https://github.com/user-attachments/assets/7541f99e-4bb9-4dfc-9e42-ee1487a0bd80" />


Here is an example of team communication through Discord.


<img width="1129" height="392" alt="Screen Shot 2026-12-10 at 9 21 33 PM" src="https://github.com/user-attachments/assets/82f64a6b-3695-4058-841a-4b077f19836f" />


Here is an example of me writing a descriptive push request to the team.

### Relevant Files:
https://github.com/samuel-greene/ecs-179-project/commit/284143a16ac360d76da7df90fcd275f4065ab32d


## Claim 2: Evaluation and Iteration - Mastered

**Name:** Felix Walden  
**GitHub Username:** fjwalden  
**Competency:** Evaluation and Iteration at Mastered  

I am claiming Mastery in Evaluation and Iteration for my implementation of two different friendly characters, the balancing of those characters, and my friendly placer.

<ins>**Wizard:**</ins>


Our game started off with a single friendly, the Henchman, but from the beginning, we wanted to expand the number of friendlies that the player could choose from. I wanted to add a wizard character to the battle as I have always enjoyed mage-like characters in video games. I decided to implement a wizard character that shot fireballs in order to give the game a mystical feel. The wizard initially worked similarly to the henchman, but with a ranged fireball attack instead of a melee attack.

I created a new Wizard.tscn file, along with the [Wizard.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Wizard.gd) file. The Wizard is a character with similar properties to the henchman (a health bar, collision shape, sprite). The Wizard has a ranged attack, which is used to shoot a blue fireball at enemies.

The Wizard was evaluated multiple times after being implemented. Initially, the Wizard moved at a speed of 30, and his fireball projectile moved at a speed of 600. After testing the Wizard in battle, it was apparent that he was firing too quickly. He also had a hard time getting close enough to enemies to damage them. Therefore, his movement speed was increased to 60, and his projectile speed was changed to 400. After testing the Wizard character again, it was apparent that these changes had improved his effectiveness in battle and stopped the Wizard from feeling like a sluggish character. 

<ins>**Nurse:**</ins>


After implementing the Wizard, I realized that the friendlies were dying quickly in battle. I realized that gameplay would be more interesting if there was a way to heal allies throughout the match and keep them alive longer. I implemented a healer character that followed friendlies around and allowed their health to be replenished throughout the battle. This character is implemented through [Healer.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/Friendlies/Healer.gd) and [Healer.tscn](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/Friendlies/Healer.tscn). 

The Healer was eventually renamed the Nurse, in order to fit more consistently with the theme of living in a neighborhood. The Nurse was equipped with a healing ability. This allowed for more interesting gameplay, as friendlies were not dying as quickly. I tested the healing ability by timing the amount of time a single friendly survived with a Nurse and without a Nurse. Without the Nurse, the Henchman lasted 18 seconds. With the Nurse, the Henchman lasted 45 seconds. Without a Nurse, the Wizard lasted 24 seconds. With the Nurse, the Wizard lasted 30 seconds. Through this testing, it became clear that the Nurse allowed allies to survive for a longer period of time. 

<ins>**FriendlyPlacer:**</ins>


Once the user had bought friendlies, they needed a way to spawn into the game. My first implementation consisted of a friendly spawn point on the map. This friendly spawn point had different coordinates on the battle scene for friendlies to spawn into. The friendlies would randomly spawn in one of the four areas. 

After playing the game multiple times, I realized this approach had significant technical and gameplay limitations. The player had no choice in where the friendlies spawned, which made gameplay uninteresting and unpredictable. Additionally, we would need to expand the number of available coordinates for friendlies to spawn, which would be tedious. This previous implementation can be found in [FriendlySpawner.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/FriendlySpawner.gd).

To fix this issue, I implemented the [FriendlyPlacer](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/FriendlyPlacer.gd), which allows the player to choose where to spawn their troops on the map. The Friendly Placer fixed the issue of the spawning feeling unpredictable, as players are allowed to position the troops themselves. It also fixed the issue of constantly needing to expand the coordinates for the previous friendly spawner. It is also easily expandable to other allies that are added to the game. 

When a new change was implemented, I evaluated the result of that change and implemented a new feature to make it more balanced. When the Wizard was implemented, I added the Nurse to fix the problem of friendlies dying too quickly. When the Friendly Spawner was implemented, I evaluated it, realized the disadvantages of that system, and replaced it with the Friendly Placer. 

I tested the Friendly Placer by placing friendlies in multiple different areas and seeing if they still placed correctly. I additionally tried to place a very large amount of friendlies to check if the logic still stayed consistent, and it did without any issues.

AI Use: AI was used to assist with programming the target selection for the Nurse. I implemented the healing effects, healing numbers, and healing ability myself.

### Relevant Files:
https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/FriendlyPlacer.gd
https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/Friendlies/Healer.gd
https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/Friendlies/Healer.tscn
https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/Wizard.gd



## Claim 3: Interaction Loops - Mastered

**Name:** Felix Walden  
**GitHub Username:** fjwalden  
**Competency:** Interaction Loops at Mastered  

### Claim

I am claiming Mastered in Interaction Loops for the implementation of the Shop and Friendly Placer. The main gameplay loop throughout the game is from Shop to Battle and Battle to Shop. The player gets to spend their currency in the shop in order to increase their chances of winning the battle. If the player does not succeed, they re-enter the shop to spend the currency they won in the battle.

### Technical Approach

In Salen and Zimmerman’s “The Art of Game Design,” the authors discuss in their section on Interaction that “The only way to properly represent this webwork is to allow the audience to explore its nooks and crannies to let them generate causes and observe effects. Thus, the highest and most complete form of representation is interactive representation.” We wanted the player to have a high level of interactivity in our game in order to make the player’s actions feel meaningful. The upgrades they purchase and which allies to add to the fight should largely determine the outcome of the battle.

Our development team wanted the game to be an infinite-loop style Tower Defense game. The interaction loop travels from the shop to the battlefield. The loop is shown below.

<img width="423" height="284" alt="Screen Shot 2026-12-10 at 9 23 05 PM" src="https://github.com/user-attachments/assets/f94a7ff1-8023-4d48-9d65-c6cb0bbf6d99" />

I implemented the Shop area of this interaction loop. Through the Shop, the player has the ability to buy troops and upgrades. The Shop runs on [ShopItems](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/ShopItem.tscn), implemented in [ShopItem.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20(Data)/ShopItem.gd). Each ShopItem has a buy button. When the player clicks the button, the price is deducted from their total currency. This feeds into the loop of meaningful decisions the player has to make, as they have to balance the available currency they have. 

I implemented the [Coin](https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/Templates/Coin.tscn) dropping when an enemy dies. This adds currency to the player’s balance when they defeat an enemy. It does this by instantiating a new coin scene where the enemy was defeated. 

When designing the game, our team considered restricting players to one of each friendly, which could be upgraded over time. However, we found that allowing the player to purchase multiple of the same type of friendly led to more interactive gameplay. We decided to continue this implementation after the Final Festival. The different strategies that emerged from choosing between friendly types were directly observed during the game jam. Our team observed some players choosing to purchase only Wizards, and some choosing to purchase a variety of different ally types. This showcases that the decision to allow for purchasing of multiple of a single type of friendly directly led to different strategies being formed. We also observed players changing their strategy when they lost a battle, leading to better gameplay. When a player noticed that their friendlies were dying too quickly, they bought more healers. Similarly, if a player noticed that their house was getting destroyed due to a lack of damage, they opted for more Henchmen and Wizards.

The friendly placer mechanic that I implemented in [FriendlyPlacer.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/FriendlyPlacer.gd) allows for even more choice in the game. The FriendlyPlacer gives the player the choice to place friendlies wherever they would like in the battle. Although the friendlies do wander over time to target aliens, their starting positions are essential, as they tend to stay in their wandering areas at the beginning of the game. This means players must factor in which friendlies they are buying and where to place them when they are doing their decision-making. The FriendlyPlacer allows for more decision making for the player, which we wanted to maximize in our game. 

Through the FriendlyPlacer and the Shop, I connected two essential parts of the interaction loop. When a player purchases a friendly, it increments the value in [GameData.gd](https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20(Data)/GameData.gd). Then, when a player is placing the friendlies on the battlefield, the values in GameData.gd get decremented. This connects the purchasing and the placement system together.

To test this system, I added print statements to check the currency. When a player successfully purchased a friendly, I checked that the friendly count went up and the currency went down. When I placed friendlies in the battlefield, I checked to see if the friendly count went down. I tested this across multiple different types of friendlies. I also tested an invalid purchasing condition and ensured that the currency did not decrement if the player did not have enough money to purchase the friendly. 

### Relevant Files:
https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20(Data)/GameData.gd
https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Core/FriendlyPlacer.gd
https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/Templates/Coin.tscn
https://github.com/samuel-greene/ecs-179-project/blob/main/Scripts/Components%20(Data)/ShopItem.gd
https://github.com/samuel-greene/ecs-179-project/blob/main/Scenes/ShopItem.tscn


