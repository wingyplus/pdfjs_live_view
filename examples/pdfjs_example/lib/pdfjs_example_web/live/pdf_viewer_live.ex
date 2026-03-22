defmodule PdfjsExampleWeb.PdfViewerLive do
  use PdfjsExampleWeb, :live_view

  def render(assigns) do
    ~H"""
    <PDFJs.viewer id="pdf-viewer" url="https://arxiv.org/pdf/2306.06391" class="h-full" />
    """
  end

  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
