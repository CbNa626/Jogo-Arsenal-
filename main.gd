extends Node3D
# Teste tecnico: planta do AGSP sem arte final, controles e FPS.

var player: CharacterBody3D
var camera: Camera3D
var hud: Label
var mats := {}
var move_id := -1
var look_id := -1
var move_origin := Vector2.ZERO
var move_vec := Vector2.ZERO

const BRANCO := Color(0.86, 0.85, 0.81)
const AZUL := Color(0.08, 0.22, 0.55)
const VERMELHO := Color(0.65, 0.08, 0.07)
const ASFALTO := Color(0.17, 0.17, 0.18)
const GRAMA := Color(0.20, 0.32, 0.12)
const CONCRETO := Color(0.55, 0.54, 0.50)
const AMARELO := Color(0.95, 0.75, 0.05)

func _ready() -> void:
	_luz()
	_mapa()
	_jogador()
	_hud()

func _mat(c: Color) -> StandardMaterial3D:
	if not mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.9
		mats[c] = m
	return mats[c]

func _caixa(pos: Vector3, tam: Vector3, cor: Color, solido := true, giro := 0.0) -> void:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = tam
	mi.mesh = mesh
	mi.material_override = _mat(cor)
	mi.position = pos
	mi.rotation_degrees.y = giro
	add_child(mi)
	if solido:
		var corpo := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = tam
		col.shape = forma
		corpo.add_child(col)
		mi.add_child(corpo)

func _texto(t: String, pos: Vector3, tamanho: int, cor := Color.BLACK) -> void:
	var l := Label3D.new()
	l.text = t
	l.font_size = tamanho
	l.pixel_size = 0.01
	l.modulate = cor
	l.outline_size = 0
	l.position = pos
	add_child(l)

func _luz() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-28, 35, 0)
	sol.light_color = Color(1.0, 0.82, 0.62)
	sol.light_energy = 1.1
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 45.0
	add_child(sol)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.70, 0.80)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.58, 0.66)
	env.ambient_light_energy = 0.7
	we.environment = env
	add_child(we)

func _mapa() -> void:
	# chao, rua, rotatoria e alameda
	_caixa(Vector3(0, -0.5, -80), Vector3(200, 1, 320), GRAMA)
	_caixa(Vector3(0, 0.01, 34), Vector3(80, 0.02, 22), ASFALTO, false)
	_caixa(Vector3(0, 0.12, 30), Vector3(7, 0.22, 7), GRAMA, false, 45)
	_caixa(Vector3(0, 0.02, -36), Vector3(8, 0.02, 118), ASFALTO, false)
	_caixa(Vector3(-5, 0.03, -48), Vector3(2, 0.04, 90), CONCRETO, false)
	_caixa(Vector3(5, 0.03, -48), Vector3(2, 0.04, 90), CONCRETO, false)
	_corpo_da_guarda()
	_alojamento_e_cadeia()
	_bifurcacao_e_mastros()
	_pavilhao_comando()
	# dois pavilhoes ao fundo
	for x in [-24.0, 24.0]:
		_caixa(Vector3(x, 5, -180), Vector3(34, 10, 30), BRANCO)
		_caixa(Vector3(x, 0.8, -164.9), Vector3(34, 1.6, 0.2), AZUL, false)

func _corpo_da_guarda() -> void:
	for lado in [-1.0, 1.0]:
		var x: float = lado * 7.0
		_caixa(Vector3(x, 2.5, 0), Vector3(10, 5, 5), BRANCO)
		_caixa(Vector3(x, 0.55, 2.55), Vector3(10, 1.1, 0.1), AZUL, false)
		_caixa(Vector3(x, 1.18, 2.56), Vector3(10, 0.14, 0.1), VERMELHO, false)
		for i in range(6):
			_caixa(Vector3(x - 4.5 + i * 1.8, 5.35, 2.2), Vector3(0.9, 0.7, 0.6), BRANCO, false)
		# guaritas embutidas na passagem
		_caixa(Vector3(lado * 1.98, 1.6, 0), Vector3(0.06, 1.1, 1.4), ASFALTO, false)
		# cancelas
		_caixa(Vector3(lado * 4.2, 0.5, 9), Vector3(0.4, 1.0, 0.4), Color(0.9, 0.4, 0.05))
		for i in range(6):
			var cor := AMARELO if i % 2 == 0 else Color.BLACK
			_caixa(Vector3(lado * (3.9 - i * 0.6), 1.0, 9), Vector3(0.6, 0.12, 0.1), cor, false)
		# cerca azul
		_caixa(Vector3(lado * 27, 1.1, 0), Vector3(30, 2.2, 0.15), AZUL)
		_caixa(Vector3(lado * 27, 2.3, 0), Vector3(30, 0.2, 0.2), VERMELHO, false)
	_caixa(Vector3(0, 4.3, 0), Vector3(4, 1.4, 5), BRANCO)
	_caixa(Vector3(-8, 6.4, 0), Vector3(2.5, 2.8, 2.5), AZUL, false)
	_texto("ARSENAL DE GUERRA", Vector3(0, 4.3, 2.56), 40)
	_texto("AGSP", Vector3(-7, 3.0, 2.56), 180)

