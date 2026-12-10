"""Gera plugins/larp-mod/src/i18n_ptbr.hpp a partir de tools/i18n/*.json."""
import json, pathlib

root = pathlib.Path(__file__).resolve().parent.parent
table = {}
for name in ("ptbr_labels.json", "ptbr_descs.json", "ptbr_extra.json"):
    p = root / "tools" / "i18n" / name
    if p.exists():
        table.update(json.loads(p.read_text(encoding="utf-8")))

def lit(s: str) -> str:
    out = []
    for ch in s:
        if ch in '\\"':
            out.append('\\' + ch)
        elif ch == '\n':
            out.append('\\n')
        else:
            out.append(ch)
    # The project compiles with /utf-8, so plain literals keep accents as UTF-8.
    return '"' + ''.join(out) + '"'

lines = [
    "#pragma once",
    "// Gerado por tools/gen_i18n.py. Nao edite a mao.",
    "#include <string>",
    "#include <string_view>",
    "#include <unordered_map>",
    "",
    "namespace vise_menu {",
    "",
    "inline const std::unordered_map<std::string_view, std::string_view>& ptbr_table() {",
    "    static const std::unordered_map<std::string_view, std::string_view> t = {",
]
for k, v in sorted(table.items()):
    if k == v:
        continue
    lines.append(f"        {{{lit(k)}, {lit(v)}}},")
lines += [
    "    };",
    "    return t;",
    "}",
    "",
    "inline void ptbr_translate(std::string& s) {",
    "    if (s.empty()) return;",
    "    const auto& t = ptbr_table();",
    "    const auto it = t.find(s);",
    "    if (it != t.end()) s.assign(it->second);",
    "}",
    "",
    "} // namespace vise_menu",
    "",
]
(root / "plugins" / "larp-mod" / "src" / "i18n_ptbr.hpp").write_text("\n".join(lines), encoding="utf-8")
print(f"{len(table)} entradas")
