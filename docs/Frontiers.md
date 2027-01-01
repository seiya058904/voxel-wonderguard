# Inside the 2.0 islands

![Moonlit Porcelain Garden during the final boss wave](media/wave20.jpg)

The last wave on Moonlit Porcelain Garden. The camera, towers, projectiles and interface come from a scripted run through the normal game controls. The player can keep this formation for wave 21.

## Filling the six slots

The first six new sets each come with a rapid-fire, artillery, frost, chain, focus and corrosion defender. Choose one per slot. A new choice changes future builds. Existing towers keep their model and upgrades. Each of the 92 units has three shared upgrade stages and a choice of two final forms, for 460 defender models in all.

| Set | Try this in a run |
| --- | --- |
| Honeywind Conservatory | Let the bee cannon slow a target every third shot. An ink bottle can mark the slowed enemy for a bounty. |
| Copper Canyon | Corrode a group with the copper still before an artillery impact. The affected enemies take 30% more mortar damage. |
| Cloud Whale Post | Put a frost fan near a straightaway to repel active dashers. The weathervane deals 40% more damage on the second half of the route. |
| Moonlit Porcelain Garden | Chill a group with the jade rabbit. The crescent beam splashes when its primary target is chilled. |
| Clockwork Orchestra | The piano interrupts on every fourth beat. A snow globe can exploit the stun. |
| Starlight Magic | Use the hat against splitters and the kaleidoscope against shields. Try the rose wand with a source of burning. |

Eight more units cover long lanes, isolated targets and crowd control. The last two fill rapid fire and artillery only.

| Defender | Where it earns a slot |
| --- | --- |
| 夜巡母舰 | A wingman attacks a second target on every fourth volley. |
| 赤钳导弹蟹 | A follow-up blast hits the center for 40% damage. |
| 霜骸骨龙 | The center of the frost breath freezes enemies for 0.3 seconds. |
| 黑洞星鳐 | Each jump reaches 35% farther. The final hit pulls enemies back. |
| 戴森星炉 | A six-hit beam streak sends a flare into nearby enemies. |
| 虚空裂门 | Repeat hits pull poisoned regular enemies back through the field. |
| 赤脉磁轨蛛 | Every third shot can hit two enemies behind the target for 70% damage. |
| 磐甲榴弹炮 | An explosion with a single victim deals double direct damage. |

The [searchable guide generator](../tools/field_guide.py) uses the same portraits as the desktop game. Run `python tools/field_guide.py build/guide.html` after creating the build directory. To refresh the [underlying data](roster.json) after balance edits, run `godot --headless --path game --script ../tools/roster.gd`.

## How the miniatures changed

Three shapes survived the concept pass and the test at battle scale. The bee's shot carries a hexagonal ring. The whale sends a letter with a red seal. The rabbit draws a crescent across the ice. The effect meshes follow the launch point of the animated model. The guide uses the combat simulation in a small arena so a player can replay the timing from different angles.

| Bee | Whale | Rabbit |
| :--: | :--: | :--: |
| ![Bee](media/bee.jpg) | ![Whale](media/post.jpg) | ![Rabbit](media/moon.jpg) |

Both strips below show the eight bosses at 2.14 seconds in the guide. Compare the furnace face, the cuffs around the hammer, the crab's eyes, and the cabinet display. The roster stays at 56 enemies. The goal was to help players identify a threat and see when it acts.

**1.1.2**

![Earlier eight bosses](media/commanders-1.jpg)

**2.0.0**

![Revised eight bosses](media/commanders-2.jpg)

## Design references

- [Ironhide's Alliance overview](https://www.ironhidegames.com/Games/kingdom-rush-alliance) prompted an experiment with how different units can cooperate within a limited roster. The tests here include poison with frost, armor with artillery, and timing a bell strike to a boss action.
- [Riot's discussion of visual clarity](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) informed the silhouette and contrast checks. The road, range marker and warning must remain visible in the wide camera. The low preset keeps distinct eyes, contact shadows and attack colors.
- [Mindustry's turret renderer](https://github.com/Anuken/Mindustry/blob/master/core/src/mindustry/world/draw/DrawTurret.java) was a reference for separating moving parts from the base. Here each rig uses part indices, pivots and firing sockets on a single surface. A multi-port defender alternates its active muzzle and recoil.

All screenshots on this page were taken in Godot. AI concept art informed the shapes and palettes. No concept image is rendered as a unit or included in the game package.
