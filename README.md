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
___

### Colin Daugherty, GitHub username: ColinDaugherty25

**Main Role: Technical Artist**

I created the game's pixel-art style, built tools that generate the art, and brought everything (battle, shop, title screen, and HUD) into one consistent look.

**Pixel art generators** ([`tools/art/`](https://github.com/samuel-greene/ecs-179-project/tree/main/tools/art); commits [fd53b8b](https://github.com/samuel-greene/ecs-179-project/commit/fd53b8b), [c9d8d1e](https://github.com/samuel-greene/ecs-179-project/commit/c9d8d1e), [a70fc03](https://github.com/samuel-greene/ecs-179-project/commit/a70fc03), [828b76c](https://github.com/samuel-greene/ecs-179-project/commit/828b76c)):
- Most of the game's art is drawn by Python scripts instead of by hand, so any sprite can be redrawn by changing a value and rerunning a script.
- My first pass replaced the placeholder art with pixel sprites for the four aliens, the henchman, coins, the house, and the lawn.
- `space.py` builds the title screen from layered value noise and scatters the stars. `wizard.py` redraws the Wizard and fireball to match the rest of the art. `neighbor.py` draws Tom. `skills.py` draws the scrap, upgrade pips, capstones, and lock icons.

**Battle background** ([d186855](https://github.com/samuel-greene/ecs-179-project/commit/d186855)): the lawn, roads, and building lots the battle takes place on.

**UI theme and shop look** ([7dd95f0](https://github.com/samuel-greene/ecs-179-project/commit/7dd95f0), [35a2df5](https://github.com/samuel-greene/ecs-179-project/commit/35a2df5), [1143c21](https://github.com/samuel-greene/ecs-179-project/commit/1143c21)): a shared [`PixelTheme.tres`](Themes/PixelTheme.tres) with pixel buttons, panels, the shop background, and logo, so every menu uses the same style. I also made the shop icons and laid out the Upgrades tab.

**Title screen** ([2729c0e](https://github.com/samuel-greene/ecs-179-project/commit/2729c0e), [deb16ab](https://github.com/samuel-greene/ecs-179-project/commit/deb16ab); [`TitleScreen.gd`](Scripts/Visuals/TitleScreen.gd)): a space intro where a UFO crashes into Earth, the story lore, aliens beam into the neighborhood, and the logo and menu. 

**HUD and cursor** ([2f173dc](https://github.com/samuel-greene/ecs-179-project/commit/2f173dc), [dd558e5](https://github.com/samuel-greene/ecs-179-project/commit/dd558e5), [489505d](https://github.com/samuel-greene/ecs-179-project/commit/489505d)): I redesigned the ability HUD as see-through squares that fill as they charge and glow when ready. I hid the cursor behind the attack circle and added the scrap counter. [`Effects.gd`](Scripts/Visuals/Effects.gd) holds the particles used for hits and Tom.

**Sub Role: Audio**

**Sound system** ([f994fa0](https://github.com/samuel-greene/ecs-179-project/commit/f994fa0); [`UISounds.gd`](Scripts/Audio/UISounds.gd)): one file handles every sound effect and the music.
- It hooks up every button in the game automatically through the scene tree's `node_added` signal.
- It plays sounds through a pool of 16 reusable audio players, so long sounds like the bomb aren't cut off.
- The same sound can't replay within 50 ms, which keeps bursts of kills from becoming noise.
- Hover sounds go through a filter so they stay subtle.
- Music fades between the menu and battle tracks.

**Sourcing, mixing, and hookup:** menu button sounds and menu music ([c07aafc](https://github.com/samuel-greene/ecs-179-project/commit/c07aafc)), in-game sound effects ([ffea1eb](https://github.com/samuel-greene/ecs-179-project/commit/ffea1eb), [cc27ed7](https://github.com/samuel-greene/ecs-179-project/commit/cc27ed7)), ability, wave, and battle music sounds ([5025f8b](https://github.com/samuel-greene/ecs-179-project/commit/5025f8b)), scrap sounds ([939e9a1](https://github.com/samuel-greene/ecs-179-project/commit/939e9a1)), and Tom's sounds ([16fab66](https://github.com/samuel-greene/ecs-179-project/commit/16fab66)). Each sound has its own volume and pitch setting so the mix stays balanced.

**Licensing** ([8437cb0](https://github.com/samuel-greene/ecs-179-project/commit/8437cb0)): I used free-use sounds and music. Every source is listed in [`Sounds/CREDITS.txt`](Sounds/CREDITS.txt).

**Contributions outside of roles:**

- **Skill tree upgrade system** ([`SkillTree.gd`](Scripts/Components%20(Data)/SkillTree.gd), [`SkillTreePanel.gd`](Scripts/Visuals/SkillTreePanel.gd); [7993107](https://github.com/samuel-greene/ecs-179-project/commit/7993107), [28c6011](https://github.com/samuel-greene/ecs-179-project/commit/28c6011), [4866315](https://github.com/samuel-greene/ecs-179-project/commit/4866315), [63b07fe](https://github.com/samuel-greene/ecs-179-project/commit/63b07fe), [757d92a](https://github.com/samuel-greene/ecs-179-project/commit/757d92a)): 11 upgrade tracks for allies, the cursor, abilities, and buildings. Each has 4 stat levels, then a maxed out ability (Brawler, Fireburst, Mulcher, Group Heal, Overcharge, Quick Fuse, and others), the cost rises with each level.
- **Save and continue** ([7993107](https://github.com/samuel-greene/ecs-179-project/commit/7993107), [60409b4](https://github.com/samuel-greene/ecs-179-project/commit/60409b4)): scrap, skill levels, unlocks, and the last wave reached are saved with `ConfigFile`. When a save exists, the title screen asks Continue or New Game.
- **Tom, the lawnmower neighbor** ([16fab66](https://github.com/samuel-greene/ecs-179-project/commit/16fab66); [`Mower.gd`](Scripts/Core/Mower.gd)): a tank that deals splash damage. He finds the densest group of aliens, drives through it, and then overheats for a moment.
- **Pause menu** ([c621109](https://github.com/samuel-greene/ecs-179-project/commit/c621109), [e998109](https://github.com/samuel-greene/ecs-179-project/commit/e998109)): Esc pauses the game, with options to resume or quit to the shop.
- **Balance pass** ([4871863](https://github.com/samuel-greene/ecs-179-project/commit/4871863)): separate scrap prices for each ally, a higher bomb price, and gentler alien health and damage growth per wave.
- **Bug fixes** ([cc27ed7](https://github.com/samuel-greene/ecs-179-project/commit/cc27ed7)):
  - The game-over sound was cut off and doubled with the tower sound, so I delayed the scene change with a SceneTree timer.
  - Extra friendlies spawned on top of each other, so I spread them in rings around the spawn points.
  - Coins are now collected by hovering over them instead of clicking.
- **Merging:** I merged most of the team's pull requests (14 of 20).

**Joint contributions:**

- **Shop:** Felix built the shop and `ShopItem`. I restyled it, added the Upgrades tab, made abilities one-time purchases, and fixed Henchmen purchases.
- **Wizard and Nurse:** Felix implemented both. I redrew the Wizard and fireball art, added their upgrade tracks, and added the Nurse's Group Heal ability in `Healer.gd`.
- **Ability HUD:** Adam built the original panel ([624e7a5](https://github.com/samuel-greene/ecs-179-project/commit/624e7a5)), and I redesigned it ([2f173dc](https://github.com/samuel-greene/ecs-179-project/commit/2f173dc)).
- **Scrap economy and waves:** Sam wrote the wave spawner and made scrap buy allies ([e57252b](https://github.com/samuel-greene/ecs-179-project/commit/e57252b)). I added the scrap pickups dropped when a wave is cleared, plus the ally prices and wave growth tuning.
- **Opening alert:** Emily wrote the intro narrative ([1a8e958](https://github.com/samuel-greene/ecs-179-project/commit/1a8e958)). I restyled it to match the game and made it show only on the first battle of a save ([bb33eb3](https://github.com/samuel-greene/ecs-179-project/commit/bb33eb3)).
___

# Ivan Savkin, GitHub username: fydakin
## Main Role: Movement/Physics: 

I created the tracking and movement for all of the aliens and allies. The tracking for the friendlies and enemies is the same coding and you just switch around who they are targeting depending on which group the code was going into. The movement was done in a way so that the enemies chase and then attack you with no fancy movement. Out of range it finds the nearest target, then moves towards that target, if the target is in range it starts executing the attack. We want the enemies funneling towards the main base without getting stuck anywhere else and going towards other friendlies far away. If they are too far away they should not go towards them. Here is example for one of the aliens code that they all share: 
https://github.com/samuel-greene/ecs-179-project/commit/9cb434427eea391a50ebc4e5e7828c059294ee30#diff-15074f39ce12577a7f9ef42cb87c47d23ecc1ac26fb2cf909416a528383804c4R32

The friendly movement is a little more complicated since they have to get around the tower while keeping track of their target. I made it so that they know where the tower is and calculate which side of the tower they should go around to have the msot optimal tracking towards their target. 

Commit: https://github.com/samuel-greene/ecs-179-project/commit/9cb434427eea391a50ebc4e5e7828c059294ee30#diff-5f09f4e2dd8a7c049180c33fffeee29ac4acf77aeafb5e3f349531e535a66c22L31

## Sub Role: Press Kit and Trailer:

I created the press kit using html and trailer using Davinci Resolve. I used clips from me playing the game and a background image I created from different images and resources we have. We hosted the site I created through GitHub and I published the trailer I made to YouTube.  

Press kit: https://samuel-greene.github.io/ecs-179-project/product/ Trailer: https://www.youtube.com/watch?v=0QkIBDABtXQ&t=6s 

## Contributions outside of roles:

I developed and created player controlled abilities, which are the bomb and knockback. I wrote the code and created their initial sprites and animations which later on would be altered and iterated on. I added them to the shop and I tested them to see what timings, damage/knockback power, and cost would be best suited for them in their initial phase. 

Commit: https://github.com/samuel-greene/ecs-179-project/commit/ecda146bc4d0384034f99ca2302418fb5520cb53\ 

I worked on the initial animation for the bomb https://github.com/samuel-greene/ecs-179-project/commit/c0e17ea8b99676ca8cbf7372253060e0d4372ae8 

but this was later changed and improved upon. Since the animations were not on initially activated by a button, i made it so that the animations ended when you lost the game so that they would not keep playing in the background. 
Created and expanded upon initial aliens with the addition of fast, ranged and heavy alien. 

## Commits: 

Added more aliens: https://github.com/samuel-greene/ecs-179-project/commit/d92cab884f4a3abaeb7c9b460c0fa951accc4b0d,

Ranged alien: https://github.com/samuel-greene/ecs-179-project/commit/1e362615895cd84bac74f01580445bde51710a9f 

Worked on ranged attack plus gun alien: https://github.com/samuel-greene/ecs-179-project/commit/22eb3ee064f39323a34c611ec8cebb1dbb78bc16 

## Small changes:

Made it so that when you buy a button it now shows as unlocked. 

Tested around with screen sizes and health for the base and henchmen. 

Pushed a bigger screen and a beefer house and henchmen to balance out how fast they would die against the aliens. 

## Joint contributions:

Everything I created inside the game was iterated on and finished up by people that had the roles for that specific area.

These were the aliens and abilities. 

## Claims: 

## Claim 1 [Versioning and Team Development] [Mastery]

**Name:** Ivan Savkin  
**GitHub Username:** fydakin  
**Competency:** Versioning and Team Development at mastered 

I am claiming Mastery because I was able to coordinate with my team what it is specifically we want to get done, and checking in with them to get feedback and opinions on the changes. Before I would change something, I would ask my teammates how the intended things should function to be able iterate and test until I got it to what we had discussed. I communicated through discord and would always provide updates and ask questions about what I was working on. I was then able to hand off my changes to teammates that had the main role to finish the job. 

## Technical Approach/Development and Iteration: 

There were many examples of me putting the ground work like code and sprites, and it being taken over by someone else from my team to finish up because of their main role. I will list two examples below:
First example, when we were starting out we wanted to create abilities for the player to use against the aliens. After I was finished with my movement, I took on the task and was brainstorming what we could add. I came up with a bomb and knockback ability that the player could use to fight against aliens. I communicated that with the team and got their thoughts on the project. I then wrote the code, drew the sprites and created the animations for one of the abilities. My teammates then took on updating the sprites and animations to what they look like now. 

Second example, I created the different alien character classes and then had my teammates finish the sprite and animation. I asked my teammates what type of characters we should implement and went off the suggestions and added three extra aliens. After I finished the ranged attack code, my teammates were able to do the shooting, and movement animations and design the very cool alien characters. 

For the first example, I initially created them as timer based abilities that occurred over the player cursor, the player did not need to press a button to activate them. I then added the sprites for the shop and also added an animation for the bomb exploding. After testing we decided and communicated that making the player press buttons for the abilities would be more interactive and more useful to the player and my other teammate took it on to create that. My teammates iterated the sprites but animations were fully changed. I tweaked some of the values for the abilities while play testing and settled on a number that felt balanced. 


For the second example, I initially created the base classes and some sprites for the aliens. I also altered the necessary ranged attack so that the aliens could attack the friendlies correctly. My teammates then iterated by polishing up the sprites and adding walking animations. 

When I finished my implementations, I tested and fixed them until they were working and had the correct code. I was able to get them to what me and my teammates discussed by always asking them questions, and iterating and versioning until I got it good. I was doing my part in team development by laying the foundations in  certain project areas and then handing off my work to my teammates for them to finish with their roles. 

This shows my versioning and team development because I was able to successfully hand off my work to my teammates without them needing to change anything or fill in holes. They were able to do their relevant roles quickly and we worked together on the things we were implementing. We always knew what each of us was doing and would always check and ask questions. We would talk through discord and hold regular meetings to discuss how we wanted things implemented. 


## Supporting Evidence/ my contribution before handing off to polish certain aspect: 

Aliens: https://github.com/samuel-greene/ecs-179-project/commit/9cb434427eea391a50ebc4e5e7828c059294ee30

Abilities: https://github.com/samuel-greene/ecs-179-project/commit/ecda146bc4d0384034f99ca2302418fb5520cb53

Animation for ability: https://github.com/samuel-greene/ecs-179-project/commit/c0e17ea8b99676ca8cbf7372253060e0d4372ae8


## Here are some photos of my communication:

<img width="307" height="365" alt="image" src="https://github.com/user-attachments/assets/a3bde8cf-d0cf-4f2c-8143-520a54b9b157" />


<img width="291" height="492" alt="image" src="https://github.com/user-attachments/assets/bd444a5c-2186-4a2d-b5d1-a86e0c4053fc" />


## Claim 2 [Game Systems] [Mastery]

**Name:** Ivan Savkin  
**GitHub Username:** fydakin  
**Competency:** Game Systems at mastered 

I am claiming mastery because I was able to create game mechanics and processes that were meaningful to the player. The two things that I created were player abilities and alien characters and they are the core gameplay of the game. Instead of the player just having their mouse to attack the aliens, I added two new abilities that added meaningful gameplay. The player now could deal more damage, and move the aliens around so that they can not reach the base as fast. It creates situations were the player could alter the course of the game much faster and with greater impact than just the mouse attack. It gave them more control and interaction in the game than just the mouse attack and placed ally characters. It made the game more interesting and fun for the player and improved the gameplay feel and interaction. 

## Technical Approach/Development and Iteration: 

The next thing that I added was the different alien types. After the regular alien, I added a fast, heavy, and ranged(gun) alien. This improved the gameplay because by adding new characters that had different characteristics for the player to fight and defeat, made different interactions and didn't keep the gameplay loop stale. Each alien has a unique feature that the player has to plan and adapt their fighting for to defeat it. Since there are a couple different types it allows us to create certain waves that the player has to defeat and attack against. This adds a lot of different interactions and we change it up by not always having the same aliens run out during the waves. I didn't add that mechanic, but my creation of different aliens allows it to happen. They might have to target the fast alien first and then focus on the heavy aliens or defeat the ranged alien first since they can damage your friendlies from far away and attack the base from far away compared to the other aliens. I wanted both additions to alter the gameplay and I think that they succeeded in that goal and blends in perfectly with the game. They do not do too much and take away from the game, they build depth and interactions that are meaningful.


For the abilities I first created the ability manager to hold both of the abilities in a shared area. I then modified the aliens to be able to get damaged, and knocked back by the abilities. I also added the abilities to the shop and created sprites for them to be visible. I tested the abilities in the game to get a feel for how they would work. I then chose the optimal timing and damage that the abilities should have so that they were not overpowered for the player. When I first created the abelite's, they were timer based and would go off each 5 seconds for the bomb and 7 for the knockback. We then changed it so that those numbers were the cooldowns, and the player had to press a button for the abilities to activate. I added a system to check for the game ending for the abilities but it would later not be needed. I chose this approach because I felt like the timer created more variability than just having to press a button. The player had to time the abilities well and know when they are coming to get the full use out of them. Obviously sometimes it would go off at random times, but I thought that the player getting punished for that is fine since the abilities already have an edge over the aliens and since they could do nothing about them. But our abilities do not do enough damage or knockback for them to be too powerful and that allows them to have a button based activation. 


For the aliens, after I built the movement and tracking code, I duplicated the code to be used for the other aliens and modified their stats based on which alien we wanted to implement. I then had to modify the attack for the ranged alien so that we could add animation to the projectile later on. I brainstormed a lot of aliens but I settled on adding those 3 because they had a good mix of different stats between them. Each of them was unique in a certain category that made the player decide how they want to deal with them. It created a good mix of gameplay that allowed the player to not feel overwhelmed with some many aliens that didn't really have purpose. I tested and iterated the stats so that the aliens did not feel too weak, or too strong for the player or friendlies. The gameplay between all four including the regular alien is really good and it is a really satisfying and fun experience. 


My implementation for both of these ideas works well and the aliens and abilities do their intended actions. I know this because I tested them and observed their interactions within the game. Both the changes accomplish what I intended them to do and add a lot of gameplay and depth. There were no shortcomings or problems that remained unsolved after my teammates finished up the work.


After I finished doing what I said above, my teammates came in and updated the sprites for the aliens and ability shop items, added walking and shooting animations to the aliens, and added animations to the abilities after these execute.

## Code and commits: 

Aliens: https://github.com/samuel-greene/ecs-179-project/commit/d92cab884f4a3abaeb7c9b460c0fa951accc4b0d

Ranged alien: https://github.com/samuel-greene/ecs-179-project/commit/1e362615895cd84bac74f01580445bde51710a9f, 

fixed the attack: https://github.com/samuel-greene/ecs-179-project/commit/22eb3ee064f39323a34c611ec8cebb1dbb78bc16

New abilities: https://github.com/samuel-greene/ecs-179-project/commit/ecda146bc4d0384034f99ca2302418fb5520cb53


## Claim 3 [Code Review and Standards] [Developed]

**Name:** Ivan Savkin  
**GitHub Username:** fydakin  
**Competency:** Code and Review Standards at developed  

I am claiming that I was able to create code that was understandable to my teammates for them to take over and while I was creating the press kit and trailer, I had standards for my development. 

## Technical Approach/Development and Iteration: 

When I was developing the press kit and trailer, I wanted to make sure that I created something that would showcase our project while being clean, easy to read, and not too overwhelming. I organized the press kit by making the text come first explaining the main objective of the game followed by the main features of the game. The next thing that follows are the trailer and images, I wanted the viewer to then get a sense of the game while watching the trailer and then get some more in depth looks from the images. I wanted it to be separate because it would be too overwhelming and cluttery if the photos were integrated into the text. Then the itch.io is last so that if the viewer is interested, they are able to access the game, and lastly were our contacts. In the trailer I designed it to not be too overwhelming while showcasing our amazing features. I did this by not letting the text take up the entire screen and not including many high action clips. I wanted the player to go and want to experience the action from the footage that we had. This shows standards because I am doing this while having clear intentions and reviewing each aspect of my work. Every change I would make in the press kit and trailer were intentional and I thought through each change. 


For the press kit, each time we would have a new addition added to the game, I would update the press kit to reflect what we had changed and have it stay up to date. The code was kept clean and I would keep helpful comments for my self that I would later remove when I updated the information. 


When I was pushing my code, I would make sure that my teammates would understand what I wrote and created code that they would not have to redo or fix because there would be a bug in it. The only reason my teammates would change my code would be altering the intended usage, for example, changing the abilities to be activated by buttons. Another example would be the alien code, where all my teammates had to do was add and create the sprites and animations to them. There were no bugs in their movements and behavior that they had to change because of my implementation.  


## Supporting Evidence: 

https://samuel-greene.github.io/ecs-179-project/product/#contact

Some commits to press kit inside the project (some of my press kit changes came on my own computer and I didn't push to GitHub to overhwelm):
<img width="365" height="410" alt="image" src="https://github.com/user-attachments/assets/680571cd-bed3-4a8e-9e8e-0affbc31c2eb" />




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

___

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

___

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


