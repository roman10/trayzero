#include "windows_paths.h"

#include <windows.h>

#include <sddl.h>
#include <shlobj.h>

#include <vector>

#include "app_identity.h"

namespace {

// This user's security identifier as text, or "".
std::wstring CurrentUserSid() {
  HANDLE token = nullptr;
  if (!OpenProcessToken(GetCurrentProcess(), TOKEN_QUERY, &token)) return L"";
  DWORD size = 0;
  GetTokenInformation(token, TokenUser, nullptr, 0, &size);
  std::vector<BYTE> buffer(size);
  wchar_t* text = nullptr;
  std::wstring sid;
  if (size > 0 &&
      GetTokenInformation(token, TokenUser, buffer.data(), size, &size) &&
      ConvertSidToStringSidW(
          reinterpret_cast<TOKEN_USER*>(buffer.data())->User.Sid, &text)) {
    sid = text;
    LocalFree(text);
  }
  CloseHandle(token);
  return sid;
}

}  // namespace

std::wstring TrayzeroSocketDir() {
  const std::wstring sid = CurrentUserSid();
  if (sid.empty()) return L"";
  wchar_t* local = nullptr;
  std::wstring folder;
  if (SUCCEEDED(
          SHGetKnownFolderPath(FOLDERID_LocalAppData, 0, nullptr, &local))) {
    folder = local;
  }
  CoTaskMemFree(local);
  if (folder.empty()) return L"";
  folder += L"\\" TRAYZERO_WIDEN(TRAYZERO_APP_NAME);
  if (!CreateDirectoryW(folder.c_str(), nullptr) &&
      GetLastError() != ERROR_ALREADY_EXISTS) {
    return L"";
  }
  folder += L"\\mcp";

  // Protected (P): nothing inherited. Full access (FA) for this user, also to
  // files made here (OICI), and no entry for anyone else.
  const std::wstring access = L"D:P(A;OICI;FA;;;" + sid + L")";
  SECURITY_ATTRIBUTES attributes = {};
  attributes.nLength = sizeof(attributes);
  if (!ConvertStringSecurityDescriptorToSecurityDescriptorW(
          access.c_str(), SDDL_REVISION_1, &attributes.lpSecurityDescriptor,
          nullptr)) {
    return L"";
  }
  bool made = CreateDirectoryW(folder.c_str(), &attributes) != 0;
  if (!made && GetLastError() == ERROR_ALREADY_EXISTS) {
    made = SetFileSecurityW(
               folder.c_str(),
               DACL_SECURITY_INFORMATION | PROTECTED_DACL_SECURITY_INFORMATION,
               attributes.lpSecurityDescriptor) != 0;
  }
  LocalFree(attributes.lpSecurityDescriptor);
  return made ? folder : L"";
}

std::string ToUtf8(const std::wstring& text) {
  const int length = static_cast<int>(text.size());
  const int size = WideCharToMultiByte(CP_UTF8, 0, text.c_str(), length,
                                       nullptr, 0, nullptr, nullptr);
  if (size <= 0) return "";
  std::string utf8(static_cast<size_t>(size), '\0');
  WideCharToMultiByte(CP_UTF8, 0, text.c_str(), length, &utf8[0], size, nullptr,
                      nullptr);
  return utf8;
}

std::wstring OwnFolder() {
  std::vector<wchar_t> buffer(32768);
  const DWORD length = GetModuleFileNameW(nullptr, buffer.data(),
                                          static_cast<DWORD>(buffer.size()));
  if (length == 0 || length >= buffer.size()) return L"";
  const std::wstring path(buffer.data(), length);
  return path.substr(0, path.rfind(L'\\') + 1);
}
