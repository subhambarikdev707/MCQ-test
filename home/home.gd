extends Node
@onready var profile_button: Button = %profile

func _ready() -> void:
	var collection: FirestoreCollection = Firebase.Firestore.collection("student_info")
	var my_doc = await collection.get_doc(Firebase.Auth.auth.localid)
	profile_button.text = my_doc.doc_fields.student_name
	if my_doc.doc_fields.role == "teacher":
		teacher_feature_on()

func teacher_feature_on():
	%"add questuion".visible = true

func _on_profile_pressed() -> void:
	var paked_scene:PackedScene = load("res://create_profile/create_profile.tscn")
	var scene = paked_scene.instantiate()
	scene.coming_from = "home"
	get_tree().root.add_child(scene)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = scene

func _on_add_questuion_pressed() -> void:
	print("add questuion paper")
	pass # Replace with function body.
