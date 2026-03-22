import "pdfjs-dist/web/pdf_viewer.css";
import * as pdfjsWorker from "pdfjs-dist/build/pdf.worker.mjs";

/**
 * Setup the PDF.js global worker. Call this once before using any PDF.js components.
 */
export function setupWorker() {
  globalThis.pdfjsWorker = pdfjsWorker;
}
