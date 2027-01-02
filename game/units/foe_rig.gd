extends "res://units/workshop.gd"
## Animation joints index the enemy palette in figurine.gdshader.
enum J {
	BODY, LEFT, RIGHT, TAIL, WING_L, WING_R, FLOAT, RING, EYE, JAW,
	SIGIL, HAND_L, HAND_R, CREST, PLUME, COUNTER,
	WHEEL, FOREWING, HINDWING, CLAW_L, CLAW_R, MOTOR, VENT, ROTOR, SHAKE, TRACK,
	BANNER, MACE, FIST, PAPER, DRIFT, FLIPPER, STORM, FIN, FOAM, GIANT_EYE,
	SURF, CASCADE, BEARD, STREAMER, ENSIGN, PUFF, PUFF_EYE, PUFF_SPIKE,
	SHUFFLE, SAILFISH, MEDUSA, TENTACLE, QUILL, SHIELD,
	GHOSTFIRE, MANE, SKIRT, TALISMAN, TASSEL, LANTERN, CHANT,
	CUSTARD, CROWN, CARAMEL, PINCH, WAFER, BROW,
	INKWELL, NIB, KEY, WING, DRIP, BLOB, JAMLET, PANACHE, SPOON, INKDROP,
	SCAN, PRESSURE, BOOSTER, HIVE_CORE, IRON_VISOR, SPARK, RUFF, HEM, PUPIL
}
const TAR := Color("161328")
const IRON := Color("2c2a3c")
const GRAPHITE := Color("424052")
const PLATE := Color("5f5e70")
const KNIFE := Color("c5b6a4")
const SILVER := Color("e3d1b1")
const MAHOGANY := Color("6a2029")
const RED := Color("af2731")
const SCARLET := Color("d93537")
const VERMILION := Color("ff4221")
const LAVA := Color("ff630b")
const COAL_FIRE := Color("ffc14c")
const BLACK_GOLD := Color("79402a")
const AMBER := Color("db7827")
const YELLOW := Color("ffaf28")
const CYAN := Color("5bf6ff")
const BLUE := Color("2370d3")
const VIOLET := Color("7e3bb9")
const PINK := Color("ff497d")
const FE := Finish.IRON
const BR := Finish.BRASS
const HOT := Finish.HOT
const LIT := Finish.LIGHT

func _init() -> void:
	_breakable = true

func _rivet(x: float, y: float, z: float, size := 1.07, paint := COPPER) -> void:
	box(x, y, z, size, size, size * 0.65, paint, BR, Vector3(0, 0, 45))
