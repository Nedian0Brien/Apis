#!/usr/bin/env python3
"""JSON Schema(export.mjs의 출력)를 Swift Codable 타입으로 바꾼다.

- 속성이 있는 객체는 struct가 된다. 같은 모양의 객체는 처음 붙은 이름을 다시 쓴다.
- 모든 갈래가 같은 키(type, kind, status, behavior, mode)의 상수 값을 가진 합집합은
  enum이 되고, 모르는 값은 `.unrecognized(JSONValue)`로 받는다.
- 그 밖의 합집합, 값이 정해지지 않은 자리, 재귀 참조는 JSONValue로 둔다.
- 문자열 enum은 String으로 둔다. 데몬이 새 값을 보내도 디코드가 깨지지 않는다.

실행: python3 gen.py schema.json > ../../Packages/ApisKit/Sources/ApisProtocol/Generated.swift
"""
import json
import re
import sys

DISCRIMINATORS = ["type", "kind", "status", "behavior", "mode"]
KEYWORDS = {
    "default", "protocol", "extension", "internal", "public", "private", "class", "struct",
    "enum", "case", "func", "var", "let", "in", "is", "as", "return", "self", "Self", "init",
    "operator", "import", "repeat", "while", "for", "if", "else", "switch", "where", "throw",
    "throws", "try", "catch", "do", "true", "false", "nil", "subscript", "static", "Type",
    "continue", "break", "fallthrough", "guard", "defer", "inout", "associatedtype", "typealias",
}

structs = {}      # name -> list of (prop, swiftType, optional, constValue)
enums = {}        # name -> (discriminatorKey, list of (caseName, constValue, payloadType))
order = []        # emit order
shape_names = {}  # canonical json -> name
used_names = set()


def upper_first(s):
    return s[:1].upper() + s[1:]


def camel(s):
    parts = re.split(r"[^A-Za-z0-9]+", s)
    parts = [p for p in parts if p]
    if not parts:
        return "value"
    out = parts[0][:1].lower() + parts[0][1:]
    for p in parts[1:]:
        out += upper_first(p)
    if out[0].isdigit():
        out = "v" + out
    return out


def pascal(s):
    return upper_first(camel(s))


def ident(name):
    return f"`{name}`" if name in KEYWORDS else name


def unique(name):
    base = name
    i = 2
    while name in used_names:
        name = f"{base}{i}"
        i += 1
    used_names.add(name)
    return name


def strip_nullable(schema):
    """anyOf [X, null] -> (X, True)."""
    for key in ("anyOf", "oneOf"):
        if key in schema:
            members = schema[key]
            non_null = [m for m in members if m.get("type") != "null"]
            if len(non_null) < len(members):
                if len(non_null) == 1:
                    return non_null[0], True
                return {key: non_null}, True
    t = schema.get("type")
    if isinstance(t, list) and "null" in t:
        rest = [x for x in t if x != "null"]
        s = dict(schema)
        s["type"] = rest[0] if len(rest) == 1 else rest
        return s, True
    return schema, False


def const_of(schema, key):
    props = schema.get("properties") or {}
    p = props.get(key)
    if p and "const" in p:
        return p["const"]
    return None


def union_members(schema):
    for key in ("oneOf", "anyOf"):
        if key in schema:
            return schema[key]
    return None


def member_const(member, key):
    """A member's discriminator value; a nested union counts when all its members agree."""
    c = const_of(member, key)
    if c is not None:
        return c
    inner = union_members(member)
    if inner:
        values = {member_const(m, key) for m in inner}
        if len(values) == 1:
            return values.pop()
    return None


def find_discriminator(members):
    for key in DISCRIMINATORS:
        values = [member_const(m, key) for m in members]
        if all(isinstance(v, str) for v in values) and len(set(values)) == len(values):
            return key
    return None


def swift_type(schema, name_hint):
    """Return (swiftType, isOptionalBecauseNullable)."""
    schema, nullable = strip_nullable(schema)
    return type_of(schema, name_hint), nullable


