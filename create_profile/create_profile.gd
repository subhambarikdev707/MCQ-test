extends Control
class_name profile

var COLLECTION_ID = "student_info"
var ROLE = "student"
var coming_from = "authenticaation"

func _ready() -> void:
	if coming_from == "home":
		var collection: FirestoreCollection = Firebase.Firestore.collection("student_info")
		var my_doc = await collection.get_doc(Firebase.Auth.auth.localid)
		%Name.text = my_doc.doc_fields.student_name
		
		if my_doc.doc_fields.class == "11":
			%class.selected = 0
			_on_class_item_selected(0)
			if my_doc.doc_fields.sem == "1st sem":
				%sem.selected = 0
			else:
				%sem.selected = 1
				
		elif my_doc.doc_fields.class == "12":
			%class.selected = 1
			_on_class_item_selected(1)
			if my_doc.doc_fields.sem == "3rd sem":
				%sem.selected = 2
			else:
				%sem.selected = 3

		my_doc.doc_fields.sem
		
		%phone.text = my_doc.doc_fields.phone
		
		if my_doc.doc_fields.role == "teacher":
			%role.selected = 1
			%teacher_code.visible = true
			%teacher_code.text = "joy ma"
		return
	
	if await chak_logged_user():
		get_tree().change_scene_to_file("res://home/home.tscn")

func chak_logged_user() -> bool:
	var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
	
	# 1. Fetch the specific document from the collection using the localid
	var doc_task = await collection.get_doc(Firebase.Auth.auth.localid)
	
	# 2. Check if the document actually exists on the server
	if doc_task and doc_task.doc_fields.size() > 0:
		return true
	else:
		return false

func _on_button_pressed() -> void:
	if not chak_logedin(Firebase.Auth.auth):
		return
	upload_data()

func chak_logedin(auth) -> bool:
	if auth.localid:
		return true
	return false

func upload_data() -> void:
	var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
	if not %Name.text:
		%Label.text = "name is mendetory"
		return
		
	var phone:String = %phone.text
	if  not phone.is_valid_int():
		%Label.text = "did you put a alfabet on your phone number"
		return

	if not phone.length() == 10:
		%Label.text = "phone must be 10 numbers"
		return
	
	if %teacher_code.visible == true:
		if %teacher_code.text != "joy ma":
			%Label.text = "dont try to guess the password"
			return
		ROLE = "teacher"
	
	var data:Dictionary = {
		"student_name" = %Name.text,
		"class" = %class.text,
		"sem" = %sem.text,
		"phone" = %phone.text,
		"role" = ROLE
	}
	var doc = FirestoreDocument.new()
	doc.doc_name = Firebase.Auth.auth.localid
	doc.doc_fields = data
	
	
	var task: FirestoreDocument = await collection.update(doc)
	print("task = ",task)
	var packed_scene:PackedScene = load("res://home/home.tscn")
	var scene = packed_scene.instantiate()
	
	get_tree().root.add_child(scene)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = scene

func _on_class_item_selected(index: int) -> void:
	if index == 0:
		%sem.set_item_disabled(0,false)
		%sem.set_item_disabled(1,false)
		%sem.selected = 0
		%sem.set_item_disabled(2,true)
		%sem.set_item_disabled(3,true)
		
	elif index == 1:
		%sem.set_item_disabled(0,true)
		%sem.set_item_disabled(1,true)
		%sem.selected = 2
		%sem.set_item_disabled(2,false)
		%sem.set_item_disabled(3,false)

func _on_role_item_selected(index: int) -> void:
	if index == 1 :
		%teacher_code.visible = true
	else:
		%teacher_code.visible = false
