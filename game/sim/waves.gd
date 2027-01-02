extends RefCounted
## Each space is a breathing beat. Reveal one threat at a time, then combine roles.

const FINAL_WAVE := 20
const MAP_COUNT := preload("res://world/layout.gd").MAP_COUNT
const SKIN_COUNT := 8
# The map sequence and the roster have independent release schedules.
# Earlier editions retain their exact enemy assignments for save validation.
const HOMES := {
	3: [0, 1, 2, 0, 1, 2, 0, 2, 0, 1, 2, 1, 2, 0, 1, 2],
	4: [0, 1, 2, 3, 3, 3, 1, 2, 3, 0, 2, 1, 2, 0, 3, 2],
	6: [0, 1, 2, 4, 5, 3, 1, 2, 4, 0, 5, 1, 2, 4, 3, 2],
	7: [0, 1, 2, 4, 5, 3, 6, 2, 4, 0, 5, 1, 2, 4, 3, 6],
	8: [0, 1, 2, 4, 5, 3, 6, 7, 4, 0, 5, 1, 7, 4, 3, 6],
}
const HOME_SKINS := HOMES[SKIN_COUNT]
const NAMES := {
	"mite": "侦察车", "dash": "机蜂", "shell": "铁甲履带车", "wisp": "浮盾机",
	"bloom": "机巢母车", "ward": "护卫机兵", "boss": "熔炉巨螯",
}
const VALLEY_NAMES := {
	"mite": "符纸小妖", "dash": "灯笼妖", "shell": "石甲兽", "wisp": "灵火",
	"bloom": "傀儡师", "ward": "结界僧", "boss": "披甲巨将",
}
const HARBOR_NAMES := {
	"mite": "刺球河豚", "dash": "飞鱼", "shell": "晶壳寄居蟹", "wisp": "幻光水母",
	"bloom": "海胆母兽", "ward": "盾卫海象", "boss": "风暴巨兽",
}
const ODDITY_NAMES := {
	"mite": "墨水怪", "dash": "发条金甲虫", "shell": "华夫堡卫", "wisp": "星云鱿鱼",
	"bloom": "果冻软糖", "ward": "餐叉机兵", "boss": "焦糖布丁蟹王",
}
const GROVE_NAMES := {
	"mite": "橡实兵", "dash": "叶翅蜂", "shell": "松果甲兽", "wisp": "萤菇精",
	"bloom": "蒲公英母球", "ward": "绿枝贤者", "boss": "王冠蘑菇王",
}
const EXPEDITION_NAMES := {
	"mite": "绿皮海盗", "dash": "发条飞船", "shell": "宝箱怪", "wisp": "星灵水手",
	"bloom": "星螺母舰", "ward": "独眼船长", "boss": "星轨时龙",
}
const FESTIVAL_NAMES := {
	"mite": "赤牙风琴", "dash": "弹簧棋马", "shell": "瓷壶犀牛", "wisp": "鸭圈史莱姆",
	"bloom": "糖果彩驴", "ward": "纸牌小丑", "boss": "街机巨猩",
}
const PELAGIC_NAMES := {
	"mite": "锯齿鱼雷", "dash": "机械狮子鱼", "shell": "虾兵潜航器", "wisp": "铃月狼",
	"bloom": "蒸笼河豚", "ward": "夜市水母", "boss": "鮟鱇母港",
}
const TITLES := {
	1: [
		"落叶", "风灯", "磐石", "双雨", "战鼓", "流火", "木偶阵", "结界", "追风", "雷动",
		"百灯", "藏锋", "夜袭", "山门", "金甲", "星火", "急行", "风卷", "枫雨", "将临",
	],
	2: [
		"浮冰", "鱼跃", "晶甲", "回流", "冰震", "极光", "棘刺", "雪墙", "逐浪", "鲸歌",
		"浮灯", "深海", "风驰", "冰壁", "风暴眼", "星海", "浪涌", "雪幕", "海啸", "巨浪",
	],
	3: [
		"扉页", "飞笺", "硬封", "卷风", "初章", "书灯", "墨点", "双页", "夹页", "回声",
		"灯海", "插画", "急翻", "精装", "书脊", "脱页", "书签", "墨潮", "终章", "合卷",
	],
	4: [
		"时针", "双星", "星甲", "回摆", "整点", "暮光", "流星雨", "星环", "追月", "钟鸣",
		"银河", "双子", "跳秒", "卫星", "天穹", "逆行", "钟摆", "星潮", "倒数", "子夜",
	],
	5: [
		"发车", "汽笛", "糖壳", "加速", "转辙", "车灯", "软糖", "车头", "赶路", "隧道",
		"灯海", "货箱", "快车", "重载", "轰鸣", "弯轨", "追车", "长列", "冲站", "终点",
	],
	6: [
		"点灯", "逐水", "石桥", "双鼓", "开锣", "流萤", "花火", "巡游", "穿巷", "河灯",
		"锦鳞", "绣球", "追月", "金甲阵", "跃龙门", "鱼灯", "赶集", "满堂彩", "急鼓", "万灯齐明",
	],
	7: [
		"潮汐", "破浪", "硬壳", "洄游", "暗流", "夜光", "鱼卵", "珠帘", "逐潮", "雾笛",
		"冷焰", "珊瑚礁", "飞梭", "潜航", "海沟", "泡影", "逆流", "海市", "漩涡", "深渊之灯",
	],
	8: [
		"晨露", "振翅", "花甲", "同巢", "蜂鸣", "夜蕊", "分蜜", "蜡墙", "采花", "授粉",
		"风铃", "蜜罐", "逐光", "金巢", "蜂拥", "花雨", "归巢", "双瓣", "蝶阵", "万花齐放",
	],
	9: [
		"探矿", "轻轨", "铜甲", "岔道", "落锤", "矿灯", "碎石", "运矿", "飞车", "爆破",
		"晶洞", "夹层", "下坡", "铁索", "熔炉", "火花", "回车", "断桥", "塌方", "赤铜之心",
	],
	10: [
		"启封", "急件", "火漆", "双程", "风笛", "灯标", "分拣", "护送", "追云", "大包裹",
		"星邮", "航线", "加急", "厚封", "乱流", "信雨", "赶航", "逆风", "回执", "云端来信",
	],
	11: [
		"微澜", "点水", "瓷片", "双莲", "初月", "引灯", "落子", "画屏", "飞花", "满盏",
		"荷灯", "叠釉", "逐影", "冰裂纹", "潮生", "碎星", "穿庭", "流水席", "瓶中月", "月满长桥",
	],
	12: [
		"下潜", "气泡", "铆钉", "邮筒", "暗流", "水母", "夜灯", "潜航", "锚链", "深渊之眼",
		"海沟", "鲸歌", "细浪", "触腕", "灯塔", "回声", "急件", "高压", "深潜", "海底来信",
	],
	13: [
		"检票", "接驳", "铁轨", "余晖", "晚班", "拱桥", "珊瑚", "钟楼", "汽笛", "穿越星门",
		"潮汐", "双城", "驿道", "天穹", "飞鲸", "信使", "折返", "末班车", "站台", "星海重逢",
	],
	14: [
		"初星", "信封", "星轨", "糖云", "客船", "曙光", "星砂", "回旋", "银河", "鲸背来客",
		"极夜", "罗盘", "逐星", "晨风", "回信", "星河", "纸翼", "长夜", "邮戳", "群鲸归航",
	],
	15: [
		"扬帆", "信风", "雷声", "乱流", "风眼", "满舵", "波峰", "横浪", "破晓", "霹雳号",
		"甲板", "抢风", "旗语", "飞渡", "漩涡", "暗礁", "海啸", "护航", "逆流", "风暴之心",
	],
}
const SKIN_OFFSET := {
	"mite": 0, "dash": 1, "shell": 2, "wisp": 1, "bloom": 2, "ward": 0, "boss": 2,
}
const MIXED_NAMES := {
	"mite": "轻兵", "dash": "快攻队", "shell": "重甲部队", "wisp": "浮空部队",
	"bloom": "分裂单位", "ward": "护卫", "boss": "首领",
}
# Keep the original roster for checking mid-wave saves from three-world builds.
const EARLY_VISITORS := [
	[0, 1], [1, 2], [2, 0], [0, 2, 1], [0, 1],
	[2, 1], [1, 0], [2, 0, 1], [0, 2], [1, 2],
	[2, 0, 1], [0, 1], [1, 2], [2, 0], [2, 1, 0],
	[1, 0], [0, 2], [2, 1], [1, 2, 0], [0, 2, 1],
]
# Relative to each island. The opening pair introduce both friendly and
# unfamiliar shapes. Save the island's own leader for the fourth boss wave.
const VISITORS := [
	[0, 1], [2, 3], [1, 0, 3], [0, 2, 1], [3, 2, 0],
	[2, 1], [3, 0], [2, 0, 1, 3], [0, 3], [1, 3, 0],
	[2, 0, 1], [3, 0], [1, 2], [2, 3, 0], [2, 1, 0],
	[1, 0, 3], [3, 2], [2, 1, 3], [1, 2, 0, 3], [3, 2, 1],
]
# Keep all earlier tables unchanged for validating a suspended campaign.
# Each relative offset is a visiting world, not a new enemy class.
const SIX_VISITORS := [
	[0, 1], [2, 3, 4, 5], [1, 5, 0], [3, 2, 4], [3, 5, 0],
	[2, 4], [4, 1, 0], [0, 3, 1, 5], [1, 2], [4, 2, 0, 3],
	[5, 1, 3], [4, 0, 2], [2, 5], [1, 3, 0], [5, 4, 2, 0],
	[3, 0, 1, 4], [5, 2, 3], [4, 3, 1, 0], [0, 5, 2, 1], [0, 1, 2, 3, 4, 5],
]
const SEVEN_VISITORS := [
	[0, 1], [2, 3, 4, 5, 6], [6, 1, 0], [3, 2, 4], [4, 5, 0],
	[2, 4, 6], [4, 1, 0], [0, 3, 6, 5], [1, 2, 5], [5, 2, 0, 3],
	[5, 1, 3], [4, 0, 2], [2, 5, 6], [1, 3, 0], [6, 4, 2, 0],
	[3, 0, 1, 4], [5, 2, 3], [4, 3, 1, 6], [0, 5, 2, 1], [0, 1, 2, 3, 4, 5, 6],
]
const EIGHT_VISITORS := [
	[0, 1], [2, 3, 4, 5, 6, 7], [6, 7, 0], [3, 2, 4], [5, 7, 0],
	[2, 4, 6], [7, 1, 0], [0, 3, 6, 5], [1, 2, 5], [6, 7, 0, 3],
	[5, 1, 3], [4, 0, 7], [2, 5, 6], [1, 3, 0], [7, 4, 2, 0],
	[3, 0, 1, 4], [5, 2, 3], [4, 7, 1, 6], [0, 5, 2, 1], [0, 1, 2, 3, 4, 5, 6, 7],
]
const TOKENS := {
	"m": "mite", "d": "dash", "s": "shell", "w": "wisp", "b": "bloom",
	"g": "ward", "k": "boss",
}
const CAMPAIGN := [
	# Title, hint, spacing, extra gap between groups, formations.
	["初啼", "在弯道内侧布防，能多打几轮。", 0.80, 1.10, "mmmm mmmmm mmmmm"],
	["疾风", "{dash}会冲刺，别忘了守住出口。", 0.67, 1.18, "mmmmdm mmmddm ddmmdm"],
	["铁衣", "{shell}自带护甲，持续毒伤可穿透。", 0.69, 1.48, "mmsmmms mmmssmm smmmmms"],
	["双潮", "两拨{dash}夹击，冷雾能减慢它们。", 0.57, 1.60, "mddmmmddm msmmsmmms ddmmmddmd"],
	["山鸣", "{boss}会呼唤援军，集中火力迎击。", 0.64, 1.20, "mmmmmsm smmmdm k mmmddmdd"],
	["夜灯", "{wisp}身披能量护盾。", 0.54, 1.04, "wmmwmmm wmmsmwm mmwdmwd wwwmmwmd"],
	["细雨", "击破{bloom}会放出一对{mite}。", 0.52, 0.92, "bmmmmdmb smmmbmmm bwwbmmwd mbmmmmmb"],
	["结阵", "{ward}会反复为身边的同伴加盾。", 0.48, 1.13, "mgmmmsmmw swgmmmwmd wmdmgdmmd gmsmdmmms"],
	["追影", "快敌会越过前排，给后方留点火力。", 0.45, 1.20, "msbmbsmmb mddmddmdmd gsmbmwmmmd dmdwdddmdm"],
	["雷鼓", "{boss}与{ward}同行，留好陨星。", 0.47, 1.00, "smbmgswmm dmmddwmms mkgmmmbw dmdgddwmmb"],
	["灯河", "{wisp}密集列队，连锁闪电正合适。", 0.39, 1.15, "wwmwmwmwmw mgwwwwswmw wwmmmwwmwmm wsgwwwwwwmw"],
	["春汛", "{bloom}混在重甲中，准备范围伤害。", 0.39, 0.98, "ssmmbbmmbmb ssmbdbbmmdb gmmmmmgbmw sbmbsbmbbmbm"],
	["突围", "{dash}连番突袭，别让它们溜走。", 0.32, 1.24, "dmdmddmdddmdd mmswgmwsmwm ddmdddwdddmdd mdgdmdddmdddd"],
	["铁壁", "坚甲与护盾叠加，优先打击强敌。", 0.37, 0.82, "sgsmmssmmmsmg sswmmgsmswsmm gssbmmsbmssm mwmsssgmswssm"],
	["震岳", "{boss}负伤后会加速冲锋。", 0.36, 1.02, "wdwddmddmddm msbgmmwmbms mswkmgwmbmd ssmbdmgmmsmb mbsmmbsddmm"],
	["繁星", "连续几群小怪，别急着交出陨星。", 0.32, 0.96, "wmgmbmwmmbmw mmgwbwbwmmmmw bmwwgmbmmbmwm bmmwmmbgmwbw wmbmbwmmbmgbw"],
	["快慢拍", "{dash}会追上重甲，抓住聚集的瞬间。", 0.30, 1.18, "ssmbwsgsmmsmbm ddmdwddmdwdmdd mgsmbwmmswmmbm ddwddmdmddmdwm bmmswbggmwmdmm"],
	["山雨", "{ward}护送{bloom}，范围减速很管用。", 0.29, 0.84, "gbmmbmbsmmsbmm mbmgmswwmbmmsb bwwbgmbmwmbwwm wgbmbmbmmdbmbm bmmsmgbgbmmbbmm"],
	["潮头", "最后一轮冲刺，为决战备好重火力。", 0.27, 0.88, "ddmdsmmddgwmdd ddsmmwmgmsbdmmd ssbgwsdwmssbmmd ddwdgdmddmddwdw smmmbmgmmwwmmbd dddmdmddwmdddmd"],
	["终响", "{boss}领军压境，守住最后一波。", 0.29, 0.80, "ssgwwbmmgsbwmmb ddwmdddmbwmmgd mmkgmwsmbmgmm dsmwdbmwmgbwmd sgmmgswwbmgsbm dddwmmdmmwdddmd"],
]
# The book forms mirrored pairs around splitting enemies. The observatory
# sends shielded stars in twos. The express packs sprinters into short trains.
# Preserve the onboarding order and keep the reward budgets close.
const ENCOUNTERS := {
	3: {
		1: ["敌人两队一组，试试在弯道布防。", "mmm mmmm mmmm mmm"],
		7: ["击破{bloom}会放出一对{mite}。", "bmmmdmb bmmmsmb bwwbmwd bmmmdmb"],
		8: ["{ward}会为身边的同伴加盾。", "gmmmwsmdm gmmmwsmdm sgwmmmdmd sgwmmmdmd"],
		12: ["成对的{bloom}和重甲交替出现。", "ssmmbbmmbb ssmmbbmmbb gmbbmdmmbbs gwbbmdmmbbs"],
		18: ["先等两队合拢，再用陨星清场。", "gsmbbmmbbwwbmm gsmbbmmbbwwbmm mbgmmbbmmsbbwm mbgmmbbmmsbbwm gbmgwwbmbsmbmmd"],
	},
	4: {
		1: ["敌人成对出现，范围攻击很管用。", "mmmm mmmm mmmmmm"],
		6: ["成双出现的{wisp}都带着护盾。", "wwmmmm wwmsmmmd mmwwmmww mmdwwmwwd"],
		11: ["{wisp}列成星河，用电弧破盾。", "wwwwmmwwmm sgwwwwmmww mmwwwwmmww sgwwwwmmww"],
		16: ["{ward}在队伍中央，优先击破。", "wwmmbbgmmwwmm mmwwbbgmmwwbb mmwwmmgbbwwmm mmbbwwgmmbbwm bmmmbmgwwbmmm"],
		19: ["快敌在前，浮空部队紧随其后。", "ddmddmddgwwmww ddsmmwmgmsbdmmd ssgwsdwmssbmmd ddmdgdmddmddwdw smmmbmgmmwwmmbd ddmddmddgwwmww"],
	},
	5: {
		1: ["车队四个一节，瞄准弯道齐射。", "mmmm mmmm mmmmmm"],
		4: ["重甲压阵，快敌紧跟着冲刺。", "smmmdddd smmmdddd smmmmdmdmm"],
		9: ["快车接连进站，在后方补些火力。", "bmsbmsbmm ddddmdddmm gsmbmwmmmd ddddwdddmm"],
		13: ["三趟快车接连出发，别放跑了。", "ddddmmddwddd mmswgmwsmwm ddddmmddwddd ddgdmdddmdddd"],
		17: ["快车追上货车时，用陨星一网打尽。", "ssmmsmgmbmmwbm ddddwwmddmddmd mgsmbwmmswmmbm ddddwwmddmddmd bmmswbggmwmdmm"],
		19: ["快车排成长列，先减速，再轰炸。", "ddddmmddsgwwmmd ddsmmwmgmsbdmmd ssbgwsdwmssbmmd ddddmgdmddmdddw smmmbmgmmwwmmbd ddddmmddwddddmd"],
	},
	6: {
		1: ["灯队沿弯道前进，试试在内侧布防。", "mmmmm mmmmm mmmm"],
		4: ["两拨快敌会在弯道会合。", "mmddmdddmm mssmmms mddmmdmdd"],
		7: ["{bloom}成群出现，击破后会放出两只轻兵。", "bmmbmmmdb msmmmbmm bmbwwwmd mmmmbmb"],
		11: ["{wisp}结伴过桥，试试连锁闪电。", "wwmwwmwwmm sgwwmmwwmw wwmmwwmmww gmmwwsmwww"],
		13: ["鼓点加快了，别让快敌冲出弯道。", "ddmdmdddmmddd mmgswwsmmdm dddmmdddmdmdm mddgdmddmddmd"],
		18: ["护卫跟着分裂单位，先用冰霜拖慢它们。", "bbgmmsmwmbmmmb bbgmwmsmbmwmbm wmbmmbbsmmgbmw mbmbsgbwwmbmmm bbgmsmmwmwmbbmm"],
	},
	7: {
		1: ["敌人一拨比一拨多，试试在弯道布防。", "mm mmmmm mmmmmmm"],
		3: ["{shell}两只一组，毒伤可以穿甲。", "ssmmmmm ssmmmmm mmmmmss"],
		6: ["{wisp}带着护盾，留意队伍末尾。", "wwmmmmm wwsmmmm ddmmmww mmmdwwww"],
		9: ["快敌踏浪而来，后方也要留火力。", "ssmbmbmbm ddddddmmmm gsmbmwmmmd dddwddmdmm"],
		14: ["重甲结队潜行，优先瞄准强敌。", "ssgssgmsmmmmm ssgsswmmswmmm ssgssbbmsmmm ssgsswwssmmmm"],
		17: ["快敌追上重甲时，正适合投下陨星。", "ssmbwsgsmmsmbm dddddwwdddmmdm mgsmbwmmswmmbm dddddmmdddmmww bmmswbggmwmdmm"],
	},
	8: {
		1: ["守住两片花瓣之间的路口。", "mmm mmmmmmmm mmm"],
		4: ["快敌藏在花团中，试试范围攻击。", "mmmddddmm smmmsmmms mmddddmdm"],
		8: ["护卫成对在花心接应同伴。", "mmmmsmmwd mwmgwmmdg dmsmdmwms mmsmggmdm"],
	},
	9: {
		1: ["矿车两头重，两个桥头都要守。", "mmmmmm mm mmmmmm"],
		3: ["重甲率先过桥，先用毒刺破甲。", "sssmmmm mmmmmmm sssmmmm"],
		6: ["护盾重叠，留心落单的快敌。", "wwwwmmm smmmwmm mmwwmmd wwwmddmm"],
	},
	10: {
		1: ["在回程弯道布防，能反复命中。", "mmmmmmm mmmm mmm"],
		4: ["快敌争先，重甲殿后。", "dddddmmmm ddmmdmdmm mmmmsmssm"],
		7: ["两端的分裂单位会放出轻兵。", "bbmmmmdm wmmmmsmb bmwwbmmm bmmmmmdb"],
	},
	11: {
		1: ["外环绕回庭心，先守住内侧。", "mmmm mmm mmmmmmm"],
		3: ["前轻后重，给最后的重甲留些火力。", "mmmmmmm msmmsmm mmssssm"],
		6: ["前后两阵护盾在庭心会合。", "wwwmwmm mmmmsmm mmdmmdm wwwwmdww"],
	},
	12: {1: ["沿着潜艇两侧的回弯布防。", "mmmmm mmmmm mmmm"]},
	13: {1: ["小心车站外绕回来的敌人。", "mmmm mmmmmm mmmm"]},
	14: {1: ["鲸背弯道密集，试试交叉火力。", "mmm mmmmm mmmmmm"]},
	15: {1: ["敌人会穿过三条船的甲板。", "mmmmmm mmmm mmmm"]},
}
# Small displacements inside each group retain the campaign's population.
const GARDEN_BEATS := [
	[0.0, 0.30, 0.42, -0.17, 0.08, 0.32],
	[0.0, -0.33, 0.21, 0.0, -0.22],
	[0.0, 0.36, -0.28, 0.08, 0.38, -0.21, 0.12],
	[0.0, -0.25, 0.0, 0.29, 0.45, 0.27, 0.0, -0.26],
	[0.0, -.28, -.34, .11, .28, .39, .11],
	[0.0, .25, -.14, .15, -.22, .30],
	[0.0, .32, .41, .21, -.14, -.35, -.23],
	[0.0, -.41, .19, -.16, .33],
]
# Two short beats, then a three-note answer. The group duration is unchanged.
const LANTERN_BEAT := [0.0, 0.25, -0.24, 0.04, 0.27]
# A short swell builds to a tight cluster, then ebbs without changing the wave budget.
const TIDAL_BEAT := [0.0, -0.21, -0.25, 0.0, 0.26, 0.36, 0.22]
const ENDLESS := [
	"mwmmbmdmgswd", "ddmdgdmmdwwd", "mbgbsmmbwmbs",
	"gmswmsbswsmm", "mwbgmwsmdmwd", "dmmsbmwdgswd",
]


