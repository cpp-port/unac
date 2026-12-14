include("${CMAKE_CURRENT_LIST_DIR}/../cmake/ExternalPort.cmake")
external_port_source(unac "${UNAC_SOURCE_DIR}" "${UNAC_URL}" "${archive_hash}" upstream_source)

find_package(Iconv REQUIRED)
include(unac-source.cmake)
external_port_install_macos_library(unac unac)
install(FILES "${upstream_source}/unac.h" DESTINATION include)
