///|
fn unwrap_version(r : Result[@analyze.Version, String]) -> @analyze.Version {
  match r {
    Ok(v) => v
    Err(_) => panic()
  }
}

///|
test "parse simple version" {
  let v = unwrap_version(@analyze.parse_version("1.2.3"))
  inspect(v.major, content="1")
  inspect(v.minor, content="2")
  inspect(v.patch, content="3")
  assert_true(v.prerelease == None)
}

///|
test "parse version with prerelease" {
  let v = unwrap_version(@analyze.parse_version("2.0.0-alpha"))
  inspect(v.major, content="2")
  inspect(v.minor, content="0")
  inspect(v.patch, content="0")
  assert_true(v.prerelease == Some("alpha"))
}

///|
test "parse invalid version" {
  let r = @analyze.parse_version("not.a.version")
  assert_true(r is Err(_))
}

///|
test "parse empty version" {
  let r = @analyze.parse_version("")
  assert_true(r is Err(_))
}

///|
test "compare equal versions" {
  let v1 = unwrap_version(@analyze.parse_version("1.2.3"))
  let v2 = unwrap_version(@analyze.parse_version("1.2.3"))
  inspect(@analyze.compare(v1, v2), content="0")
}

///|
test "compare different major" {
  let v1 = unwrap_version(@analyze.parse_version("1.0.0"))
  let v2 = unwrap_version(@analyze.parse_version("2.0.0"))
  inspect(@analyze.compare(v1, v2), content="-1")
  inspect(@analyze.compare(v2, v1), content="1")
}

///|
test "compare different minor" {
  let v1 = unwrap_version(@analyze.parse_version("1.2.0"))
  let v2 = unwrap_version(@analyze.parse_version("1.3.0"))
  inspect(@analyze.compare(v1, v2), content="-1")
}

///|
test "compare different patch" {
  let v1 = unwrap_version(@analyze.parse_version("1.2.3"))
  let v2 = unwrap_version(@analyze.parse_version("1.2.4"))
  inspect(@analyze.compare(v1, v2), content="-1")
}

///|
test "compare prerelease vs stable" {
  let pre = unwrap_version(@analyze.parse_version("1.0.0-alpha"))
  let stable = unwrap_version(@analyze.parse_version("1.0.0"))
  inspect(@analyze.compare(pre, stable), content="-1")
  inspect(@analyze.compare(stable, pre), content="1")
}

///|
test "compare prerelease strings" {
  let v1 = unwrap_version(@analyze.parse_version("1.0.0-alpha"))
  let v2 = unwrap_version(@analyze.parse_version("1.0.0-beta"))
  inspect(@analyze.compare(v1, v2), content="-1")
}

///|
test "is outdated" {
  let current = unwrap_version(@analyze.parse_version("0.1.0"))
  let latest = unwrap_version(@analyze.parse_version("0.3.0"))
  assert_true(@analyze.is_outdated(current, latest))
  assert_false(@analyze.is_outdated(latest, current))
}

///|
test "satisfies exact match" {
  let v = unwrap_version(@analyze.parse_version("1.2.3"))
  assert_true(@analyze.satisfies(v, "1.2.3"))
  assert_false(@analyze.satisfies(v, "1.2.4"))
}

///|
test "satisfies caret" {
  let v = unwrap_version(@analyze.parse_version("1.2.3"))
  assert_true(@analyze.satisfies(v, "^1.2.0"))
  assert_true(@analyze.satisfies(v, "^1.0.0"))
  assert_false(@analyze.satisfies(v, "^2.0.0"))
  assert_false(@analyze.satisfies(v, "^1.3.0"))

  // ^0.y.z 只允许 patch 升级
  let v0 = unwrap_version(@analyze.parse_version("0.2.3"))
  assert_true(@analyze.satisfies(v0, "^0.2.0"))
  assert_false(@analyze.satisfies(v0, "^0.3.0"))
}

///|
test "satisfies tilde" {
  let v = unwrap_version(@analyze.parse_version("1.2.5"))
  assert_true(@analyze.satisfies(v, "~1.2.0"))
  assert_true(@analyze.satisfies(v, "~1.2.3"))
  assert_false(@analyze.satisfies(v, "~1.3.0"))
  assert_false(@analyze.satisfies(v, "~1.1.0"))
}

///|
test "satisfies tilde arrow" {
  let v = unwrap_version(@analyze.parse_version("0.2.1"))
  assert_true(@analyze.satisfies(v, "~> 0.2.0"))
  assert_false(@analyze.satisfies(v, "~> 0.3.0"))
}

///|
test "satisfies greater than or equal" {
  let v = unwrap_version(@analyze.parse_version("2.0.0"))
  assert_true(@analyze.satisfies(v, ">=1.0.0"))
  assert_true(@analyze.satisfies(v, ">=2.0.0"))
  assert_false(@analyze.satisfies(v, ">=3.0.0"))
}

///|
test "satisfies greater than" {
  let v = unwrap_version(@analyze.parse_version("2.0.0"))
  assert_true(@analyze.satisfies(v, ">1.0.0"))
  assert_false(@analyze.satisfies(v, ">2.0.0"))
}

///|
test "satisfies less than or equal" {
  let v = unwrap_version(@analyze.parse_version("1.5.0"))
  assert_true(@analyze.satisfies(v, "<=2.0.0"))
  assert_true(@analyze.satisfies(v, "<=1.5.0"))
  assert_false(@analyze.satisfies(v, "<=1.0.0"))
}

///|
test "satisfies less than" {
  let v = unwrap_version(@analyze.parse_version("1.0.0"))
  assert_true(@analyze.satisfies(v, "<2.0.0"))
  assert_false(@analyze.satisfies(v, "<1.0.0"))
}

///|
test "satisfies equal" {
  let v = unwrap_version(@analyze.parse_version("3.0.0"))
  assert_true(@analyze.satisfies(v, "=3.0.0"))
  assert_false(@analyze.satisfies(v, "=3.0.1"))
}
