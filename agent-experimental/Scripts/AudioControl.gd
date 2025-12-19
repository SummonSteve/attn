extends Control

@onready var mic_input: MicrophoneInput = $MicrophoneInput
@onready var device_selector: OptionButton = $DeviceSelector
@onready var volume_bar: ProgressBar = $VolumeBar
@onready var rms_label: Label = $RmsLabel

func _ready() -> void:
	await get_tree().process_frame
	_populate_input_devices()
	device_selector.item_selected.connect(_on_device_selected)

func _process(_delta: float) -> void:
	var rms = mic_input.get_current_rms()
	# Convert RMS to dB for better visualization (with floor at -60dB)
	var db = linear_to_db(rms) if rms > 0 else -60.0
	db = clamp(db, -60.0, 0.0)
	# Normalize to 0-100 range for progress bar
	var normalized = (db + 60.0) / 60.0 * 100.0
	volume_bar.value = normalized
	rms_label.text = 'RMS: %.4f (%.1f dB)' % [rms, db]

func _populate_input_devices() -> void:
	device_selector.clear()
	var devices = mic_input.get_input_devices()
	var current_device = mic_input.get_current_input_device()
	var current_index = 0
	
	for i in range(devices.size()):
		device_selector.add_item(devices[i])
		if devices[i] == current_device:
			current_index = i
	
	device_selector.select(current_index)

func _on_device_selected(index: int) -> void:
	var device_name = device_selector.get_item_text(index)
	mic_input.set_input_device(device_name)
