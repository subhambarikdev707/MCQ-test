extends Node

const API_KEY = "AIzaSyAt3MzPHUJG1PH5wz6ap7OryZy35Yhah1A"
const PROJECT_ID = "mcqtest-da3b0"
const FIRESTORE_URL = "https://firestore.googleapis.com/v1/projects/" + PROJECT_ID + "/databases/(default)/documents/messages/shared"

@onready var text_edit = $VBoxContainer/TextEdit
@onready var send_button = $VBoxContainer/SendButton
@onready var output_label = $VBoxContainer/OutputLabel

var http_send = HTTPRequest.new()
var http_read = HTTPRequest.new()
var timer = Timer.new()

func _ready():
	add_child(http_send)
	add_child(http_read)
	add_child(timer)

	send_button.pressed.connect(_on_send_pressed)
	http_send.request_completed.connect(_on_send_done)
	http_read.request_completed.connect(_on_read_done)

	# Poll every 3 seconds
	timer.wait_time = 3.0
	timer.autostart = true
	timer.timeout.connect(_fetch_message)
	timer.start()

func _on_send_pressed():
	var message = text_edit.text.strip_edges()
	if message == "":
		return

	var body = JSON.stringify({
		"fields": {
			"text": { "stringValue": message }
		}
	})

	var headers = ["Content-Type: application/json"]
	var url = FIRESTORE_URL + "?key=" + API_KEY
	http_send.request(url, headers, HTTPClient.METHOD_PATCH, body)

func _on_send_done(result, code, headers, body):
	if code == 200:
		output_label.text = "✅ Sent!"
	else:
		output_label.text = "❌ Error: " + str(code)

func _fetch_message():
	var url = FIRESTORE_URL + "?key=" + API_KEY
	http_read.request(url)

func _on_read_done(result, code, headers, body):
	if code != 200:
		return
	var json = JSON.new()
	json.parse(body.get_string_from_utf8())
	var data = json.get_data()
	var message = data["fields"]["text"]["stringValue"]
	output_label.text = "📩 " + message
