# Started by render.ps1. Renders every STEP-th frame of the open .blend and skips frames that are already there.
import bpy, sys, os
out, start, end, step, scale, samples = sys.argv[sys.argv.index('--') + 1:]
sc = bpy.context.scene; start, end, step = int(start), int(end), int(step); r = sc.render
r.image_settings.file_format = 'PNG'; r.resolution_percentage = int(scale)
if int(samples):
    if r.engine == 'CYCLES': sc.cycles.samples = int(samples)
    else: sc.eevee.taa_render_samples = int(samples)
for f in range(start, end + 1, step):
    path = os.path.join(out, f'{f:04d}.png')
    if os.path.exists(path) and os.path.getsize(path): continue
    sc.frame_set(f); r.filepath = path + '.part.png'; bpy.ops.render.render(write_still=True); os.replace(path + '.part.png', path)   # a stopped render never leaves half a frame