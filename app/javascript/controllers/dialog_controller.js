import { Controller } from "@hotwired/stimulus"

// Manages the modal that lives inside the "modal" Turbo Frame.
// Closing simply empties the frame so the dialog disappears.
export default class extends Controller {
  close() {
    const frame = document.getElementById("modal")
    if (frame) frame.innerHTML = ""
  }

  // Only close when the click lands on the backdrop itself, not the dialog.
  closeBackground(event) {
    if (event.target === this.element) this.close()
  }
}
