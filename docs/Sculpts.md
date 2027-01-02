# Defender sculpts in 2.1.0

The art pass covered 92 defenders across 17 procedural model generators. Each defender has three shared ranks followed by a choice of two final forms. The table uses the original catalogue IDs and the labels shown in the game. Gaps in the IDs reflect the original selection of designs.

## How the models were checked

We compared before and after contact sheets rendered with Godot 4.8 from the same orthographic camera. We also reviewed the silhouettes from a 43° battle angle in the Compatibility renderer and inspected selected models up close. The study names identify local concept boards. Some older models share a family reference. The boards are outside the release.

All 460 full-detail meshes had different vertex-position hashes from their 2.0.0 counterparts. The firing point and socket tables stayed unchanged for 450 forms. Across all five forms, unit 86 now tracks a moving rocket and unit 134 tracks a sliding barrel. Summing one copy of every full-detail mesh gives 3,954,864 triangles before and 4,153,044 after, an increase of 5.01%. A battle draws only the deployed forms at the active detail level.

The atlas test checks distinct geometry, rig data and mesh limits. The visual review covers the poses sampled on the sheets and selected close-ups. It cannot rule out every intersection during attacks or establish how the game performs on a physical phone.

## Changes by catalogue ID

| ID | In-game name | Study | Main change |
| ---: | --- | --- | --- |
| 1 | 速射机炮 | ForgeUp | Bridged the cannon sleeve to its side pivots and added calibration marks and rivets. |
| 2 | 重装榴炮 | ForgeUp | Split the shoulder rails into separate recoil supports. |
| 3 | 冷凝机 | ForgeUp | Set diamond-shaped veins into the ice core to separate its light and dark facets. |
| 4 | 电弧阵列 | EnergyUp | Separated the outer coils with forked ceramic supports. |
| 5 | 聚光棱镜 | EnergyUp | Added stepped radial jaws around the focusing disc. |
| 6 | 藤蔓工坊 | EnergyUp | Broke up the leaf margins with serrated veins. |
| 7 | 飞剑楼 | JadeUp | Extended the eaves and raised the tile ridges. |
| 8 | 神火铳 | JadeUp | Overlapped the lion's mane around a deeper barrel mouth. |
| 9 | 玄冰莲 | JadeUp | Separated white tails with cool inner veins and darkened the fox's eye sockets and cheeks. |
| 10 | 盘龙柱 | PalaceUp | Swept the layered ice mane back along the dragon's spine. |
| 11 | 乾坤镜 | PalaceUp | Set crystals into four corners of the mirror frame. |
| 12 | 灵藤阁 | PalaceUp | Added budding side shoots and vine tracery to the gallery walls. |
| 13 | 极光鲸弩 | 05-Aurora | Softened the whale's belly line with baleen, eyelids and small cheek highlights. |
| 14 | 火山蟹炮 | Polar | Reinforced the crab's narrow legs with knee guards, lava seams and foot plates. |
| 15 | 霜冠海鹿 | 05-Aurora | Framed the stag's face with an ice mane, brows and deeper eye sockets. |
| 16 | 风暴鳐 | Polar | Extended and angled the ray's outer wing tips. |
| 17 | 极昼灯塔 | Polar | Wound a staircase around the beacon shaft. |
| 18 | 珊瑚使 | Polar | Threaded pearl strands through the sides of the hair. |
| 19 | 章鱼寿司师 | Oddities | Separated the smile from the tentacles and reshaped the chef's headscarf knot. |
| 20 | 轨道星猫 | Oddities | Lifted the cat's face and picked out the muzzle, whiskers and gold-lined ears. |
| 21 | 纸龙书匠 | Oddities | Added loose pages and creases to the folded dragon wings. |
| 22 | 雷云羊 | Oddities | Used chin curls and droplets to separate the sheep's face from its cloud. |
| 23 | 太阳蜂鸟 | Oddities | Changed the ratio between the hummingbird's outer wings and tail feathers. |
| 24 | 竹叶熊猫 | Oddities | Turned the panda's cheek fur outward. |
| 25 | 白鹭弓手 | Verdant | Broadened the egret's feathers and layered the outer wing tips. |
| 26 | 古树投手 | 02-Grove | Hung fruit from the side branches and brought stray leaves back into the crown. |
| 27 | 霜花精灵 | 02-Grove | Added a fine frost crown with raised crystal tips. |
| 28 | 镇水玄武 | Verdant | Set segmented jade plates along the shell's edge. |
| 29 | 向日葵使 | Herbalists | Added new shoots beneath the sunflower at successive ranks. |
| 30 | 灵芝药师 | Herbalists | Hung berries and strings of ornaments from the mushroom cap. |
| 31 | 兔子游侠 | Herbalists | Framed the rabbit's face with pink cheek tufts. |
| 32 | 蒸汽炮手 | 04-Expedition | Layered return pipes and vents along the steam cannon's shroud. |
| 33 | 星帽法师 | 04-Expedition | Fastened a quill to the wizard's hat. |
| 34 | 风雷学者 | Navigators | Flared the owl's cheek feathers to separate its head from its neck. |
| 35 | 星际观测员 | Navigators | Added a sliding toothed rail below the telescope. |
| 36 | 航海炼金师 | Navigators | Added a set of pennants to the ship's stern. |
| 37 | 光翼蜂鸟 | SunTroupe | Swept short solar feathers back along the inner wing edge. |
| 38 | 战鼓醒狮 | SunTroupe | Added brocade streamers and bells beneath the lion's ears. |
| 39 | 冰刃海獭 | SunTroupe | Blended the otter's black and white muzzle with brown fur. |
| 40 | 爵士黑猫 | PrismBand | Added single and paired musical notes to the top hat. |
| 41 | 蚀日烛龙 | Kinetic | Extended the gilded scales along the dragon's cheekbones. |
| 42 | 泡泡变色龙 | PrismBand | Added cheek scales and enlarged the chameleon's irises. |
| 43 | 磁轨飞轮 | TurretsHeavy | Added a ventilated brake housing beside the flywheel. |
| 44 | 垂发导弹井 | TurretsStorm | Varied external actuators and retaining bands across the launcher ranks. |
| 45 | 双罐冰雾炮 | TurretsFlux | Routed frost-covered return bends around the paired tanks. |
| 46 | 双极电塔 | TurretsFlux | Mounted insulated busbar supports outside the copper coils. |
| 47 | 黑洞引擎 | TurretsFlux | Added polar alignment claws to the inner gimbal. |
| 48 | 炼金酸浆炮 | TurretsAlchemist | Fitted a reagent gauge between the barrel's copper bands. |
| 49 | 蜜蜂机炮 | Honey | Enlarged the bee's eyes and added an ammunition belt and evolving wing profiles. |
| 50 | 橡桶蜜炮 | Honey | Fitted an amber pump and reinforcing hoops to the barrel. |
| 51 | 铃兰风铃 | Chimes | Introduced flower bells of different sizes and dew drops as the plant grows. |
| 52 | 萤火灯笼 | Chimes | Extended the maple branches and staggered the hanging lights. |
| 53 | 花盘日晷 | Suntrap | Varied the petal spread and gnomon markings across ranks. |
| 54 | 捕蝇草 | Suntrap | Restaggered the flytrap teeth and sap spines so the jaws interlock. |
| 55 | 矿脉钻枪 | Ironworks | Connected the tracks to the mining drill with hydraulic rods, hoses and vents. |
| 56 | 铜锤重炮 | Ironworks | Braced the hammer columns and added head plates and flywheel variations. |
| 57 | 冰晶凿岩机 | Ironworks | Layered ice pipes, spines and cutting fins around the drill head. |
| 58 | 磁石吊车 | Ironworks | Added cable runs, pulleys, counterweights and magnet windings. |
| 59 | 熔炉切割机 | Ironworks | Set heat exchanger fins into the furnace walls. |
| 60 | 铜锈蒸馏塔 | Ironworks | Added a sight column, return pipe and larger dial to the still. |
| 61 | 裂隙双刃 | Rift | Split the rift into sections and added retaining claws beneath the suspended blades. |
| 62 | 气球投递艇 | Cloudship | Paired the suspension ropes and added gold bands, tail fins and side wings. |
| 63 | 霜云风扇 | Cloudship | Added curled vanes, wing braces and ice ridges to the fan housing. |
| 64 | 引雷风标 | Skywright | Split the eagle's copper feathers and picked out their tips in gold. |
| 65 | 云鲸探照灯 | Ferry | Rounded the whale's belly and reshaped its brow, flukes, bell and spout. |
| 66 | 羽笔墨水瓶 | Skywright | Staggered the quill barbs and added ink drops. |
| 67 | 月白连弩 | Koi | Defined the phoenix's beak and eyes and reshaped the bolt fletching. |
| 68 | 锦鲤茶壶 | Koi | Forked the koi tail behind the teapot and rebuilt the lotus ornament. |
| 69 | 玉兔捧莲 | Jade | Added cheek tufts, lotus leaves and bands of cloud around the rabbit. |
| 70 | 雷纹编钟 | Jade | Stepped the chimes by rank and extended the eaves and corner horns. |
| 71 | 月牙灯塔 | MoonTemple | Curled the clouds beneath the eaves and sharpened the crescent rim. |
| 72 | 兰草青瓷瓶 | MoonTemple | Chamfered the vase neck in sections and added glaze patterns. |
| 73 | 发条钢琴 | Keys | Linked the piano keys to the upper case with velvet edging and side pipes. |
| 74 | 大号轰鸣炮 | Brass | Extended the U-shaped tubing by rank and added brass brackets. |
| 75 | 水晶竖琴 | Keys | Added back feathers and ice wings along the swan's arch. |
| 76 | 电音吉他 | Rock | Added lightning-shaped points and level bars to the guitar body. |
| 77 | 留声花 | Rock | Rolled the petal edges around the gramophone bell. |
| 78 | 风箱手琴 | Dealer | Reinforced the accordion's side cases with pipes and ornamental supports. |
| 79 | 纸牌机 | Dealer | Rearranged the initial three cards and arched the hearts above them. |
| 80 | 礼帽惊奇箱 | Enchanted | Separated the eyes from the flying-card joint and rounded the ear tips and cuffs. |
| 81 | 雪花水晶球 | Enchanted | Separated the globe from the firefly joint and added meridians, snow and lit windows. |
| 82 | 魔术环 | Spectral | Set triangular claws and diamond inlays around the rings. |
| 83 | 万花筒 | Spectral | Added a sight rail and dark dividers between the patterned sections. |
| 84 | 玫瑰魔杖 | Briar | Layered the rose petals around a thorned support. |
| 86 | 赤钳导弹蟹 | Turn-86 | Changed the launcher arrays to 3×2, 3×3, 4×3, 2×2 heavy and 4×4 rapid. Added claw teeth and vents and attached the firing point to the inner upper rocket. |
| 87 | 夜巡母舰 | Turn-87 | Varied the swept wings, illuminated flight deck and aircraft formations. |
| 97 | 霜骸骨龙 | Turn-97 | Layered forked horns, cheek bones, fangs and ice ribs around the skull. |
| 103 | 戴森星炉 | Turn-103 | Changed the solar panels' opening angles, antennae and stellar flares. |
| 104 | 黑洞星鳐 | Turn-104 | Varied the tail segments, twin tails, dorsal spines and crescent wing tips. |
| 133 | 赤脉磁轨蛛 | Turn-133 | Grew from four to six legs, segmented the rails and added armour fins, energy rings and inset shin lights. |
| 134 | 磐甲榴弹炮 | Turn-134 | Moved the firing point to the recoiling muzzle lip and added side shields and opening magazine covers. |
| 138 | 虚空裂门 | Turn-138 | Reinforced the arch with forked horns, guard rings and illuminated ribs. |
