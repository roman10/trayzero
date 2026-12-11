#include "json_rpc.h"

#include <cstddef>
#include <cstdio>

namespace {

// The length of the valid UTF-8 sequence at [i], or 0.
size_t SequenceLength(const std::string& s, size_t i) {
  const auto byte = [&](size_t k) -> unsigned {
    return k < s.size() ? static_cast<unsigned char>(s[k]) : 0u;
  };
  const unsigned lead = byte(i);
  if (lead < 0x80) return 1;
  const size_t length = lead >= 0xC2 && lead <= 0xDF   ? 2
                        : lead >= 0xE0 && lead <= 0xEF ? 3
                        : lead >= 0xF0 && lead <= 0xF4 ? 4
                                                       : 0;
  for (size_t k = 1; k < length; k++) {
    if ((byte(i + k) & 0xC0) != 0x80) return 0;
  }
  // Overlong forms, surrogates and code points past U+10FFFF.
  const unsigned second = byte(i + 1);
  if ((lead == 0xE0 && second < 0xA0) || (lead == 0xED && second > 0x9F) ||
      (lead == 0xF0 && second < 0x90) || (lead == 0xF4 && second > 0x8F)) {
    return 0;
  }
  return length;
}

// Walks JSON one value at a time, without building it.
class Scanner {
 public:
  explicit Scanner(const std::string& text) : text_(text) {}

  bool Take(char c) {
    SkipSpace();
    if (at_ >= text_.size() || text_[at_] != c) return false;
    at_++;
    return true;
  }

  bool AtEnd() {
    SkipSpace();
    return at_ == text_.size();
  }

  // Reads a value and returns its text, or "" if there is none.
  std::string Value() {
    SkipSpace();
    const size_t start = at_;
    if (at_ < text_.size() && text_[at_] == '"') {
      if (!SkipString()) return "";
    } else if (at_ < text_.size() && (text_[at_] == '{' || text_[at_] == '[')) {
      // Brackets only have to balance: the app parses messages, not this.
      size_t depth = 0;
      do {
        if (at_ >= text_.size()) return "";
        const char c = text_[at_];
        if (c == '"') {
          if (!SkipString()) return "";
          continue;
        }
        if (c == '{' || c == '[') depth++;
        if (c == '}' || c == ']') depth--;
        at_++;
      } while (depth > 0);
    } else {
      while (at_ < text_.size() && !IsSpace(text_[at_]) && text_[at_] != ',' &&
             text_[at_] != '}' && text_[at_] != ']') {
        at_++;
      }
    }
    return text_.substr(start, at_ - start);
  }

 private:
  static bool IsSpace(char c) {
    return c == ' ' || c == '\t' || c == '\r' || c == '\n';
  }

  void SkipSpace() {
    while (at_ < text_.size() && IsSpace(text_[at_])) at_++;
  }

  bool SkipString() {
    for (at_++; at_ < text_.size(); at_++) {
      if (text_[at_] == '\\') {
        at_++;
      } else if (text_[at_] == '"') {
        at_++;
        return true;
      }
    }
    at_ = text_.size();
    return false;
  }

  const std::string& text_;
  size_t at_ = 0;
};

}  // namespace

std::string JsonString(const std::string& utf8) {
  std::string out = "\"";
  for (size_t i = 0; i < utf8.size();) {
    const size_t length = SequenceLength(utf8, i);
    if (length == 0) {
      out += "\xEF\xBF\xBD";
      i++;
      continue;
    }
    const char c = utf8[i];
    if (c == '"' || c == '\\') {
      out += '\\';
      out += c;
    } else if (static_cast<unsigned char>(c) < 0x20) {
      char escaped[8];
      snprintf(escaped, sizeof(escaped), "\\u%04x", static_cast<unsigned>(c));
      out += escaped;
    } else {
      out.append(utf8, i, length);
    }
    i += length;
  }
  return out + "\"";
}

std::string RequestId(const std::string& line) {
  Scanner scan(line);
  if (!scan.Take('{')) return "";
  std::string id;
  bool has_method = false;
  do {
    const std::string key = scan.Value();
    if (key.empty() || key[0] != '"' || !scan.Take(':')) return "";
    const std::string value = scan.Value();
    if (value.empty()) return "";
    if (key == "\"id\"") id = value;
    if (key == "\"method\"") has_method = true;
  } while (scan.Take(','));
  if (!scan.Take('}') || !scan.AtEnd()) return "";
  if (!has_method || id.empty()) return "";
  const char first = id[0];
  const bool usable =
      first == '"' || first == '-' || (first >= '0' && first <= '9');
  return usable ? id : "";
}

std::string ErrorReply(const std::string& id, const std::string& message) {
  return "{\"jsonrpc\":\"2.0\",\"id\":" + id +
         ",\"error\":{\"code\":-32000,\"message\":" + JsonString(message) +
         "}}\n";
}
