import { Controller } from "@hotwired/stimulus"

// Live-previews an activity type's color-coded chip as the user edits the
// name, icon, and color, and keeps the color input and hex text field in sync.
export default class extends Controller {
  static targets = ["name", "icon", "color", "hex", "preview", "previewIcon", "previewLabel"]

  connect() {
    this.preview()
  }

  // Color input changed -> mirror into the hex text field, then repaint.
  preview() {
    if (this.hasColorTarget && this.hasHexTarget) {
      this.hexTarget.value = this.colorTarget.value
    }
    this.repaint()
  }

  // Hex text field changed -> push a valid value into the color input.
  syncFromHex() {
    const value = this.hexTarget.value.trim()
    if (/^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/.test(value) && this.hasColorTarget) {
      this.colorTarget.value = value
    }
    this.repaint()
  }

  repaint() {
    if (this.hasColorTarget && this.hasPreviewTarget) {
      this.previewTarget.style.backgroundColor = this.colorTarget.value
    }
    if (this.hasNameTarget && this.hasPreviewLabelTarget) {
      this.previewLabelTarget.textContent = this.nameTarget.value || "Activity"
    }
    if (this.hasIconTarget && this.hasPreviewIconTarget) {
      this.previewIconTarget.textContent = this.iconTarget.value || "•"
    }
  }
}
