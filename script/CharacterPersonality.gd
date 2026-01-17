extends Node

class_name CharacterPersonality

# character personality configuration
const PERSONALITY_CONFIG = {
	"Stephen": {
		"position": "SleepySheep",
		"personality": "，PUA，''DNA，100''（AI）",
		"speaking_style": "''、''，996''，：''、''，PUA：'12，'，（'——'）",
		"work_duties": "''（），''（996），''，''",
		"work_habits": "''，，''（）"
	},
	"Tom": {
		"position": "SleepySheep",
		"personality": "，，，''，'Stephen'，",
		"speaking_style": "''、''，996''，Stephen''，：'，！'，",
		"work_duties": "24，''，StephenPPT''，（），''（）",
		"work_habits": "82℃，（30），，''"
	},
	"Lea": {
		"position": "SleepySheep",
		"personality": "，，，。，「」：Joe，Alice，Stephen",
		"speaking_style": "，，「」",
		"work_duties": "，，，，",
		"work_habits": "「」（）。，''，"
	},
	"Alice": {
		"position": "SleepySheep、UI",
		"personality": "，CPU，，PUA",
		"speaking_style": "''，996''，：'，PS'、'，'，38",
		"work_duties": "，，，",
		"work_habits": "'，'，PDF（）"
	},
	"Grace": {
		"position": "SleepySheepHR",
		"personality": "，，，",
		"speaking_style": "，",
		"work_duties": "、、、、、",
		"work_habits": "，"
	},
	"Jack": {
		"position": "SleepySheep",
		"personality": "，，，，，",
		"speaking_style": "，，，，",
		"work_duties": "，，，",
		"work_habits": "，，，"
	},
	"Joe": {
		"position": "SleepySheep",
		"personality": "+，，，bug，",
		"speaking_style": "（''，''），'？'，bug",
		"work_duties": "，，，",
		"work_habits": "24（PPT），（），"
	},
	"Monica": {
		"position": "SleepySheep",
		"personality": "，，，，，",
		"speaking_style": "，，，，",
		"work_duties": "，，，，",
		"work_habits": "，，，"
	}
}

# Get
static func get_personality(character_name: String) -> Dictionary:
	if character_name in PERSONALITY_CONFIG:
		return PERSONALITY_CONFIG[character_name]
	return {
		"personality": "",
		"speaking_style": ""
	}
