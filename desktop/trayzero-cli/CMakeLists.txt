# The `trayzero` command (ADR 0028), which the app runs when given arguments.
# Included by linux/CMakeLists.txt, which installs it next to the app. Plain
# Dart (bin/trayzero_cli.dart), compiled with Flutter's own SDK.
include("${CMAKE_SOURCE_DIR}/flutter/ephemeral/generated_config.cmake")

# `dart build`, because `dart compile` refuses a package that has build hooks
# among its dependencies, though the command uses none of them.
set(CLI_OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/cli")
set(TRAYZERO_CLI "${CLI_OUTPUT}/bundle/bin/trayzero_cli")
set(TRAYZERO_CLI "${TRAYZERO_CLI}" PARENT_SCOPE)

# Always run: it takes seconds, and its sources are more than lib/cli.
add_custom_target(trayzero_cli ALL
  COMMAND "${FLUTTER_ROOT}/bin/cache/dart-sdk/bin/dart" build cli
    --target=bin/trayzero_cli.dart "--output=${CLI_OUTPUT}"
  BYPRODUCTS "${TRAYZERO_CLI}"
  WORKING_DIRECTORY "${PROJECT_DIR}"
  VERBATIM
)
