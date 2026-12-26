# Sibun Romanum - (c) 2019-2026 Andreas Strauch - SPDX-License-Identifier: MIT
extends Control

const ROMAN := ["N", "I", "II", "III", "IV", "V", "VI", "VII"]
const SPREAD := {1: 0, 2: 1, 3: 2, 4: 2}
const STONE := Color("b9ad96")
const CHOSEN := Color("8f8370")
const STAGES := [Color("8f9e6e"), Color("c4a35a"), Color("a8604c")]

var values := []
var stages := []
var used := []
var joker := 0
var rolled := 1
var roman := true
var cells := []
var jokers := []
var status: Label
var toggle: Button
var click := AudioStreamPlayer.new()

func _ready() -> void:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(grid)
	for i in 25:
		cells.append(_button(grid, Vector2(68, 68), _play.bind(i)))
	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 32)
	box.add_child(status)
	var row := _row(box)
	for n in range(1, 5):
		jokers.append(_button(row, Vector2(68, 58), _joker.bind(n)))
	var actions := _row(box)
	_button(actions, Vector2(160, 50), _new_game).text = "NEW GAME"
	toggle = _button(actions, Vector2(160, 50), _numerals)
	click.stream = _stone_sound()
	add_child(click)
	_new_game()

func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(row)
	return row

func _button(parent: Node, min_size: Vector2, action: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

# A short, fading burst of noise: the finest synthetic marble
func _stone_sound() -> AudioStreamWAV:
	var data := PackedByteArray()
	for i in 1200:
		data.append(int(randf_range(-90, 90) * pow(1.0 - i / 1200.0, 4)) & 0xFF)
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.data = data
	return wav

func _won() -> bool:
	return values.all(func(v): return v == 7)

func _new_game() -> void:
	values = range(25).map(func(_i): return randi_range(1, 5))
	stages = range(25).map(func(_i): return 0)
	used = []
	joker = 0
	rolled = randi_range(1, 4)
	_draw_board()

func _numerals() -> void:
	roman = not roman
	_draw_board()

func _joker(n: int) -> void:
	if not _won():
		joker = 0 if joker == n else n
		_draw_board()

func _add(i: int, amount: int) -> void:
	var total: int = values[i] + amount
	values[i] = total if total <= 7 else 0
	stages[i] = 0

func _hit(i: int, share: int) -> void:
	if values[i] != 7:
		_add(i, share)
	elif stages[i] < 2:
		stages[i] += 1
	else:
		values[i] = 0
		stages[i] = 0

func _play(i: int) -> void:
	if values[i] == 7 or _won():
		return
	var v := joker if joker else rolled
	var share: int = SPREAD[v]
	_add(i, v)
	if share:
		if i >= 5: _hit(i - 5, share)
		if i < 20: _hit(i + 5, share)
		if i % 5 > 0: _hit(i - 1, share)
		if i % 5 < 4: _hit(i + 1, share)
	if joker:
		used.append(joker)
	joker = 0
	rolled = randi_range(1, 4)
	click.play()
	_draw_board()

func _num(v: int) -> String:
	return ROMAN[v] if roman else str(v)

func _paint(b: Button, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = color.darkened(0.4)
	style.set_border_width_all(4)
	for state in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(state, style)
	for key in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(key, Color("2e271d"))

func _draw_board() -> void:
	for i in 25:
		cells[i].text = _num(values[i])
		_paint(cells[i], STAGES[stages[i]] if values[i] == 7 else STONE)
	for n in range(1, 5):
		var b: Button = jokers[n - 1]
		b.text = _num(n)
		b.disabled = n in used
		b.modulate.a = 0.0 if n in used else 1.0
		_paint(b, CHOSEN if joker == n else STONE)
	for b in [toggle, toggle.get_parent().get_child(0)]:
		_paint(b, STONE)
	toggle.text = "1 2 3" if roman else "I II III"
	status.text = "VICTORY!" if _won() else "NEXT  " + _num(joker if joker else rolled)
