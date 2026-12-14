#!/usr/bin/env python3
#
# Builds the SDL_shadercross tool and installs it locally.
#
# Prerequisites:
#   Python 3
#   Git
#   C++ compiler
#   CMake
#   Ninja
#
# Linux-only prerequisites:
#   patchelf
#

# todo; add downloads for pre-built binaries of all this stuff.

# you shouldn't really need to run this for a local install
# only on macos you'd need to- due to it's messed up security rules.

import os
import re
import shutil
import subprocess
import sys

SHADERCROSS_REPOSITORY = "https://github.com/libsdl-org/SDL_shadercross"
SHADERCROSS_COMMIT = "9a461644308366b50f0c364069d762be8e3b3443"

platform = sys.platform

origDir = os.path.abspath(os.path.dirname(__file__))
WORKING_DIR = os.path.join(origDir, "build_temp")
os.makedirs(WORKING_DIR, exist_ok=True)

SDL_INSTALL_DIR = os.path.join(WORKING_DIR, "SDL")
SDL_CMAKE_DIR = os.path.join(SDL_INSTALL_DIR, "lib", "cmake", "SDL3")

BIN_INSTALL_DIR = os.path.join(origDir, 'bin')

from sys import platform
if platform == "linux" or platform == "linux2":
    BIN_INSTALL_DIR = os.path.join(BIN_INSTALL_DIR, 'linux')
elif platform == "darwin":
    BIN_INSTALL_DIR = os.path.join(BIN_INSTALL_DIR, 'osx')
elif platform == "win32":
    BIN_INSTALL_DIR = os.path.join(BIN_INSTALL_DIR, 'win64')

LIB_INSTALL_DIR = BIN_INSTALL_DIR #os.path.join(origDir, 'lib')

os.makedirs(BIN_INSTALL_DIR, exist_ok=True)
os.makedirs(LIB_INSTALL_DIR, exist_ok=True)

def main():
    if platform == "win32":
        print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
        print("If you get the error:")
        print("    No CMAKE_C_COMPILER could be found.")
        print("then you need to run this script from a Developer Command Prompt for Visual Studio.")
        print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")

    os.makedirs(WORKING_DIR, exist_ok=True)

    if not os.path.exists(BIN_INSTALL_DIR):
        raise RuntimeError(f"Install directory {BIN_INSTALL_DIR} does not exist")

    if not os.path.exists(LIB_INSTALL_DIR):
        raise RuntimeError(f"Install directory {LIB_INSTALL_DIR} does not exist")

    sdl_cmake_dir = build_sdl()

    clone_and_build_shadercross(sdl_cmake_dir)

    if platform == "darwin":
        install_binaries_macos()
    elif platform == "win32":
        install_binaries_windows()
    elif platform == "linux":
        install_binaries_linux()
    else:
        raise RuntimeError("Unsupported platform")

    cleanup()


def find_sdl_source_dir():
    if "SDL_SOURCE_DIR" in os.environ:
        return os.path.abspath(os.environ["SDL_SOURCE_DIR"])

    candidates = [
        os.path.join(origDir, "..", "sdl3"),
        os.path.join(origDir, "..", "SDL"),
    ]
    for candidate in candidates:
        if os.path.exists(os.path.join(candidate, "build.zig")):
            return os.path.abspath(candidate)

    raise RuntimeError(
        "Could not find the sibling SDL Zig package. "
        "Set SDL_SOURCE_DIR to the SDL source directory."
    )


