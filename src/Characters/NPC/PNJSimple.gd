@tool
extends Sprite2D

@export var palette_scheme_sampler : PaletteSchemeSampler
@export_tool_button("sample palette") var update_action = update_palette

var rng = RandomNumberGenerator.new()

func set_palette():
	if palette_scheme_sampler:
		var p = palette_scheme_sampler.sample(rng)
		p.apply_to_shader_material(material)

func update_palette():
	set_palette()

func _ready() -> void:
	$AnimationPlayer.speed_scale = rng.randf_range(0.8,1.2)
