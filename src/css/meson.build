sass_files = files(
    'dark-frontend.scss',
    'dark-sitenav.scss',
    'light-frontend.scss',
    'light-sitenav.scss',
)

css_files = files(
  npm_files_dir / 'malihu-custom-scrollbar-plugin/jquery.mCustomScrollbar.css',
  npm_files_dir / 'bootstrap-toc/dist/bootstrap-toc.min.css',
)

foreach css: sass_files
    # sass cannot emit a dependency list, so wrap it (see sass-compile.py) to
    # produce one from the source map in the same custom_target, mirroring how
    # a C compiler emits e.g. foo.o and foo.o.d from a single invocation: the
    # depfile discovers every actual sass import, including ones only reachable
    # via sass_include_path, without needing to hardcode a (possibly
    # incomplete) file list, and without registering a cross-subproject file
    # as a Meson dependency input.
    targets += [
      custom_target(
        input: css,
        output: '@BASENAME@.css',
        depfile: '@BASENAME@.css.d',
        command: [
          python, files('sass-compile.py'),
          sass.full_path(), '@INPUT@', '@OUTPUT@', '@DEPFILE@',
        ] + sass_options,
        build_by_default: true,
        install: get_option('install'),
        install_dir: install_dir / 'css',
      )
    ]
endforeach

foreach css: css_files
    configure_file(
        input: css,
        output: '@PLAINNAME@',
        copy: true,
        install: get_option('install'),
        install_dir: install_dir / 'css',
    )
endforeach