def build_sdl():
    sdl_source_dir = find_sdl_source_dir()
    if os.path.exists(SDL_INSTALL_DIR):
        shutil.rmtree(SDL_INSTALL_DIR)

    zig_cache_dir = os.path.join(WORKING_DIR, "SDL-zig-cache")
    zig_global_cache_dir = os.path.join(WORKING_DIR, "SDL-zig-global-cache")
    run(
        "Building SDL from sibling Zig package",
        [
            "zig",
            "build",
            "install_sdl",
            "-Dpreferred_linkage=dynamic",
            "-Doptimize=ReleaseFast",
            "-Dstrip=true",
            "--prefix",
            SDL_INSTALL_DIR,
            "--cache-dir",
            zig_cache_dir,
            "--global-cache-dir",
            zig_global_cache_dir,
        ],
        cwd=sdl_source_dir,
    )
    write_sdl_cmake_package(sdl_source_dir)
    return SDL_CMAKE_DIR


def sdl_version(sdl_source_dir):
    zon_path = os.path.join(sdl_source_dir, "build.zig.zon")
    with open(zon_path, "r", encoding="utf-8") as f:
        zon = f.read()

    match = re.search(r'\.version\s*=\s*"[^"+]+\+([^"]+)"', zon)
    if match:
        return match.group(1)

    return "3.1.3"


def sdl_shared_library_path():
    if platform == "linux" or platform == "linux2":
        return os.path.join(SDL_INSTALL_DIR, "lib", "libSDL3.so")
    elif platform == "darwin":
        return os.path.join(SDL_INSTALL_DIR, "lib", "libSDL3.0.dylib")
    elif platform == "win32":
        return os.path.join(SDL_INSTALL_DIR, "bin", "SDL3.dll")
    else:
        raise RuntimeError("Unsupported platform")


def write_sdl_cmake_package(sdl_source_dir):
    os.makedirs(SDL_CMAKE_DIR, exist_ok=True)
    library_path = sdl_shared_library_path()
    if not os.path.exists(library_path):
        raise RuntimeError(f"SDL build did not produce {library_path}")

    config_path = os.path.join(SDL_CMAKE_DIR, "SDL3Config.cmake")
    with open(config_path, "w", encoding="utf-8") as f:
        f.write(
            """\
get_filename_component(_sdl3_prefix "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
set(_sdl3_include_dir "${_sdl3_prefix}/include")
set(_sdl3_library "${_sdl3_prefix}/%s")

set(SDL3_FOUND TRUE)
set(SDL3_Headers_FOUND TRUE)
set(SDL3_SDL3_FOUND TRUE)
set(SDL3_SDL3-shared_FOUND TRUE)

if(NOT TARGET SDL3::Headers)
  add_library(SDL3::Headers INTERFACE IMPORTED)
  set_target_properties(SDL3::Headers PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES "${_sdl3_include_dir}"
  )
endif()

if(NOT TARGET SDL3::SDL3-shared)
  add_library(SDL3::SDL3-shared SHARED IMPORTED)
  set_target_properties(SDL3::SDL3-shared PROPERTIES
    IMPORTED_LOCATION "${_sdl3_library}"
    INTERFACE_INCLUDE_DIRECTORIES "${_sdl3_include_dir}"
  )
endif()

if(NOT TARGET SDL3::SDL3)
  add_library(SDL3::SDL3 ALIAS SDL3::SDL3-shared)
endif()

foreach(_sdl3_component IN LISTS SDL3_FIND_COMPONENTS)
  if(_sdl3_component STREQUAL "Headers")
    set(SDL3_Headers_FOUND TRUE)
  elseif(_sdl3_component STREQUAL "SDL3")
    set(SDL3_SDL3_FOUND TRUE)
  elseif(_sdl3_component STREQUAL "SDL3-shared")
    set(SDL3_SDL3-shared_FOUND TRUE)
  else()
    set(SDL3_${_sdl3_component}_FOUND FALSE)
    if(SDL3_FIND_REQUIRED_${_sdl3_component})
      set(SDL3_FOUND FALSE)
    endif()
  endif()
endforeach()

set(SDL3_LIBRARIES SDL3::SDL3)
"""
            % os.path.relpath(library_path, SDL_INSTALL_DIR).replace(os.sep, "/")
        )

    version_path = os.path.join(SDL_CMAKE_DIR, "SDL3ConfigVersion.cmake")
    with open(version_path, "w", encoding="utf-8") as f:
        f.write(
            """\
set(PACKAGE_VERSION "%s")

if(PACKAGE_FIND_VERSION VERSION_LESS_EQUAL PACKAGE_VERSION)
  set(PACKAGE_VERSION_COMPATIBLE TRUE)
  if(PACKAGE_FIND_VERSION VERSION_EQUAL PACKAGE_VERSION)
    set(PACKAGE_VERSION_EXACT TRUE)
  endif()
else()
  set(PACKAGE_VERSION_COMPATIBLE FALSE)
endif()
"""
            % sdl_version(sdl_source_dir)
        )


