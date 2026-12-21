# MoonBit

In this tutorial you'll build a [MoonBit](https://www.moonbitlang.com/)
component that implements the [`adder` world][adder-wit]. You'll generate
bindings from WebAssembly Interface Types (WIT), implement one function in
MoonBit, and call it from Wasmtime.

[adder-wit]: https://github.com/bytecodealliance/component-docs/blob/main/component-model/examples/tutorial/wit/adder/world.wit

## 1. Install the tools

Install [MoonBit](https://www.moonbitlang.com/download) and download the
following command-line tools from their release pages:

- [`wit-bindgen`](https://github.com/bytecodealliance/wit-bindgen/releases) generates the MoonBit project and bindings.
- [`wasm-tools`](https://github.com/bytecodealliance/wasm-tools/releases) packages the compiled module as a component.
- [Wasmtime](https://github.com/bytecodealliance/wasmtime/releases) runs the component.

If you have [Rust and Cargo](https://www.rust-lang.org/tools/install), you can
also install the three tools with:

```sh
cargo install --locked wit-bindgen-cli@0.64.1
cargo install --locked wasm-tools
cargo install --locked wasmtime-cli
```

Check your installation:

```sh
moon version --all
wit-bindgen --version
wasm-tools --version
wasmtime --version
```

This guide was tested with MoonBit `v1.0.0-rc2`, `wasm-tools 1.254.0`, and
Wasmtime `49.0.1`. The generated code shown below reflects
[wit-bindgen #1817](https://github.com/bytecodealliance/wit-bindgen/pull/1817).
With `wit-bindgen-cli 0.64.1`, the declaration is in a separate file in the
same package. The implementation and build commands work with both versions.

## 2. Define the interface

Create a project directory and run the remaining commands from there:

```sh
mkdir moonbit-adder && cd moonbit-adder
mkdir wit
```

Create `wit/world.wit` with the following content:

```wit
{{#include ../../../examples/tutorial/wit/adder/world.wit}}
```

The `adder` world exports the `add` interface from the package
`docs:adder@0.1.0`. Its only function takes two unsigned 32-bit integers
and returns their sum.

## 3. Generate the MoonBit bindings

```sh
wit-bindgen moonbit wit
```

The generator creates a complete MoonBit module. Three files are especially
useful here:

- `moon.mod` names the module `docs/adder` and sets `preferred_target = "wasm"`.
- `gen/moon.pkg` configures the entry package as a foreign library.
- `gen/interface/docs/adder/add/ffi.mbt` declares the function you need to implement:

```moonbit
declare pub fn add(x : UInt32, y : UInt32) -> UInt32
```

At this point, `moon check` reports that `add` has no implementation.
The generator also writes the Wasm exports in `gen/ffi.mbt`, so you don't
need to configure the exports yourself.

## 4. Implement the function

Create **`gen/interface/docs/adder/add/add.mbt`** next to `ffi.mbt`:

```moonbit
{{#include ../../../examples/tutorial/moonbit/adder/add.mbt}}
```

MoonBit matches the definition to the declaration because both files belong
to the same package. Keeping your code in `add.mbt` lets you regenerate the
bindings without overwriting the implementation.

> [!NOTE]
> In this implementation, `UInt32` addition wraps around modulo 2³².
> For example, adding `1` to `4,294,967,295` returns `0`. The WIT function
> returns only a `u32`, so the return value alone cannot tell you whether
> the sum overflowed. The advanced example below uses a WIT `result` to
> distinguish a sum from an overflow error.

## 5. Build the component

Check the implementation and compile the core Wasm module in release mode:

```sh
moon check
moon build --release
```

The release build writes `_build/wasm/release/build/gen/gen.wasm`.
Embed the WIT world in that module, then wrap it in a component:

```sh
wasm-tools component embed wit _build/wasm/release/build/gen/gen.wasm \
    --encoding utf16 --output adder.wasm
wasm-tools component new adder.wasm --output adder.component.wasm
```

Validate the component and inspect its public interface:

```sh
wasm-tools validate adder.component.wasm
wasm-tools component wit adder.component.wasm
```

Validation succeeds silently. The second command should show the exported
`docs:adder/add@0.1.0` interface:

```wit
package root:component;

world root {
  export docs:adder/add@0.1.0;
}
package docs:adder@0.1.0 {
  interface add {
    add: func(x: u32, y: u32) -> u32;
  }
}
```

## 6. Test the component

Invoke the exported function directly with Wasmtime:

```console
$ wasmtime run --invoke 'add(10, 20)' adder.component.wasm
30
```

You can also use this book's [Rust example host][example-host]. From
`moonbit-adder`, clone the book into a sibling directory so MoonBit won't
pick up other examples as part of your module. Then run the host with Cargo:

```sh
git clone https://github.com/bytecodealliance/component-docs.git ../component-docs
cargo run --locked --manifest-path ../component-docs/component-model/examples/example-host/Cargo.toml \
    -- 5 3 adder.component.wasm
```

The host prints `5 + 3 = 8`.

[example-host]: https://github.com/bytecodealliance/component-docs/blob/main/component-model/examples/example-host/README.md

## Advanced: Handle errors from an imported interface

The previous component exported `add`. Now consider a **caller** that imports
a version of `add` that can report overflow. Start a separate project so the
two WIT definitions stay independent:

```sh
mkdir ../adder-with-error && cd ../adder-with-error
mkdir wit
```

Save the following as `wit/world.wit`:

```wit
{{#include ../../../examples/tutorial/moonbit/adder-with-error/world.wit}}
```

Generate the bindings with `--derive-error` to turn `computation-error` into a
MoonBit [suberror](https://docs.moonbitlang.com/en/latest/language/error-handling.html#error-types)
named `ComputationError`:

```sh
wit-bindgen moonbit wit --derive-error
```

The imported function still returns a `Result`. To call it from your own
package, create `moon.pkg` in the project root:

```moonbit
{{#include ../../../examples/tutorial/moonbit/adder-with-error/moon.pkg}}
```

Next to `moon.pkg`, create `checked_add.mbt`:

```moonbit
{{#include ../../../examples/tutorial/moonbit/adder-with-error/checked_add.mbt}}
```

`unwrap_or_error()` returns the sum on success and raises
`@add.ComputationError::Overflow` on failure. Run `moon check` to type-check
the caller. Running the caller requires a provider of this fallible interface.

## Other binding options

- `--derive-debug` and `--derive-eq` derive `Debug` and `Eq` for generated types.
- `--project-name` overrides the module name inferred from the WIT package.
- `--ignore-module-file` preserves an existing `moon.mod`.
- `--gen-dir` changes the entry package directory from `gen`. Use the
  corresponding output path printed by `moon build --release` when embedding WIT.

Run `wit-bindgen moonbit --help` for the full list of options.

## References and Further Reading

- [MoonBit Official Website](https://www.moonbitlang.com/)
- [MoonBit Language Documentation](https://docs.moonbitlang.com/)
- [WebAssembly Component Model](https://component-model.bytecodealliance.org/)
- [WIT Format Specification](https://component-model.bytecodealliance.org/design/wit.html)
- [`wit-bindgen` Documentation](https://github.com/bytecodealliance/wit-bindgen)
- [WebAssembly Tools](https://github.com/bytecodealliance/wasm-tools)
- [Wasmtime Runtime](https://wasmtime.dev/)
- [Component Model Examples](https://github.com/bytecodealliance/component-docs/tree/main/component-model/examples)
