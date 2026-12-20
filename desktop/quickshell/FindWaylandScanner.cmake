find_package(PkgConfig REQUIRED)
pkg_check_modules(PKG_WAYLAND_SCANNER REQUIRED wayland-scanner)
pkg_get_variable(WAYLAND_SCANNER_EXECUTABLE wayland-scanner wayland_scanner)

if(NOT WAYLAND_SCANNER_EXECUTABLE)
    message(FATAL_ERROR "wayland-scanner executable not found")
endif()

if(CMAKE_SYSROOT AND NOT EXISTS "${WAYLAND_SCANNER_EXECUTABLE}")
    set(WAYLAND_SCANNER_EXECUTABLE "${CMAKE_SYSROOT}${WAYLAND_SCANNER_EXECUTABLE}")
endif()

if(NOT EXISTS "${WAYLAND_SCANNER_EXECUTABLE}")
    message(FATAL_ERROR "wayland-scanner executable not found at ${WAYLAND_SCANNER_EXECUTABLE}")
endif()

if(NOT TARGET Wayland::Scanner)
    add_executable(Wayland::Scanner IMPORTED)
    set_target_properties(Wayland::Scanner PROPERTIES
        IMPORTED_LOCATION "${WAYLAND_SCANNER_EXECUTABLE}")
endif()

set(WaylandScanner_FOUND TRUE)