def clone_and_build_shadercross(sdl_cmake_dir):
    shadercross_dir = os.path.join(WORKING_DIR, "SDL_shadercross")
    if not os.path.exists(shadercross_dir):
        run(
            "Cloning shadercross",
            [
                "git",
                "clone",
                "--recursive",
                SHADERCROSS_REPOSITORY,
                shadercross_dir,
            ],
        )

    run("Fetching shadercross refs", ["git", "fetch", "--tags", "origin"], cwd=shadercross_dir)

    run(
        f"Resetting shadercross to {SHADERCROSS_COMMIT}",
        ["git", "reset", "--hard", "--recurse-submodules", SHADERCROSS_COMMIT],
        cwd=shadercross_dir,
    )
    run(
        "Updating shadercross submodules",
        ["git", "submodule", "update", "--init", "--recursive"],
        cwd=shadercross_dir,
    )
    pinned_head = output(["git", "rev-parse", "HEAD"], cwd=shadercross_dir).strip()
    if pinned_head != SHADERCROSS_COMMIT:
        raise RuntimeError(
            f"SDL_shadercross pin mismatch: expected {SHADERCROSS_COMMIT}, got {pinned_head}"
        )

    build_dir = os.path.join(shadercross_dir, "build")
    if os.path.exists(build_dir):
        shutil.rmtree(build_dir)

    run(
        "Configuring shadercross",
        [
            "cmake",
            "-Bbuild",
            "-S.",
            "-GNinja",
            "-DCMAKE_BUILD_TYPE=Release",
            "-DSDLSHADERCROSS_DXC=ON",
            "-DSDLSHADERCROSS_VENDORED=ON",
            "-DSDLSHADERCROSS_SHARED=OFF",
            "-DSDLSHADERCROSS_STATIC=ON",
            f"-DSDL3_DIR={sdl_cmake_dir}",
        ],
        cwd=shadercross_dir,
    )
    run("Building shadercross", ["cmake", "--build", "build"], cwd=shadercross_dir)


def install_binaries_macos():
    print(f"Installing binaries to {BIN_INSTALL_DIR} and libraries to {LIB_INSTALL_DIR}")

    shadercross_build_dir = os.path.join(WORKING_DIR, "SDL_shadercross", "build")

    shutil.copy(os.path.join(shadercross_build_dir, "shadercross"), BIN_INSTALL_DIR)

    spirv_cross_build_dir = os.path.join(shadercross_build_dir, "external", "SPIRV-Cross")

    shutil.copy(os.path.join(spirv_cross_build_dir, "libspirv-cross-c-shared.0.dylib"), LIB_INSTALL_DIR)

    directx_shader_compiler_build_dir = os.path.join(
        shadercross_build_dir, "external", "DirectXShaderCompiler", "lib"
    )

    shutil.copy(os.path.join(directx_shader_compiler_build_dir, "libdxcompiler.dylib"), LIB_INSTALL_DIR)

    sdl_build_dir = os.path.join(SDL_INSTALL_DIR, "lib")

    shutil.copy(os.path.join(sdl_build_dir, "libSDL3.0.dylib"), LIB_INSTALL_DIR)

    shadercross_bin = os.path.join(BIN_INSTALL_DIR, "shadercross")

    run(
        "Fixing shadercross rpath #1",
        ["install_name_tool", "-delete_rpath", sdl_build_dir, shadercross_bin],
    )

    run(
        "Fixing shadercross rpath #2",
        ["install_name_tool", "-delete_rpath", spirv_cross_build_dir, shadercross_bin],
    )

    run(
        "Fixing shadercross rpath #3",
        [
            "install_name_tool",
            "-rpath",
            directx_shader_compiler_build_dir,
            LIB_INSTALL_DIR,
            shadercross_bin,
        ],
    )


