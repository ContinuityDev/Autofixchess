extends Panel
class_name WeatherBadge

var icon_frame: Panel
var icon: TextureRect
var name_label: Label
var summary_label: Label
var weather_id: String = ""

func _ready() -> void:
	position = WeatherLayout.BADGE.position
	size = WeatherLayout.BADGE.size
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_stylebox_override("panel",HudStyle.box_style(HudStyle.DEEP,Color.BLACK,3,10,false))
	icon_frame = HudStyle.panel(self,WeatherLayout.BADGE_ICON_FRAME,HudStyle.DARK,2,8)
	icon = HudStyle.icon(self,WeatherLayout.BADGE_ICON,"")
	name_label = HudStyle.compact_label(self,WeatherLayout.BADGE_NAME,"",WeatherLayout.NAME_FONT)
	summary_label = HudStyle.compact_label(self,WeatherLayout.BADGE_SUMMARY,"",WeatherLayout.SUMMARY_FONT)
	hide()

func _fit(label: Label, value: String, largest: int, smallest: int) -> void:
	label.text = value
	label.add_theme_font_size_override("font_size",HudStyle.fit_font_size(HudStyle.font(),value,label.size.x,largest,smallest))

func show_weather(id: String, summary: Dictionary, config: Dictionary) -> void:
	weather_id = id
	icon_frame.add_theme_stylebox_override("panel",HudStyle.box_style(WeatherData.badge_color(config,id),Color.BLACK,2,8,false))
	icon.texture = UnitView._get_cached_texture(WeatherData.icon_path(config,id))
	_fit(name_label,WeatherData.name_of(config,id),WeatherLayout.NAME_FONT,12)
	_fit(summary_label,WeatherData.summary_of(config,id),WeatherLayout.SUMMARY_FONT,11)
	tooltip_text = tooltip_for(id,summary,config)
	show()

func clear() -> void:
	hide()
	weather_id = ""

static func tooltip_for(id: String, summary: Dictionary, config: Dictionary) -> String:
	var lines: PackedStringArray = ["%s · %s" % [WeatherData.name_of(config,id),WeatherData.summary_of(config,id)],WeatherData.description_of(config,id)]
	var reason: String = ""
	match str(summary.get("mode","derived")):
		"forced":
			reason = "Why: forced"
		"random":
			reason = "Why: random weather"
		"off":
			reason = "Why: weather is off"
		_:
			if id != WeatherModel.NEUTRAL:
				reason = "Why: %d %s units on the board (needs %d)" % [int(summary.get("scores",{}).get(id,0)),WeatherData.synergy_of(config,id).capitalize(),WeatherData.threshold(config,id)]
			else:
				var best: String = str(summary.get("best",""))
				var score: int = int(summary.get("best_score",-1))
				if best.is_empty():
					reason = "Why: no weather types on the board"
				elif bool(summary.get("tie",false)):
					reason = "Why: tie for the strongest weather (%d each)" % score
				else:
					reason = "Why: strongest is %s with %d/%d" % [WeatherData.name_of(config,best),score,WeatherData.threshold(config,best)]
	lines.append(reason)
	var notes: Array[String] = WeatherData.not_ported(config,id)
	if not notes.is_empty():
		lines.append("Not in this version: "+"; ".join(notes))
	return "\n".join(lines)
