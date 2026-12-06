import sys
from PIL import Image, ImageChops, ImageEnhance, ImageFilter
src, out = sys.argv[1], sys.argv[2]
flat = Image.open(src).convert("RGBA")
pad, depth = 80, 36
W, H = flat.width + pad*2, flat.height + pad*2
canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
alpha = flat.split()[3]

# soft drop shadow
sh = Image.new("RGBA", flat.size, (0, 0, 0, 150)); sh.putalpha(alpha.point(lambda a: a*0.55))
sh_layer = Image.new("RGBA", (W, H), (0,0,0,0)); sh_layer.paste(sh, (pad+depth+14, pad+depth+22), sh)
canvas = Image.alpha_composite(canvas, sh_layer.filter(ImageFilter.GaussianBlur(14)))

# extrusion: darkened copies stepping toward the top-left face
for i in range(depth, 0, -1):
    shade = 0.28 + 0.32 * (1 - i/depth)
    side = ImageEnhance.Brightness(flat).enhance(shade)
    layer = Image.new("RGBA", (W, H), (0,0,0,0)); layer.paste(side, (pad+i, pad+i), side)
    canvas = Image.alpha_composite(canvas, layer)

# front face with top-left light: gradient highlight + bevel edge
face = flat.copy()
grad = Image.linear_gradient("L").rotate(45, expand=True).resize(flat.size)
light = Image.merge("RGBA", [grad.point(lambda v: 255)]*3 + [ImageChops.multiply(grad.point(lambda v: int((255-v)*0.35)), alpha)])
face = Image.alpha_composite(face, light)
edge = ImageChops.subtract(alpha, alpha.transform(alpha.size, Image.AFFINE, (1,0,4,0,1,4)))
rim = Image.new("RGBA", flat.size, (255,255,255,0)); rim.putalpha(edge.filter(ImageFilter.GaussianBlur(1.5)).point(lambda a: int(a*0.8)))
face = Image.alpha_composite(face, rim)
layer = Image.new("RGBA", (W, H), (0,0,0,0)); layer.paste(face, (pad, pad), face)
canvas = Image.alpha_composite(canvas, layer)
canvas.crop(canvas.getbbox()).save(out)
