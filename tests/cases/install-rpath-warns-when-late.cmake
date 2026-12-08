# The variables only reach targets created after the call, so a repo that creates a target
# first gets a target with no relocatable run-time search path and no complaint. That is the
# one real way to misuse this macro, so it is reported instead.
add_custom_target(nd_rpath_too_late COMMAND "${CMAKE_COMMAND}" -E true)

nd_make_install_rpath_relocatable()
