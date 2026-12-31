extends RefCounted
# Local primitive and font atlas renderer. The display and capture tests share this Image.
var im:Image
var ts=TextServerManager.get_primary_interface()
var faces:Array=[]
var cache={}
var clipped=[]
var lines=[]
var ink="163C42"
var white="FFFCF1"
var teal="146D70"
var leaf="13866F"
var gray="597777"
var coral="E85D42"
var red="BA402D"
var sun="FFB74B"
var paper="FAF3DD"
var mint="D3EDE0"
var rim="C9DBCB"
func _init():
	for weight in [500,700]:
		var f=SystemFont.new()
		f.font_names=["Microsoft YaHei","Microsoft YaHei UI","PingFang SC","Noto Sans CJK SC","Source Han Sans SC","WenQuanYi Micro Hei","SimHei","Segoe UI"]
		f.font_weight=weight
		f.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_DISABLED
		faces.append(f)
	reset()

func reset():
	im=Image.create(1280,800,false,Image.FORMAT_RGBA8)
	im.fill(Color(paper))
	clipped.clear();lines.clear()

func strip(x,y,w,h,c):
	if w<=0 or h<=0:return
	var box=Rect2i(roundi(x),roundi(y),roundi(w),roundi(h)).intersection(Rect2i(0,0,1280,800))
	if box.has_area():im.fill_rect(box,Color(c))

func box(x,y,w,h,c,r=0):
	r=mini(int(r),int(minf(w,h)*.5))
	if r<=0:
		strip(x,y,w,h,c);return
	strip(x,y+r,w,h-2*r,c)
	for j in r:
		var a=ceilf(r-sqrt(r*r-(r-j-.5)*(r-j-.5))-.5)
		strip(x+a,y+j,w-2*a,1,c)
		strip(x+a,y+h-j-1,w-2*a,1,c)

func oval(x,y,w,h,c):
	var rx=w*.5;var ry=h*.5
	for j in roundi(h):
		var a=rx*sqrt(maxf(0.,1.-pow((j+.5-ry)/ry,2)))
		strip(roundi(x-a),roundi(y-ry+j),maxi(1,roundi(a*2)),1,c)
func dot(x,y,r,c):
	oval(x,y,r*2,r*2,c)
func poly(points:Array,c):
	var low=801;var high=-1
	for v in points:
		low=mini(low,floori(v[1]));high=maxi(high,ceili(v[1]))
	for y in range(maxi(0,low),mini(800,high)):
		var xs=[]
		for i in points.size():
			var a=points[i];var b=points[(i+1)%points.size()]
			var z=y+.5
			if (a[1]<=z and b[1]>z) or (b[1]<=z and a[1]>z):
				xs.append(a[0]+(b[0]-a[0])*(z-a[1])/(b[1]-a[1]))
		xs.sort()
		for i in range(0,xs.size()-1,2):
			strip(roundi(xs[i]),y,roundi(xs[i+1])-roundi(xs[i]),1,c)

func line(x,y,u,v,width,c):
	var t=Vector2(u-x,v-y).normalized().orthogonal()*float(width)*.5
	poly([[x+t.x,y+t.y],[u+t.x,v+t.y],[u-t.x,v-t.y],[x-t.x,y-t.y]],c)
	dot(x,y,width*.5,c);dot(u,v,width*.5,c)

func glyph(code,size,bold,color):
	var key="%d:%d:%d:%s"%[code,size,int(bold),color]
	if cache.has(key):return cache[key]
	var f=faces[int(bold)]
	for rid in f.get_rids():
		var idx=ts.font_get_glyph_index(rid,size,code,0)
		if idx<=0:continue
		var step=roundi(ts.font_get_glyph_advance(rid,size,idx).x)
		var sz=Vector2i(size,0)
		var atlas=ts.font_get_glyph_texture_idx(rid,sz,idx)
		var bounds=Rect2i(ts.font_get_glyph_uv_rect(rid,sz,idx))
		var offset=Vector2i(ts.font_get_glyph_offset(rid,sz,idx))
		var tile=null
		if atlas>=0 and bounds.has_area():
			var bitmap=ts.font_get_texture_image(rid,sz,atlas)
			if bitmap:
				tile=bitmap.get_region(bounds)
				tile.convert(Image.FORMAT_RGBA8)
				var tone=Color(color)
				for j in tile.get_height():
					for i in tile.get_width():
						var a=tile.get_pixel(i,j).a
						if a>.0:
							tone.a=a
							tile.set_pixel(i,j,tone)
		var data=[step,offset,tile]
		cache[key]=data
		return data
	if code!=63:
		clipped.append("glyph "+str(code))
		return glyph(63,size,bold,color)
	return [size,Vector2i(),null]

func text(x,y,value,size,c,bold=false,align=0,width=0):
	var s=str(value)
	var run=[]
	var span=0
	for ch in s.length():
		var g=glyph(s.unicode_at(ch),size,bold,c)
		span+=g[0];run.append(g)
	if width>0 and span>width and size>13:
		return text(x,y,value,size-1,c,bold,align,width)
	if width>0 and span>width:clipped.append(s)
	var a=roundi(x-span*align*.5)
	var baseline=roundi(y+.93*size)
	if a<0 or a+span>1280 or y<0 or y+size>800:clipped.append(s)
	lines.append([s,a,y,span,size])
	for info in run:
		var part=info[2]
		if part:
			im.blend_rect(part,Rect2i(Vector2i.ZERO,part.get_size()),Vector2i(a,baseline)+info[1])
		a+=info[0]
	return span

func label(x,y,w,h,s,size,c,fg,bold=true):
	box(x,y,w,h,c,h*.5)
	text(x+w*.5,y+(h-size)*.5-1,s,size,fg,bold,1,w-12)