static func default_skin(map_id: int, roster: int = SKIN_COUNT) -> int:
	var island := clampi(map_id, 0, MAP_COUNT - 1)
	return HOMES[roster][island]


static func enemy_name(kind: String, skin_id: int) -> String:
	if skin_id == 1:
		return VALLEY_NAMES.get(kind, kind)
	if skin_id == 2:
		return HARBOR_NAMES.get(kind, kind)
	if skin_id == 3:
		return ODDITY_NAMES.get(kind, kind)
	if skin_id == 4:
		return GROVE_NAMES.get(kind, kind)
	if skin_id == 5:
		return EXPEDITION_NAMES.get(kind, kind)
	if skin_id == 6:
		return FESTIVAL_NAMES.get(kind, kind)
	if skin_id == 7:
		return PELAGIC_NAMES.get(kind, kind)
	return NAMES.get(kind, kind)


static func skin(kind: String, n: int, map_id: int, ordinal: int = 0, roster: int = SKIN_COUNT) -> int:
	var home := default_skin(map_id, roster)
	if n <= 0:
		return home
	if kind == "boss":
		return posmod(home + maxi(1, floori(n / 5.0)) - 4 + maxi(ordinal, 0), roster)
	var opening := n == 1 or (roster >= 7 and n == 2)
	var pack := maxi(ordinal, 0) if opening else floori(maxi(ordinal, 0) / 3.0)
	var slot := pack + int(SKIN_OFFSET.get(kind, 0))
	if n <= FINAL_WAVE:
		var themes: Array = VISITORS[n - 1]
		if roster == 3:
			themes = EARLY_VISITORS[n - 1]
		elif roster == 6:
			themes = SIX_VISITORS[n - 1]
		elif roster == 7:
			themes = SEVEN_VISITORS[n - 1]
		elif roster == 8:
			themes = EIGHT_VISITORS[n - 1]
		return (home + int(themes[slot % themes.size()])) % roster
	return (home + n - FINAL_WAVE + slot) % roster


