# trayzero-mcp, the helper AI assistants start (ADR 0023, section 2). Included
# by linux/CMakeLists.txt and windows/CMakeLists.txt, which install it next to
# the app. C++ because both platforms already build their runner with it, and
# it needs no runtime of its own. macOS has a Swift one.
add_executable(trayzero-mcp main.cc json_rpc.cc)
target_compile_features(trayzero-mcp PRIVATE cxx_std_17)
find_package(Threads REQUIRED)
target_link_libraries(trayzero-mcp PRIVATE Threads::Threads)
trayzero_use_identity(trayzero-mcp)
# Test builds name it as macOS does, so that AI apps list it separately and
# packaging, which looks for trayzero-mcp, refuses them.
foreach(config Debug Profile Release)
  if(NOT TRAYZERO_IDENTITY_${config} STREQUAL production)
    string(TOUPPER ${config} suffix)
    set_target_properties(trayzero-mcp PROPERTIES
      OUTPUT_NAME_${suffix} trayzero-mcp-qa)
  endif()
endforeach()

if(WIN32)
  target_sources(trayzero-mcp PRIVATE platform_windows.cc windows_paths.cc)
  # A Windows program, not a console one: started by a client without a
  # console, that would flash one. The client's pipes work the same.
  set_target_properties(trayzero-mcp PROPERTIES WIN32_EXECUTABLE ON)
  target_link_libraries(trayzero-mcp PRIVATE ws2_32 advapi32 shell32 ole32)
  if(MSVC)
    # 4702: unreachable code, after the functions that end the process.
    target_compile_options(trayzero-mcp PRIVATE /W4 /WX /wd4702 /EHsc)
  endif()
else()
  target_sources(trayzero-mcp PRIVATE platform_linux.cc linux_paths.cc)
  target_compile_options(trayzero-mcp PRIVATE -Wall -Wextra -Werror -O2)
endif()
