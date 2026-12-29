# Which app a Linux or Windows build is, so test builds never share the everyday
# app's data, lock, windows or AI assistant connection: Debug is Dev, Profile is
# QA and Release is production. To choose another for every configuration:
#   TRAYZERO_BUILD_IDENTITY=qa flutter build linux --release
# trayzero-mcp/app_identity.h holds the names each one uses.
set(TRAYZERO_IDENTITY_Debug dev)
set(TRAYZERO_IDENTITY_Profile qa)
set(TRAYZERO_IDENTITY_Release production)
if(NOT "$ENV{TRAYZERO_BUILD_IDENTITY}" STREQUAL "")
  if(NOT "$ENV{TRAYZERO_BUILD_IDENTITY}" MATCHES "^(dev|qa|production)$")
    message(FATAL_ERROR "Unknown TRAYZERO_BUILD_IDENTITY: $ENV{TRAYZERO_BUILD_IDENTITY}")
  endif()
  foreach(config Debug Profile Release)
    set(TRAYZERO_IDENTITY_${config} "$ENV{TRAYZERO_BUILD_IDENTITY}")
  endforeach()
endif()

function(trayzero_use_identity TARGET)
  foreach(config Debug Profile Release)
    string(TOUPPER "${TRAYZERO_IDENTITY_${config}}" identity)
    target_compile_definitions(${TARGET} PRIVATE
      "$<$<CONFIG:${config}>:TRAYZERO_IDENTITY_${identity}>")
  endforeach()
endfunction()
