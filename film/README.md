# The film

A 55 second film for Autopsy. Every pixel and every sound comes from this Blood program. It uses no graphics
card, no 3D program, no recorded sound and no picture. `ffmpeg` only packs the finished frames and sound into an
`.mp4`.

    ./render.sh autopsy.mp4              1920 x 1080, 60 pictures a second. Takes about an hour and a half on two cores
    ./render.sh small.mp4 480 0.09       a small one to look at first

It needs Blood 0.0.22 and `ffmpeg`. Each shot becomes a file of its own in `.film/`, so a stopped render goes on
where it was.

    .film/film shots 9.2 46.1 -w 960     single pictures, at these seconds
    .film/film sound sound.wav           only the sound

| File | What it does |
|---|---|
| `src/score.blood` | When every heart beat comes, and what it shows |
| `src/shots.blood` | The camera, the light and what happens in each shot |
| `src/world.blood` | The pool: waves, reflections, light from below, mist |
| `src/fluid.blood` | The splashes: a 3D fluid of particles on a grid |
| `src/skin.blood` | Finding and shading the surface of that fluid |
| `src/letters.blood` | Reading a TrueType font and turning letters into solid shapes |
| `src/picture.blood` | Glow, film colour, grain |
| `src/sound.blood` | Hearts, booms, drops, the flat line |

## Fonts

Libre Caslon Condensed and Grenze Gotisch, both under the SIL Open Font License 1.1. The licences are next to the
fonts.

## The numbers in it

They are measured; see "Next to SearXNG" in the [main README](../README.md). SearXNG's name is there only to compare. The
film is not made or approved by the SearXNG project.
