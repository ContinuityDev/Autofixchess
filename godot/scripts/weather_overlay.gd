extends Control
class_name WeatherOverlay

var weather_id: String = ""
var tint_color: Color = Color(1,1,1,0)
var particle_spec: Dictionary = {}
var particles: Array[Vector2] = []
var particle_factors: Array[float] = []
var flashes: Array[Dictionary] = []
var flash_ms: int = 300
var time_ms: int = 0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	position = WeatherLayout.OVERLAY.position
	size = WeatherLayout.OVERLAY.size
	hide()

func begin(id: String, config: Dictionary) -> void:
	weather_id = id
	position = WeatherLayout.OVERLAY.position
	size = WeatherLayout.OVERLAY.size
	tint_color = WeatherData.tint(config,id)
	particle_spec = WeatherData.particles(config,id)
	flash_ms = int(config.get("overlay",{}).get("flash_ms",300))
	rng.seed = int(config.get("overlay",{}).get("seed",9001))+WeatherData.ids(config).find(id)
	particles.clear()
	particle_factors.clear()
	var count: int = int(particle_spec.get("count",0))
	for i in range(count):
		var x: float = rng.randf_range(0,size.x)
		var y: float = rng.randf_range(0,size.y)
		particles.append(Vector2(fposmod(x,size.x),fposmod(y,size.y)))
		particle_factors.append(rng.randf_range(0.8,1.2))
	flashes.clear()
	time_ms = 0
	visible = tint_color.a > 0 or count > 0
	queue_redraw()

func _velocity() -> Vector2:
	var v: Array = particle_spec.get("velocity",[0,0])
	return Vector2(float(v[0]),float(v[1]))

func advance(delta: float) -> void:
	if not visible or not is_finite(delta) or delta <= 0:
		return
	var velocity: Vector2 = _velocity()
	for i in range(particles.size()):
		var p: Vector2 = particles[i]+velocity*particle_factors[i]*delta
		particles[i] = Vector2(fposmod(p.x,size.x),fposmod(p.y,size.y))
	queue_redraw()

func render(model: WeatherModel, now_ms: int) -> void:
	time_ms = now_ms
	flashes.clear()
	if model != null:
		for ev in model.lightning_events():
			var age: int = now_ms-int(ev.t)
			if age >= 0 and age <= flash_ms:
				flashes.append(ev)
	queue_redraw()

func bolt_points(event: Dictionary) -> PackedVector2Array:
	var c: Vector2 = WeatherLayout.cell_center(int(event.x),int(event.y))
	return PackedVector2Array([Vector2(c.x+20,0),Vector2(c.x-14,c.y*0.35),Vector2(c.x+12,c.y*0.6),Vector2(c.x-8,c.y*0.82),c])

func flash_alpha(event: Dictionary) -> float:
	return clampf(1.0-float(time_ms-int(event.t))/float(maxi(1,flash_ms)),0,1)

func _draw() -> void:
	if tint_color.a > 0:
		var f: int = WeatherLayout.FEATHER
		for k in range(f):
			var c: Color = tint_color
			c.a *= float(k+1)/float(f+1)
			draw_rect(Rect2(k,k,size.x-2*k,size.y-2*k),c,false,1.0)
		draw_rect(Rect2(f,f,size.x-2*f,size.y-2*f),tint_color)
	if not particles.is_empty():
		var c: Color = Color(str(particle_spec.get("color","#ffffff")))
		c.a = float(particle_spec.get("alpha",0))
		var velocity: Vector2 = _velocity()
		var diameter: float = float(particle_spec.get("size",0))
		var streak: bool = str(particle_spec.get("shape","dot")) == "streak" and not velocity.is_zero_approx()
		var tail: Vector2 = velocity.normalized()*float(particle_spec.get("length",0))
		for p in particles:
			if streak:
				draw_line(p,p-tail,c,diameter)
			else:
				draw_circle(p,diameter/2.0,c)
	for ev in flashes:
		var alpha: float = flash_alpha(ev)
		var c: Color = WeatherLayout.BOLT_COLOR
		c.a = alpha
		draw_polyline(bolt_points(ev),c,WeatherLayout.BOLT_WIDTH)
		draw_circle(WeatherLayout.cell_center(int(ev.x),int(ev.y)),WeatherLayout.FLASH_RADIUS,Color(1,1,0.8,0.45*alpha))

func end() -> void:
	hide()
	weather_id = ""
	particles.clear()
	particle_factors.clear()
	flashes.clear()
	queue_redraw()
