include(FindPackageHandleStandardArgs)

if(NOT SWITCH)
  message(
    FATAL_ERROR
      "This helper can only be used when cross-compiling for the Switch."
  )
endif()

# Named VORBIS, not Vorbis, because the module name is the contract with
# find_package() and SFML asks for VORBIS. The targets below keep the upstream
# namespace. Do not add a Vorbis-cased twin: on a case-insensitive filesystem the
# two files are the same path.
#
# pkg-config only supplies hints and versions here. The portlibs .pc files are
# reachable because the toolchain sets PKG_CONFIG_PATH, but that only prepends to
# pkg-config's default search, so a missing .pc silently falls back to the host.
# Resolving with find_library() instead keeps the answer inside
# CMAKE_FIND_ROOT_PATH, whatever pkg-config reports.
find_package(PkgConfig QUIET)
if(PKG_CONFIG_FOUND)
  pkg_check_modules(PC_OGG QUIET ogg)
  pkg_check_modules(PC_VORBIS QUIET vorbis)
  pkg_check_modules(PC_VORBISFILE QUIET vorbisfile)
  pkg_check_modules(PC_VORBISENC QUIET vorbisenc)
endif()

find_path(
  OGG_INCLUDE_DIR
  NAMES ogg/ogg.h
  HINTS ${PC_OGG_INCLUDE_DIRS}
  PATH_SUFFIXES include
)
find_path(
  VORBIS_INCLUDE_DIR
  NAMES vorbis/vorbisfile.h
  HINTS ${PC_VORBIS_INCLUDE_DIRS}
  PATH_SUFFIXES include
)

find_library(
  OGG_LIBRARY
  NAMES libogg.a
  HINTS ${PC_OGG_LIBRARY_DIRS}
  PATH_SUFFIXES lib
)
find_library(
  VORBIS_LIBRARY
  NAMES libvorbis.a
  HINTS ${PC_VORBIS_LIBRARY_DIRS}
  PATH_SUFFIXES lib
)
find_library(
  VORBISFILE_LIBRARY
  NAMES libvorbisfile.a
  HINTS ${PC_VORBISFILE_LIBRARY_DIRS}
  PATH_SUFFIXES lib
)
find_library(
  VORBISENC_LIBRARY
  NAMES libvorbisenc.a
  HINTS ${PC_VORBISENC_LIBRARY_DIRS}
  PATH_SUFFIXES lib
)

# Dependents before dependencies: these are static archives.
set(VORBIS_LIBRARIES ${VORBISENC_LIBRARY} ${VORBISFILE_LIBRARY}
                     ${VORBIS_LIBRARY} ${OGG_LIBRARY}
)
set(VORBIS_INCLUDE_DIRS ${OGG_INCLUDE_DIR} ${VORBIS_INCLUDE_DIR})

find_package_handle_standard_args(
  VORBIS
  REQUIRED_VARS OGG_INCLUDE_DIR VORBIS_INCLUDE_DIR OGG_LIBRARY VORBIS_LIBRARY
                VORBISFILE_LIBRARY VORBISENC_LIBRARY
  VERSION_VAR PC_VORBIS_VERSION
)

mark_as_advanced(
  OGG_INCLUDE_DIR VORBIS_INCLUDE_DIR OGG_LIBRARY VORBIS_LIBRARY
  VORBISFILE_LIBRARY VORBISENC_LIBRARY
)

if(VORBIS_FOUND)
  add_library(switch::ogg STATIC IMPORTED GLOBAL)
  add_library(Ogg::ogg ALIAS switch::ogg)
  set_target_properties(
    switch::ogg PROPERTIES IMPORTED_LOCATION "${OGG_LIBRARY}"
                           INTERFACE_INCLUDE_DIRECTORIES "${OGG_INCLUDE_DIR}"
  )

  add_library(switch::vorbis STATIC IMPORTED GLOBAL)
  add_library(Vorbis::vorbis ALIAS switch::vorbis)
  set_target_properties(
    switch::vorbis
    PROPERTIES IMPORTED_LOCATION "${VORBIS_LIBRARY}"
               INTERFACE_INCLUDE_DIRECTORIES "${VORBIS_INCLUDE_DIR}"
               INTERFACE_LINK_LIBRARIES "switch::ogg"
  )

  add_library(switch::vorbisfile STATIC IMPORTED GLOBAL)
  add_library(Vorbis::vorbisfile ALIAS switch::vorbisfile)
  set_target_properties(
    switch::vorbisfile PROPERTIES IMPORTED_LOCATION "${VORBISFILE_LIBRARY}"
                                  INTERFACE_LINK_LIBRARIES "switch::vorbis"
  )

  add_library(switch::vorbisenc STATIC IMPORTED GLOBAL)
  add_library(Vorbis::vorbisenc ALIAS switch::vorbisenc)
  set_target_properties(
    switch::vorbisenc PROPERTIES IMPORTED_LOCATION "${VORBISENC_LIBRARY}"
                                 INTERFACE_LINK_LIBRARIES "switch::vorbis"
  )
endif()
