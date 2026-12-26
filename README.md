# parallel-render

Renders one Blender animation with several Blender processes on Windows. Stop it at any time and run the same line again: finished frames are kept.

![Four frames of the example](example.jpg)

## Try it

```powershell
blender -b -P example.py
.\render.ps1 -Blend spin.blend -Out frames -Start 1 -End 24 -Mp4 spin.mp4
```

- `-Workers 3`: number of Blender processes. Each one loads the whole scene, so watch the memory
- `-Scale 50 -Samples 8`: quick draft
- `-Mp4 video.mp4`: joins the frames, needs ffmpeg
- `-Blender "D:\Blender\blender.exe"`: if it is not in Program Files

Why several processes? Between frames Blender prepares the scene mostly on the processor. In heavy scenes made from many objects several copies can use the time better. In light scenes there may be no gain, so try 1, 2 and 3 on a few frames.

A frame gets its final name only after it is complete, so a stopped render never leaves half a picture. Tested with Blender 5.3.1 and Windows PowerShell 5.1.

If Windows says that running scripts is disabled, start it like this:

```powershell
powershell -ExecutionPolicy Bypass -File render.ps1 -Blend spin.blend -Out frames -End 24
```

## The set

Start here: [character-starter](https://github.com/Flindar/character-starter), a simple viking and a plague doctor, one command to a finished video

1. [blender-shapes](https://github.com/Flindar/blender-shapes): build a detailed object from Python
2. [blender-hand](https://github.com/Flindar/blender-hand): a realistic hand that holds something
3. [impact-fx](https://github.com/Flindar/impact-fx): ice, shockwave, sparks and lightning
4. [mouse-orbit](https://github.com/Flindar/mouse-orbit): turn any model like a person with a mouse
5. [parallel-render](https://github.com/Flindar/parallel-render): render with several Blender processes, stop and resume
6. [studio-hud](https://github.com/Flindar/studio-hud): put it inside a 3D editor panel
7. [hit-sounds](https://github.com/Flindar/hit-sounds): make the sound
8. [html-to-mp4](https://github.com/Flindar/html-to-mp4): turn the page into a video

This is a cleaned up, simplified version of the code behind the character videos on [@8Flindar8](https://x.com/8Flindar8). It was written with Claude. The full characters from the videos are not included.

MIT license.
