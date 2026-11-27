# character_generator.gd
class_name CharacterGenerator
extends Node

# --------------------------------------------------
# CONFIGURATION
# --------------------------------------------------

@export_dir var assets_root: String = "res://assets/art/characters/pedestrian-assets/"
@export_dir var output_directory: String = "user://generated_characters"

# Directories, from TOP layer to BOTTOM layer.
const LAYERS: Array[String] = [
	"0-A",
	"1-T",
	"2-H",
	"3-B",
	"4-S",
	"5-P",
	"6-AB"
]

const SIZE_DIRECTORIES = {
	CharacterInfo.Size.TALL: "tall",
	CharacterInfo.Size.SMALL: "small",
	CharacterInfo.Size.MED: "med",
	CharacterInfo.Size.KID: "kid"
}

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()

func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_T:
			generate()
# --------------------------------------------------
# MAIN GENERATION FUNCTION
# --------------------------------------------------

func generate(charac_info: CharacterInfo = null) -> Image:

	# Generate random character information if necessary.
	if charac_info == null:
		charac_info = _random_character_info()

	var size_directory: String = SIZE_DIRECTORIES[charac_info.size]
	var character_directory: String = assets_root.path_join(size_directory)

	# Create an empty list of selected images.
	var selected_images: Array[Image] = []

	print("NEW " + str(charac_info.size) + " " + str(charac_info.gender))
	# Select one image from each layer.
	for layer_name in LAYERS:
		var layer_directory: String = character_directory.path_join(layer_name)
		var selected_path: String = _get_random_image(
			layer_directory,
			charac_info.gender,
			layer_name == "1-T"
		)
		print("   -   " + layer_name)
		# No image selected (possible for 1-T).
		if selected_path.is_empty():
			if layer_name != "1-T":
				push_warning("No images for: " + layer_name)
			continue # skip wesh
		print("   -   " + selected_path)
		
		var load_image = load(selected_path)
		var image_layer := Image.new()
		if load_image is Image:
			image_layer = load_image
		elif load_image is Texture2D:
			image_layer = load_image.get_image()
		else:
			push_warning("Could not load image: " + selected_path)
			continue

		selected_images.append(image_layer)

	# No images found.
	if selected_images.is_empty():
		push_error("No images found for character generation.")
		return null

	# Create the final image using the dimensions of the first layer.
	var image := Image.create(
		selected_images[0].get_width(),
		selected_images[0].get_height(),
		false,
		Image.FORMAT_RGBA8
	)

	image.fill(Color.TRANSPARENT)

	# Layers are stored from TOP to BOTTOM.
	# Composite them in reverse order (BOTTOM to TOP).
	for i in range(selected_images.size() - 1, -1, -1):
		var layer: Image = selected_images[i]
		if layer.get_size() != image.get_size():
			push_warning("Image dimensions do not match. Skipping layer.")
			continue

		image.blend_rect(
			layer,
			Rect2i(Vector2i.ZERO, layer.get_size()),
			Vector2i.ZERO
		)
	return image
	# Save the generated character.
	#return _save_character(canvas)


# --------------------------------------------------
# RANDOM IMAGE SELECTION
# --------------------------------------------------

func _get_random_image(
	directory: String,
	gender: CharacterInfo.Gender,
	optional_layer: bool = false
) -> String:

	# 66% chance of skipping the optional layer.
	if optional_layer and rng.randf() < 0.66:
		return ""

	if not DirAccess.dir_exists_absolute(directory):
		push_warning("Directory does not exist: " + directory)
		return ""

	var files := DirAccess.get_files_at(directory)
	var valid_files: Array[String] = []

	for file in files:
		# Only PNG files.
		if not file.to_lower().ends_with(".png"):
			#print("skip " + file)
			continue

		# Gender filtering.
		var prefix := file.substr(0, 1).to_upper()
		if prefix in ["N","F","M"]:
			if (gender == CharacterInfo.Gender.NEUTRAL) or \
			  (gender == CharacterInfo.Gender.FEMALE and prefix != "M") or \
			  (gender == CharacterInfo.Gender.MALE and prefix != "F"):
				valid_files.append(directory.path_join(file))

	# No valid images.
	if valid_files.is_empty():
		push_warning("no valid images " + directory)
		return ""

	# Pick a random image.
	return valid_files[rng.randi_range(0, valid_files.size() - 1)]


# --------------------------------------------------
# RANDOM CHARACTER INFORMATION
# --------------------------------------------------

func _random_character_info() -> CharacterInfo:
	var info := CharacterInfo.new()
	info.size = rng.randi_range(
		CharacterInfo.Size.TALL,
		CharacterInfo.Size.KID
	) as CharacterInfo.Size
	info.gender = rng.randi_range(
		CharacterInfo.Gender.FEMALE,
		CharacterInfo.Gender.MALE
	) as CharacterInfo.Gender

	return info

# --------------------------------------------------
# SAVE GENERATED CHARACTER
# --------------------------------------------------

func _save_character(image: Image) -> String:
	var absolute_directory := ProjectSettings.globalize_path(output_directory)
	var error := DirAccess.make_dir_recursive_absolute(absolute_directory)

	if error != OK and error != ERR_ALREADY_EXISTS:
		push_error("Could not create output directory.")
		return ""

	var filename := "character_%d.png" % Time.get_ticks_usec()
	var output_path := output_directory.path_join(filename)

	error = image.save_png(output_path)

	if error != OK:
		push_error("Could not save generated character: " + output_path)
		return ""
	print("Character successfully generated: ", output_path)
	return output_path

# made using chat gpt. prompt:
#Hi, I am making a character generator in Godot for a 2D game.
#I would like two GDscript files: character_generator.md, character_info.gd
#--------------------------------
#character_info.gd
#
#Resource
#
#enum size tall/small/med/kid/
#enum gender neutral/female/male/
#--------------------------------
#character_generator.gd:
#
#Node or Sprite (I don't know which one is appropriate...)
#
#Here is the asset directory organization:
#there are 4 directory (tall/, small/, med/ and kids/) each of them contains 7 other directories:
	#- 0-T
	#- 1-A
	#- 2-H
	#- 3-B
	#- 4-S
	#- 5-P
	#- 6-AB
#
#def generate(CharacterInfo charac_info):
#generates a png file by layering several png files chosen randomly according to charac_info.
#This function should look at charac_info to determine which main directory (tall/, small/, med/ or kids/). Then, the function should build the resulting png by adding one random image per subdirectory (7 in total) (note that the images are transparent).
#Additional rules:
#- Layer ordering : image from 0-T/ should be above and image from 6-AB/ should be below, etc.
#- for subdirectories 1 to 6, chose a random image according to gender: each image filename begin with a 'N', 'F' or 'M' representing its gender. Precisely, if charac_info.gender == female, I want only image begining with a 'F' or 'N'. If charac_info.gender == male, I want only image begining with a 'M' or 'N'. If charac_info.gender == neutral, any image works.
#- For the 0-T/ subdirectory, I want 50% chance that no image is chosen (only for this subdirectory!)
#- If no charac_info is provided (charac_info == NULL), then build a randomized charac_info.
#- save the resulting png in a specific directory, so I can see the result and debug, before merging it with the code.
