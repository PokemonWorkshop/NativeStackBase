include(DeclareNativeDependency)

# No include guard, as we want to detect if different dependee have a TRACY_ENABLE conflict

# ##############################################################################
# Tracy
#
# Reads the `NSB_TRACY_ENABLE` variable to enable/disable the profiling
#
# Targets exposed by this dependency:
#   TracyClient
# ##############################################################################
if(SWITCH)
  # Custom tracy fork
  declare_default_native_dependency(
    tracy
    MODE git
    GIT_URL https://github.com/cybervisi0n/tracy.git
    GIT_TAG 796d12e3a0f35ba37272633026a496438028db1e # v0.13.1
    OPTIONS TRACY_ENABLE=${NSB_TRACY_ENABLE}
            # Lifetime management
            TRACY_ON_DEMAND=ON
            TRACY_DELAYED_INIT=ON
            TRACY_MANUAL_LIFETIME=ON
            TRACY_STATIC=ON
            # network & discovery
            TRACY_ONLY_IPV4=ON
            TRACY_NO_BROADCAST=ON
            # automatic sampling
            TRACY_NO_SAMPLING=ON
            TRACY_NO_CONTEXT_SWITCH=ON
            TRACY_NO_SYSTEM_TRACING=ON
            TRACY_NO_VSYNC_CAPTURE=ON
            TRACY_NO_FRAME_IMAGE=ON
            # Misc
            TRACY_NO_CRASH_HANDLER=ON
            CMAKE_DL_LIBS=""
  )
else()
  # TODO: should TRACY_STATIC be set for ANDROID as well ?
  declare_default_native_dependency(
    tracy
    MODE git
    GIT_URL https://github.com/wolfpld/tracy.git
    GIT_TAG 05cceee0df3b8d7c6fa87e9638af311dbabc63cb # v0.13.1
    OPTIONS TRACY_ENABLE=${NSB_TRACY_ENABLE} TRACY_ON_DEMAND=ON
            TRACY_DELAYED_INIT=ON TRACY_MANUAL_LIFETIME=ON
  )
endif()
