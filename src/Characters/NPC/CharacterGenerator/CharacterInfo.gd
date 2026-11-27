# character_info.gd
class_name CharacterInfo
extends Resource

enum Size {
	TALL,
	SMALL,
	MED,
	KID
}

enum Gender {
	NEUTRAL,
	FEMALE,
	MALE
}

@export var size: Size = Size.MED
@export var gender: Gender = Gender.NEUTRAL
