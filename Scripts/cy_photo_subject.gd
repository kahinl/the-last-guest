extends StaticBody3D
##  Fotograflanabilir prop isareti. generator (tools/gen_levels.py) bu script'i
##  yalnizca secilmis Code Yellow prop'larina takar; baska davranisi yok.
##  Objectives fotograf isininda collider'in grubunu ve subject_id'sini okur.

@export var subject_id: String = ""


func _ready() -> void:
	if subject_id == "":
		subject_id = name
	add_to_group("photo_subject")
	set_meta("subject_id", subject_id)
	set_meta("subject_kind", "prop")
