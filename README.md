# toml

TOML 1.0 documents for [tiko](https://tiko-lang.net): parse a string or a file, then read values
by dotted path. Built on [tomlc17](https://github.com/cktan/tomlc17) by CK Tan (MIT), which ships
with this package as prebuilt libraries for windows-x86_64, linux-x86_64 and macos-arm64.

```
tiko add paulsquires/toml
```

```
#import "toml/toml"

dim as toml.Doc d
if toml.Parse( "[server]" & chr( 10 ) & "port = 8080", d ) then
    dim as int64 port
    if toml.GetInt64( d, "server.port", port ) then print "port"; port
else
    print "bad TOML: " & d.errmsg
end if
toml.Free( d )
```

## API

Module `toml/toml`:

- `toml.Doc` is a parsed document: `ok`, and `errmsg` when it is not.
- `toml.Parse( text, d )` and `toml.ParseFile( path, d )` parse, returning `ok`. Text is `ustring`
  (UTF-8) going in and coming out.
- `toml.Free( d )` releases a document. Freeing it twice does nothing.
- `toml.GetString`, `toml.GetInt64`, `toml.GetFloat64` (an integer is accepted) and `toml.GetBool`
  read the value at a dotted path into their last argument. Each returns false when the path is
  missing or holds another kind of value.
- `toml.Count( d, path )` is an array's length or a table's key count, -1 for anything else.
  `""` is the top table.
- `toml.Key( d, path, i )` is a table's i-th key, in document order.
- `toml.ItemString( d, path, i, s )` reads the i-th string of an array.

tomlc17's whole C API (`toml_parse`, `toml_seek`, `toml_get`, ...) comes with the import too, from
`toml/tomlc17.ti`, translated from `csrc/tomlc17.h` by `tiko c2t`.

## Linking

By default the shared library is used: `toml.dll`, `toml_linux_x86_64.so` or
`toml_macos_arm64.dylib`, which tiko copies beside your program. To link tomlc17 into the
program instead:

```
#import "toml/toml" link static
```

## Building the libraries

`csrc/` holds tomlc17 R261116 (`tomlc17.c`, `tomlc17.h`, `LICENSE-tomlc17`).
`bash csrc/build-natives.sh toml <target>` builds `lib/` for one target. On a `v*` tag,
`.github/workflows/natives.yml` builds all three and attaches them to the release, where
`tiko add` fetches them from.

## Licence

MIT (`LICENSE`); tomlc17 is MIT too (`csrc/LICENSE-tomlc17`).
