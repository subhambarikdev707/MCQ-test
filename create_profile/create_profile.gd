extends Control

var COLLECTION_ID = "student_info"
var ROLE = "student"

func _ready() -> void:
	var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
	
	# 1. Fetch the specific document from the collection using the localid
	var doc_task = await collection.get_doc(Firebase.Auth.auth.localid)
	
	# 2. Check if the document actually exists on the server
	if doc_task and doc_task.doc_fields.size() > 0:
		print("am i in collection ? = true")
		get_tree().change_scene_to_file("res://home/home.tscn")
	else:
		print("am i in collection ? = false (Document does not exist)")
		
		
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
		print("name is mendetory")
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
	get_tree().change_scene_to_file("res://home/home.tscn")
	
	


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
		
		
