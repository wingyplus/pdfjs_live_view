# PDFJs

A Phoenix LiveView component that renders PDF documents in the browser using
[PDF.js](https://mozilla.github.io/pdf.js/).

The component renders a wrapper element together with a colocated LiveView hook
that downloads the PDF on the client and paints every page into its own
`<canvas>`.

## Installation

### 1. Add the Hex package

Add `pdfjs_live_view` to the deps in your `mix.exs`:

```elixir
def deps do
  [
    {:pdfjs_live_view, "~> 0.1.0"}
  ]
end
```

Then fetch it:

```sh
mix deps.get
```

### 2. Install the JavaScript dependency

The colocated hook imports `pdfjs-dist`, so the package has to be available to
your assets bundler. Add it to `assets/package.json`:

```json
{
  "dependencies": {
    "pdfjs_live_view": "file:../deps/pdfjs_live_view",
    "pdfjs-dist": "^5.5.207"
  }
}
```

Install it with whichever bundler your app already uses (`bun install`,
`npm install`, …).

### 3. Register the colocated hook

Phoenix LiveView ships colocated hooks under `phoenix-colocated/<otp_app>`.
Import them and pass them to `LiveSocket` in `assets/js/app.js`:

```js
import { LiveSocket } from "phoenix_live_view";
import { Socket } from "phoenix";
import { hooks as colocatedHooks } from "phoenix-colocated/pdfjs_live_view";

const csrfToken = document
  .querySelector("meta[name='csrf-token']")
  ?.getAttribute("content");

const liveSocket = new LiveSocket("/live", Socket, {
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks },
});

liveSocket.connect();
```

### 4. Make sure `pdfjs-dist` resolves at bundle time

If your bundler resolves modules from `assets/node_modules`, the previous step
is enough. If you bundle with [`:bun`](https://hexdocs.pm/bun) (as the example
does), point `NODE_PATH` at both the Elixir `deps/` directory and the build
directory so `pdfjs-dist` can be found:

```elixir
# config/config.exs
config :bun,
  default: [
    args: ~w(build js/app.js --bundle --outdir=../priv/static/assets/js),
    cd: Path.expand("../assets", __DIR__),
    env: %{
      "NODE_PATH" =>
        Enum.join([Path.expand("../deps", __DIR__), Mix.Project.build_path()], ":")
    }
  ]
```

## Usage

Render a PDF from any LiveView or function component:

```heex
<PDFJs.render id="pdf-viewer" url="https://arxiv.org/pdf/2306.06391" />
```

`:url` accepts anything PDF.js can load — a remote URL (subject to CORS) or a
`data:` URL with base64-encoded PDF bytes. See `PDFJs.render/1` for the full
attribute list.

## Example app

A runnable Phoenix app is included under
[`examples/pdfjs_example`](examples/pdfjs_example):

```sh
cd examples/pdfjs_example
mix setup
mix phx.server
```

Then open <http://localhost:4000>.

## Documentation

Documentation can be generated with [ExDoc](https://github.com/elixir-lang/ex_doc)
and published on [HexDocs](https://hexdocs.pm). Once published, the docs can be
found at <https://hexdocs.pm/pdfjs_live_view>.
