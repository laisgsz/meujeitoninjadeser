extends Control

const API_URL = "https://dattebayo-api.onrender.com/characters/"

@onready var http_request = $HTTPRequest
@onready var line_edit_id = $VBoxContainer/LineEditId
@onready var button_buscar = $VBoxContainer/ButtonBuscar
@onready var label_status = $VBoxContainer/LabelStatus
@onready var label_id = $VBoxContainer/LabelId
@onready var label_nome = $VBoxContainer/LabelNome
@onready var label_pai = $VBoxContainer/LabelPai
@onready var label_mae = $VBoxContainer/LabelMae
@onready var vbox_jutsus = $VBoxContainer/ScrollContainer/VBoxJutsus

func _ready():

	button_buscar.pressed.connect(_on_button_buscar_pressed)

	http_request.request_completed.connect(_on_request_completed)


func _on_button_buscar_pressed():

	var id_digitado = line_edit_id.text.strip_edges()

	if id_digitado == "":
		label_status.text = "Digite um ID."
		return

	limpar_jutsus()

	button_buscar.disabled = true

	label_status.text = "Buscando personagem..."

	var url = API_URL + id_digitado

	var erro = http_request.request(url)

	if erro != OK:
		label_status.text = "Erro ao iniciar requisição."
		button_buscar.disabled = false


func _on_request_completed(result, response_code, headers, body):

	button_buscar.disabled = false

	if response_code == 404:
		label_status.text = "Personagem não encontrado."
		return

	if response_code != 200:
		label_status.text = "Erro HTTP: %d" % response_code
		return

	var texto_json = body.get_string_from_utf8()

	print(texto_json)

	var json = JSON.new()

	var erro_json = json.parse(texto_json)

	if erro_json != OK:

		label_status.text = "Erro ao interpretar JSON."

		print("Erro JSON: ", json.get_error_message())

		print("Texto recebido: ", texto_json)

		return

	var data = json.data

	var id_personagem = data.get("id", "Desconhecido")

	var nome = data.get("name", "Desconhecido")

	var family = data.get("family", {})

	var pai = family.get("father", "Desconhecido")

	var mae = family.get("mother", "Desconhecido")

	label_id.text = "ID do Personagem: " + str(id_personagem)

	label_nome.text = "Nome: " + str(nome)

	label_pai.text = "Pai: " + str(pai)

	label_mae.text = "Mãe: " + str(mae)

	var jutsus = data.get("jutsu", [])

	if jutsus.size() == 0:

		var lbl = Label.new()

		lbl.text = "Nenhum jutsu encontrado."

		vbox_jutsus.add_child(lbl)

	else:

		for jutsu in jutsus:

			var lbl = Label.new()

			lbl.text = "• " + str(jutsu)

			vbox_jutsus.add_child(lbl)

	label_status.text = "Personagem carregado com sucesso."


func limpar_jutsus():

	for child in vbox_jutsus.get_children():

		child.queue_free()
