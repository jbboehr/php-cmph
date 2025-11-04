
m4_include(m4/ax_append_compile_flags.m4)
m4_include(m4/ax_append_flag.m4)
m4_include(m4/ax_append_link_flags.m4)
m4_include(m4/ax_cflags_warn_all.m4)
m4_include(m4/ax_check_link_flag.m4)
m4_include(m4/ax_compiler_flags.m4)
m4_include(m4/ax_compiler_flags_cflags.m4)
m4_include(m4/ax_compiler_flags_gir.m4)
m4_include(m4/ax_compiler_flags_ldflags.m4)
m4_include(m4/ax_compiler_vendor.m4)
m4_include(m4/ax_is_release.m4)
m4_include(m4/ax_prepend_flag.m4)
m4_include(m4/ax_require_defined.m4)

m4_define(AM_LDFLAGS, [LDFLAGS])

PHP_ARG_ENABLE(cmph,     whether to enable cmph,
[AS_HELP_STRING([--enable-cmph], [Enable cmph])])

PHP_ARG_ENABLE(cmph-debug, whether to enable cmph debug support,
[AS_HELP_STRING([--enable-cmph-debug], [Enable cmph debug support])], [no], [no])

PHP_ARG_ENABLE(cmph-coverage, whether to enable cmph coverage support,
[AS_HELP_STRING([--enable-cmph-coverage], [Enable cmph coverage support])], [no], [no])

AC_DEFUN([PHP_CMPH_ADD_SOURCES], [
  PHP_CMPH_SOURCES="$PHP_CMPH_SOURCES $1"
])

if test "$PHP_CMPH" != "no"; then
    AX_IS_RELEASE([git-directory])
    AX_CFLAGS_WARN_ALL([WARN_CFLAGS])

    # a lot of these are in PHP headers...
    AX_COMPILER_FLAGS([WARN_CFLAGS],[WARN_LDFLAGS],,,[ \
        -Wno-undef -Wno-error=undef \
        -Wno-redundant-decls -Wno-error=redundant-decls \
        -Wno-missing-include-dirs -Wno-error=missing-include-dirs \
        -Wno-declaration-after-statement -Wno-error=declaration-after-statement \
        -Wno-shadow -Wno-error=shadow \
        -Wno-missing-prototypes -Wno-error=missing-prototypes \
        -Wno-missing-declarations -Wno-error=missing-declarations \
        -Wno-cast-align -Wno-error=cast-align \
    ])

    AC_CHECK_SIZEOF(pid_t)
    AC_CHECK_SIZEOF(uint64_t)

    AC_PATH_PROG(PKG_CONFIG, pkg-config, no)

    CFLAGS="$WARN_CFLAGS $CFLAGS"
    LDFLAGS="$WARN_LDFLAGS $LDFLAGS"

    if test "$PHP_CMPH_DEBUG" == "yes"; then
        AC_DEFINE([CMPH_DEBUG], [1], [Enable cmph debug support])
    else
        AC_DEFINE([NDEBUG], [1], [Disable debug support])
    fi

    if test "$PHP_CMPH_COVERAGE" == "yes"; then
        CFLAGS="-fprofile-arcs -ftest-coverage $CFLAGS"
        LDFLAGS="--coverage $LDFLAGS"
    fi

    PHP_CMPH_ADD_SOURCES([
        src/extension.c
    ])

    AC_MSG_CHECKING([for libcmph])
    if test -x "$PKG_CONFIG" && $PKG_CONFIG --exists cmph; then
        LIBCMPH_CFLAGS=`$PKG_CONFIG cmph --cflags`
        LIBCMPH_LIBS=`$PKG_CONFIG cmph --libs`
        LIBCMPH_VERSION=`$PKG_CONFIG cmph --modversion`
        LIBCMPH_PATH=`$PKG_CONFIG cmph --libs-only-L | tail -c+3`
        AC_MSG_RESULT([version $LIBCMPH_VERSION found using pkg-config ($LIBCMPH_PATH)])
        PHP_EVAL_LIBLINE($LIBCMPH_LIBS, HANDLEBARS_SHARED_LIBADD)
        PHP_EVAL_INCLINE($LIBCMPH_CFLAGS)
    else
        AC_MSG_ERROR([cmph not found])
    fi

    PHP_ADD_BUILD_DIR(src)
    PHP_INSTALL_HEADERS([ext/cmph], [php_cmph.h])
    PHP_NEW_EXTENSION(cmph, $PHP_CMPH_SOURCES, $ext_shared, -DZEND_ENABLE_STATIC_TSRMLS_CACHE=1)
    PHP_ADD_EXTENSION_DEP(cmph, spl, false)
    PHP_ADD_EXTENSION_DEP(cmph, ast, true)
    PHP_ADD_EXTENSION_DEP(cmph, opcache, true)
    PHP_SUBST(CMPH_SHARED_LIBADD)
fi
