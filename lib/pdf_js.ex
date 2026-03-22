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

  attr :id, :string, required: true, doc: "The id of the viewer element."
  attr :class, :any, default: nil, doc: "CSS class for decorating the viewer container."
  attr :url, :string, required: true, doc: "The PDF URL to render."

  def viewer(assigns) do
    ~H"""
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Viewer">
      import * as pdfjsLib from "pdfjs-dist";
      import * as pdfjsViewer from "pdfjs-dist/web/pdf_viewer.mjs";

      export default {
        async mounted() {
          const url = this.el.dataset.url;
          const container = this.el.querySelector(".pdfjs-viewer-container");
          const toolbar = this.el.querySelector(".pdfjs-toolbar");

          const eventBus = new pdfjsViewer.EventBus();
          const linkService = new pdfjsViewer.PDFLinkService({ eventBus });

          const viewer = new pdfjsViewer.PDFViewer({
            container,
            eventBus,
            linkService,
          });

          linkService.setViewer(viewer);

          const pageNum = toolbar.querySelector("[data-page-num]");
          const pageCount = toolbar.querySelector("[data-page-count]");
          const zoomLevel = toolbar.querySelector("[data-zoom-level]");

          const updateToolbar = () => {
            pageNum.textContent = viewer.currentPageNumber;
            zoomLevel.textContent = Math.round(viewer.currentScale * 100) + "%";
          };

          eventBus.on("pagesinit", () => {
            viewer.currentScaleValue = "page-width";
            pageCount.textContent = viewer.pagesCount;
            updateToolbar();
          });

          eventBus.on("pagechanging", (evt) => {
            pageNum.textContent = evt.pageNumber;
          });

          eventBus.on("scalechanging", () => {
            zoomLevel.textContent = Math.round(viewer.currentScale * 100) + "%";
          });

          toolbar.querySelector("[data-prev]").addEventListener("click", () => {
            viewer.previousPage();
          });

          toolbar.querySelector("[data-next]").addEventListener("click", () => {
            viewer.nextPage();
          });

          toolbar.querySelector("[data-zoom-in]").addEventListener("click", () => {
            viewer.increaseScale({ steps: 1 });
          });

          toolbar.querySelector("[data-zoom-out]").addEventListener("click", () => {
            viewer.decreaseScale({ steps: 1 });
          });

          const pdf = await pdfjsLib.getDocument(url).promise;
          viewer.setDocument(pdf);
          linkService.setDocument(pdf, null);
        }
      }
    </script>
    <div id={@id} class={@class} phx-hook=".Viewer" data-url={@url} style="height: 100%; display: flex; flex-direction: column;">
      <div class="pdfjs-toolbar" style="display: flex; align-items: center; gap: 8px; padding: 6px 12px; background: #333; color: #fff; font-size: 14px; flex-shrink: 0;">
        <button data-prev aria-label="Previous page" style="background: none; border: none; color: #fff; cursor: pointer; padding: 4px 8px;">&#9664;</button>
        <span><span data-page-num>1</span> / <span data-page-count>1</span></span>
        <button data-next aria-label="Next page" style="background: none; border: none; color: #fff; cursor: pointer; padding: 4px 8px;">&#9654;</button>
        <span style="border-left: 1px solid #666; height: 20px;"></span>
        <button data-zoom-out aria-label="Zoom out" style="background: none; border: none; color: #fff; cursor: pointer; padding: 4px 8px;">&#8722;</button>
        <span data-zoom-level>100%</span>
        <button data-zoom-in aria-label="Zoom in" style="background: none; border: none; color: #fff; cursor: pointer; padding: 4px 8px;">&#43;</button>
      </div>
      <div style="flex: 1; position: relative; overflow: hidden;">
        <div class="pdfjs-viewer-container" style="position: absolute; inset: 0; overflow: auto;">
          <div id={"#{@id}-viewer"} class="pdfViewer"></div>
        </div>
      </div>
    </div>
    """
  end
end
