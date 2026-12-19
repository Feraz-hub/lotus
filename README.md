# For Minaye

[Watch the lotus bloom](https://kaisee-hub.github.io/lotus-for-minaye/) · [Portrait film with music](https://kaisee-hub.github.io/lotus-for-minaye/assets/Minaye.mp4)

A green butterfly scatters gold dust that gathers into a closed lotus. Four rings of petals open around a center made of the name Minaye. The camera moves in to reveal the words in the flower, then returns to the full bloom.

The page plays automatically and starts muted. The speaker toggles the original music. Replay starts the bloom again. With reduced motion enabled, the page opens on the full flower and waits for the play button.

## Running locally

Serve the directory over HTTP, for example with `python -m http.server 8000`. Open the local address in a browser with WebGL 2. The page loads its fonts, artwork, shaders, and audio from this repository. A rendered H.264 film is available when WebGL 2 is unavailable.

## Production files

- `lotus.glsl` contains the parametric flower, the butterfly path, the dust particles, and the lettering shader.
- `studio/prepare.py` builds the type atlas. `studio/wing.cjs` draws the butterfly wing.
- `studio/score.py` synthesizes the original music.
- `studio/film.py` uses the same shaders through ModernGL to render the 21-second portrait film.

To regenerate the artwork, install the packages in `studio/requirements.txt` in a Python 3 environment and run `npm install --prefix .work @resvg/resvg-js @fontsource/great-vibes @fontsource/cormorant-garamond @fontsource/ibm-plex-mono`. Run the preparation, wing, and score scripts from the repository root, then run `python studio/film.py --preview` and `python studio/film.py`. Rendering requires OpenGL 3.3. The local master is written to `Minaye.mp4`. The smaller copy in `assets/` is encoded for sharing.

Cormorant Garamond, Great Vibes, and IBM Plex Mono are distributed under the SIL Open Font License. The font licenses are in `assets/`.
