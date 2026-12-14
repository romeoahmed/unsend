checks = executable(
    'verify',
    'Verify.swift',
    'Subtitles.swift',
    'Mathematics.swift',
    link_with: studio,
)
test(
    'Edit, mathematics, signal and assets',
    checks,
    args: [take, equations, files('../film/unsent.zh-Hans.ass')],
)
test(
    'Parallel camera and light meter',
    python,
    args: [
        '-B',
        files('camera.py'),
        timing,
        camera,
        take,
        equations,
        shader,
        song,
    ],
    env: {'PYTHONPATH': meson.project_source_root() / 'tools'},
    timeout: 90,
)