static func plan(n: int, map_id: int, roster: int = SKIN_COUNT) -> Dictionary:
	if n < 1:
		return {}
	var title: String
	var desc: String
	var spacing: float
	var gap: float
	var groups: PackedStringArray
	if n <= FINAL_WAVE:
		var entry: Array = CAMPAIGN[n - 1]
		title = TITLES[map_id][n - 1] if TITLES.has(map_id) else entry[0]
		var island: Dictionary = ENCOUNTERS.get(map_id, {})
		desc = island[n][0] if island.has(n) else entry[1]
		spacing = entry[2]
		gap = entry[3]
		var formation: String = island[n][1] if island.has(n) else entry[4]
		groups = formation.split(" ")
	else:
		var depth := n - FINAL_WAVE
		title = "群山回响" if n % 5 == 0 else "余音无尽"
		desc = "{boss}再次来袭。" if n % 5 == 0 else "敌潮变强了，注意沿途补强。"
		spacing = maxf(0.135, 0.27 - depth * 0.004)
		gap = maxf(0.35, 0.77 - depth * 0.012)
		# Bound population, never turn endless scaling into unbounded spawning.
		groups = PackedStringArray()
		for i in range(mini(16, 8 + floori(depth / 6.0))):
			groups.append(ENDLESS[(n + i + map_id) % ENDLESS.size()])
			if i == 2 and n % 5 == 0:
				groups.append("gkg" if depth < 30 else "gkgkg")
	var kinds := PackedStringArray()
	var times := PackedFloat64Array()
	var ordinals := PackedInt32Array()
	var counts := {}
	var t := 0.0
	for i in groups.size():
		var group := groups[i]
		if ((map_id == 1 and n > 5) or (map_id == 3 and i % 2 == 1)) and not group.contains("k"):
			group = group.reverse()
		for j in group.length():
			var kind: String = TOKENS[group[j]]
			kinds.append(kind)
			# Shift spawns within a beat without accelerating the whole wave.
			var advance := 0.0
			if map_id == 4:
				advance = spacing * 0.45 * (j % 2)
			elif map_id == 5:
				advance = spacing * 0.29 * (j % 4)
			elif map_id == 6:
				advance = spacing * LANTERN_BEAT[j % LANTERN_BEAT.size()]
			elif map_id == 7:
				advance = spacing * TIDAL_BEAT[j % TIDAL_BEAT.size()]
			if map_id >= 8:
				var beats: Array = GARDEN_BEATS[map_id - 8]
				advance = spacing * beats[j % beats.size()]
			times.append(t - advance)
			var serial := int(counts.get(kind, 0))
			ordinals.append(serial)
			counts[kind] = serial + 1
			t += spacing
		t += gap * (0.42 if i % 2 == 0 else 1.58) if map_id == 3 else gap
	var skins := {}
	var variants := {}
	var display_names := {}
	for kind in NAMES:
		skins[kind] = skin(kind, n, map_id, 0, roster)
		var seen: Array[int] = []
		for ordinal in mini(3 * roster, int(counts.get(kind, 0))):
			var appearance := skin(kind, n, map_id, ordinal, roster)
			if not seen.has(appearance):
				seen.append(appearance)
		variants[kind] = seen
		display_names[kind] = MIXED_NAMES[kind] if seen.size() > 1 else enemy_name(kind, skins[kind])
	desc = desc.format(display_names)
	return {
		"wave": n, "title": title, "desc": desc, "counts": counts, "boss": counts.has("boss"),
		"kinds": kinds, "times": times, "ordinals": ordinals, "skins": skins, "variants": variants,
	}