def type_of(schema, name_hint):
    if not schema or "$ref" in schema:
        return "JSONValue"
    if "const" in schema:
        c = schema["const"]
        return {str: "String", bool: "Bool", int: "Int", float: "Double"}.get(type(c), "JSONValue")
    members = union_members(schema)
    if members is not None:
        members = [m for m in members if m.get("type") != "null"]
        if len(members) == 1:
            return type_of(members[0], name_hint)
        if all(m.get("type") == "string" for m in members):
            return "String"
        key = find_discriminator(members)
        if key:
            return make_enum(members, key, name_hint)
        return "JSONValue"
    t = schema.get("type")
    if t == "string":
        return "String"
    if t == "integer":
        return "Int"
    if t == "number":
        return "Double"
    if t == "boolean":
        return "Bool"
    if t == "array":
        items = schema.get("items")
        if not items:
            return "[JSONValue]"
        inner, nullable = swift_type(items, singular(name_hint))
        return f"[{inner}]" if not nullable else f"[{inner}?]"
    if t == "object":
        props = schema.get("properties")
        if props:
            return make_struct(schema, name_hint)
        add = schema.get("additionalProperties")
        if isinstance(add, dict) and add:
            inner, nullable = swift_type(add, name_hint + "Value")
            return f"[String: {inner}]" if not nullable else "[String: JSONValue]"
        return "[String: JSONValue]"
    return "JSONValue"


def singular(name):
    if name.endswith("ies"):
        return name[:-3] + "y"
    if name.endswith("s") and not name.endswith("ss"):
        return name[:-1]
    return name + "Item"


def canonical(schema):
    return json.dumps(schema, sort_keys=True)


def make_struct(schema, name_hint):
    key = canonical(schema)
    if key in shape_names:
        return shape_names[key]
    name = unique(name_hint)
    shape_names[key] = name
    fields = []
    required = set(schema.get("required") or [])
    for prop, sub in (schema.get("properties") or {}).items():
        c = sub.get("const") if isinstance(sub, dict) else None
        if isinstance(c, str):
            fields.append((prop, "String", False, c))
            continue
        t, nullable = swift_type(sub, name + pascal(prop))
        optional = nullable or prop not in required or "default" in sub
        fields.append((prop, t, optional, None))
    structs[name] = fields
    order.append(("struct", name))
    return name


def make_enum(members, key, name_hint):
    canon = canonical({"enum_of": members, "key": key})
    if canon in shape_names:
        return shape_names[canon]
    name = unique(name_hint)
    shape_names[canon] = name
    cases = []
    for m in members:
        value = member_const(m, key)
        payload = type_of(m, name + pascal(value))
        cases.append((camel(value), value, payload))
    enums[name] = (key, cases)
    order.append(("enum", name))
    return name


def swift_name(prop):
    return prop if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", prop) else camel(prop)


def emit_struct(name):
    fields = structs[name]
    lines = [f"public struct {name}: Codable, Sendable, Equatable {{"]
    for prop, t, optional, const in fields:
        n = ident(swift_name(prop))
        if const is not None:
            lines.append(f'    public var {n}: String = "{const}"')
        else:
            lines.append(f"    public var {n}: {t}{'?' if optional else ''}")
    if any(swift_name(p) != p for p, *_ in fields):
        lines.append("")
        lines.append("    enum CodingKeys: String, CodingKey {")
        for prop, *_ in fields:
            n = swift_name(prop)
            lines.append(f'        case {ident(n)}' + (f' = "{prop}"' if n != prop else ""))
        lines.append("    }")
    params = []
    for prop, t, optional, const in fields:
        if const is not None:
            continue
        default = " = nil" if optional else ""
        params.append(f"{ident(swift_name(prop))}: {t}{'?' if optional else ''}{default}")
    lines.append("")
    lines.append(f"    public init({', '.join(params)}) {{")
    for prop, t, optional, const in fields:
        if const is not None:
            continue
        n = ident(swift_name(prop))
        lines.append(f"        self.{n} = {n}")
    lines.append("    }")
    lines.append("}")
    return "\n".join(lines)


