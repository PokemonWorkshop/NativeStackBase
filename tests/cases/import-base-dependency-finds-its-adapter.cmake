# A base declaration names its adapter relative to itself. Pinned because it is
# what keeps the adapter path out of the importing project: the declaration is
# included, so CMAKE_CURRENT_LIST_DIR inside it is external/base, whoever imports it.
set(_NATIVE_STACK_BASE_DIR ${CMAKE_CURRENT_SOURCE_DIR})
set(ND_IMPORT_DEMO_WITH_ADAPTER ON)

nd_import_base_dependency(demobase)
