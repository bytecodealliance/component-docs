# C# Tooling

WebAssembly components in C# can be built with [componentize-dotnet][componentize-dotnet],
a NuGet package that can be used to create a fully ahead-of-time-compiled component,
giving .NET developers a component experience comparable to those in Rust and TinyGo.

[componentize-dotnet]: https://github.com/bytecodealliance/componentize-dotnet

Components can also be built with [NetWasm](#building-a-component-with-netwasm),
an ahead-of-time C# compiler that produces WASI 0.3 components.

## Building a Component with `componentize-dotnet`

[`componentize-dotnet`][componentize-dotnet] serves as a one-stop shop, wrapping several tools into one:

- [NativeAOT-LLVM](https://github.com/dotnet/runtimelab/tree/feature/NativeAOT-LLVM) (compilation)
- [wit-bindgen](https://github.com/bytecodealliance/wit-bindgen) (WIT imports and exports)
- [wasm-tools](https://github.com/bytecodealliance/wasm-tools) (component conversion)
- [WASI SDK](https://github.com/WebAssembly/wasi-sdk) (SDK used by NativeAOT-LLVM)
- [Wac](https://github.com/bytecodealliance/wac) (used to compose components)

First, install the .NET SDK. For this walkthrough, we’ll use the [.NET 10 SDK preview][dotnet-sdk].
You should also have [wasmtime](https://wasmtime.dev/) installed so you can run the binary that you produce.
You will also need to install [wac][wac] for composing components.

[dotnet-sdk]: https://dotnet.microsoft.com/en-us/download/dotnet/10.0
[wasmtime]: https://wasmtime.dev/
[wac]: https://github.com/bytecodealliance/wac

## 1. Create a new project

Once you have the .NET SDK installed, create a new project:

```sh
dotnet new install BytecodeAlliance.Componentize.DotNet.Templates
dotnet new componentize.wasi.cli -o adder
cd adder
```

## 2. Create or download your WIT world

Next, create or download the WIT world you would like to target.

For this example we will use a WIT file containing two worlds
(we'll only use the `example` world at first).
Copy and paste the following into a new file called "`wit/component.wit`".

```wit
{{#include ../../../examples/tutorial/csharp/adder/world-hostapp.wit}}
```

In the `adder.csproj` project file, add a new `<ItemGroup>`
at the same level as the existing `<ItemGroup>`:

```xml
<ItemGroup>
    <Wit Update="wit/component.wit" World="example" />
</ItemGroup>
```

Since this component will only export functionality, dotnet considers this a library project.
Let's update the `<OutputType>` to be a library in the `adder.csproj`:

```diff
- <OutputType>Exe</OutputType>
+ <OutputType>Library</OutputType>
```

And remove the automatically generated `Program.cs` file:

```bash
rm Program.cs
```

## 3. Write the implementation for the `adder` world

If you try to build the project with `dotnet build`, you'll get an error like the following:

```
➜ dotnet build
Restore complete (8.6s)
You are using a preview version of .NET. See: https://aka.ms/dotnet-support-policy
  adder failed with 1 error(s) (25.6s)
    /path/to/adder/obj/Debug/net10.0/wasi-wasm/wit_bindgen/AdderWorld.wit.exports.docs.adder.v0_1_0.AddInterop.cs(15,19): error CS0103: The name 'AddImpl' does not exist in the current context

Build failed with 1 error(s) in 34.6s
```

This is because we've promised an implementation, but haven't yet written one for the `example` world.

To fix this, add the following code in a file called `Component.cs`:

```csharp
{{#include ../../../examples/tutorial/csharp/adder/Component.cs}}
```

Then, we can build our component:

```sh
dotnet build
```

The component will be available at `bin/Debug/net10.0/wasi-wasm/native/adder.wasm`.

### 4. (optional) Run the component from the example host

The following section requires you to have [a Rust toolchain][rust] installed.

{{#include ../example-host-part1.md}}

A successful run should show the following output
(of course, the paths to your example host and adder component will vary):

{{#include ../example-host-part2.md}}

[rust]: https://www.rust-lang.org/learn/get-started

## Building a component that imports an interface

So far, we've been dealing with library components.
Now we will be creating a command component that implements the `hostapp` world.
This component will import the `add` interface that is exported from our `adder` component
and call the `add` function.
We will later compose this command component with the `adder` library component we just built.

Now we will be taking the `adder` component and executing it from another WebAssembly component.

`dotnet new componentize.wasi.cli` creates a new project that creates an executable.

Change to the parent directory of your current project and create a new project:

```sh
cd ..
dotnet new componentize.wasi.cli -o host-app
cd host-app
```

Copy the following WIT file into a file called `wit/add.wit` in your project:

```wit
{{#include ../../../examples/tutorial/csharp/adder/world-hostapp.wit}}
```

Add it to your `host-app.csproj` project file as a new `ItemGroup` at the top level:

```xml
<ItemGroup>
    <Wit Update="wit/add.wit" World="hostapp" />
</ItemGroup>
```

Notice how the `World` changed from `example` to `hostapp`.
The previous examples focused on implementing the class library
for this WIT file—the `export` functions.
Now we'll be focusing on the executable side of the application—the `hostapp` world.

Modify `Program.cs` to look like this:

```csharp
{{#include ../../../examples/tutorial/csharp/adder/Program.cs}}
```

Once again, compile your component with `dotnet build`:

```sh
$ dotnet build
Restore complete (0.4s)
You are using a preview version of .NET. See: https://aka.ms/dotnet-support-policy
  host-app succeeded (1.1s) → bin/Debug/net10.0/wasi-wasm/host-app.dll

Build succeeded in 2.5s
```

At this point, you'll have two WebAssembly components:

1. A component that implements the `example` world.
2. A component that implements the `hostapp` world.

Since the `host-app` component depends on the `add` function which is defined in the `example` world,
it needs to be composed with the first component.
You can compose your `host-app` component with your `adder` component
by running [`wac plug`](https://github.com/bytecodealliance/wac):

```sh
wac plug \
    bin/Debug/net10.0/wasi-wasm/native/host-app.wasm \
    --plug ../adder/bin/Debug/net10.0/wasi-wasm/native/adder.wasm \
    -o main.wasm
```

If you get an error message like:

```
error: the socket component had no matching imports for the plugs that were provided
```

then make sure that the package names in both .wit files
(the one for your `adder` component and the one for your `host-app` component) are the same.

You can also automate the process by adding the following to your `host-app.csproj`:

```xml
<Target Name="ComposeWasmComponent" AfterTargets="Publish">
    <PropertyGroup>
        <EntrypointComponent>bin/$(Configuration)/$(TargetFramework)/wasi-wasm/native/host-app.wasm</EntrypointComponent>
        <DependencyComponent>../adder/bin/$(Configuration)/$(TargetFramework)/wasi-wasm/native/adder.wasm</DependencyComponent>
    </PropertyGroup>
    <MakeDir Directories="dist" />
    <Exec Command="$(WacExe) plug $(EntrypointComponent) --plug $(DependencyComponent) -o dist/main.wasm" />
</Target>
```

This requires your original `adder.wasm` component to be in `../adder`
relative to the directory your `host-app` component is in.

If you run `dotnet build` again, you will have a composed component in `./dist/main.wasm`.

Then you can run the composed component:

```sh
wasmtime run ./dist/main.wasm
1 + 2 = 3
```

## Using registries

WIT packages and components can be distributed through
[OCI registries](../../composing-and-distributing/distributing.md),
such as the GitHub Container Registry.
`componentize-dotnet` can pull WIT from a registry as part of the build,
and the components it produces can be published with [`wkg`][wkg].

[wkg]: https://github.com/bytecodealliance/wasm-pkg-tools

### Pulling WIT from a registry

Instead of copying a WIT file into your project,
you can reference a WIT package stored in an OCI registry
by adding a `Registry` attribute to the `Wit` item.
The value is an OCI reference;
the `Include` path is where the package is saved.

For example, the `docs:adder` package used in this guide
is published at `ghcr.io/bytecodealliance/docs/adder`.
To build the `adder` component against it,
replace the `<ItemGroup>` you added to `adder.csproj` in [step 2](#2-create-or-download-your-wit-world) with:

```xml
<ItemGroup>
    <Wit Remove="**\*.wit" />
    <Wit Include="wit/adder.wasm" World="adder" Registry="ghcr.io/bytecodealliance/docs/adder:0.1.0" />
</ItemGroup>
```

The `Remove` line stops the build from also picking up `.wit` files in your project,
such as `wit/component.wit` from step 2.

On `dotnet build`, `componentize-dotnet` runs `wkg oci pull`
(`wkg` ships with the NuGet package, so there's nothing extra to install)
to download the package to `wit/adder.wasm`,
then generates bindings from it.
The package is a WIT package encoded as a Wasm binary;
to read the WIT it contains, run:

```sh
wasm-tools component wit wit/adder.wasm
```

The published package names its world `adder` rather than `example`,
so the generated namespace changes too.
Update the first line of `Component.cs` to:

```csharp
namespace AdderWorld.wit.exports.docs.adder.v0_1_0;
```

You can list several `Wit` items with a `Registry` attribute in the same project,
for example to target worlds from both `wasi:cli` and `wasi:http`:

```xml
<ItemGroup>
    <Wit Remove="**\*.wit" />
    <Wit Include="wit/cli.wasm" World="command" Registry="ghcr.io/webassembly/wasi/cli:0.2.0" />
    <Wit Include="wit/http.wasm" World="proxy" Registry="ghcr.io/webassembly/wasi/http:0.2.0" />
</ItemGroup>
```

### Publishing your component

`componentize-dotnet` doesn't publish components itself.
Once you've built one, [install `wkg`][wkg] and push the component to an OCI registry:

```sh
wkg oci push ghcr.io/<your-user>/adder:0.1.0 bin/Debug/net10.0/wasi-wasm/native/adder.wasm
```

Or, with `wkg` configured for your namespace, publish it by package name:

```sh
wkg publish bin/Debug/net10.0/wasi-wasm/native/adder.wasm --package docs:adder@0.1.0
```

See [Distributing and Fetching Components and WIT](../../composing-and-distributing/distributing.md)
for how to configure `wkg`, authenticate with a registry, and publish WIT packages.

Check out the [componentize-dotnet docs][componentize-dotnet-docs] for more configuration options.

[componentize-dotnet-docs]: https://github.com/bytecodealliance/componentize-dotnet

## Building a Component with NetWasm

[NetWasm][netwasm] compiles C# ahead of time to WebAssembly.
It is an MSBuild SDK on NuGet: `dotnet build` generates C# bindings from a WIT world
and produces a WASI 0.3 component, with no other toolchain to install.
The compiler is free for individuals, non-commercial open-source work,
and small and medium-sized businesses under the [NetWasm Community License][netwasm-licensing];
the runtime and libraries it puts in a component are MIT or Apache-2.0 licensed.

You will need the [.NET SDK][dotnet-sdk] 10.0.303 or newer,
and [Wasmtime][wasmtime] 50 or newer to run the component.

### 1. Create the project

Create a directory called `adder`, and save the `adder` world in `wit/world.wit` inside it:

```wit
{{#include ../../../examples/tutorial/wit/adder/world.wit}}
```

Then add this `adder.csproj` next to the `wit` directory:

```xml
<Project Sdk="NetWasm.Sdk/0.17.1">
  <PropertyGroup>
    <OutputType>Component</OutputType>
    <TargetFramework>net10.0-netwasm</TargetFramework>
    <NetWasmWitPath>$(MSBuildProjectDirectory)/wit</NetWasmWitPath>
    <NetWasmWorld>docs:adder/adder@0.1.0</NetWasmWorld>
  </PropertyGroup>
  <ItemGroup>
    <NetWasmWit Include="wit" Namespace="Adder" />
  </ItemGroup>
</Project>
```

`NetWasmWorld` selects the world the component exports,
and the `NetWasmWit` item generates C# bindings for it in the `Adder` namespace.

### 2. Implement the `adder` world

The generated bindings declare `AdderExports.Add` as a partial method.
Implement it in `Adder.cs`:

```csharp
namespace Adder;

public static partial class AdderExports
{
    public static partial uint Add(uint x, uint y) => x + y;
}
```

### 3. Build and run the component

```sh
dotnet publish -c Release -o publish
wasmtime run --invoke 'add(1, 2)' publish/adder.wasm
```

The second command prints `3`.

The component uses WASI 0.3, so the
[example host](https://github.com/bytecodealliance/component-docs/tree/main/component-model/examples/example-host)
in this repository, which links WASI 0.2, cannot instantiate it.

The [NetWasm documentation][netwasm-wit] covers WIT imports, HTTP services and other hosts.

[netwasm]: https://github.com/zion-sati/NetWasm
[netwasm-licensing]: https://github.com/zion-sati/NetWasm/blob/main/docs/licensing.md
[netwasm-wit]: https://github.com/zion-sati/NetWasm/blob/main/docs/wit-bindings.md
