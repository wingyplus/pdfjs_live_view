import { LiveSocket } from "phoenix_live_view";
import { Socket } from "phoenix";
import { hooks as colocatedHooks } from "phoenix-colocated/pdfjs_live_view";
import { setupWorker } from "pdfjs_live_view";

setupWorker();

let csrfToken = document
  .querySelector("meta[name='csrf-token']")
  ?.getAttribute("content");

let liveSocket = new LiveSocket("/live", Socket, {
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks },
});

liveSocket.connect();