def emit_enum(name):
    key, cases = enums[name]
    lines = [f"public enum {name}: Codable, Sendable, Equatable {{"]
    for case, value, payload in cases:
        lines.append(f"    case {ident(case)}({payload})")
    lines.append("    case unrecognized(JSONValue)")
    lines.append("")
    lines.append(f'    public static let discriminator = "{key}"')
    lines.append("")
    lines.append("    public init(from decoder: Decoder) throws {")
    lines.append("        let raw = try JSONValue(from: decoder)")
    lines.append(f'        switch raw["{key}"]?.stringValue {{')
    for case, value, payload in cases:
        lines.append(f'        case "{value}":')
        lines.append(f"            if let v = try? {payload}(from: decoder) {{ self = .{ident(case)}(v) }} else {{ self = .unrecognized(raw) }}")
    lines.append("        default:")
    lines.append("            self = .unrecognized(raw)")
    lines.append("        }")
    lines.append("    }")
    lines.append("")
    lines.append("    public func encode(to encoder: Encoder) throws {")
    lines.append("        switch self {")
    for case, value, payload in cases:
        lines.append(f"        case .{ident(case)}(let v): try v.encode(to: encoder)")
    lines.append("        case .unrecognized(let v): try v.encode(to: encoder)")
    lines.append("        }")
    lines.append("    }")
    lines.append("}")
    return "\n".join(lines)


def type_name(export_name):
    n = export_name
    for suffix in ("MessageSchema", "Schema"):
        if n.endswith(suffix):
            n = n[: -len(suffix)]
            break
    if not n.endswith("Message") and export_name.endswith("MessageSchema"):
        n += "Message"
    return n


# 긴 경로 이름을 화면 쪽에서 부르는 이름으로 줄인다. 앞에 있는 것부터 바꾼다.
RENAMES = [
    ("AgentSnapshotPayloadPendingPermissionDetail", "ToolDetail"),
    ("AgentSnapshotPayloadPendingPermission", "PermissionRequest"),
    ("AgentStreamMessagePayloadEventTimelineItemToolCall", "ToolCall"),
    ("AgentStreamMessagePayloadEventTimelineItem", "TimelineItem"),
    ("AgentStreamMessagePayloadEventPermissionResolvedResolution", "PermissionResolution"),
    ("AgentStreamMessagePayloadEvent", "StreamEvent"),
    ("AgentSnapshotPayload", "AgentSnapshot"),
    ("FetchAgentTimelineResponseMessagePayloadEntry", "TimelineEntry"),
    ("FetchAgentsResponseMessagePayloadEntry", "AgentEntry"),
]


def rename(text):
    for old, new in RENAMES:
        text = re.sub(r"\b" + old + r"([A-Za-z0-9]*)\b", new + r"\1", text)
    return text


def main():
    data = json.load(open(sys.argv[1]))
    roots = []
    for export_name, schema in data.items():
        schema = {k: v for k, v in schema.items() if k != "$schema"}
        name = type_name(export_name)
        t = type_of(schema, name)
        if t != name:
            roots.append(f"public typealias {name} = {t}")
    out = [
        "// 생성된 파일이다. 손으로 고치지 않는다.",
        "// 원본: packages/protocol/src/messages.ts",
        "// 다시 만들기: apple/Tools/protocol-gen/generate.sh",
        "",
        "import Foundation",
        "",
    ]
    for kind, name in order:
        out.append(emit_struct(name) if kind == "struct" else emit_enum(name))
        out.append("")
    out.extend(roots)
    out.append("")
    sys.stdout.write(rename("\n".join(out)))


if __name__ == "__main__":
    main()
