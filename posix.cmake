option(UNAC_USE_SYSTEM "Prefer an installed unac development package" ON)
if(UNAC_USE_SYSTEM AND NOT UNAC_SOURCE_DIR AND NOT UNAC_URL AND NOT UNAC_SHA256
        AND UNAC_VERSION STREQUAL "1.8.0")
    find_path(UNAC_INCLUDE_DIR unac.h HINTS /usr/pkg/include /usr/local/include)
    find_library(UNAC_LIBRARY unac HINTS /usr/pkg/lib /usr/local/lib)
    if(UNAC_INCLUDE_DIR AND UNAC_LIBRARY)
        message(STATUS "Using system unac: ${UNAC_LIBRARY}")
        add_library(unac INTERFACE)
        target_include_directories(unac INTERFACE "${UNAC_INCLUDE_DIR}")
        target_link_libraries(unac INTERFACE "${UNAC_LIBRARY}")
        return()
    endif()
endif()

message(STATUS "Building unac ${UNAC_VERSION} from source")
find_package(Iconv REQUIRED)
if(UNAC_SOURCE_DIR)
    set(upstream_source "${UNAC_SOURCE_DIR}")
else()
    if(NOT UNAC_URL)
        set(UNAC_URL "${unac_default_url}")
    endif()
    include(FetchContent)
    FetchContent_Declare(unac_upstream
        URL "${UNAC_URL}"
        URL_HASH "SHA256=${archive_hash}"
        DOWNLOAD_EXTRACT_TIMESTAMP TRUE)
    FetchContent_MakeAvailable(unac_upstream)
    set(upstream_source "${unac_upstream_SOURCE_DIR}")
endif()

# Some BSD iconv implementations take const char ** for the input buffer.
include(CheckCSourceCompiles)
include(CMakePushCheckState)
cmake_push_check_state(RESET)
set(CMAKE_REQUIRED_LIBRARIES Iconv::Iconv)
check_c_source_compiles([=[
    #include <stddef.h>
    #include <iconv.h>
    extern size_t iconv(iconv_t, const char **, size_t *, char **, size_t *);
    int main(void) { return 0; }
]=] UNAC_ICONV_CONST)
cmake_pop_check_state()

set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${upstream_source}/unac.c")
include(unac-source.cmake)
if(UNAC_ICONV_CONST)
    target_compile_definitions(unac PRIVATE ICONV_CONST=const)
endif()
include(GNUInstallDirs)
install(TARGETS unac LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}")
install(FILES "${upstream_source}/unac.h" DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}")
