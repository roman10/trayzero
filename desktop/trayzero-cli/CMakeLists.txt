# The `trayzero` command (ADR 0028), which the app runs when given arguments.
# Included by linux/CMakeLists.txt, which installs it next to the app. Plain
# Dart (bin/trayzero_cli.dart), compiled with Flutter's own SDK.
include("${CMAKE_SOURCE_DIR}/flutter/ephemeral/generated_config.cmake")

# One self-contained file, so that it keeps its path beside the app: assistant
# approvals are stored by path. `dart build cli` splits the program from its
# starter since Dart 3.14, and `dart compile exe` refuses a package that has
# build hooks among its dependencies, though the command uses none of them.
# Compiling through a kernel file avoids both.
set(CLI_OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/cli")
set(CLI_KERNEL "${CLI_OUTPUT}/trayzero_cli.dill")
set(TRAYZERO_CLI "${CLI_OUTPUT}/trayzero_cli")
set(TRAYZERO_CLI "${TRAYZERO_CLI}" PARENT_SCOPE)
set(CLI_DART "${FLUTTER_ROOT}/bin/cache/dart-sdk/bin/dart")

# Always run: it takes seconds, and its sources are more than lib/cli.
add_custom_target(trayzero_cli ALL
  COMMAND "${CMAKE_COMMAND}" -E make_directory "${CLI_OUTPUT}"
  COMMAND "${CLI_DART}" compile kernel bin/trayzero_cli.dart -o "${CLI_KERNEL}"
  COMMAND "${CLI_DART}" compile exe "${CLI_KERNEL}" -o "${TRAYZERO_CLI}"
  BYPRODUCTS "${CLI_KERNEL}" "${TRAYZERO_CLI}"
  WORKING_DIRECTORY "${PROJECT_DIR}"
  VERBATIM
)
