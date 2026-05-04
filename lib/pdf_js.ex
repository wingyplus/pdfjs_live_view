defmodule PDFJs do
  @moduledoc """
  A Phoenix LiveView components that render a PDF using [PDF.js](https://mozilla.github.io/pdf.js)
  """

  use Phoenix.Component

  @doc """
  Renders a PDF document inside a `<div>` wrapper.

  The component emits a wrapper element together with a colocated
  [LiveView hook](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.ColocatedHook.html)
  that loads [PDF.js](https://mozilla.github.io/pdf.js) on the client. When the
  hook mounts, it fetches the document at `:url`, then renders every page into
  its own `<canvas>` element appended to the wrapper. Canvases are scaled by
  `window.devicePixelRatio` so the output stays crisp on HiDPI displays, and the
  base PDF.js viewport is rendered at a `1.5` zoom factor.

  Because rendering happens in the browser, the page count is not known at
  render time on the server: the wrapper starts empty and is populated
  asynchronously once the document has been downloaded and decoded.

  ## Attributes

    * `:id` (`:string`, required) - the DOM id of the wrapper element. Required
      by Phoenix LiveView so the hook can be attached.
    * `:url` (`:string`, required) - the PDF source. Accepts either a URL that
      PDF.js can fetch (subject to CORS) or a `data:` URL containing
      base64-encoded PDF bytes.
    * `:class` (`:any`, default: `nil`) - optional CSS class applied to the
      wrapper element so callers can style the layout of the rendered pages.

  ## Examples

      <PDFJs.render id="pdf-viewer" url="https://arxiv.org/pdf/2306.06391" />

      <PDFJs.render
        id="invoice"
        class="border shadow"
        url={~p"/invoices/#{@invoice.id}.pdf"}
      />

  ## Client-side requirements

  The colocated hook imports `pdfjs-dist` and `pdfjs-dist/build/pdf.worker.mjs`,
  so the host application's JavaScript bundle must be able to resolve those
  modules (for example by adding `pdfjs-dist` to `assets/package.json`).
  """
  attr :id, :string, required: true, doc: "The id of the wrapper element."
  attr :class, :any, default: nil, doc: "CSS class for decorating a wrapper element."
  attr :url, :string, required: true, doc: "The PDF URL to render, it can be URL or base64 encoded."

  def render(assigns) do
    ~H"""
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Render">
      import * as pdfjsLib from "pdfjs-dist";
      import * as pdfjsWorker from "pdfjs-dist/build/pdf.worker.mjs";

      globalThis.pdfjsWorker = pdfjsWorker;

      export default {
        async mounted() {
          const url = this.el.dataset.url;
          const pdf = await pdfjsLib.getDocument(url).promise;
          const dpr = window.devicePixelRatio || 1;
          for (let pageNum = 1; pageNum <= pdf.numPages; pageNum++) {
            const page = await pdf.getPage(pageNum);
            const viewport = page.getViewport({ scale: 1.5 });
            const canvas = document.createElement("canvas");
            canvas.width = viewport.width * dpr;
            canvas.height = viewport.height * dpr;
            canvas.style.width = viewport.width + "px";
            canvas.style.height = viewport.height + "px";
            this.el.appendChild(canvas);
            const ctx = canvas.getContext("2d");
            ctx.scale(dpr, dpr);
            await page.render({ canvasContext: ctx, viewport }).promise;
          }
        }
      }
    </script>
    <div id={@id} class={@class} phx-hook=".Render" data-url={@url}></div>
    """
  end
end