def install_binaries_windows():
    print(f"Installing binaries to {BIN_INSTALL_DIR} and libraries to {LIB_INSTALL_DIR}")

    shadercross_build_dir = os.path.join(WORKING_DIR, "SDL_shadercross", "build")

    shutil.copy(os.path.join(shadercross_build_dir, "shadercross.exe"), BIN_INSTALL_DIR)

    spirv_cross_build_dir = os.path.join(shadercross_build_dir, "external", "SPIRV-Cross")

    shutil.copy(os.path.join(spirv_cross_build_dir, "spirv-cross-c-shared.dll"), LIB_INSTALL_DIR)

    directx_shader_compiler_build_dir = os.path.join(
        shadercross_build_dir, "external", "DirectXShaderCompiler", "bin"
    )

    shutil.copy(os.path.join(directx_shader_compiler_build_dir, "dxcompiler.dll"), LIB_INSTALL_DIR)

    sdl_build_dir = os.path.join(SDL_INSTALL_DIR, "bin")

    shutil.copy(os.path.join(sdl_build_dir, "SDL3.dll"), LIB_INSTALL_DIR)


def install_binaries_linux():
    print(f"Installing binaries to {BIN_INSTALL_DIR} and libraries to {LIB_INSTALL_DIR}")

    shadercross_build_dir = os.path.join(WORKING_DIR, "SDL_shadercross", "build")

    shutil.copy(os.path.join(shadercross_build_dir, "shadercross"), BIN_INSTALL_DIR)

    spirv_cross_build_dir = os.path.join(shadercross_build_dir, "external", "SPIRV-Cross")

    shutil.copy(os.path.join(spirv_cross_build_dir, "libspirv-cross-c-shared.so.0"), LIB_INSTALL_DIR)

    directx_shader_compiler_build_dir = os.path.join(
        shadercross_build_dir, "external", "DirectXShaderCompiler", "lib"
    )

    shutil.copy(os.path.join(directx_shader_compiler_build_dir, "libdxcompiler.so"), LIB_INSTALL_DIR)

    sdl_build_dir = os.path.join(SDL_INSTALL_DIR, "lib")

    shutil.copy(os.path.join(sdl_build_dir, "libSDL3.so.0"), LIB_INSTALL_DIR)

    shadercross_bin = os.path.join(BIN_INSTALL_DIR, "shadercross")

    run("Fixing shadercross rpath", ["patchelf", "--set-rpath", LIB_INSTALL_DIR, shadercross_bin])


def cleanup():
    print("Cleaning-up")
    shutil.rmtree(SDL_INSTALL_DIR, ignore_errors=True)
    shutil.rmtree(os.path.join(WORKING_DIR, "SDL-zig-cache"), ignore_errors=True)
    shutil.rmtree(os.path.join(WORKING_DIR, "SDL-zig-global-cache"), ignore_errors=True)
    shutil.rmtree(os.path.join(WORKING_DIR, "SDL_shadercross", "build"), ignore_errors=True)


def run(purpose, cmd_line, cwd=None):
    print("{}: {}".format(purpose, " ".join(cmd_line)))
    subprocess.run(cmd_line, check=True, encoding="utf-8", cwd=cwd)


def output(cmd_line, cwd=None):
    return subprocess.check_output(cmd_line, encoding="utf-8", cwd=cwd)


if __name__ == "__main__":
    main()
