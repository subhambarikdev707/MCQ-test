extends Control


func _ready() -> void:
	Firebase.Auth.login_succeeded.connect(on_login_succeeded)
	Firebase.Auth.signup_succeeded.connect(on_signup_succeeded)
	Firebase.Auth.login_failed.connect(on_login_failed)
	Firebase.Auth.signup_failed.connect(on_signup_failed)
	if Firebase.Auth.check_auth_file():
		%State_Label.text = "login success"
		get_tree().change_scene_to_file("res://create_profile/create_profile.tscn")

func _on_log_in_button_pressed() -> void:
	var email = %Gmail_LineEdit.text
	var password = %PasswordLineEdit.text
	Firebase.Auth.login_with_email_and_password(email,password)
	%State_Label.text = "logging in"
func _on_sign_up_button_pressed() -> void:
	var email = %Gmail_LineEdit.text
	var password = %PasswordLineEdit.text
	Firebase.Auth.signup_with_email_and_password(email,password)
	%State_Label.text = "Singing up in"

func on_login_succeeded(auth):
	print(auth)
	%State_Label.text = "login success"
	Firebase.Auth.save_auth(auth)
	get_tree().change_scene_to_file("res://create_profile/create_profile.tscn")
func on_signup_succeeded(auth):
	print(auth)
	%State_Label.text = "sign up success"
	Firebase.Auth.save_auth(auth)
	get_tree().change_scene_to_file("res://create_profile/create_profile.tscn")

func on_login_failed(error_code, message):
	%State_Label.text = "login failed, (error - " + str(error_code) +")|"+ message
func on_signup_failed(error_code, message):
	%State_Label.text = "signin failed, (error - " + str(error_code) +")|"+ message
