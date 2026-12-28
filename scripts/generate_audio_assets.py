from pathlib import Path

import foleykit


OUTPUT = Path("assets/audio")
SOUNDS = (
    ("engine_idle.wav", "mecha.engine_idle", True, 0.72, {"duration": 8.0}),
    ("hydraulic_piston.wav", "mecha.hydraulic_piston", False, 0.82, {"duration": 1.6}),
    ("digging_soil.wav", "nature.digging", False, 0.72, {"duration": 3.0}),
    ("rain_loop.wav", "nature.rain", True, 0.58, {"duration": 10.0}),
    ("footsteps_gravel.wav", "nature.steps_gravel", False, None, {"duration": 3.4, "count": 5, "pace": 0.58}),
)


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for index, (filename, sound_id, loop, intensity, params) in enumerate(SOUNDS):
        render_params = dict(params)
        if intensity is not None:
            render_params["intensity"] = intensity
        audio = foleykit.render(
            sound_id,
            seed=20261228 + index,
            loop=loop,
            **render_params,
        )
        path = foleykit.save(audio, OUTPUT / filename)
        if not path.exists() or path.stat().st_size < 1024:
            raise RuntimeError(f"Generated audio asset is missing or too small: {path}")
        print(f"Generated {sound_id}: {path} ({path.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