func _alojamento_e_cadeia() -> void:
	# alojamento (esquerda): paredes com porta aberta, beliches dentro
	_caixa(Vector3(-20, 1.7, -16), Vector3(0.3, 3.4, 12), BRANCO)
	_caixa(Vector3(-15, 1.7, -22), Vector3(10, 3.4, 0.3), BRANCO)
	_caixa(Vector3(-15, 1.7, -10), Vector3(10, 3.4, 0.3), BRANCO)
	_caixa(Vector3(-10, 1.7, -19.5), Vector3(0.3, 3.4, 5), BRANCO)
	_caixa(Vector3(-10, 1.7, -12.5), Vector3(0.3, 3.4, 5), BRANCO)
	_caixa(Vector3(-15, 3.55, -16), Vector3(10.5, 0.3, 12.5), CONCRETO)
	for z in [-20.0, -17.0, -14.0]:
		for y in [0.45, 1.45]:
			_caixa(Vector3(-18.8, y, z), Vector3(2.0, 0.18, 0.9), GRAMA)
	# cadeia e sala do comandante da guarda (direita)
	_caixa(Vector3(15, 1.7, -16), Vector3(10, 3.4, 12), BRANCO)
	for z in [-20.0, -17.5, -15.0]:
		for i in range(5):
			_caixa(Vector3(9.95, 1.8, z - 0.5 + i * 0.25), Vector3(0.05, 1.0, 0.05), ASFALTO, false)

func _bifurcacao_e_mastros() -> void:
	_caixa(Vector3(-7.5, 0.025, -112), Vector3(7, 0.02, 40), ASFALTO, false, 20)
	_caixa(Vector3(7.5, 0.025, -112), Vector3(7, 0.02, 40), ASFALTO, false, -20)
	_caixa(Vector3(0, 0.1, -105), Vector3(6, 0.2, 14), GRAMA, false)
	_mastro(0.0, 12.0, Color(0.0, 0.45, 0.15))
	_caixa(Vector3(0.9, 11.2, -104.94), Vector3(0.7, 0.55, 0.05), AMARELO, false)
	_mastro(-2.0, 8.5, BRANCO)
	_texto("AGSP", Vector3(-1.1, 7.8, -104.9), 50, AZUL)
	_mastro(2.0, 8.5, Color.TRANSPARENT)

func _mastro(x: float, altura: float, bandeira: Color) -> void:
	_caixa(Vector3(x, altura / 2.0, -105), Vector3(0.14, altura, 0.14), CONCRETO)
	if bandeira.a > 0.0:
		_caixa(Vector3(x + 0.9, altura - 0.8, -105), Vector3(1.7, 1.1, 0.05), bandeira, false)

func _pavilhao_comando() -> void:
	for x in [17.0, 24.0, 31.0]:
		for z in [-117.0, -108.0, -99.0, -90.0]:
			_caixa(Vector3(x, 1.7, z), Vector3(0.6, 3.4, 0.6), CONCRETO)
	_caixa(Vector3(24, 5.4, -103.5), Vector3(16, 4, 30), BRANCO)
	var salas := ["COMANDANTE", "1a SECAO", "3a SECAO", "4a SECAO", "SECAO"]
	for i in range(salas.size()):
		var z := -91.0 - i * 6.0
		_caixa(Vector3(15.95, 5.4, z), Vector3(0.1, 1.6, 2.6), ASFALTO, false)
		var l := Label3D.new()
		l.text = salas[i]
		l.font_size = 48
		l.pixel_size = 0.01
		l.modulate = Color.BLACK
		l.position = Vector3(15.85, 6.6, z)
		l.rotation_degrees.y = -90
		add_child(l)

func _jogador() -> void:
	player = CharacterBody3D.new()
	var col := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = 0.35
	forma.height = 1.7
	col.shape = forma
	col.position.y = 0.85
	player.add_child(col)
	camera = Camera3D.new()
	camera.position.y = 1.62
	camera.fov = 70
	camera.far = 260
	player.add_child(camera)
	player.position = Vector3(0, 0.1, 42)
	add_child(player)

func _hud() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	hud = Label.new()
	hud.position = Vector2(40, 24)
	hud.add_theme_font_size_override("font_size", 30)
	hud.add_theme_color_override("font_outline_color", Color.BLACK)
	hud.add_theme_constant_override("outline_size", 6)
	camada.add_child(hud)

func _input(e: InputEvent) -> void:
	var meio := get_viewport().get_visible_rect().size.x * 0.5
	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.x < meio and move_id == -1:
				move_id = e.index
				move_origin = e.position
			elif e.position.x >= meio and look_id == -1:
				look_id = e.index
		elif e.index == move_id:
			move_id = -1
			move_vec = Vector2.ZERO
		elif e.index == look_id:
			look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			move_vec = ((e.position - move_origin) / 110.0).limit_length(1.0)
		elif e.index == look_id:
			player.rotate_y(-e.relative.x * 0.004)
			camera.rotation.x = clampf(camera.rotation.x - e.relative.y * 0.004, -1.4, 1.4)

func _physics_process(delta: float) -> void:
	var vel := 6.5 if move_vec.length() > 0.95 else 3.5
	var dir := player.transform.basis * Vector3(move_vec.x, 0, move_vec.y)
	player.velocity.x = dir.x * vel
	player.velocity.z = dir.z * vel
	if not player.is_on_floor():
		player.velocity.y -= 9.8 * delta
	player.move_and_slide()

func _process(_delta: float) -> void:
	hud.text = "FPS: %d   (teste tecnico 1)" % Engine.get_frames_per_second()
