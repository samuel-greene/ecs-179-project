# Alien Invasion

## Summary

Will you help save the world from the alien invaders? *Alien Invasion* is a 2D tower-defense game that challenges you to defend your house from different types of aliens. Their goal is to destroy your house and ruin your life, but you need to stop them.

You can fight these aliens using your cursor or with the help of allies. You can recruit allies such as henchmen, nurses, and wizards, and unlock opportunities to evolve and strengthen your allies as you progress through the waves. You can also unlock and upgrade abilities and defenses, including bombs, knockback, tower health, cursor fire rate, cursor damage range, and the coin magnet.

You can purchase two additional defensive buildings, the sprinkler and zapper, to help protect your house. Both must be placed in designated areas. Each enemy you defeat drops a coin, and completing a wave rewards you with alien scrap. You can spend coins in the shop to upgrade allies, improve abilities, and purchase additional buildings. Alien scrap can be used to recruit additional aliens to help fight the invading forces.

Will you survive until the final wave and fend off the aliens?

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

## Game Pitch

Alien Invasion is a 2D tower-defense game where players must protect their home from waves of invading aliens. Players defend their house by attacking enemies using the cursor, recruiting friendly units, and purchasing upgrades to strengthen their defenses. As the invasion progresses, players can unlock new abilities, buildings, and allies to help them survive increasingly difficult waves. Defeated aliens drop coins and resources that can be used to improve defenses and prepare for future encounters. With different enemy types, environmental events, and a variety of upgrades, players must adapt their strategy and manage their resources to survive the invasion and defend their home.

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

### Adam Geyer, GitHub username:

**Main Role: Animation and Visuals**

**Sub Role: Gameplay Testing**

**Contributions outside of roles:**

**Joint contributions:**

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
