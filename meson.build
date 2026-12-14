project(
    'unsent',
    'swift',
    version: '3.0.0',
    meson_version: '>=1.12',
    license: 'Apache-2.0',
    license_files: 'LICENSE',
    default_options: {'swift_std': '6', 'buildtype': 'release'},
)

fs = import('fs')
bash = find_program('bash', version: '>=5.3')
python = find_program('python3.15', 'python3', version: '>=3.14')
music = get_option('music')
if music != '' and (not fs.is_absolute(music) or not fs.is_file(music))
    error('Set -Dmusic to the absolute path of the Sleepwalker recording.')
endif
song = music == '' ? [] : files(music)

# Homebrew keeps ffmpeg-full off PATH. Prefer a complete toolchain already on PATH.
ffmpeg = find_program('ffmpeg', required: false)
has_zscale = ffmpeg.found() and run_command(
    ffmpeg,
    '-hide_banner',
    '-filters',
    check: true,
).stdout().contains(' zscale ')
if not ffmpeg.found() or (music != '' and not has_zscale)
    brew = find_program('brew')
    prefix = run_command(brew, '--prefix', 'ffmpeg-full', check: true).stdout().strip()
    ffmpeg = find_program(prefix / 'bin/ffmpeg')
endif
encoders = run_command(ffmpeg, '-hide_banner', '-encoders', check: true).stdout()
can_preview = encoders.contains(' libx264 ') and encoders.contains(' aac ')
if music != '' and not can_preview
    error('The viewing copies need FFmpeg with libx264 and AAC.')
endif
hdr = encoders.contains(' ffv1 ') and encoders.contains(' libsvtav1 ')

subdir('src')

# A threaded whole-module build produces the per-file objects Meson links.
threads = run_command(
    python,
    '-c',
    'import os; print(os.process_cpu_count() or 1)',
    check: true,
).stdout().strip()
add_project_arguments(
    '-parse-as-library',
    '-package-name',
    meson.project_name(),
    '-module-cache-path',
    meson.current_build_dir() / 'ModuleCache',
    language: 'swift',
)
studio = static_library(
    'Studio',
    studio_sources,
    swift_args: ['-whole-module-optimization', '-num-threads', threads],
)
camera = executable('unsent', camera_sources, link_with: studio)
take = files('assets/decoder.json')
tex_cache = meson.current_build_dir() / 'tex'
equations = custom_target(
    'equations',
    input: 'assets/equations.tex',
    output: 'equations.pdf',
    command: [
        find_program('lualatex'),
        '-no-shell-escape',
        '-interaction=nonstopmode',
        '-halt-on-error',
        '@INPUT@',
    ],
    env: {'TEXMFVAR': tex_cache, 'TEXMFCACHE': tex_cache},
    build_by_default: true,
)
timing = custom_target(
    'timing',
    output: 'timing.tsv',
    command: [camera, 'timing'],
    capture: true,
)
chapters = custom_target(
    'chapters',
    output: 'chapters.ffmeta',
    command: [camera, 'chapters'],
    capture: true,
)

subdir('tests')

# The stills and the test suite also work without the recording.
editions = {
    'cover': ['cover.png'],
    'study': ['white-dragon.png'],
}
if song.length() > 0
    editions += {
        'review': ['review.mp4'],
        'preview': ['unsent-sdr.mp4'],
        'motion': ['white-dragon-motion.mp4'],
    }
    if encoders.contains(' ffv1 ')
        editions += {'negative': ['negative.nut', 'negative.csv']}
    endif
endif

meter = files('tools/meter.py')
render = files('tools/render.sh')
environment = {
    'PYTHON': python.full_path(),
    'WORKERS': get_option('workers').to_string(),
}
outputs = {}
foreach edition, filenames : editions
    media = []
    if edition not in ['study', 'cover']
        media += song
    endif
    if edition in ['preview', 'review']
        media += chapters
    endif
    target = custom_target(
        edition,
        input: [ffmpeg, timing, media],
        output: filenames,
        command: [
            bash,
            render,
            edition,
            '@OUTPUT@',
            '@INPUT@',
            camera,
            '--model',
            take,
            '--equations',
            equations,
            '--shader',
            shader,
        ],
        env: environment,
        depend_files: edition == 'negative' ? meter : [],
        console: true,
    )
    outputs += {edition: target}
endforeach

summary(
    {
        'FFmpeg': ffmpeg.full_path(),
        'Music': song.length() > 0,
        'AV1 HDR10': hdr and song.length() > 0,
    },
)
if song.length() == 0
    message(
        'Stills and tests are available. Set -Dmusic=/path/to/Sleepwalker.m4a for movies.',
    )
    subdir_done()
endif

ffprobe = find_program('ffprobe', dirs: fs.parent(ffmpeg.full_path()))
playback = executable(
    'playback',
    'tools/Playback.swift',
    build_by_default: false,
)
publish = [
    python,
    '-B',
    files('tools/publish.py'),
    '--output',
    meson.project_source_root() / 'film',
    '--tools',
    ffmpeg,
    ffprobe,
    playback,
    '--edit',
    timing,
    chapters,
]
sdr = ['--sdr', outputs['preview']]
run_target('publish-sdr', command: [publish, sdr])

if hdr
    negative = outputs['negative']
    master = custom_target(
        'master',
        input: [ffmpeg, timing, chapters, song, negative],
        output: 'unsent-hdr.mp4',
        command: [bash, files('tools/master.sh'), '@OUTPUT@', '@INPUT@'],
        env: {'PYTHON': python.full_path()},
        depend_files: meter,
        console: true,
    )
    hdr_files = ['--hdr', song, negative[0], negative[1], master]
    run_target('publish-hdr', command: [publish, hdr_files])
    run_target(
        'publish',
        command: [
            publish,
            sdr,
            hdr_files,
            '--extras',
            outputs['motion'],
            outputs['cover'],
            outputs['study'],
        ],
    )
else
    warning('The HDR master needs FFmpeg with FFV1 and libsvtav1.')
endif
