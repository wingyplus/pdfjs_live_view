defmodule PDFJs do
  @moduledoc """
  A Phoenix LiveView components that render a PDF using [PDF.js](https://mozilla.github.io/pdf.js)
  """

  use Phoenix.Component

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
